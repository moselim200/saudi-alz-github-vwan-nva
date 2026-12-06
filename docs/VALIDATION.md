> **Region-portability revision:** Bootstrap and policy identity regions are now
> independent customer inputs. UAE North is only the retained default.
> Read [region selection and existing-state cautions](REGION-SELECTION.md)
> before the historical instructions below. No automatic migration or live region validation is implied.

# Current validation boundary

GitHub vWAN NVA-ready: **Customer-reported verified** as of 22 November 2026.

GitHub verification is reported by the package owner. No independent run evidence or NVA traffic/security certification accompanies this publication. Azure DevOps scenarios are not represented as end-to-end verified. No production-readiness or failure-free guarantee.

Historical preparation/test statements in earlier guide sections are superseded by this publication status. No deployment source or input values changed for publication; only documentation/manifests/hashes changed. Inactive tfvars-only scenario candidates were omitted to avoid confusing them with verified active packages.

Local preparation evidence remains historical. Azure DevOps packages passed native bootstrap init/validate, stubbed launcher checks and local rendered YAML checks; these do not prove live Azure DevOps execution. Customer environments require separate regional capacity, inheritance, state ownership, quota and security review.

