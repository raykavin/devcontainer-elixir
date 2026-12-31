---
description: Add a configuration setting end to end - runtime value, validation, wiring, tests and docs - following the repository's configuration rules.
argument-hint: "<NAME or key> <type> <purpose, default and whether it is required>"
disable-model-invocation: true
---

# Add a configuration setting

Setting: $ARGUMENTS

1. **Design.** Decide the environment variable name, the application key, the
   type, the default and whether it is required. Ask if required-ness or the
   default is unclear. Secrets are configuration too: never a hard-coded
   default.
2. **Read it** in `config/runtime.exs`: `System.fetch_env!/1` for required
   values, `System.get_env/2` with a default otherwise. Convert the type there
   and fail at boot with a message that names the variable. Use the other
   config files only for build-time settings (`.claude/rules/elixir.md`).
3. **Development and test** values go in `config/dev.exs` and
   `config/test.exs` when they differ. Personal secrets go in
   `.devcontainer/.env.local`: tell the user which key to add, and add a
   placeholder to `.devcontainer/.env.example`. Never read the real file.
4. **Use** the value through a function argument or child option passed from
   `application.ex`; don't read the environment elsewhere.
5. **Tests** for the conversion or validation branch when it has logic.
6. Run `/validate` and update `README.md` if it documents configuration.
