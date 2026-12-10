# just-train – instructions for Claude Code

A Connect IQ watch app (Monkey C) for the original Garmin Venu, API 3.3. Read docs/DEVELOPMENT.md (build, test,
platform limits) and docs/FORMAT.md (the contract with servers) before coding. Each issue says what to build
and how to check it: follow it, don't redo its research.

- One branch per issue: `feature/N-short-slug` from an up-to-date `origin/main`, PR into `main` with
  `Closes #N`, squash-merge once CI is green.
- Test before pushing, without installing the SDK:
  `docker run --rm -v "$PWD":/app -w /app ghcr.io/matco/connectiq-tester:latest venu`
  (compiles with strict typing and runs every `(:test)` function in the Venu simulator).
- Logic without a screen lives in plain modules with `(:test)` functions in `tests/`; views only draw and
  forward input. New logic gets a test.
- Changing docs/FORMAT.md changes the contract: only when an issue says so, and say it in the PR.
- Update the README's user-facing steps when a change alters what the user sees or does.
- Releases: publish a GitHub Release `vX.Y.Z`; `release.yml` attaches `just-train.prg`.
