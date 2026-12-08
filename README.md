# Renku MCP workshop

In this workshop you ask an AI coding agent to work with your RenkuLab projects
for you: list them, create new ones, add data and session launchers. The agent
talks to RenkuLab through the **Renku MCP server**, using your usual
renkulab.io account.

Any agent that supports remote MCP servers with OAuth can be used. This guide
describes two setups; everything after the setup is the same for both.

The workshop has two parts:

1. **Get to know the Renku MCP tools:** setup (below), then the [exercises](EXERCISES.md).
2. **Bring your own project:** set up your own code, data and software on
   RenkuLab with a prompt template: [BRING-YOUR-OWN-PROJECT.md](BRING-YOUR-OWN-PROJECT.md).

| | **Option A: Codex in a RenkuLab session** | **Option B: Claude Code on your laptop** |
|---|---|---|
| Best for | Everyone; recommended if unsure | People who already use Claude Code |
| Runs in | A RenkuLab session in your browser | A terminal on your own laptop |
| Install on your laptop | Nothing | Claude Code |
| Account needed | Free ChatGPT account | Claude account with Claude Code access (paid plan or Anthropic Console) |
| Setup | One script and two logins, about 10 min | One command and one login, about 5 min |

Option B only works on your laptop, not inside a RenkuLab session: the Renku
login needs to call back to your own computer.

## Before the workshop

- Make sure you can log in to [renkulab.io](https://renkulab.io).
- **Option A:** create a free ChatGPT account at [chatgpt.com](https://chatgpt.com)
  (phone verification may be required).
- **Option B:** install Claude Code ([setup guide](https://code.claude.com/docs/en/setup)),
  sign in, and check that `claude --version` works in your terminal.

---

## Option A: Codex in a RenkuLab session

### A1. Start a session

1. Open the workshop project on RenkuLab
   ([renku-team/renku-mcp-workshop](https://renkulab.io/p/renku-team/renku-mcp-workshop))
   and click **Launch** on its session launcher.
2. When the session is running, open a terminal (JupyterLab: **File → New → Terminal**).
3. Go to the workshop folder:

   ```bash
   cd renku-mcp-workshop
   ```

### A2. Run the setup script

```bash
bash setup/setup-codex.sh
```

It checks that Codex is installed, writes the Codex configuration and checks
that Codex can see the Renku MCP server. It ends with `OK` and prints the next
two steps. Running it again is safe.

### A3. Sign in to ChatGPT (device code)

```bash
codex login --device-auth
```

Open the printed link (`https://auth.openai.com/codex/device`) on your laptop,
sign in to ChatGPT and enter the one-time code shown in the terminal. The
terminal confirms when you are signed in.

(Alternative: run `codex` and choose **Sign in with Device Code**, then `/quit`.
Do **not** choose "Sign in with ChatGPT": that browser login cannot reach the
session and fails with `invalid_authorize_client`.)

### A4. Log in to Renku

Run this in the plain terminal, **not inside Codex**:

```bash
codex mcp login renku --no-browser
```

1. Open the printed URL in your laptop browser and log in with your RenkuLab account.
2. The browser lands on a `localhost:8484/callback?...` page that fails to load
   ("Could not connect to the server", "This site can't be reached", "Unable to
   connect"): **this is expected, your login worked**.
3. Copy that full URL from the address bar and paste it into the terminal at the
   `Callback URL (input hidden):` prompt (nothing is shown while you paste), then
   press Enter. Do this within about a minute: the code in the URL expires
   quickly. If it has expired, press Ctrl+C and run the command again.

Never share that callback URL: it contains your login code.

### A5. Check that it works

```bash
codex mcp list      # the renku line should no longer say "Not logged in"
codex
```

In Codex, type `/mcp` to see the Renku tools, then try `List my Renku projects.`
Continue with the [exercises](EXERCISES.md).

---

## Option B: Claude Code on your laptop

Run these steps in a terminal on your own laptop (macOS or Linux terminal,
Windows PowerShell).

### B1. Get the workshop files

```bash
git clone https://github.com/SwissDataScienceCenter/renku-mcp-workshop
cd renku-mcp-workshop
```

No Git? Use **Code → Download ZIP** on this page, unpack it and open a terminal
in that folder.

### B2. Add the Renku MCP server

macOS or Linux:

```bash
bash setup/setup-claude-code.sh
```

Or, on any system (one line):

```bash
claude mcp add --transport http --scope user --client-id renku-mcp --callback-port 8484 renku https://mcp-renkulab.dev.renku.ch/mcp
```

`--scope user` makes the Renku server available in every folder where you start
Claude Code. Check with `claude mcp list`: you should see a line for `renku`.

### B3. Log in to Renku

1. Start Claude Code in the workshop folder: `claude`
2. Type `/mcp`, select **renku** and choose **Authenticate**.
3. Your browser opens the renkulab.io login page. Log in with your RenkuLab account.
4. The browser confirms the login. Close the tab and go back to the terminal.

### B4. Check that it works

Type `/mcp` again: `renku` should show as connected. Then try
`List my Renku projects.` Continue with the [exercises](EXERCISES.md).

---

## Other agents

Other agents that support remote MCP servers with OAuth work the same way.
Configure them with these values (they are fixed by the server):

| Setting | Value |
|---|---|
| Server URL | `https://mcp-renkulab.dev.renku.ch/mcp` |
| Transport | Streamable HTTP |
| OAuth client ID | `renku-mcp` (public client, no secret, PKCE) |
| OAuth redirect URI | `http://localhost:8484/callback` (the only one registered: use callback port 8484) |
| Login | renkulab.io, with your RenkuLab account |

The redirect goes to `localhost`, so the login has to finish on the machine
where the agent runs. If the agent runs remotely (as in option A), it needs a
way to paste the callback URL back, like Codex's `--no-browser`.

---

## Troubleshooting

### Option A: Codex in a RenkuLab session

| Symptom | Fix |
|---|---|
| `No MCP server named 'renku'` | Config is in the wrong place: it must be `~/.codex/config.toml` (or `$CODEX_HOME/config.toml` if `CODEX_HOME` is set, as in the workshop session; check with `echo $CODEX_HOME`). Re-run the setup script. |
| `invalid configuration at ...config.toml:N` | Renku defined twice or curly quotes. Re-run the setup script (it backs up and rewrites). |
| "Can't reach the server from this environment" | You ran the login inside a Codex session (sandboxed). Quit Codex, run it in the plain terminal. |
| `Invalid parameter: redirect_uri` | Look at `redirect_uri=` in the browser URL; it must be `http://localhost:8484/callback`. Tell the instructor. |
| `invalid_authorize_client` ("Check that client_id and redirect_uri match...") when signing in to ChatGPT | You chose the browser login ("Sign in with ChatGPT"). Use the device code instead: `codex login --device-auth`. |
| Device-code page refuses the code | The code expires after 15 minutes: run `codex login --device-auth` again. If ChatGPT's **Settings → Security** offers device code sign-in, turn it on. |
| Expired or invalid code after pasting the Renku callback URL | You waited too long or pasted a URL from an earlier attempt. Press Ctrl+C and repeat step A4, pasting within a minute. |
| Codex usage limit reached | Free-plan limit: wait, or pair with a neighbour. |
| `codex: command not found` | Open a new terminal (or run `source ~/.bashrc`) and try again. If it persists, re-run the setup script. |

**Note on restarts:** if the session is restarted, the home folder may be reset;
just repeat steps A2 to A4. In the workshop session, Codex keeps its settings and
logins in `$CODEX_HOME`, inside the session's persistent work folder, so they
should survive pausing and resuming the session.

### Option B: Claude Code on your laptop

| Symptom | Fix |
|---|---|
| `claude: command not found` | Claude Code is not installed, or the terminal was opened before installing. Follow the [setup guide](https://code.claude.com/docs/en/setup), then open a new terminal. |
| `MCP server renku already exists` | It is already added. To start over: `claude mcp remove renku --scope user`, then repeat step B2. |
| `renku` is missing from `/mcp` in some folders | It was added without `--scope user`. Run `claude mcp remove renku`, then repeat step B2. |
| `renku` shows "needs authentication" or "failed" in `/mcp` | Select **renku** in `/mcp` and choose **Authenticate** again. |
| The browser login ends on an error page, or port 8484 is "already in use" | Another program is using port 8484 (for example a Codex login still waiting). Close it and authenticate again. |
| `Invalid parameter: redirect_uri` | The server was added without `--client-id renku-mcp --callback-port 8484`. Remove it and repeat step B2. |
| The login never completes inside a RenkuLab session | Expected: option B only works on your laptop. In a session, use option A. |
| Usage limit reached | Limit of your Claude plan: wait, or pair with a neighbour. |

After the workshop you can remove the server with
`claude mcp remove renku --scope user`.
