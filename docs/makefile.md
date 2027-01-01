# The Makefile: one API for bots and bods

The `Makefile` is how people and agents drive the factory. Both use the same
targets; OpenCode permissions decide which targets agents may call.

All targets below are **planned**. They are built in issues 1 to 3 (see
[roadmap.md](roadmap.md)). Until then, run the underlying commands by hand.

## Rules

1. **Every step of the loop, and every setup step, gets a target.** How often
   you type it only changes why:
   - frequent commands get short names, for **speed**;
   - rare but important commands get targets so nobody has to **remember**
     them;
   - risky commands get targets so they can **check before acting**.

   Only one-off exploration stays a bare command.
2. **`make help` is the index.** Targets are grouped by loop stage, each with a
   one-line description and who may run it. `make` on its own shows the help.
3. **Issue-scoped targets take `N=<issue>`.** Inside a worktree they work it
   out from the branch name (`42-...`) when `N` is missing.
4. **Recipes stay short.** Anything longer than a few lines moves to
   `scripts/`, and the target calls it.
5. **Same command everywhere.** CI runs `make verify` in the flake, exactly as
   you do.
6. **Who may run each target is recorded:** **both**, **bods** (people only)
   or **bods → bots** (people now, agents at a later lights level; see
   [factory.md](factory.md#turning-the-lights-off)).

## Targets

| Stage  | Target                                      | Runs                                                                                                     | Who          |
| ------ | ------------------------------------------- | -------------------------------------------------------------------------------------------------------- | ------------ |
| Setup  | `help`                                      | Lists the targets, grouped, with who may run each                                                        | both         |
|        | `doctor`                                    | Checks tools and versions, `gh auth status` and `entire status`                                          | both         |
|        | `setup`                                     | After a fresh clone: `direnv allow`, then `entire enable --agent opencode` (Git hooks don't travel with a clone) | bods  |
|        | `labels`                                    | Creates the GitHub labels the factory uses: `spec`, `task` and `implementation`                          | bods         |
| Specs  | `issues`                                    | `gh issue list`                                                                                          | both         |
|        | `issue N=`                                  | `gh issue view N`                                                                                        | both         |
|        | `spec`                                      | `gh issue create --template spec.md`                                                                     | bods         |
|        | `spec-draft`                                | Starts OpenCode with a read-only spec agent that interviews you and drafts the issue                     | bods         |
| Floor  | `floor`                                     | Creates or reattaches the `rasputin` tmux session                                                        | bods         |
|        | `start N=`                                  | `gh issue develop N --worktree ../rasputin-N`, `direnv allow` there, then opens tmux window `#N`          | bods → bots  |
|        | `agent N=`                                  | Starts OpenCode interactively in issue N's worktree                                                      | bods         |
|        | `bot N=`                                    | Runs OpenCode headless on issue N (lights level 2 and up)                                                | bods → bots  |
|        | `status`                                    | Worktrees, open PRs with their checks, and `entire status`                                               | both         |
| Build  | `fmt`                                       | `cargo fmt`                                                                                              | both         |
|        | `lint`                                      | `cargo fmt --check`, then `cargo clippy` with warnings treated as errors                                 | both         |
|        | `test`                                      | `cargo test --workspace`                                                                                 | both         |
|        | `acceptance`                                | The outside-in acceptance tests in `tests/acceptance/`                                                   | both         |
|        | `verify`                                    | `lint`, `test` and `acceptance`, then builds every crate and the web app                                 | both         |
|        | `run-cli`, `run-tui`, `run-gtk`, `run-web`  | Runs one frontend (`run-web` uses `trunk serve`)                                                         | both         |
| Ship   | `commit`                                    | `make verify`, then `git commit`                                                                         | bods → bots  |
|        | `pr`                                        | `git push -u origin HEAD`, then `gh pr create --fill` with `Closes #N`                                   | bods → bots  |
|        | `checks`                                    | `gh pr checks`                                                                                           | both         |
|        | `review`                                    | `gh pr diff` and `entire checkpoint list`                                                                | bods         |
|        | `merge`                                     | `gh pr merge --merge --delete-branch`; refuses while checks are failing                                  | bods         |
|        | `done N=`                                   | Removes the worktree, closes the tmux window, deletes the local branch                                   | bods         |
| Entire | `sessions`                                  | `entire session list`                                                                                    | both         |
|        | `checkpoints`                               | `entire checkpoint list`                                                                                 | both         |
|        | `explain ID=`                               | `entire checkpoint explain <checkpoint or commit>`                                                       | both         |
|        | `resume N=`                                 | `entire session resume <issue branch>`                                                                   | bods         |
|        | `checkpoints-push`                          | `entire checkpoint push`                                                                                 | bods         |
|        | `entire-doctor`                             | `entire doctor`                                                                                          | bods         |
| Tidy   | `prune`                                     | `git worktree prune`, `git fetch --prune`, then deletes merged local branches                            | bods         |

## Adding a target

1. Add it to the table above: what it runs and who may run it.
2. Add it to the `Makefile` with a `## description` comment, so `make help`
   shows it.
3. If agents may run it, add it to the agent's allowed commands in
   `opencode.json`.
