---
description: Write a hand-written test double for a behaviour, passed explicitly to the code under test.
argument-hint: "<Behaviour module> [test path]"
disable-model-invocation: true
---

# Add a test double

Behaviour: $ARGUMENTS

1. Find the behaviour (`@callback` definitions). If the name is ambiguous,
   list the candidates and ask. If the boundary has no behaviour yet, propose
   one with only the callbacks its callers use.
2. Check how the caller receives its implementation. Prefer an argument or
   option with the real module as default. If it is hard-coded, report that and
   propose the change instead of patching modules globally.
3. Placement: inside the test file when one file uses it; under `test/support/`
   when several do (`elixirc_paths(:test)` must include that directory).
   Reuse an existing double of the same behaviour.
4. Shape: implement every callback with `@impl true` and tell the test process
   what happened, so tests stay `async: true`:

   ```elixir
   defmodule MyApp.MailerStub do
     @behaviour MyApp.Mailer

     @impl true
     def deliver(message) do
       send(self(), {:delivered, message})
       {:ok, message}
     end
   end
   ```

   When the caller runs in another process, pass the test pid through an
   option instead of using `self()`.
5. Don't add Mox or another library unless the project already uses it
   (`.claude/rules/testing.md`).
6. Run `mix compile --warnings-as-errors` and the affected tests, and report
   the file created.
