#Requires -Version 7.0
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "High")]
param(
  [switch]$CheckOnly,
  [string]$TerraformPath = "terraform"
)

$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $false
$root = $PSScriptRoot
$inputsPath = Join-Path $root "config\inputs.yaml"
$platformPath = Join-Path $root "config\platform-landing-zone.tfvars"
$bootstrapPath = Join-Path $root "sources\bootstrap"
$additionalFiles = @(
  (Join-Path $root "config\lib")
  (Join-Path $root "overlays\main.connectivity.virtual.wan.tf")
  (Join-Path $root "overlays\modules")
  (Join-Path $root "overlays\tests")
)

Import-Module powershell-yaml -ErrorAction Stop
$settings = Get-Content -LiteralPath $inputsPath -Raw | ConvertFrom-Yaml -Ordered

# ALZ 7.1.5 prioritizes file/environment values over CLI paths. Reject stale wiring.
foreach ($key in @("bootstrap_module_override_folder_path", "starter_additional_files", "output_folder_path")) {
  if ($settings.Contains($key) -or [Environment]::GetEnvironmentVariable("ALZ_$key")) {
    throw "Remove $key from inputs.yaml and ALZ_$key from this process; the launcher supplies this path."
  }
}

foreach ($key in @("root_parent_management_group_id", "github_organization_name", "service_name", "environment_name")) {
  $value = [string]$settings[$key]
  if ([string]::IsNullOrWhiteSpace($value) -or $value -match "[<>]") {
    throw "Set customer input '$key' in config\inputs.yaml."
  }
}

$subscriptions = @()
foreach ($role in @("management", "identity", "connectivity", "security")) {
  $value = [string]$settings.subscription_ids[$role]
  $id = [guid]::Empty
  if (-not [guid]::TryParse($value, [ref]$id) -or $id -eq [guid]::Empty) {
    throw "Set a real customer subscription GUID for '$role' in config\inputs.yaml."
  }
  $subscriptions += $id.ToString()
}
if (@($subscriptions | Select-Object -Unique).Count -ne 4) {
  throw "This architecture places four distinct platform subscriptions into different management groups."
}
$bootstrapSubscription = [guid]::Empty
if (-not [guid]::TryParse([string]$settings.bootstrap_subscription_id, [ref]$bootstrapSubscription) -or
    $bootstrapSubscription -eq [guid]::Empty) {
  throw "Set bootstrap_subscription_id in config\inputs.yaml."
}

foreach ($key in @("github_personal_access_token", "github_runners_personal_access_token")) {
  if ($settings[$key] -ne "<$key>") {
    throw "Keep the literal <$key> placeholder in inputs.yaml. Supply the PAT through TF_VAR_$key."
  }
}
if ($settings.iac_type -ne "terraform" -or $settings.bootstrap_module_name -ne "alz_github" -or
    $settings.starter_module_name -ne "platform_landing_zone" -or
    $settings.starter_module_version -ne "v17.7.0" -or $settings.terraform_version -ne "1.14.9") {
  throw "The starter/tool pins differ from the tested package. Revalidate before changing this profile."
}
if ($settings.bootstrap_location -isnot [string] -or
    $settings.bootstrap_location -cnotmatch '^[a-z][a-z0-9]+$') {
  throw "Set bootstrap_location to a canonical Azure region name, for example uaenorth or westeurope."
}
foreach ($key in @("ALZ_bootstrap_location", "TF_VAR_azure_location")) {
  $override = [Environment]::GetEnvironmentVariable($key)
  if ($null -ne $override -and $override -ne $settings.bootstrap_location) {
    throw "Remove conflicting $key; select bootstrap_location in config\inputs.yaml."
  }
}
foreach ($key in @("ALZ_management_group_settings", "TF_VAR_management_group_settings")) {
  if ($null -ne [Environment]::GetEnvironmentVariable($key)) {
    throw "Remove $key; select policy identity location in config\platform-landing-zone.tfvars."
  }
}

if ($settings.use_self_hosted_runners -ne $true -or
    $settings.use_private_networking -ne $true -or $settings.allow_storage_access_from_my_ip -ne $false) {
  throw "This package represents the private-runner profile. Review a different design separately."
}

foreach ($path in @($bootstrapPath, $platformPath) + $additionalFiles) {
  if (-not (Test-Path -LiteralPath $path)) {
    throw "Required package source is missing: $path"
  }
}
foreach ($name in @("ci", "cd")) {
  $path = Join-Path $bootstrapPath "alz\github\actions\terraform\templates\workflows\$name-template.yaml"
  $text = Get-Content -LiteralPath $path -Raw
  $expected = if ($name -eq "ci") { 1 } else { 2 }
  if ([regex]::Matches($text, 'ARM_PROVIDER_ENHANCED_VALIDATION_LOCATIONS:\s*"false"').Count -ne $expected -or
      $text -match "ARM_PROVIDER_ENHANCED_VALIDATION:") {
    throw "The expected AzureRM location-validation guards are missing or conflicting in $name."
  }
}

$terraform = (Get-Command $TerraformPath -ErrorAction Stop).Source
$versionJson = & $terraform version -json
if ($LASTEXITCODE -ne 0) { throw "Cannot inspect the selected Terraform executable." }
if (($versionJson | ConvertFrom-Json).terraform_version -ne "1.14.9") {
  throw "Use Terraform 1.14.9 for the workflow-matching format check; pass its path with -TerraformPath."
}
& $terraform fmt -check $platformPath
if ($LASTEXITCODE -ne 0) {
  throw "Run Terraform 1.14.9 fmt on config\platform-landing-zone.tfvars after the last edit, then retry."
}
& $terraform fmt -check -recursive (Join-Path $root "overlays")
if ($LASTEXITCODE -ne 0) { throw "Staged Terraform files fail formatting." }

$regionJson = 'jsonencode({errors=local.region_selection_errors,policy_identity_location=var.management_group_settings.location})' |
  & $terraform "-chdir=$(Join-Path $root 'checks')" console -no-color "-var-file=$platformPath"
if ($LASTEXITCODE -ne 0) { throw "Cannot evaluate the customer-selected policy identity location." }
$regionSelection = ($regionJson | ConvertFrom-Json) | ConvertFrom-Json
if (@($regionSelection.errors).Count -gt 0) {
  throw ("Region selection failed: " + ($regionSelection.errors -join "; "))
}
Write-Output "Bootstrap region: $($settings.bootstrap_location); policy identity region: $($regionSelection.policy_identity_location); workloads: saudiarabiaeast."
Write-Output "Region syntax is checked offline; service availability, subscription access and quota must be verified before deployment."

Write-Output "Local customer-input, path, template-guard and Terraform-format checks passed."
Write-Output "These offline checks do not verify Azure/GitHub permissions, IPAM, regional capacity or production readiness."
if ($CheckOnly) { return }

Import-Module ALZ -RequiredVersion 7.1.5 -ErrorAction Stop
foreach ($key in @("github_personal_access_token", "github_runners_personal_access_token")) {
  if ([string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable("TF_VAR_$key"))) {
    throw "Set TF_VAR_$key securely in this PowerShell process before starting bootstrap."
  }
}

$profile = "Saudi workloads; bootstrap region $($settings.bootstrap_location), policy identity region $($regionSelection.policy_identity_location); monitoring/Firewall/Resolver/DDoS/gateways omitted. GitHub Free creates public repos. Review customer approvals, outside-contributor policy, IPAM, RBAC and naming first."
if (-not $PSCmdlet.ShouldProcess($profile, "Run the official ALZ bootstrap with this reviewed customer profile")) {
  return
}

# Keep only the replacement AzureRM setting; never let the wizard rewrite prepared inputs.
if (Test-Path Env:\ARM_PROVIDER_ENHANCED_VALIDATION) {
  Remove-Item Env:\ARM_PROVIDER_ENHANCED_VALIDATION
}
$env:ARM_PROVIDER_ENHANCED_VALIDATION_LOCATIONS = "false"
# The exact import above replaces the unpinned online latest-version lookup.
Deploy-Accelerator `
  -skipAlzModuleVersionRequirementsCheck `
  -inputs $inputsPath, $platformPath `
  -starterAdditionalFiles $additionalFiles `
  -bootstrapModuleOverrideFolderPath $bootstrapPath `
  -output (Join-Path $root "output")
