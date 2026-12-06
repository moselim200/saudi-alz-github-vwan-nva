> **Region-portability revision:** Bootstrap and policy identity regions are now
> independent customer inputs. UAE North is only the retained default.
> Read [region selection and existing-state cautions](REGION-SELECTION.md)
> before the historical instructions below. No automatic migration or live region validation is implied.

# Current publication note

GitHub vWAN NVA-ready: **Customer-reported verified** as of 22 November 2026.

GitHub verification is reported by the package owner. No independent run evidence or NVA traffic/security certification accompanies this publication. Azure DevOps scenarios are not represented as end-to-end verified. No production-readiness or failure-free guarantee.

Historical preparation/test statements in earlier guide sections are superseded by this publication status. No deployment source or input values changed for publication; only documentation/manifests/hashes changed. Inactive tfvars-only scenario candidates were omitted to avoid confusing them with verified active packages.

See [exact changed files and generated locations](FILE-CHANGES.md).

## Historical change record

# Changes from the initial ALZ deployment through bootstrap

## Revision 5: common launcher fix and Word instructions

The vWAN launcher now passes the official
`-skipAlzModuleVersionRequirementsCheck` switch, retaining its exact ALZ 7.1.5
import. This avoids the online latest-release lookup that failed on a machine
with an Azure Artifacts feed requiring an undiscoverable credential provider.
All other prerequisite checks and vWAN-specific staging remain unchanged.
No signed installed module, feed registration or Terraform source is changed.

Customer instructions and the review checklist are also supplied as
`CUSTOMER-GUIDE-VWAN-NVA-READY.docx` in this directory. This is a package update,
not a reason to rerun an existing deployment or delete its state/resources.
The previously recorded CD status below is historical; it was not refreshed
for this documentation update.
Three focused stubbed launcher cases passed: required-input rejection, offline
isolation and exact vWAN forwarding with the narrow version-check switch and
the exact ALZ import retained. No Azure/GitHub operation was performed.

## Scope and evidence

The starting point was the official Terraform/GitHub Virtual WAN ALZ accelerator.
The target remained Saudi Arabia East. This preparation preserves a **reduced
baseline**, not the complete default ALZ monitoring/security design.

An earlier platform deployment succeeded after troubleshooting. A separate
fresh-bootstrap test then moved every known fix into local source **before**
bootstrap, rather than repairing generated GitHub repositories. The latest
fresh bootstrap completed and its first CI succeeded on 18 November 2026.
The clean test's CD was still running when this handover was prepared; no
first-attempt platform apply success is claimed here.

## Complete functional and procedural change register

| Area | What changed | Why / boundary |
| --- | --- | --- |
| Workload location | Retained `starter_locations = ["saudiarabiaeast"]`. | Do not move workloads to UAE to work around provider metadata. |
| Provider metadata | Set `ARM_PROVIDER_ENHANCED_VALIDATION_LOCATIONS: "false"` in CI plan, CD plan and CD apply job environments. | AzureRM's public location metadata rejected Saudi although the test subscription exposed it. Does not prove service availability. |
| Provider setting compatibility | Removed the legacy process setting `ARM_PROVIDER_ENHANCED_VALIDATION` when using the replacement location setting. | AzureRM rejects both being defined together, even if both are false. |
| Backup Private DNS | Added `saudiarabiaeast = "sae"` to the pinned local DNS root, retaining upstream fallback elsewhere. | Saudi geo-code metadata was null. The zone was confirmed from Azure's `privateLinkResources` API as `privatelink.sae.backup.windowsazure.com`. |
| Module wiring | Root Virtual WAN selects `./modules/vendor/virtual-wan`; that root selects `../private-dns-zones`. Unchanged child sources remain immutable Git references. | Carries the DNS fix without editing downloaded `.terraform` caches or changing resource addresses. |
| DNS policy | Set the real upstream parameter `dnzZoneRegionShortNames` for the `corp` `Deploy-Private-DNS-Zones` assignment. | Keeps policy-created DNS mappings consistent with directly deployed zones. The unusual `dnz` spelling is upstream, not a typo to correct. |
| Private DNS Resolver | Disabled Resolver and its dependent endpoints/subnet. | Azure rejected the Saudi deployment in the test. Private zones, links and auto-registration remain enabled. No alternative forwarding appliance is deployed. |
| Monitoring | Set `management_resources_enabled = false`. Removed workspace/AMA-dependent policy defaults and the unsupported related policy modification. | Saudi Log Analytics deployment was rejected; DCR/DCE absence was a metadata observation. No replacement workspace outside Saudi was introduced. |
| Policy exclusions | Retained/applied the exact exclusions below while keeping benchmark and relevant Defender initiatives. | Prevent policies from redeploying omitted services or referencing nonexistent resources. |
| Bastion | Set `zones = []` on both Bastion and its public IP. | Saudi zonal creation failed; the pinned module requires matching host/public-IP zone settings. |
| Firewall | Kept Firewall and its dependent policy disabled. | A selected test requirement; not a new successful/failed service probe in this procedure. No substitute inspection design is supplied. |
| DDoS | Disabled the plan and DDoS resource-group enablement via the shared flag; removed `Enable-DDoS-VNET` from both connectivity and landing-zones archetypes. | Those sibling archetypes assign it independently. This is a lab/customer design omission, not evidence that DDoS is unavailable. |
| Gateways | Kept VPN and ExpressRoute gateways disabled. | Lab scope, not a proven regional availability limitation. |
| Policy identities | Set `management_group_settings.location = "uaenorth"`. | Saudi system-assigned policy identity creation failed with `IdentityServiceUnavailable`. Customer residency approval is required; switching to UAMIs was not tested. |
| Policy-created resources | Kept explicit `private_dns_zone_region` and `resource_group_location` on the Saudi replacement token. | Avoid policy library defaults following the policy identity location to UAE. |
| Architecture | For the fresh bootstrap, retained wizard root ID `alz` and set its display name to `Saudi Landing Zone`; the older lab used a different root ID. | Branding without changing all ID references. Source root remains `exists: false`; bootstrap creates it and intentionally publishes `exists: true`. |
| Management-group conflicts | Checked every architecture ID and subscription placement before bootstrap. | IDs are tenant-wide unique. Cleanup/adoption is a separately approved environment operation, never an automatic customer-template action. |
| Dependency provenance | Pinned starter, bootstrap source and the two local AVM roots; retained licenses. | Preserves the tested combination. Other dependency constraints still require resolution/version recording. |
| Bootstrap/runner region | Selected `bootstrap_location: uaenorth`. | The pinned bootstrap has no runner-only region input: state, registry, networking and pipeline identities move with runners. This requires broader approval than policy identities alone. |
| Private runners/backend | Enabled native self-hosted ACI runners and private networking; disabled client-IP public storage access. | Two runners, Premium ACR, private Blob/ACR endpoints and DNS, NAT outbound and ZRS state storage are the selected native design. This does not make GitHub repositories private or harden public workflow execution. |
| Regional preflight | Checked ACI quota/capabilities, ACR Tasks API advertisement, network headroom, ZRS and IP overlap in the test subscriptions. | UAE North and Qatar Central passed basic checks; UAE North matched the existing approved exception. Not a capacity reservation, latency comparison or universal regional certification. |
| GitHub plan/triggers | Kept GitHub Free compatibility and standard CI PR/manual + CD main/manual triggers. | The pinned source makes repositories public on GitHub Free. Paid-plan/private variants need their own review; no workflow-trigger workaround was added. |
| Customer comments | Marked customer inputs and regional exceptions in YAML, tfvars and architecture. | Separate customer parameters from compatibility code and from optional lab reductions. |
| YAML save behavior | Resumed with explicit input files instead of the bare ALZ 7.1.5 wizard. | Its input saver can double-quote unescaped Windows paths and retain duplicate block-list entries, including during sensitive-only prompting. No signed installed ALZ module was modified. |
| Formatting | Ran Terraform 1.14.9 formatting after all annotations and checked exact generated/planned root files before bootstrap apply. | Comments split assignment groups; seven spacing lines initially caused CI `fmt -check` exit 3. The source correction preserves all values and comments. CI checks were not weakened. |
| Repeat testing | Verified deletion/placement before resetting, preserved old state/plan as archives, then reviewed a fresh create-only bootstrap plan. | Deleting only repositories/RGs does not remove a management group, subscription placements, approver team or all access bindings. These cleanup operations are not part of this customer template. |
| This handover | Copied source only, replaced lab identity/org/name values with placeholders, removed absolute machine paths and added relocation-safe launch/preflight commands. | Customers configure inputs, not the module patch. Runtime output, state, plans, tokens, binaries and Git history are excluded. |

## Exact policy exclusions

| Archetype | Assignments removed |
| --- | --- |
| Root | `Deploy-AzActivity-Log`, `Deploy-Diag-LogsCat`, `Deploy-MDFC-Config-H224` |
| Connectivity | `Enable-DDoS-VNET` |
| Landing zones | `Deploy-AzSqlDb-Auditing`, `Deploy-MDFC-DefSQL-AMA`, `Deploy-VM-ChangeTrack`, `Deploy-VM-Monitoring`, `Deploy-vmArc-ChangeTrack`, `Deploy-vmHybr-Monitoring`, `Deploy-VMSS-ChangeTrack`, `Deploy-VMSS-Monitoring`, `Enable-DDoS-VNET` |
| Platform | `DenyAction-DeleteUAMIAMA`, `Deploy-MDFC-DefSQL-AMA`, `Deploy-VM-ChangeTrack`, `Deploy-VM-Monitoring`, `Deploy-vmArc-ChangeTrack`, `Deploy-vmHybr-Monitoring`, `Deploy-VMSS-ChangeTrack`, `Deploy-VMSS-Monitoring` |

`Deploy-ASC-Monitoring` and `Deploy-MCSB2-Monitoring` remain: they are benchmark
initiatives, not just workspace deployment. `Deploy-MDEndpoints` and
`Deploy-MDEndpointsAMA` also remain; the inspected latter configures integration
settings rather than deploying the omitted workspace.

## Pins and intentional limits

| Component | Prepared reference |
| --- | --- |
| ALZ PowerShell | `7.1.5` |
| Terraform CLI | `1.14.9` |
| Starter | `v17.7.0` |
| Bootstrap source | `7887040f5e865ba134b4108aeac7b83a397a0d5c` plus the two patched workflow templates |
| Management-group/policy AVM | `0.21.0` |
| Management resources AVM | `0.9.0`, disabled |
| Virtual WAN local root | `0.18.0`, `116594239389f448c8db52b225566ef9e7ca68b5` |
| Private DNS local root | `0.23.2`, `4d2214f162806d48ea9a157de4b904f879fc61d4` |
| Bastion | `0.6.0` |
| ALZ library | `platform/alz` `2026.11.0` |

The package is not a complete lock of every transitive provider/module version.
Record resolved versions and preserve generated dependency locks for the actual
customer deployment. Do not update pins merely to obtain a newer release without
revalidating the regional changes.

A passing CI/plan does not prove apply permissions, physical capacity, RBAC
propagation, connectivity, DR, monitoring coverage, policy compliance or
regulatory approval. This package reduces known preparation errors; it cannot
guarantee failure-free deployment in every customer environment.
