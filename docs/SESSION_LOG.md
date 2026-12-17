# Session log

What each working session did, decided and left, newest first. Read it
with the roadmap's "Now" section when resuming. One entry per session; the
state of the project itself is in the roadmap, the issues and the pull
requests.

## 2026-12-17 (night): v0.1.0, built by an agent

Brief: build and publish Revizo v0.1.0 overnight, alone, on the model of
Envelo; one pull request per step, merged when CI is green; every
decision accepted in advance, to review after testing.

- Labels, milestones (`v0.1.0`, `Later`) and issues #1 to #23 created.
- Foundations pull request (#1): workspace, docs, ADRs 0001 to 0008, CI,
  release workflow.
- The car-parts shops refuse automated requests from the build machine
  (HTTP 403): their search addresses (ADR 0006) are not verified.
