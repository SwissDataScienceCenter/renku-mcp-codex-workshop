#!/usr/bin/env bash
# One-shot setup for the Renku MCP + Codex workshop.
# Safe to run more than once. Needs no sudo.
#
#   bash setup/setup-codex.sh
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_CONFIG="${SCRIPT_DIR}/codex-config.toml"

# Codex reads its config from $CODEX_HOME if set (the RenkuLab workshop image
# sets it to a folder that survives session pause/resume), else ~/.codex.
CODEX_DIR="${CODEX_HOME:-${HOME}/.codex}"
TARGET_CONFIG="${CODEX_DIR}/config.toml"

step() { printf '\n==> %s\n' "$*"; }
info() { printf '    %s\n' "$*"; }
fail() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

[[ -f "${SOURCE_CONFIG}" ]] || fail "Cannot find ${SOURCE_CONFIG}. Run this script from the workshop repository."

# ---------------------------------------------------------------------------
step "1/3  Codex CLI"
NEW_SHELL_HINT=0
if command -v codex >/dev/null 2>&1; then
    info "Codex is already installed: $(command -v codex) ($(codex --version 2>/dev/null || echo 'version unknown'))"
else
    info "Codex not found. Installing it (this takes about a minute)..."
    curl -fsSL https://chatgpt.com/codex/install.sh | sh
    # Make it available in this shell: common install locations of the installer.
    for d in "${HOME}/.local/bin" "${HOME}/bin" "${HOME}/.codex/bin" "${CODEX_DIR}/bin"; do
        if [[ -x "${d}/codex" && ":${PATH}:" != *":${d}:"* ]]; then
            export PATH="${d}:${PATH}"
        fi
    done
    command -v codex >/dev/null 2>&1 \
        || fail "Codex was installed but is not on PATH. Open a new terminal and run this script again."
    info "Installed: $(command -v codex) ($(codex --version 2>/dev/null || echo 'version unknown'))"
    NEW_SHELL_HINT=1
fi

# ---------------------------------------------------------------------------
step "2/3  Codex configuration (${TARGET_CONFIG})"
mkdir -p "${CODEX_DIR}"
if [[ -f "${TARGET_CONFIG}" ]] && cmp -s "${SOURCE_CONFIG}" "${TARGET_CONFIG}"; then
    info "Config is already up to date. Nothing to change."
else
    if [[ -f "${TARGET_CONFIG}" ]]; then
        BACKUP="${TARGET_CONFIG}.bak-$(date +%Y%m%d-%H%M%S)"
        cp -p "${TARGET_CONFIG}" "${BACKUP}"
        if grep -qE '^[[:space:]]*\[mcp_servers\.renku\][[:space:]]*$' "${TARGET_CONFIG}"; then
            info "Your existing config already defines [mcp_servers.renku]."
            info "To avoid a duplicate entry it is replaced, not appended to."
        else
            info "Your existing config has no Renku entry. It is replaced with the workshop config."
        fi
        info "Backup of your old config: ${BACKUP}"
    fi
    cp "${SOURCE_CONFIG}" "${TARGET_CONFIG}"
    chmod 600 "${TARGET_CONFIG}"
    info "Wrote the workshop config."
fi

# ---------------------------------------------------------------------------
step "3/3  Check that Codex sees the Renku MCP server"
if ! MCP_LIST="$(codex mcp list 2>&1)"; then
    printf '%s\n' "${MCP_LIST}" >&2
    fail "'codex mcp list' failed. Check the message above, or ask the instructor."
fi
printf '%s\n' "${MCP_LIST}" | sed 's/^/    /'
if ! printf '%s\n' "${MCP_LIST}" | grep -qw 'renku'; then
    fail "The 'renku' MCP server is not listed. Codex reads ${TARGET_CONFIG}; check that CODEX_HOME is not pointing elsewhere, then re-run this script."
fi
info "OK: the 'renku' MCP server is configured."

# ---------------------------------------------------------------------------
cat <<EOF

========================================================================
 Setup complete. Two manual steps remain:

 A) Sign in to ChatGPT (device code)
      codex login --device-auth
    Open the printed link on your laptop, sign in to ChatGPT and enter
    the one-time code. (Do NOT use the "Sign in with ChatGPT" browser
    login: it cannot reach this session.)

 B) Log in to Renku  (in this plain terminal, NOT inside Codex)
      codex mcp login renku --no-browser
    1. Open the printed URL in your laptop browser, log in with your
       RenkuLab account.
    2. The browser lands on a localhost:8484 page that fails to load
       ("Could not connect to the server"). This is expected.
    3. Within a minute, copy that full URL from the address bar and
       paste it at the "Callback URL" prompt (input is hidden), Enter.

 Then run  codex , type  /mcp , and try: "List my Renku projects."
========================================================================
EOF
if [[ "${NEW_SHELL_HINT}" -eq 1 ]]; then
    echo "Note: Codex was just installed. If 'codex' is not found, open a new terminal."
fi
