# Renku MCP + Codex workshop

In this workshop you ask an AI coding assistant (the **Codex CLI**) to work with
your RenkuLab projects for you: list them, create new ones, add data and session
launchers. Codex talks to RenkuLab through the **Renku MCP server**.

Everything runs inside a RenkuLab session in your browser. You install nothing on
your laptop. Setup takes one script and two logins.

## Before the workshop

- Create a free ChatGPT account at [chatgpt.com](https://chatgpt.com)
  (phone verification may be required).
- Make sure you can log in to [renkulab.io](https://renkulab.io).

## Step 1: Start a session

1. Open the workshop project on RenkuLab and click **Launch** on its session launcher.
2. When the session is running, open a terminal (JupyterLab: **File → New → Terminal**).
3. Go to the workshop folder:

   ```bash
   cd renku-mcp-codex-workshop
   ```

## Step 2: Run the setup script

```bash
bash setup/setup-codex.sh
```

It checks that Codex is installed, writes the Codex configuration and checks
that Codex can see the Renku MCP server. It ends with `OK` and prints the next
two steps.

## Step 3: Sign in to ChatGPT (device code)

```bash
codex login --device-auth
```

Open the printed link (`https://auth.openai.com/codex/device`) on your laptop,
sign in to ChatGPT and enter the one-time code shown in the terminal. The
terminal confirms when you are signed in.

(Alternative: run `codex` and choose **Sign in with Device Code**, then `/quit`.
Do **not** choose "Sign in with ChatGPT": that browser login cannot reach the
session and fails with `invalid_authorize_client`.)

## Step 4: Log in to Renku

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

## Step 5: Use it

```bash
codex
```

Type `/mcp` to see the Renku tools, then try:

```
List my Renku projects.
```

Continue with the exercises in [EXERCISES.md](EXERCISES.md).

## Troubleshooting

| Symptom | Fix |
|---|---|
| `No MCP server named 'renku'` | Config is in the wrong place: it must be `~/.codex/config.toml` (or `$CODEX_HOME/config.toml` if `CODEX_HOME` is set, as in the workshop session; check with `echo $CODEX_HOME`). Re-run the setup script. |
| `invalid configuration at ...config.toml:N` | Renku defined twice or curly quotes. Re-run the setup script (it backs up and rewrites). |
| "Can't reach the server from this environment" | You ran the login inside a Codex session (sandboxed). Quit Codex, run it in the plain terminal. |
| `Invalid parameter: redirect_uri` | Look at `redirect_uri=` in the browser URL; it must be `http://localhost:8484/callback`. Tell the instructor. |
| `invalid_authorize_client` ("Check that client_id and redirect_uri match...") when signing in to ChatGPT | You chose the browser login ("Sign in with ChatGPT"). Use the device code instead: `codex login --device-auth`. |
| Device-code page refuses the code | In ChatGPT, open **Settings → Security** and allow device code sign-in for Codex (if offered), then run `codex login --device-auth` again. The code expires after 15 minutes. |
| Codex usage limit reached | Free-plan limit: wait, or pair with a neighbour. |
| `codex: command not found` | Open a new terminal (or run `source ~/.bashrc`) and try again. If it persists, re-run the setup script. |

**Note on restarts:** if the session is restarted, the home folder may be reset;
just repeat steps 2 to 4. In the workshop session, Codex keeps its settings and
logins in `$CODEX_HOME`, inside the session's persistent work folder, so they
should survive pausing and resuming the session.
