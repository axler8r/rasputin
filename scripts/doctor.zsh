#!/usr/bin/env -S zsh -f
# Checks that this machine can run the factory loop. See docs/makefile.md.
# Prints one line per check (ok, warn or FAIL) and exits 1 if any check failed.

setopt no_unset pipe_fail

cd "${0:A:h}/.."

readonly checkpoint_remote=axler8r/rasputin-context
integer failures=0 warnings=0

ok()   { print -r -- "  ok    $*" }
warn() { print -r -- "  warn  $*"; (( warnings += 1 )) }
fail() { print -r -- "  FAIL  $*"; (( failures += 1 )) }

# tool <fail|warn> <command> [version arguments]: reports the first line the
# command prints about its version, or fails or warns if it isn't on PATH.
tool() {
  local level=$1 cmd=$2
  shift 2
  (( $# )) || set -- --version
  if (( $+commands[$cmd] )); then
    ok "$cmd: $($cmd "$@" 2>&1 | head -n 1)"
  else
    $level "$cmd: not found"
  fi
}

print "Dev shell"
want=$(sed -n 's/^channel = "\(.*\)"$/\1/p' rust-toolchain.toml)
have=$(rustc --version 2>/dev/null) || have=
if [[ $have == "rustc $want "* ]]; then
  ok "$have, as pinned in rust-toolchain.toml"
else
  fail "rust-toolchain.toml pins rustc $want, found ${have:-no rustc}; run make inside the dev shell"
fi
if [[ -n ${DIRENV_DIR:-} && ${DIRENV_DIR#-} != $PWD ]]; then
  warn "direnv loaded ${DIRENV_DIR#-}, not $PWD"
fi

print "\nTools from the flake"
for cmd in cargo cargo-clippy rustfmt rust-analyzer trunk wasm-bindgen \
  pkg-config make zsh git gh jq; do
  tool fail $cmd
done
for lib in gtk4 libadwaita-1; do
  if version=$(pkg-config --modversion $lib 2>/dev/null); then
    ok "$lib: $version"
  else
    fail "$lib: not found by pkg-config"
  fi
done

print "\nHost tools"
tool warn direnv version
tool warn nix
tool warn opencode
tool warn tmux -V

print "\nGitHub"
if (( ! $+commands[gh] )); then
  fail "gh: not found"
elif auth=$(gh auth status 2>&1); then
  ok "gh: ${$(grep -m 1 -o 'Logged in to .*' <<<$auth):-logged in}"
else
  fail "gh: not logged in, or GitHub unreachable (gh auth login)"
fi

print "\nEntire"
if (( ! $+commands[entire] )); then
  fail "entire: not found"
elif (( ! $+commands[jq] )); then
  fail "entire: can't read entire status without jq"
else
  tool fail entire version
  entire_json=$(entire status --json 2>/dev/null) || entire_json='{}'
  if [[ $(jq -r '.enabled' <<<$entire_json) == true ]]; then
    ok "entire: enabled"
  else
    fail "entire: not enabled here (entire enable --agent opencode)"
  fi
  sync=$(jq -r '"\(.checkpoint_sync_remote_source) \(.checkpoint_sync_remote)"' <<<$entire_json)
  if [[ $sync == "dedicated $checkpoint_remote" ]]; then
    ok "entire: checkpoints sync to $checkpoint_remote"
  else
    fail "entire: checkpoints sync to '$sync', not dedicated $checkpoint_remote; don't push"
  fi
  hooks=$(git rev-parse --git-path hooks)
  missing=()
  for hook in prepare-commit-msg commit-msg post-commit post-rewrite pre-push; do
    grep -qs 'entire hooks git' $hooks/$hook || missing+=$hook
  done
  if (( $#missing )); then
    fail "entire: Git hooks missing: $missing (entire enable --agent opencode)"
  else
    ok "entire: Git hooks installed"
  fi
fi

print
if (( failures )); then
  print -r -- "doctor: $failures failed, $warnings warned"
  exit 1
fi
print -r -- "doctor: all checks passed, $warnings warned"
