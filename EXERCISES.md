# Part 1: Exercises

Start your agent in the workshop folder and type each prompt:

| Setup | Start the agent | List the Renku tools |
|---|---|---|
| Option A: Codex in a RenkuLab session | `codex` | `/mcp` |
| Option B: Claude Code on your laptop | `claude` | `/mcp`, then select **renku** |

Keep prompts short: free and paid plans both have usage limits.

> **Read every tool-call approval before you accept it.** Your agent shows which
> Renku tool it wants to call and with which values (Codex: an approval prompt;
> Claude Code: "Do you want to proceed?"). Say no if it is not what you asked
> for. Avoid "always allow" options for tools that create, change or delete.

Replace `<yourname>` with a short name of your own (lowercase, no spaces).

---

## 1. Discover

**Prompt**

```
What can you do with the Renku MCP tools? Short list, please.
```

**You should see:** a summary of the tool groups: projects, groups, data
connectors, session launchers, sessions, environments and builds.
Nothing changes in RenkuLab.

**Verify:** type `/mcp` in your agent to see the same tools listed under `renku`.

---

## 2. Read

**Prompt**

```
Who am I on Renku? Then list my 5 most recent projects.
```

Then pick one:

```
Show the details of the project <namespace>/<slug>.
```

**You should see:** your username (`get_current_user`), a list of projects
(`list_projects`) and the details of one project: description, repositories,
visibility (`get_project_by_slug`). Read-only tools may run without asking,
depending on your agent's settings.

**Verify:** on renkulab.io, open **Dashboard → My projects** and the project page.

---

## 3. Create

**Prompt**

```
Create a private Renku project named workshop-<yourname> in my own namespace.
```

**You should see:** the agent looks up your namespace (`list_namespaces`), asks
you to approve `create_project`, and returns the new project's ID and link.

**Verify:** open the link, or go to `https://renkulab.io/p/<your-username>/workshop-<yourname>`.

---

## 4. Configure: data and a session launcher

**Prompt (data)**

```
Add the Zenodo dataset with DOI 10.5281/zenodo.10058130 to my project workshop-<yourname>.
```

**You should see:** `create_global_data_connector` returns the public
"MNIST dataset" data connector (it already exists, so `created: false`) and
links it to your project.

**Prompt (session launcher)**

```
Add a session launcher to workshop-<yourname> using a global Python/Jupyter environment. Show me the environments first.
```

**You should see:** a list of environments (`list_environments`), then, after
you choose one, `create_session_launcher`.

**Verify:** on the project page, the **Data** section shows the dataset and
the **Sessions** section shows the new launcher.

---

## 5. Combine with code

**Prompt**

```
Read example/analysis.py. Update the description of workshop-<yourname> to explain what this script does, and add 3 matching keywords.
```

**You should see:** the agent reads the file in the workshop folder (Claude
Code may first ask permission to read it), then calls `get_project` and
`update_project` with a new description and keywords.

Option B: the file is there only if you started the agent in the workshop
folder (step B1). Otherwise, point it to any script of your own.

**Verify:** the project page shows the new description and keywords.

---

## 6. Clean up (optional)

**Prompt**

```
Delete my project workshop-<yourname>.
```

**You should see:** the agent asks for confirmation before `delete_project`.
Deleting cannot be undone, so double-check the project name.

**Verify:** the project no longer appears under **My projects**.

---

**Next:** part 2, [bring your own project](BRING-YOUR-OWN-PROJECT.md).
