Complete [GitHub platform prerequisites](GITHUB-PREREQUISITES.md) before bootstrap. Keep the existing Git/tool, Azure and regional checks.

Before bootstrap, [install Git and verify it is on PATH](GIT-PREREQUISITE.md) in the same PowerShell session used for deployment. Downloading this package as a ZIP does not remove this prerequisite.

> **Region-portability revision:** Bootstrap and policy identity regions are now
> independent customer inputs. UAE North is only the retained default.
> Read [region selection and existing-state cautions](REGION-SELECTION.md)
> before the historical instructions below. No automatic migration or live region validation is implied.

# Customer review before bootstrap

This is a review checklist, not evidence that any customer's environment has
already passed. Complete it for each new tenant/subscription/date.

- Use this package's active vWAN configuration; no scenario-file swap is needed.
  For hub-spoke NVA-ready, use the separate prewired package and its own Word
  guide. Inactive candidates under `config\scenarios` are references, not a
  replacement for topology-specific source/launcher integration.
- Approve Saudi workload placement, UAE policy identities and the broader UAE
  bootstrap footprint, including state contents and deployment processing.
- Approve the reduced monitoring/security/network baseline and document the
  replacement operational/inspection/DNS-forwarding design where required.
- Select the correct Azure tenant, existing parent management group, four distinct
  platform subscriptions and bootstrap subscription. Verify all subscriptions
  belong to that tenant, and assess existing workloads and inherited policies.
- Check availability of every management-group ID, Azure name and GitHub
  repository/team name. Never point new state at another deployment's resources.
- Review bootstrap deployment/role-assignment permissions and the generated
  plan/apply identities separately. Check required resource providers are
  registered; this starter disables automatic provider registration.
- Revalidate Saudi service support and UAE ACI/ACR Tasks/private endpoints/ZRS,
  subscription quotas, logical zone mappings and deployment-time capacity.
- Have IPAM approve bootstrap VNet/subnets, Saudi hub/sidecar/subnets, reserved
  NVA IP and the private DNS namespace against all connected/future networks.
- For NVA designs, allocate the real vendor-supported appliance/HA next hop
  and complete routes before carrying traffic. For Firewall Premium, verify
  Saudi eligibility and supply customer rules, diagnostics and any TLS/IDPS
  settings; the prepared SKU/policy alone do not configure those capabilities.
- Confirm NAT/outbound, DNS, GitHub/Azure/dependency access and private state/
  registry connectivity. Private endpoints do not imply internet isolation.
- Review GitHub organization plan/visibility, PAT permissions and expiry, OIDC,
  branch protection, outside-contributor approval policy and CD reviewers.
  Never execute untrusted workflow/code on privileged public self-hosted runners.
- Replace every required placeholder and review all `CUSTOMER INPUT` comments,
  including names, tags, mailbox/disabled-policy dependencies and telemetry.
- Before the first launcher invocation, install/verify Terraform 1.14.9 using
  the README's official-download and SHA256 instructions, or select an existing
  verified executable. A fresh source-only copy has no `output\.tools` yet.
- Run workflow-matching formatting after the last edit, then launcher `-CheckOnly`
  with `-TerraformPath` pointing to that executable.
  This does not replace the live access, regional and IPAM checks above.
- Review the fresh bootstrap plan and actual generated formatter result before
  bootstrap apply. Do not format caches as the fix or apply a stale saved plan.
- After bootstrap, verify runners, run 01 CI, review the authenticated plan and
  complete 02 CD using customer approval controls. A `main` push can start CD.
- Verify actual resource placement, policy identities, compliance/remediation,
  functional networking, monitoring/operational gaps and customer acceptance
  after apply. Preserve state and record resolved versions/run evidence.

## Safe sharing and reuse

Share only the unmodified source template or a separately sanitized source copy.
Never redistribute a customer-used folder wholesale: `output`, state archives,
plans, runtime `terraform.tfvars.json`, tokens, logs/transcripts and caches can
contain sensitive customer information. The provided `.gitignore` is a guardrail,
not a secret scanner or authorization to commit every remaining file.

For repeat testing, prefer the existing deployment's state-aware lifecycle.
Manual deletion can leave management-group subscription placements, teams and
role assignments behind. Moving subscriptions changes policy/RBAC inheritance.
Any cleanup is a separate, explicitly approved operation; the launcher performs
none and never archives/deletes state for a customer.
