# Architecture

## Shape

One Rust core holds all the calculator's behaviour. Every frontend is a thin
layer that turns input into messages for the core and draws the core's state.

```text
rasputin/
├── flake.nix            every tool the repository needs
├── rust-toolchain.toml  the Rust version, components and targets
├── .envrc               `use flake`
├── Makefile             the factory's API (docs/makefile.md)
├── Cargo.toml           Cargo workspace
├── LICENSE              MIT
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
  `wasm32-unknown-unknown` target, through rust-overlay;
- web: `trunk` and `wasm-bindgen-cli`;
- GNOME: `pkg-config`, GTK 4 and libadwaita;
- the floor: `gnumake`, `zsh`, `git`, `gh` and `jq`.

Decided in issue 1:

- **nixpkgs follows `nixos-unstable`**, the same branch as the NixOS host, so
  the dev shell can share most of its packages with the host's Nix store.
- **The flake supports `x86_64-linux` only.** Add systems when someone needs
  them.
- **`rust-toolchain.toml` pins Rust:** the version, the components and the
  WebAssembly target. The flake builds the toolchain from it through
  rust-overlay, so the version lives in one file. `.envrc` also watches it,
  because nix-direnv reloads only when the flake's own files change.
- **wasm-bindgen is pinned twice, to one version.** The `wasm-bindgen` CLI
  refuses any crate version but its own, and nixpkgs' default moves. The flake
  names an exact package (`wasm-bindgen-cli_0_2_130`), and `apps/rpn_web` will
  pin the crate with `=` to match. Update both in one commit.
- **OpenCode and Entire stay host tools**, installed on the host through Nix.
  Revisit at lights level 4, when runs may start on machines without them (see
  [factory.md](factory.md#turning-the-lights-off)).

tmux is a host tool too, and stays out of the flake: a tmux client must speak
the same protocol version as the tmux server it talks to, and that server is
the one you started on the host.

`flake.lock` pins everything. Change it deliberately, in its own commit.

## The Cargo workspace

The root `Cargo.toml` is a virtual workspace: it has no package of its own.

- **Members:** `crates/*`. `apps/*` joins with the first app, because Cargo
  fails on a member glob that matches nothing.
- **Shared settings** live in `[workspace.package]`: edition 2024 and the MIT
  licence. `resolver = "3"` is written out, because a virtual workspace can't
  infer it from an edition. `rust-version` is unset, so `rust-toolchain.toml`
  stays the only Rust pin.
- **Lints** live in `[workspace.lints]`: unsafe code is denied, and Clippy's
  `pedantic` group warns, with `priority = -1` so single lints can override
  it. Clippy's default groups are left alone, which keeps its correctness
  lints at deny. `make lint` turns every warning into an error.
- **Crates opt in.** A crate ignores the workspace's settings unless its
  manifest says `edition.workspace = true`, `license.workspace = true` and
  `[lints] workspace = true`.
- **`Cargo.lock` is committed**, and the Makefile runs Cargo with `--locked`,
  so a stale lock file fails instead of changing quietly.

## CI

GitHub Actions installs Nix and runs `nix develop --command make verify` on
every pull request to `stable` and every push to `stable`: the same command
and the same tools as on your machine. The workflow is
`.github/workflows/ci.yml`. Its one job, `verify`, is the check the
`protect-stable` ruleset requires.

- **Nix comes from `cachix/install-nix-action`:** upstream Nix, like the NixOS
  host.
- **The Nix store isn't cached yet.** Each run starts empty and downloads the
  dev shell. Measure first, then add a cache in its own commit if runs are
  slow.
- **Actions are pinned to commit SHAs**, with the version in a comment: a tag
  can be moved, a commit can't. Update them deliberately.
- **The runner image is pinned** (`ubuntu-26.04`), so its `/etc` can't change
  without a commit. This matters because Zsh reads `/etc/zshenv` even with
  `-f`, and the recipes' `-u` applies to it.
- **The workflow can only read the repository**
  (`permissions: contents: read`), and the checkout doesn't keep the token.

## Branches

`stable` is the default branch. It changes only through merged pull requests.
