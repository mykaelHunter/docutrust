# ATT&CK Coverage Map (Project 8)

Navigator layer: `evidence/project8/attack-navigator-layer.json`
Rendered view: `evidence/project8/attack-coverage.svg`

## Tested

| Tactic | Technique | Atomic test | Detection | Result |
|---|---|---|---|---|
| Credential Access | T1552.001 Credentials In Files | T1552.001-1 "Find AWS credentials" | Falco rule "Credential File Search in Container" | Not detected before Falco (D3). Detected after (D5), and in the CI simulation (D6) |

## Observed, not tested

| Technique | What happened | Status |
|---|---|---|
| T1059.004 Unix Shell | Falco's built-in terminal-shell rule fired on a `kubectl exec` canary | Incidental. No atomic test was run, so no coverage is claimed |
| T1552.001 (file-open variant) | "Cloud Credential File Opened in Container" fired on a manual read of the credentials file | The atomic itself only runs `find`, so this rule was not exercised by the test |

## Not covered

One sub-technique was tested, with one atomic test. The ATT&CK Enterprise matrix has 14 tactics and hundreds of techniques and sub-techniques. This shows the detect-and-gate mechanism works. It does not show broad protection.

- **Within T1552.001:** 21 Linux atomic tests exist (1, 3, 6, 15 to 32). Only test 1 was run. The rule matches only `.aws/credentials` and `.aws/` in process arguments, so tests for Azure, GCP, Docker, Kubernetes configs, `.env` files and npm tokens would not alert.
- **Tactics with no tests:** Reconnaissance, Resource Development, Initial Access, Execution, Persistence, Privilege Escalation, Defense Evasion, Discovery, Lateral Movement, Collection, Command and Control, Exfiltration, Impact.
- **Known evasions of the current rule:** a search that does not put `.aws` in the command arguments, or an interpreter reading the file directly. The file-open rule is a backstop for AWS paths only.
- **Test scope:** the test ran from a separate attacker pod in the `docutrust` namespace, not inside the DocuTrust API container. It models a foothold in the namespace, not a compromise of the app.
- **Environment limits:** Falco's TOCTOU mitigation probes failed to attach on this kernel. In k3d, both Falco pods see the shared host kernel, so each event is reported twice and the second copy loses Kubernetes metadata.
- **Operational limit:** GitHub disables scheduled workflows after 60 days without repository activity, which would silently stop the simulation.
