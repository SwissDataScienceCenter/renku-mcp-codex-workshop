#!/usr/bin/env bash
# Adds the Renku MCP server to Claude Code on your own laptop (macOS / Linux).
# Safe to run more than once. Needs no sudo.
#
#   bash setup/setup-claude-code.sh
#
set -euo pipefail

SERVER_NAME="renku"
SERVER_URL="https://mcp-renkulab.dev.renku.ch/mcp"
CLIENT_ID="renku-mcp"
CALLBACK_PORT="8484"

step() { printf '\n==> %s\n' "$*"; }
info() { printf '    %s\n' "$*"; }
fail() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

# ---------------------------------------------------------------------------
step "1/3  Where this runs"
if [[ "${RENKU_SESSION:-}" == "1" ]]; then
    fail "This is a RenkuLab session. Claude Code's Renku login needs to call back to your own laptop, so option B only works there. In a RenkuLab session, use option A: bash setup/setup-codex.sh"
fi
info "Running on this computer (not a RenkuLab session)."

# ---------------------------------------------------------------------------
step "2/3  Claude Code"
command -v claude >/dev/null 2>&1 \
    || fail "Claude Code ('claude') is not installed or not on PATH. Install it (https://code.claude.com/docs/en/setup), open a new terminal and run this script again."
info "Found: $(command -v claude) ($(claude --version 2>/dev/null || echo 'version unknown'))"

# ---------------------------------------------------------------------------
step "3/3  Renku MCP server"
if EXISTING="$(claude mcp get "${SERVER_NAME}" 2>/dev/null)"; then
    printf '%s\n' "${EXISTING}" | sed 's/^/    /'
    if printf '%s\n' "${EXISTING}" | grep -qF "${SERVER_URL}"; then
        info "The '${SERVER_NAME}' server is already added. Nothing to change."
    else
        fail "A server named '${SERVER_NAME}' exists but points elsewhere. Remove it with: claude mcp remove ${SERVER_NAME} --scope user   (or without --scope for a folder-only entry), then run this script again."
    fi
else
    claude mcp add --transport http --scope user \
        --client-id "${CLIENT_ID}" --callback-port "${CALLBACK_PORT}" \
        "${SERVER_NAME}" "${SERVER_URL}"
    info "Added the '${SERVER_NAME}' server for all your folders (--scope user)."
fi

cat <<EOF

========================================================================
 Setup complete. One manual step remains: log in to Renku.

   1. Start Claude Code in the workshop folder:   claude
   2. Type  /mcp , select "renku" and choose "Authenticate".
   3. Log in with your RenkuLab account in the browser that opens.
   4. Back in Claude Code, try: "List my Renku projects."
========================================================================
EOF
