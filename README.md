# Rasputin

**R**as**P**uti**N** is a reverse Polish notation (RPN) calculator with one Rust
core and several frontends:

| Part         | Crate               | Technology                    |
| ------------ | ------------------- | ----------------------------- |
| Core         | `crates/rpn_stack`  | Rust library, no I/O          |
| Command line | `apps/rpn_cli`      | Standard input and output     |
| Terminal UI  | `apps/rpn_tui`      | Ratatui                       |
| GNOME app    | `apps/rpn_gtk`      | Relm4, GTK 4, libadwaita      |
| Web          | `apps/rpn_web`      | Yew, compiled to WebAssembly  |

Rasputin is also a learning project. It is built on an agentic "factory
floor", where a GitHub issue becomes a pull request. People ("bods") and AI
agents ("bots") share one loop and one set of `make` targets. The lights start
fully on and are dimmed as the factory earns trust. Rasputin is the lab for a
future `factory-template`: lessons collect on the
[wiki](https://github.com/axler8r/rasputin/wiki/Lessons) and move to the
template once they have proved themselves.

## Status

The skeleton is in place: the flake, a Cargo workspace with an empty
`rpn_stack` crate, a `Makefile` with the first targets, and CI that runs
`make verify` on every pull request. There is no calculator code yet; the
floor targets come next. See [docs/roadmap.md](docs/roadmap.md).

## Getting started

You need Nix with flakes, direnv and [Entire](docs/entire.md) on the host.
NixOS is the reference platform. Everything else comes from `flake.nix`.

```zsh
git clone https://github.com/axler8r/rasputin.git
cd rasputin
direnv allow                    # loads the dev shell; the first time takes a while
entire enable --agent opencode  # installs Entire's Git hooks, once per clone
make doctor                     # checks tools, gh and Entire
make verify                     # lint, test and build, as CI does
make help                       # lists every target and who may run it
```

`make doctor` also needs `gh` logged in to GitHub (`gh auth login`). In
issue 3, `make setup` replaces `direnv allow` and `entire enable`.

## Documentation

| Document                                     | Covers                                            |
| -------------------------------------------- | ------------------------------------------------- |
| [AGENTS.md](AGENTS.md)                       | Rules for AI agents working in this repository    |
| [docs/factory.md](docs/factory.md)           | The factory floor: the loop and the tools         |
| [docs/makefile.md](docs/makefile.md)         | The `make` targets: one API for bots and bods     |
| [docs/specs.md](docs/specs.md)               | How specs are written                             |
| [docs/architecture.md](docs/architecture.md) | Rasputin's design, environment and CI             |
| [docs/entire.md](docs/entire.md)             | Recording agent sessions with Entire              |
| [docs/roadmap.md](docs/roadmap.md)           | Learning stages and the first issues              |

## Provenance

Agent sessions are recorded with [Entire](https://docs.entire.com). The code is
public; session transcripts go to a separate private repository. See
[docs/entire.md](docs/entire.md).

## Licence

MIT. See [LICENSE](LICENSE).
