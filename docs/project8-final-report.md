# Project 8 Final Report: Breach Simulation and Review Enforcement
Closes Chain C's first two projects. Handoff to Project 9 (DSOMM).
Date: 2026-12-17

## Summary
Project 7 showed DocuTrust's code keeps being attacked with generated input.
Project 8 asked two harder questions. Would anyone notice an attacker technique
running in the environment, and can a review requirement be quietly bypassed?
Both answers started as "no". Detection is now in place and gated in CI. Merge
enforcement now holds on all four long-lived branches, with one deliberate gap
(no required human review).

## Findings

| # | Finding | Status | Evidence |
|---|---|---|---|
| 1 | No runtime detection, no API audit log, no FIM, no NetworkPolicies. Kyverno is admission-time only | Fixed for T1552.001 only | d1-baseline.txt |
| 2 | T1552.001-1 ran undetected. Node logs, pod logs, events and Kyverno held nothing | Fixed | d3-gap-check.txt (incl. 5b) |
| 3 | Admin bypass on `main`: unsigned direct push `149207e` accepted ("Bypassed rule violations"); unreviewed PR merged; unsigned PR merged via admin override | Fixed (admin bypass off) | push output, merged PRs |
| 4 | `dev`, `staging`, `vuln-testing` had no protection: unsigned pushes `273d2d2`, `b714731`, `40d783f` accepted | Fixed (classic rules) | push output |
| 5 | Required approvals set to 0 (solo maintainer). Human review is NOT enforced | Open, deliberate | protection API output |
| 6 | No required status checks, so a PR can merge with a failing CI gate | Open, deliberate | protection API output |

## Detection (D1 to D7)
- Technique: T1552.001-1 "Find AWS credentials", run from an attacker pod in the
  `docutrust` namespace with Invoke-AtomicRedTeam.
- Before: window 11:20:42Z to 11:20:44Z, no signal anywhere.
- After: Falco (modern eBPF) rule "Credential File Search in Container" fired on
  `find / -path */.aws/credentials -type f` (pod=atomic-attacker, ns=docutrust).
  The rule matches process execution, because `find` never opens the file.
- Scheduled simulation: `.github/workflows/breach-sim.yml` builds a throwaway
  k3d cluster, installs Falco, runs the atomic, and fails if no alert appears.
  Negative control (rules removed) failed with DETECTION GAP, and the log shows
  the sensor was live and only the rule was missing. Nine green `schedule` runs
  recorded; one daily slot (about 6 days before the capture) did not run, so the
  schedule is best-effort.

### Detection limits
- One sub-technique, one of 21 Linux atomic tests. See `docs/attack-coverage.md`.
- The rule only matches `.aws` in arguments and is easy to evade.
- The test ran from a separate pod, not inside the DocuTrust API container.
- TOCTOU mitigation probes failed to attach. In k3d both Falco pods see the
  shared kernel, so events duplicate and one copy loses Kubernetes metadata.
- Scheduled workflows are disabled after 60 days without repository activity.

## Review enforcement (D8 to D9)
Attempts while admin bypass was allowed: all three succeeded (see finding 3).
After enabling "Do not allow bypassing": the same unsigned direct push to `main`
was rejected (`379a578`, GH006). The same retest on `dev`, `staging` and
`vuln-testing` was rejected after protection was added.
Current state on all four branches: PR required, signed commits required, admins
enforced, force pushes and deletions blocked.
- Signed PR under enforcement: mergeable through the normal merge button, with no bypass option offered and the commit showing Verified.
- Unsigned PR under enforcement: blocked because of the unverified commit, even with approvals at 0 and no admin override available. This shows the signature rule is independent of the review rule.
- No CI job is a required status check, so SAST, Gitleaks and SCA run on PRs but do not block a merge. Left open on purpose, to be scored in Project 9.
- Required approvals are 0. A solo maintainer can merge their own change once it
  is signed. This trades review for the ability to ship, and it is not a fix.

Historic note: the unsigned test commits remain in history as evidence. They
were deliberately not rewritten.

## Chain C so far
Fuzzing (P7) keeps testing the code, breach simulation (P8) checks that
detection still works, and branch enforcement (P8) controls what reaches `main`.
Fuzzing finds bugs, simulation checks detection, and enforcement controls change.
None of them covers human review.

## Inputs to Project 9 (DSOMM)
- Culture and organization: no enforced human review (finding 5), a single
  maintainer, no second approver.
- Logging and monitoring: Falco covers one technique, and there is no API audit
  log and no alert routing (alerts go to pod logs only).
- Process enforcement: signing and PR rules hold, but status checks are NOT required
  a known weakness: a PR can merge while SAST, secrets or SCA jobs fail.
- Branch coverage was incomplete until this project (finding 4).
