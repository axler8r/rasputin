# The factory floor

Rasputin is built on a small factory: a repeatable loop that turns a GitHub
issue into a merged pull request. People (bods) and AI agents (bots) use the
same loop and the same `make` targets. We start with the lights on, with
someone watching every step, and dim them as the factory earns trust.

## The loop

| Step            | What happens                                                    | Tools                                          | Target             |
| --------------- | --------------------------------------------------------------- | ---------------------------------------------- | ------------------ |
| 1. Issue        | Write the spec or task, with acceptance criteria                | GitHub, `gh`, Helix, an agent helping draft    | `make spec`        |
| 2. Start        | Create the issue's branch and worktree; open a tmux window there | `gh issue develop`, Git worktrees, tmux, direnv | `make start N=42`  |
| 3. Build        | An agent, or you, works inside the worktree                     | OpenCode, Helix; Entire records the session    | `make agent N=42`  |
| 4. Check        | Run the same checks as CI                                       | `make`, Cargo                                  | `make verify`      |
| 5. Commit       | Commit; Entire links the agent session to the commit            | Git, Entire                                    | `make commit`      |
| 6. Pull request | Push the branch and open a PR that closes the issue             | `gh`                                           | `make pr`          |
| 7. Review       | Read the diff, the checks and, when needed, the session behind it | GitHub, Zed, Entire                          | `make review`      |
| 8. Merge        | Merge with a merge commit                                       | `gh`                                           | `make merge`       |
| 9. Done         | Remove the worktree and the tmux window                         | Git, tmux                                      | `make done N=42`   |

Only `make verify` exists so far. The other loop targets arrive with issue 2;
until then, run the commands [makefile.md](makefile.md) gives for them.

## The tools and their jobs

| Tool               | Job on the floor                                                                                                                                                                  |
| ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| kitty              | The window, nothing more. tmux owns sessions, windows and panes.                                                                                                                  |
| tmux               | The floor plan. One session per repository (`rasputin`), one window per issue (`#42`), plus a `workbench` window for the main checkout. Survives closing kitty.                  |
| Zsh                | The shell, and the shell `make` recipes run in.                                                                                                                                   |
| direnv + Nix flake | The environment. `.envrc` says `use flake`; `flake.nix` provides every tool. Each worktree has its own `.envrc` path, so each new worktree needs `direnv allow` once (`make start` does it). |
| Git worktrees      | One checkout per issue, side by side: `~/Projects/AxlER8R/rasputin-42`. Issues run in parallel without touching each other's files.                                              |
| `gh`               | GitHub from the terminal: issues, branches linked to issues, PRs, checks and merges.                                                                                             |
| OpenCode           | The agent. Started inside an issue's worktree. Reads `AGENTS.md`.                                                                                                                |
| Entire             | The flight recorder. Captures each OpenCode session and links it to the commits it produced. See [entire.md](entire.md).                                                         |
| Helix (`hx`)       | Fast editing in a tmux pane: specs, issues, small fixes.                                                                                                                          |
| Zed (`zeditor`)    | Reviewing larger diffs, and a graphical front end for OpenCode through ACP. On NixOS the command is `zeditor`; `zed` is the ZFS event daemon.                                    |
| GitHub Actions     | CI. Runs `make verify` inside the flake, exactly as you do locally.                                                                                                              |

### Suggested tmux layout

- Session `rasputin`.
- Window `workbench`: the main checkout (branch `stable`), for specs, issues
  and tidying up.
- One window per issue, named `#42`, in that issue's worktree: OpenCode on the
  left (about 60% of the width), Helix top right, a shell bottom right.

## Rules of the floor

- One issue, one branch, one worktree, one tmux window.
- Branches come from `gh issue develop`, so they are linked to their issue and
  named like `42-short-title`.
- `stable` changes only through merged pull requests. The very first commit
  was the one exception.
- Merge with merge commits, not squash or rebase, so every commit keeps its
  `Entire-Checkpoint` line. See [entire.md](entire.md).
- Specs and acceptance tests are written before the code, and the agent
  building the code may not change them. See [specs.md](specs.md).

## Turning the lights off

Each level adds autonomy. Move up a level only when its "before moving on"
column is true.

| Level         | What it looks like                                                                           | Before moving on                                                                                                          |
| ------------- | -------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| 1. Lights on  | You drive OpenCode in its terminal UI, inside the issue's worktree.                          | The loop targets exist and you have used them for several issues. CI runs `make verify` on every PR.                      |
| 2. Supervised | `make bot N=42` runs OpenCode headless (`opencode run`) on the issue while you watch.        | Agents may run only **both** targets. Acceptance tests exist before each build. Runs have time and iteration limits.       |
| 3. Unwatched  | The bot runs through to a pull request; you review the result.                               | A check fails any bot PR that changes specs or acceptance tests. A stuck bot stops and comments on the issue.              |
| 4. Triggered  | Adding the `factory` label to an issue starts a run (an OpenCode automation or a GitHub Action). | Level 3 has been uneventful for a good run of issues, and you track how often you have to step in.                     |
| 5. Dim        | Agreed low-risk kinds of change merge themselves when every check passes.                    | Reverting is quick and the rate of interventions is low.                                                                  |
