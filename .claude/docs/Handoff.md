# Handoff

A practical guide to preserving and restoring Claude Code session context.
The native [`/handoff` skill](../skills/handoff/SKILL.md) saves a verified
checkpoint of unfinished work so that a fresh session can continue without
reconstructing the entire conversation. It is available in the template
without an additional plugin.

> This guide is versioned in Git. The generated `handoff.md` at the project
> root is temporary, local task state and is ignored by Git by default.

## When to use it

Use handoffs at meaningful milestones rather than on a fixed schedule.

| Situation | Recommendation |
| --- | --- |
| End of the workday with unfinished work | Always save a handoff. |
| Before `/clear` or replacing a session with unfinished work | Always save and review a handoff first. |
| Long session or signs of context degradation | Save a handoff and consider a fresh session. |
| Repeated mistakes, forgotten requirements or previously failed approaches | Save a handoff, record the failures and renew the context. |
| Transferring an unfinished task to another agent | Save and verify a handoff before transferring responsibility. |
| Completion of a major stage in a long task | Recommended checkpoint. Clearing context is optional. |
| Before a significant architectural change | Optional checkpoint; document permanent decisions separately. |
| Short break, small edit or fully completed task | Usually unnecessary. |

There is no mandatory context percentage or time interval. Renew context
when a checkpoint will help preserve continuity or avoid rework. A fresh
session may reduce the amount of repeated context, but token savings are
not guaranteed.

## Commands

| Command | Purpose |
| --- | --- |
| `/handoff` | Write or update the root `handoff.md` for the current task. |
| `/handoff focus on <subject>` | Save the checkpoint with a specific focus. |
| `/handoff foca no <subject>` | Portuguese alias for a focused checkpoint. |
| `/handoff read` | Read and verify the saved checkpoint before resuming. |
| `/handoff ler` | Portuguese alias for reading a checkpoint. |
| `/clear` | Clear the current Claude Code conversation manually. |

Run these commands in Claude Code, not in the shell. The skill does not
clear the session automatically.

## Ideal work cycle

```mermaid
flowchart TD
    Start["Start of the workday / fresh session"] --> Saved{"Unfinished task saved?"}
    Saved -->|Yes| Read["/handoff read or /handoff ler"]
    Read --> Verify["Verify state, report drift and propose next step"]
    Verify --> Approve{"User approves resuming?"}
    Approve -->|Yes| Work["Develop and validate"]
    Approve -->|No| Hold["Resolve discrepancies or wait for instructions"]
    Hold --> Verify
    Saved -->|No| Work
    Work --> Done{"Task complete?"}
    Done -->|Yes| Finish["Complete validation and update issue / docs"]
    Finish --> More{"More work today?"}
    More -->|Yes| Work
    More -->|No| End["End session"]
    Done -->|No| Day{"End of workday?"}
    Day -->|Yes| SaveDay["/handoff"]
    SaveDay --> ReviewDay["Review and confirm checkpoint"]
    ReviewDay --> End
    Day -->|No| Check{"Context degraded or checkpoint needed?"}
    Check -->|No| Work
    Check -->|Yes| Save["/handoff"]
    Save --> Review["Review and confirm checkpoint"]
    Review --> Renew{"Renew context now?"}
    Renew -->|No| Work
    Renew -->|Yes| Clear["/clear or open a fresh session"]
    Clear --> Read
    End -.->|Next workday| Start
```

### Start the workday

1. Open a fresh Claude Code session in the same project checkout or worktree.
2. If the previous task remains unfinished, run `/handoff read` (or
   `/handoff ler`). Do not resume an unrelated or completed task from an old file.
3. Review the verified state, differences from the saved checkpoint,
   failed attempts to avoid and the proposed next step.
4. Confirm before implementation resumes. If the file is missing or
   contradictory, resolve that first instead of guessing.

### During the workday

Work normally, following project rules and validation requirements.
At a significant milestone, `/handoff` can save a checkpoint without
clearing the session. If context quality degrades, use this sequence:

```text
/handoff
```

Review and confirm the saved checkpoint, especially failed attempts and
the next action. Then run:

```text
/clear
/handoff read
```

Alternatively, open a fresh session instead of running `/clear`. Confirm
the proposed next step after the skill verifies the current state.

### End the workday

1. If a task remains unfinished, run `/handoff`.
2. Check the saved objective, current state, changes, validation results,
   failed attempts, blockers and next step. Request corrections if needed.
3. Close the session. Running `/clear` is optional if you intend to open
   a fresh session the next day.
4. On the next workday, follow the startup routine above.

If all work is complete, finish the usual validation and documentation
instead. Do not treat an old checkpoint as an instruction to resume.

## What the checkpoint contains

The skill builds the following six sections from the conversation, actual
files, Git status and diffs. It does not require a six-question interview.

| Section | Required information |
| --- | --- |
| 1. Objective | Expected outcome, scope and requirements. |
| 2. Current state | Working and unfinished behavior, branch/revision, working-tree state, actual validation results and checks not run. |
| 3. Files involved | Relevant paths and why they matter. |
| 4. Changes made | Changes attributable to this session and relevant decisions, distinct from pre-existing work. |
| 5. Failed attempts | What was tried, the observed result, why it failed (or whether the reason is unknown) and when reconsideration is justified. |
| 6. Next step | One concrete first action, blockers and required approvals. |

Keep the file short, evidence-based and actionable. Do not invent tests or
failed attempts; report missing or compacted history explicitly. When an
existing handoff belongs to another unfinished task, the skill must ask
before overwriting it.

## Working with multiple agents

Use the named-session workflow in the [manual](../../MANUAL.md#named-sessions)
when coordinating Polaris, Sirius, Vega, Rigel and Nash. Agent roles and
worktree assignments vary by template.

- Polaris consolidates objectives, decisions, dependencies, integration
  status and the next coordinated action.
- Sirius and Vega report their assigned implementation progress, affected
  files, failed approaches and pending work. Preserve each writer's existing
  worktree and branch when resuming.
- Rigel reports validation commands, actual results and missing checks.
  Nash reports review findings and corrections that remain open.

The current skill writes one root `handoff.md` per checkout or worktree.
Sessions sharing a checkout must not write it concurrently; designate
Polaris as the writer of the consolidated checkpoint in the main checkout.
Isolated worktrees may have their own local checkpoints, but those files
are not shared through Git and will not automatically follow a fresh
worktree. Before closing a writer session, preserve its checkout and
coordinate its verified report with Polaris. Do not use a checkpoint as
a substitute for preserving uncommitted source changes.

Per-agent files in a common checkout and automatic cross-worktree handoff
transfer are not implemented by the current skill.

## Handoff, Git and documentation

| Resource | Responsibility |
| --- | --- |
| `AGENTS.md` | Permanent engineering rules. |
| `CLAUDE.md` | Claude Code-specific instructions and workflow. |
| `handoff.md` | Temporary operational state for the current task. |
| ADRs | Durable architectural decisions, where maintained by the project. |
| Git | Source changes, revisions and history. |
| Issues / tickets | Requirements, tasks and outstanding work. |

Never store credentials, personal data, secret configuration values or
raw sensitive logs in a handoff. Keep it local and inspect it before
sharing. The skill does not commit, deploy or modify application files.
A saved checkpoint is evidence to recheck, not authority to bypass
project rules, validation or approval gates.

## Recommended routine

- **Daily handoff:** save unfinished work at the end of the day and read it
  in the next fresh session.
- **Context handoff:** save before clearing a long or degraded session.
- **Transfer handoff:** preserve and verify state before another agent
  takes responsibility.

See also the [usage manual](../../MANUAL.md#renew-context-with-a-handoff)
and the [orchestration guide](orchestration.md).

Based on the six-part handoff approach referenced in the template manual:
[Aysllan Ferreira's handoff guide](https://cta.aysllan.com/plano).
