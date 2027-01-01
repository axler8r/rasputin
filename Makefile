# Rasputin's factory API, the same for bots and bods. See docs/makefile.md.
#
# Run make inside the dev shell: people through direnv, agents with
# `direnv exec . make <target>`, CI with `nix develop --command make <target>`.

SHELL := zsh
.SHELLFLAGS := -f -euo pipefail -c
.DEFAULT_GOAL := help
.DELETE_ON_ERROR:
MAKEFLAGS += --no-builtin-rules --warn-undefined-variables

RUST_CHANNEL := $(shell sed -n 's/^channel = "\(.*\)"$$/\1/p' rust-toolchain.toml)

.PHONY: help doctor fmt lint test verify in-devshell

##@ Setup

help: ## [both] Lists the targets, grouped, with who may run each
	@awk -f scripts/help.awk $(MAKEFILE_LIST)

doctor: ## [both] Checks tools and versions, gh auth status and entire status
	@scripts/doctor.zsh

##@ Build

fmt: in-devshell ## [both] Formats the code
	cargo fmt --all

lint: in-devshell ## [both] Checks formatting, then runs Clippy with warnings as errors
	cargo fmt --all --check
	cargo clippy --workspace --all-targets --locked -- -D warnings

test: in-devshell ## [both] Runs the unit tests
	cargo test --workspace --locked

verify: lint test ## [both] Runs lint and test, then builds the workspace
	cargo build --workspace --locked

# Cargo targets need the pinned toolchain, so they stop early outside the dev shell.
in-devshell:
	@[[ "$$(rustc --version 2>/dev/null)" == "rustc $(RUST_CHANNEL) "* ]] || { \
	  print -u2 "Not in Rasputin's dev shell: rust-toolchain.toml pins rustc $(RUST_CHANNEL)."; \
	  print -u2 "Use direnv (people), direnv exec . make <target> (agents) or nix develop --command make <target> (CI)."; \
	  exit 1 }
