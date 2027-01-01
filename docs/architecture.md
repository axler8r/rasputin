# Architecture

## Shape

One Rust core holds all the calculator's behaviour. Every frontend is a thin
layer that turns input into messages for the core and draws the core's state.

```text
rasputin/
├── flake.nix            every tool the repository needs
├── .envrc               `use flake`
├── Makefile             the factory's API (docs/makefile.md)
├── Cargo.toml           Cargo workspace
├── crates/
│   └── rpn_stack/       core: Model, Msg, update; no I/O
├── apps/
│   ├── rpn_cli/         command line; drives the acceptance tests
│   ├── rpn_tui/         Ratatui
│   ├── rpn_gtk/         Relm4, GTK 4, libadwaita
│   └── rpn_web/         Yew, compiled to WebAssembly with Trunk
├── specs/               one spec per capability, with numbered criteria
├── tests/acceptance/    outside-in acceptance tests
├── scripts/             longer recipes called by make
└── .github/             issue and PR templates, CI workflow
```

## The core: the Elm Architecture in `rpn_stack`

Relm4, Ratatui and Yew all suit the Elm Architecture: a model, messages, an
update function and a view. Instead of repeating it in every frontend, the
core provides it:

- **`Model`**: the calculator's whole state (the stack, the number being
  typed, the last error).
- **`Msg`**: everything that can happen (a digit typed, Enter, an operator,
  drop, swap, clear, and so on).
- **`update`**: applies one `Msg` to the `Model`. Pure, no I/O, fully
  testable.

A frontend only maps its input (key presses, button clicks, command-line
tokens) to `Msg`, calls `update` and draws the `Model`. Behaviour lives in one
place, so the acceptance tests only need to target one place.

The exact types, including how numbers are represented (`f64`, decimal or
rational), are decided in the core's spec, not here.

## Frontends

| Frontend | Crate           | Notes                                                                                                                         |
| -------- | --------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| CLI      | `apps/rpn_cli`  | Reads tokens from arguments or standard input and prints the stack. The simplest frontend; the acceptance tests drive it as a process. |
| TUI      | `apps/rpn_tui`  | Ratatui.                                                                                                                      |
| GNOME    | `apps/rpn_gtk`  | Relm4 with libadwaita. Enable the Relm4 `gnome_*` feature matching the GNOME version in nixpkgs.                              |
| Web      | `apps/rpn_web`  | Yew, built for `wasm32-unknown-unknown` with Trunk. Yew's message-and-update components mirror Relm4's.                       |

## Testing layers

| Layer                   | Where                 | Written by                                                                                                    |
| ----------------------- | --------------------- | ------------------------------------------------------------------------------------------------------------- |
| Unit and property tests | Inside each crate     | The builder, person or agent                                                                                  |
| Acceptance tests        | `tests/acceptance/`   | From the spec, **before** the code, by someone other than the builder. The builder may not change them.       |
| Frontend smoke tests    | Each app              | The builder                                                                                                   |

`make verify` runs them all, plus formatting, Clippy and a build of every
crate.

## Environment: everything in `flake.nix`

`flake.nix` provides the whole toolchain, and `.envrc` (`use flake`) loads it
through direnv:

- Rust: `rustc`, `cargo`, `clippy`, `rustfmt` and `rust-analyzer`, with the
  `wasm32-unknown-unknown` target (probably through a toolchain overlay such as
  rust-overlay or fenix; chosen in issue 1);
- web: `trunk` and `wasm-bindgen-cli`;
- GNOME: `pkg-config`, GTK 4 and libadwaita;
- the floor: `gnumake`, `zsh`, `git`, `gh` and `jq`.

tmux is a host tool and stays out of the flake: a tmux client must speak the
same protocol version as the tmux server it talks to, and that server is the
one you started on the host. OpenCode and Entire are currently host tools too,
installed on the host through Nix. Issue 1 decides whether the flake provides
them.

`flake.lock` pins everything. Change it deliberately, in its own commit.

## CI

GitHub Actions installs Nix and runs `nix develop --command make verify` on
every pull request: the same command and the same tools as on your machine.

## Branches

`stable` is the default branch. It changes only through merged pull requests.
