# Recording agent sessions with Entire

[Entire](https://docs.entire.com) records what AI agents did and links it to
the commits they produced. It is the factory's flight recorder: for any change
you can find the prompts and the session behind it.

## Our setup

| Setting     | Value                                                                                                   |
| ----------- | ------------------------------------------------------------------------------------------------------- |
| Entire CLI  | 0.13.6, installed on the host through Nix                                                               |
| Agent       | OpenCode, through `.opencode/plugin/entire.ts`                                                          |
| Storage     | `git-refs`: one Git ref per checkpoint                                                                  |
| Code        | <https://github.com/axler8r/rasputin> (public)                                                          |
| Checkpoints | <https://github.com/axler8r/rasputin-context> (**private**), set by `checkpoint_remote` in `.entire/settings.json` |
| Uploads     | Automatic on `git push`, to the private repository only                                                 |
| Telemetry   | Off                                                                                                     |

`entire status` should report:

```text
Checkpoints sync to: dedicated checkpoint remote (axler8r/rasputin-context)
```

If it ever names `origin` instead, stop and fix it before pushing: that would
publish session transcripts.

## What gets recorded

While an OpenCode session runs, Entire collects:

- your prompts and the agent's replies;
- the full transcript, including files the agent read and the output of the
  commands it ran;
- the files it changed, and the token usage.

When a commit includes that work, Entire saves a **checkpoint** and adds one
line to the commit message:

```text
Entire-Checkpoint: 01MB8PPG2XJHKHWQCKS7JYCZ95
```

That line is only an ID, 26 characters long. The checkpoint itself is a Git
ref, `refs/entire/checkpoints/<last two characters>/<id>` (here
`refs/entire/checkpoints/95/01MB8PPG2XJHKHWQCKS7JYCZ95`), which `git push`
sends to the private checkpoint repository. No checkpoint exists until there
is a commit.

Entire can't track a session at all until the repository has its first
commit. Before that, its log shows `failed to get HEAD: reference not found`
and `entire session list` is empty, so the session that prepares the first
commit isn't recorded.

## Keeping transcripts clean

Transcripts are private, but treat them as if they might be shared one day.

- Don't paste secrets, tokens, API keys, private endpoints (Azure AI Foundry
  URLs, for example) or personal data into a session, and don't let an agent
  print them.
- Entire redacts likely secrets before saving: random-looking strings, known
  key formats and passwords inside URLs. It doesn't redact personal data by
  default, or images at all. Its own documentation calls redaction "a safety
  net rather than a guarantee".
- Never run `git push --all` or `git push --mirror`. During a live session
  Entire keeps local **shadow branches** (`entire/...`) holding raw,
  unredacted snapshots of your working tree. They must never leave your
  machine.

## Everyday commands

| Command                                     | Shows or does                                                   |
| ------------------------------------------- | --------------------------------------------------------------- |
| `entire status`                             | Whether Entire is on, active sessions, where checkpoints sync   |
| `entire session list`                       | Sessions in every worktree                                      |
| `entire session current`                    | The session for the current worktree                            |
| `entire checkpoint list`                    | Checkpoints on the current branch                               |
| `entire checkpoint explain <id or commit>`  | The prompts, transcript and files behind a checkpoint           |
| `entire session resume <branch>`            | Switches to a branch and continues its session                  |
| `entire checkpoint push`                    | Uploads waiting checkpoints now                                 |
| `entire doctor`                             | Diagnoses and repairs session or hook problems                  |
| `entire agent-help`                         | Machine-readable usage, for agents                              |

These become `make` targets; see [makefile.md](makefile.md).

## Rules that protect the links

- **Merge commits only.** Squash and rebase merges rewrite commits. A merge
  commit keeps every original commit and its `Entire-Checkpoint` line.
- **Fresh clones need `entire enable`.** The settings and the OpenCode plugin
  are tracked in Git, but Git hooks are not cloned. Run
  `entire enable --agent opencode` once per clone (`make setup` from issue 3).
  Every worktree of the clone shares its hooks. `entire status` says
  *Enabled* even before the hooks exist, because that setting is tracked;
  `make doctor` checks the hooks themselves.
- **Commit from a terminal.** The hooks need to find `entire` on `PATH`.
  Without it they do nothing, silently: no `Entire-Checkpoint` line, no
  checkpoint, and `git push` sends no checkpoints. GUI Git clients may not
  have it on `PATH`.
- **Start the session, then prompt.** In OpenCode, start a new session
  (`/new`) on its own, then send its first prompt. A prompt typed after `/new`
  in the same message can land in the old session.
- **Stop leftover sessions before pushing.** `entire status` lists the active
  ones; `entire session stop <id>` ends one. Commit its work first: stopping
  writes no checkpoint.
- After agent work, a commit may ask *Link this commit to session context?*
  Answer yes unless the commit has nothing to do with the session.

## entire.com

Entire also runs a hosted service, entire.com, which can index checkpoints for
search. We don't use it. It sees nothing unless you sign in and connect a
repository.
