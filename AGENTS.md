# Agent instructions

Rasputin is built by people ("bods") and AI agents ("bots") together. People
own intent, acceptance and merging. Agents propose and implement within the
scope of one issue.

## Before you start

- Read [README.md](README.md), then what your task needs:
  [docs/factory.md](docs/factory.md), [docs/makefile.md](docs/makefile.md),
  [docs/specs.md](docs/specs.md), [docs/architecture.md](docs/architecture.md)
  and [docs/entire.md](docs/entire.md).
- The GitHub issue, and any spec in `specs/` it points to, defines the task.
  If the intent or the acceptance criteria are materially unclear, ask before
  building.
- Check what you are told about the repository's state (branch, commit,
  files) instead of assuming it.

## Working with a learner

The maintainer is learning these tools. When you run or suggest a command that
is part of the factory loop, say in one line what it does. Let the human run
loop commands (commits, pushes, worktrees, `gh`) unless asked to run them
yourself.

To hand over a commit, write the whole message to
`/tmp/opencode/commit-msg-<issue>.txt` and show it word for word, with any
notes outside it, so nothing is lost in copying. The person commits with
`git commit -F <file>`. Then compare the file with the commit
(`git cat-file commit HEAD | sed '1,/^$/d'`, then `diff`): only the
`Entire-Checkpoint` line and the blank line before it should differ.

## Environment

- Every tool comes from `flake.nix` through direnv. Don't install tools any
  other way.
- Don't change `flake.nix` or `flake.lock` unless the issue is about them.
- Use a `make` target when one exists; `make help` lists them. Targets marked
  **bods** in [docs/makefile.md](docs/makefile.md) are for people only.
- If your commands don't run in this worktree's dev shell (OpenCode may run
  them in a background service that doesn't inherit it), run targets as
  `direnv exec . make <target>` and other project tools as
  `direnv exec . <command>`. The Cargo targets stop with this advice when the
  toolchain on `PATH` isn't the pinned one.

## Boundaries

- Work only in the issue's worktree, on its branch.
- Don't edit specs (`specs/`) or acceptance tests (`tests/acceptance/`) unless
  the issue is about them. If one looks wrong, say so. Never change one to make
  a failing check pass.
- Never merge, push to `stable`, force-push, delete remote branches, change
  repository settings or push Entire checkpoints.
- Commit or open a pull request only when asked, through `make commit` and
  `make pr` once they exist (issue 2). Until then, the person commits, pushes
  and opens the pull request.
- Never print, paste or echo secrets, tokens, private endpoints or personal
  data. Sessions are recorded; see [docs/entire.md](docs/entire.md).
- Don't add dependencies (crates, flake inputs, tools) without explaining why
  and getting agreement.

## Finishing

- Run `make verify` before saying you are done.
- Report what you changed, what you ran and its result, your assumptions and
  anything left open. Never claim a check you didn't run.
