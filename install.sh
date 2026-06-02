#!/usr/bin/env bash
#
# Street Labs - desktop bootstrap ENTRYPOINT (public).
#
# Fresh Mac, one line (no manual clone):
#   curl -fsSL https://raw.githubusercontent.com/street-labs/bootstrap/main/install.sh | bash
#
# Installs Xcode CLT + Homebrew + gh, runs `gh auth login` (log in as ldstreet),
# clones the PRIVATE street-labs/street-labs repo, then hands off to its
# setup/bootstrap.sh (all tools + connected repos). Contains no secrets - it only
# bootstraps auth and clones the private repo, which gates everything else.

set -euo pipefail

REPO="street-labs/borg"
DEST="$HOME/Development/borg"
TTY=/dev/tty   # piped via curl|bash, so read interactive prompts from the terminal

log() { printf "\n\033[1;34m==>\033[0m %s\n" "$*"; }

# 1. Xcode Command Line Tools (provides git)
if ! xcode-select -p >/dev/null 2>&1; then
  log "Installing Xcode Command Line Tools - approve the GUI prompt, then re-run this one-liner."
  xcode-select --install || true
  exit 1
fi

# 2. Homebrew
if ! command -v brew >/dev/null 2>&1; then
  log "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" < "$TTY"
fi
if [ -x /opt/homebrew/bin/brew ]; then eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then eval "$(/usr/local/bin/brew shellenv)"; fi

# 3. gh + GitHub auth (log in as ldstreet - the one interactive step)
command -v gh >/dev/null 2>&1 || { log "Installing gh"; brew install gh; }
if ! gh auth status >/dev/null 2>&1; then
  log "Authenticate to GitHub (log in as ldstreet)"
  gh auth login < "$TTY"
fi

# 4. Clone the private brain repo
if [ -d "$DEST/.git" ]; then
  log "$DEST already exists - pulling"
  git -C "$DEST" pull --ff-only || true
else
  log "Cloning $REPO"
  mkdir -p "$(dirname "$DEST")"
  gh repo clone "$REPO" "$DEST"
fi

# 5. Hand off to the full bootstrap
log "Running setup/bootstrap.sh"
exec "$DEST/setup/bootstrap.sh" < "$TTY"
