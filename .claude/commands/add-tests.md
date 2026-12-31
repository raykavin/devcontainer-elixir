---
description: Add or complete ExUnit tests for a module, file or function following the repository's testing rules, then run them.
argument-hint: "<module, file or function>"
disable-model-invocation: true
---

# Add tests

Target: $ARGUMENTS

1. Read `.claude/rules/testing.md` and the target code. Identify the behavior
   worth protecting: happy path, business errors, edge cases, the required
   cases for endpoints and LiveViews, and crash or restart behavior for
   processes.
2. Check the existing tests and `test/support/`; reuse their helpers and style.
3. Write tests:
   - `describe "function/arity"`, names that state the behavior, pattern
     matching assertions, `async: true` unless global state prevents it;
   - `start_supervised!/1` for processes and `assert_receive` for messages,
     never `Process.sleep/1`;
   - test doubles in the rule's order of preference
     (`.claude/commands/add-mock.md`).
4. Run `mix test path/to/file_test.exs` until green, then repeat it with
   `--repeat-until-failure 20` if processes are involved.
5. Don't change production code to make it testable without asking. If the
   code is hard to test, report why and propose the refactor.
6. Report the cases covered, the cases deliberately left out and why, and
   the command output summary.
