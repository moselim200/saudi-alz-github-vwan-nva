# GitHub prerequisites for this deployment package

Applies to the GitHub hub-spoke and GitHub vWAN packages. Azure DevOps accounts
and PATs are not prerequisites for deploying these GitHub packages.

## Configuration quick reference

Edit the existing entries in **`config\inputs.yaml`**; policy identity location is in **`config\platform-landing-zone.tfvars`**. Keep PAT placeholders and all other reviewed settings unchanged.

| Setting | Reader action / meaning |
| --- | --- |
| **`github_organization_name`** | Accepted GitHub organization name, not a full URL or personal account. |
| **`github_organization_domain_name`** | Set only for the corresponding supported Enterprise data-residency offering. |
| **`use_self_hosted_runners`** | Retain `true` for this package's native ACI runners. |
| **`bootstrap_location`** | Bootstrap region for state, registry, network and runners/agents; editable default. |
| **`management_group_settings.location`** | Policy assignment/identity region, selected independently of bootstrap. |
| **`apply_approvers`** | Set valid platform reviewers before bootstrap; empty `[]` does not enforce human approval. |

## Organization, access and licensing

1. Use a GitHub organization, not a personal-account repository deployment
   target. Your user must be an accepted organization member with permissions
   to create/manage repositories, teams, environments and Actions configuration.
   Coordinate with the organization owner for token approvals, enterprise
   policies and SSO requirements.
2. Set **`github_organization_name`** to the organization name, not its full URL.
   Check generated platform/templates repository names for collisions. Use
   **`github_organization_domain_name`** only for the corresponding supported
   Enterprise Cloud data-residency offering and review host compatibility.
3. The pinned bootstrap creates **PUBLIC repositories** for **GitHub Free** organizations;
   paid plans select private repositories. Confirm environment reviewer and
   branch-protection availability for the actual plan/visibility. A paid plan
   alone is not proof that every required control is available.
4. Do not use the Free/public privileged-runner arrangement as a production
   security baseline. Self-hosted runners can execute attacker-controlled code
   and expose credentials/private resources. Organization security owners must
   approve the design; restrict workflow/repository access and runner use.
   Outside-contributor workflow approval is not a complete isolation boundary.

## Create two distinct fine-grained PATs

Use **Settings > Developer settings > Personal access tokens > Fine-grained tokens**.
For each token, select the target organization as **Resource owner**. Obtain any
required organization approval before bootstrap. Token scopes do not elevate
the owner's underlying permissions.

### token-1: bootstrap

Use a short, approved expiration that covers the bootstrap session. The official
accelerator instructions select **All repositories** to support newly created repos.

| Permission category | Permission | Required access |
| --- | --- | --- |
| Repository | Actions | Read and write |
| Repository | Administration | Read and write |
| Repository | Contents | Read and write |
| Repository | Environments | Read and write |
| Repository | Secrets | Read and write |
| Repository | Variables | Read and write |
| Repository | Workflows | Read and write |
| Organization | Members | Read and write |
| Organization | Self-hosted runners | Read and write, only when using organization runner groups |

### token-2: self-hosted runner registration

Select the same organization and initially **All repositories** as the official
bootstrap instructions specify.

| Permission category | Permission | Required access |
| --- | --- | --- |
| Repository | Administration | Read and write |
| Organization | Self-hosted runners | Read and write, only when using organization runner groups |

Choose an organization-approved expiration and assign a renewal/rotation owner;
no-expiration tokens are not a requirement. After bootstrap, review narrowing
repository access to the actual runner repository. The pinned source only uses
organization runner groups when enabled and the organization plan is Enterprise;
do not assume all self-hosted deployments use an organization group.

Keep the literal PAT placeholders in `config\inputs.yaml`. In PowerShell 7,
supply the tokens only in the bootstrap process, without recording or logging them:

```powershell
$env:TF_VAR_github_personal_access_token = Read-Host 'Bootstrap PAT' -MaskInput
$env:TF_VAR_github_runners_personal_access_token = Read-Host 'Runner-registration PAT' -MaskInput
```

Do not commit tokens, generated output, state or plans. Generated bootstrap state
may contain secrets. Restrict access and retention; clear these process variables
after the bootstrap process no longer needs them.

## Actions, self-hosted runners and approvals

- Confirm organization/repository policies allow Actions, the generated reusable
  workflows, required actions, self-hosted runners and OIDC federation.
- Bootstrap creates the runners; you do not need to manually register replacement
  runners beforehand. Confirm registration, online status, correct labels/group
  and private backend access after bootstrap. Assign image maintenance and token
  rotation ownership, and review approved outbound access to GitHub endpoints.
- Set **`apply_approvers`** to valid organization GitHub usernames, not Azure DevOps
  principal names. Empty `[]` **does not enforce human apply approval**. The pinned
  source uses a team reviewer for apply when approvers exist, and a required PR
  review when its effective approver count exceeds one and branch policies are
  enabled. Inspect actual controls; do not infer two-person approval or prevention
  of self-approval from this list.
- Use restricted trusted repositories/workflows for privileged deployment runners.
  Protect reusable templates as well as platform code. Review approvals before
  main-branch pushes because the standard CD trigger can start automatically.

## Azure, workstation and network prerequisites

- Retain the Git installation/PATH checks in [Git installation and PATH checks](GIT-PREREQUISITE.md), PowerShell
  7.4+, Azure CLI, ALZ PowerShell 7.1.5, powershell-yaml and Terraform 1.14.9.
  Git is needed even after downloading the ZIP and for Azure DevOps deployments.
- Confirm the approved Azure tenant, existing parent management-group ID and
  four distinct platform subscriptions: Management, Connectivity, Identity and
  Security. Select the bootstrap subscription explicitly; it may be Management
  when approved. Do not reuse another deployment's subscriptions or state.
- The official Terraform bootstrap prerequisites specify **Owner** on the parent
  management group and each platform subscription. Also confirm effective
  permissions on a separate bootstrap subscription, including resource creation
  and role assignments. Activate approved time-bound access before bootstrap;
  do not assume a GitHub/DevOps administrator has Azure RBAC access.
- Approve **`bootstrap_location`** and independently
  **`management_group_settings.location`**; UAE North is only the editable default.
  Workload placement remains Saudi Arabia East. Check regional service/SKU
  availability, quota, inherited policies, names and IPAM before deployment.
- These packages create native self-hosted ACI runners/agents with private
  state-storage and ACR access. Review NAT/HTTPS outbound, private endpoint DNS
  and registry/storage connectivity from that network, not just your laptop.
  Permit approved Azure, source-control, container-image and Terraform dependency
  endpoints. Use approved proxy/CA settings; do not disable TLS verification.
- PATs authenticate bootstrap/source-control or runner/agent registration.
  Deployment jobs authenticate to Azure using federated managed identities.
  These are different permissions and credentials; a PAT does not grant Azure RBAC.

## Before the first deployment job

1. Confirm the generated runners/agents are online and the workflow/pipeline
   targets the intended repository, pool/labels and trusted templates.
2. Verify separate plan/apply identities and their federation settings, Azure
   role assignments and backend configuration. The pinned bootstrap assigns
   **Storage Blob Data Contributor** to both identities at the state-container
   scope. Management-group Reader/**Owner** is not a substitute for blob-data access.
3. Confirm private DNS/network access and data-plane permissions to the intended
   state account/container. For an init 403, check the identity used by the
   failing job, container-scoped RBAC, networking and propagation; do not grant
   broad extra roles or replace state as a troubleshooting shortcut.
4. Review the generated approval/branch controls before any main-branch push
   or manual CD run. Run CI/plan first, inspect the proposed changes, then use
   the approved CD/apply process. Bootstrap completion is not landing-zone
   deployment completion.
5. Run `Start-CustomerBootstrap.ps1 -CheckOnly -TerraformPath <verified-path>`
   after completing non-secret inputs, then follow the existing guide for
   authentication and bootstrap. CheckOnly is an offline configuration check,
   not proof of Azure/platform permissions, live connectivity or quota.

## Sources and scope

This 13 December 2026 supplement adds platform prerequisites to the existing
package; it does not change deployment code, input defaults, topology or state.
Published in place on the existing public repository main branch on 13 December 2026. The source pages below can evolve;
the retained package pins remain ALZ 7.1.5, starter v17.7.0 and Terraform 1.14.9.

- [Azure permissions](https://azure.github.io/Azure-Landing-Zones/accelerator/1_prerequisites/platform-subscriptions/)

- [GitHub accelerator prerequisites](https://azure.github.io/Azure-Landing-Zones/accelerator/1_prerequisites/github/)
- [Self-hosted runner security](https://docs.github.com/en/actions/reference/security/secure-use#hardening-for-self-hosted-runners)
