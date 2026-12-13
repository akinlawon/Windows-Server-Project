# Windows Deployment Services (WDS) — Scope & Variance Note

[Architecture Overview](../README.md) | Previous: [WSUS Update Governance](../10-WSUS-Update-Governance/README.md)

## Scope Variance

- **Problem:** The original Contoso Pharmaceuticals project specification listed **Windows Deployment Services (WDS)** installation and client policy enforcement, whereas the executed infrastructure work implemented **WSUS** and the `WSUS Policy Management` GPO (`Remove access to "Pause updates"`).
- **Solution:** Rather than misrepresenting WSUS screenshots as WDS, this repository transparently scopes [WSUS Update Governance](../10-WSUS-Update-Governance/README.md) and [Group Policy](../04-Group-Policy-and-Security-Baseline/README.md) to the verified update-management implementation and documents the exact WDS build path below if PXE OS imaging is required later.
- **Steps Taken:**
  1. Audited every deployment screenshot and verified `wsus-role-selection.png` through `wsus-console-dashboard.png` and `update-policy.png` document WSUS + Windows Update GPO controls, not WDS boot/install images.
  2. Separated WDS explicitly into this scope note so reviewers have an accurate inventory of verified vs. unexecuted objectives.


[Return to Architecture Overview](../README.md)

[Back to project overview](../README.md)
