# Exercises

Run `codex` in the terminal and type each prompt. Keep prompts short: the free
ChatGPT plan has usage limits.

> **Read every tool-call approval before you accept it.** Codex shows which
> Renku tool it wants to call and with which values. Say no if it is not what
> you asked for.

Replace `<yourname>` with a short name of your own (lowercase, no spaces).

---

## 1. Discover

**Prompt**

```
What can you do with the Renku MCP tools? Short list, please.
```

**You should see:** a summary of the tool groups: projects, groups, data
connectors, session launchers, sessions, environments and builds.
No approval is needed; nothing changes.

**Verify:** type `/mcp` in Codex to see the same tools listed under `renku`.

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
visibility (`get_project_by_slug`).

**Verify:** on renkulab.io, open **Dashboard → My projects** and the project page.

---

## 3. Create

**Prompt**

```
Create a private Renku project named workshop-<yourname> in my own namespace.
```

**You should see:** Codex looks up your namespace (`list_namespaces`), asks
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

**You should see:** Codex reads the file locally, then calls `get_project`
and `update_project` with a new description and keywords.

**Verify:** the project page shows the new description and keywords.

---

## 6. Clean up (optional)

**Prompt**

```
Delete my project workshop-<yourname>.
```

**You should see:** Codex asks for confirmation before `delete_project`.
Deleting cannot be undone, so double-check the project name.

**Verify:** the project no longer appears under **My projects**.
