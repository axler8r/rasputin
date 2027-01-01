# Seed prompt

This prompt started the first OpenCode session in this repository. It is kept
as a record and as an example of a handover. To reuse it, paste everything
below the line into a new OpenCode session started in
`~/Projects/AxlER8R/rasputin`.

---

You are joining **Rasputin** on day zero. Rasputin is an RPN calculator: a
Rust core (`rpn_stack`), a CLI, a Ratatui TUI, a Relm4 GNOME app and a Yew web
UI. It is just as much a project for learning to run an agentic "factory
floor", where a GitHub issue goes to a worktree, then to an agent, then to a
pull request, with the lights dimmed gradually.

## Baseline (check it, don't trust it)

- Local repository: `~/Projects/AxlER8R/rasputin`, branch `stable`, no
  commits yet.
- `origin` is <https://github.com/axler8r/rasputin>: public and empty.
- Entire 0.13.6 is enabled for OpenCode. Checkpoints go to
  <https://github.com/axler8r/rasputin-checkpoints>, which is private and
  empty, configured in `.entire/settings.json`.
- Only documentation and configuration exist: `README.md`, `AGENTS.md`,
  `docs/`, `.github/` templates, `.gitignore`, and Entire's files
  (`.entire/`, `.opencode/plugin/entire.ts`). There is no `flake.nix`,
  `.envrc`, `Makefile` or code yet.

## Read first

`README.md`, `AGENTS.md`, `docs/roadmap.md`, `docs/factory.md`,
`docs/makefile.md` and `docs/entire.md`. Skim `docs/specs.md` and
`docs/architecture.md`.

## About me

I'm new to OpenCode and Entire. I'm learning how kitty, tmux, Zsh, Git
worktrees, `gh`, `make` and Nix flakes fit together into a factory floor. I
use NixOS with direnv, kitty, tmux, Helix (`hx`) and Zed (`zeditor`). Teach
as we go: before each command that is part of the loop, tell me in a line or
two what it does, then let me run it myself. Keep explanations short.

## Goals for this session, in order

1. **Orient.** Summarise the project and the plan in ten bullets or fewer.
   List anything in the docs that is contradictory, missing or, in your view,
   wrong.
2. **Check the baseline.** Confirm the repository state, the remote and
   `entire status`: checkpoints must sync to the private repository. Report
   what you find; don't fix anything silently.
3. **First commit and push.** Walk me through reviewing the files, staging
   them, committing to `stable` and pushing. This is the only commit that goes
   straight to `stable`. Then show me what Entire did: the commit message,
   `entire checkpoint list`, and whether anything reached
   `rasputin-checkpoints` (`git ls-remote`).
4. **Labels and the first issues.** Turn issues 1 to 5 in `docs/roadmap.md`
   into GitHub issues, using the templates in `.github/ISSUE_TEMPLATE/`. Show
   me every draft first; create the labels and issues with `gh` only after I
   approve.
5. **Prepare issue 1.** Help me create its worktree with
   `gh issue develop 1 --worktree ../rasputin-1` and a tmux window there.
   Then write a short handover prompt for a new OpenCode session inside that
   worktree, where we will build `flake.nix` and `.envrc` together. Follow the
   handover shape in `docs/seed-prompt.md`: baseline, reading list, goals,
   constraints. This session ends there.

## Constraints

- Follow `AGENTS.md`.
- Ask before anything that writes to GitHub (labels, issues, pushes). Never
  merge.
- If the docs and reality disagree, tell me and propose a change to the docs;
  don't quietly work around it.
- Stop and ask when the intent is unclear, or when a step fails in a way you
  don't understand.
