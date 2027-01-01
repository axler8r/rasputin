# Roadmap

Rasputin is learned in stages. Each stage adds one part of the factory to the
same loop, from issue to pull request, and ends with a clear "done when".

## Stage 0: bootstrap (done)

- Public repository `axler8r/rasputin` and private repository
  `axler8r/rasputin-context` (first named `rasputin-checkpoints`) created on
  GitHub.
- Local repository at `~/Projects/AxlER8R/rasputin`, default branch `stable`.
- Entire enabled for OpenCode, with checkpoints going to the private
  repository.
- This documentation.

**Next:** review the documentation, make the first commit on `stable` and push
it. This is the only commit that doesn't go through a pull request.

## The first issues

Each becomes a GitHub issue. Issues 1 to 3 are factory work, done by hand with
an agent alongside. From issue 4, the agent does more of the building.

### 1. Skeleton: flake, Makefile, workspace and CI (task)

- `flake.nix` and `.envrc`, providing the toolchain listed in
  [architecture.md](architecture.md).
- A first `Makefile` with `help`, `doctor`, `fmt`, `lint`, `test` and
  `verify`. Until there are acceptance tests and apps, `verify` runs `lint`,
  `test` and a build of the workspace.
- A Cargo workspace containing an empty `rpn_stack` crate.
- A GitHub Actions workflow that runs `make verify` in the flake.
- Decide the licence, and whether the flake provides OpenCode and Entire.

**Done when** a fresh clone passes `direnv allow` and `make verify` locally,
and CI passes on the pull request.

### 2. Floor targets (task)

- `floor`, `start`, `agent`, `status`, `commit`, `pr`, `checks`, `review`,
  `merge`, `done`, `prune`, `labels`, `issues`, `issue` and `spec`.
- `opencode.json` with an agent that may run the **both** targets and no
  others.

**Done when** two issues have run side by side in two worktrees and both were
merged using only `make` targets.

### 3. Entire targets (task)

- `setup`, `sessions`, `checkpoints`, `explain`, `resume`,
  `checkpoints-push` and `entire-doctor`.
- Confirm that checkpoints reach `rasputin-context` and nothing reaches the
  public repository.

**Done when** `make explain` shows the session behind any merged pull request.

### 4. Core spec and acceptance tests (spec)

- A spec for `rpn_stack` version 1: entering numbers, `+ − × ÷`, drop, swap,
  clear, and errors (stack underflow, division by zero).
- Decide how numbers are represented and how errors affect the stack.
- The `rpn_cli` interface that the acceptance tests drive.
- Acceptance tests in `tests/acceptance/`, failing because there is nothing to
  test yet, and a `make acceptance` target that runs them. `verify` doesn't
  run them yet, so this pull request's checks can pass.

**Done when** the spec has no open questions and the acceptance tests run and
fail for the right reason.

### 5. Core and CLI (implementation)

- Implement `rpn_stack` and `rpn_cli` against spec 4. This is the first build
  where the agent does the work and you review it.
- Add `acceptance` to `verify`.

**Done when** `make verify`, including the acceptance tests, passes, and the
pull request's checkpoint shows how it was built.

### 6 to 8. Frontends in parallel

- The TUI (Ratatui), GNOME app (Relm4) and web app (Yew) as three issues, in
  three worktrees at the same time, each with a short spec.

**Done when** all three are merged and each runs from its `make run-*` target.

## After that

More calculator (stack operations, undo, history, number formatting), and
dimming the lights one level at a time; see
[factory.md](factory.md#turning-the-lights-off).

## The template's lab

Rasputin is also the lab for a future pair of repositories,
`factory-template` and `factory-template-context`, from which new projects
will get the factory floor. Lessons go to the
[Lessons](https://github.com/axler8r/rasputin/wiki/Lessons) page of this
repository's wiki first, and move to the template once they have proved
themselves.

Private repositories are named `<project>-context`, for the context they hold
for bots. Rasputin's Entire checkpoints go to `axler8r/rasputin-context`.

## Open decisions

| Decision                                                   | Decided in            |
| ---------------------------------------------------------- | --------------------- |
| Number representation                                      | Issue 4               |
| Acceptance test language (Rust driving the binary, or Zsh) | Issue 4               |
| Whether bots may push Entire checkpoints (`make pr` does)  | Before lights level 3 |

## Settled decisions

| Decision                                       | Outcome                                                          | Settled in |
| ---------------------------------------------- | ---------------------------------------------------------------- | ---------- |
| Licence                                        | MIT ([LICENSE](../LICENSE)); private `rasputin-context` has none | Issue 1    |
| Whether the flake provides OpenCode and Entire | No, they stay host tools; revisit at lights level 4              | Issue 1    |

Issue 1's other decisions, about the flake and the Cargo workspace, are in
[architecture.md](architecture.md#environment-everything-in-flakenix).
