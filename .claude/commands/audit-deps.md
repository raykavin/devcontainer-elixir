---
description: Audit Hex dependencies - known advisories, retired and outdated packages, unused entries. Report only; nothing is upgraded without approval.
argument-hint: "[package to focus on]"
disable-model-invocation: true
allowed-tools:
  - Bash(mix hex.audit)
  - Bash(mix hex.outdated *)
  - Bash(mix deps.tree *)
  - Bash(mix deps.unlock --check-unused)
  - Bash(elixir --version)
---

# Audit dependencies

Focus: $ARGUMENTS

1. **Advisories and retirements.** `mix hex.audit` reports packages in
   `mix.lock` with known vulnerabilities or retired by their maintainers. List
   entries ignored in `mix.exs` (`hex: [ignore_advisories: ...]`) and check
   that each still has a valid reason.
2. **Toolchain.** `elixir --version`: compare the Elixir and OTP patch
   releases with the current ones on their release pages.
3. **Updates.** `mix hex.outdated` for direct dependencies, `--all` for the
   rest. Separate updates allowed by `mix.exs` from those that need a
   requirement change, and flag major versions.
4. **Hygiene.** `mix deps.unlock --check-unused`, packages without references
   in the code, Git or path dependencies, and `override: true` entries
   (`mix deps.tree` shows who requires what).
5. **Report** a table: package, current, available, risk (vulnerability,
   breaking change, routine) and recommendation. Do not run `mix deps.update`
   or edit `mix.exs`; upgrades of high-impact dependencies need approval per
   `AGENTS.md`.
