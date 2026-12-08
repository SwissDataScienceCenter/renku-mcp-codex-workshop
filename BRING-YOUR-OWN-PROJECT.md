# Part 2: Bring your own project to Renku

In this part you ask your agent to set up **your own research project** on
RenkuLab: your code, your data, and the environment your analysis needs, in a
session that you and your colleagues can start with one click.

You need a working agent from part 1 (option A or B in the [README](README.md)).
Plan about 50 minutes.

## 1. Gather what you need

- [ ] **Code:** the URL of your Git repository (GitHub or GitLab). A public
      repository is easiest. For a private one, RenkuLab needs access to it:
      connect your GitHub or GitLab account in RenkuLab.
- [ ] **Software:** a file in your repository that lists your dependencies
      (see [section 4](#4-bring-your-own-software)). No such file? Start from a
      global Python or R environment and add one later.
- [ ] **Data (optional):** a dataset DOI (Zenodo, EnviDat, ...) or the name of
      an existing Renku data connector. Storage that needs a password or key
      (S3, WebDAV, ...) works too, but you add the credentials yourself in the
      RenkuLab UI, never in the chat with the agent.
- [ ] **Where:** your own namespace or a group you belong to (e.g. your lab's).

Do not use confidential data, personal data or anything under an NDA: your
prompts and the files the agent reads are sent to the agent's provider.

## 2. Pick a prompt

Two templates are in the [prompts](prompts/) folder. Both make the agent show
you a plan and wait for your "go" before it creates anything.

| Template | Use it when | You fill in |
|---|---|---|
| [`my-project-simple.md`](prompts/my-project-simple.md) | First time, one repository, one environment. Recommended on the free ChatGPT plan. | Name, namespace, visibility, repository, optional dataset, environment |
| [`my-project-full.md`](prompts/my-project-full.md) | You want a complete, documented project: several repositories, data connectors and launchers, `type:`/`status:` keywords and project documentation | Everything in the simple template, plus launchers, resource class, keywords, contributors and funding |

## 3. Fill it in and run it

1. Copy the template to a file of your own (it stays out of Git):

   ```bash
   cp prompts/my-project-simple.md my-project.md
   ```

2. Open `my-project.md` in an editor (option A: double-click it in the
   JupyterLab file browser) and replace every `<...>`. Delete lines you
   do not need.
3. In your agent (`codex` or `claude`), type:

   ```
   Read my-project.md and follow the instructions in it.
   ```

4. Read the plan. Correct it in plain words ("use my group my-lab instead",
   "make it private") and type `go` when it is right.
5. Read every tool-call approval before you accept it.

Building an environment takes about 3 to 15 minutes; the agent waits for it and tells
you the result.

## 4. Bring your own environment

For research code with specific software needs, let RenkuLab **build the
session image from your repository**. You do not write a Dockerfile: RenkuLab
detects your dependency files and installs what they list, and the agent starts
and watches the build for you through the MCP server.

| File in your repository | What gets installed |
|---|---|
| `requirements.txt` | Python packages with pip |
| `pyproject.toml` + `uv.lock` or `poetry.lock` | Python project with uv or Poetry |
| `environment.yml` | Conda packages. Use `conda-forge` (and `bioconda`) with `nodefaults`: a build that uses the `defaults` channel fails. |
| `renv.lock` | R packages (Bioconductor too) |
| `Brewfile` | Command-line tools from Homebrew |
| `project.toml` with `[com.heroku.buildpacks.deb-packages]` | System (apt) packages |
| `init.d/*.sh` | Scripts that run when each session starts |

Choose the interface you want with the launcher: **JupyterLab**, **VSCodium**,
**RStudio** or a plain terminal (**ttyd**). Examples of each file:
[renku-frontend-buildpacks samples](https://github.com/SwissDataScienceCenter/renku-frontend-buildpacks/tree/main/samples).

Useful prompts:

```
Which dependency files are in my repository, and which builder (python or r) fits it?
```

```
Add a session launcher to my project that builds the image from my repository with RStudio. Wait for the build.
```

```
The build failed. Show me the relevant lines of the build log and suggest a fix to my dependency files.
```

After you push a fix to your repository, ask the agent to rebuild the launcher's
environment from the new commit, or use **Rebuild** in the RenkuLab UI.

In cases with special software needs (e.g. Matlab, visualization tools, etc.) you can interact with the agent to get an external image built in your GitHub repository.

## 5. Check it

1. Open the project URL the agent gives you.
2. Launch a session from your new launcher. You start the session yourself, from the RenkuLab page.
3. Check that your code is in the work folder, your data is mounted, and your
   packages import (e.g. `python -c "import pandas"`).

## 6. Share it

- **With everyone:** a public project can be opened by any RenkuLab user. 
- **With specific people:** add them as members on the project's settings page
  in the RenkuLab UI (the MCP tools cannot add members).
- **With your lab:** create the project in your group's namespace; group
  members get access automatically.

Swap project URLs with a neighbour and launch each other's sessions: they get
the same code, data and environment you have, without installing anything.

## Troubleshooting

| Symptom | Fix |
|---|---|
| The build failed | Ask the agent for the build log. Common causes: `defaults` channel in `environment.yml`, a package name or version that does not exist, a lock file that does not match its project file. |
| The repository cannot be cloned | The repository is private and RenkuLab has no access. Make it public, or connect your GitHub account in RenkuLab. |
| The data connector shows no files | It needs credentials: add them in the RenkuLab UI on the data connector's page. |
| The agent says the name or slug is taken | A project with that name is already in the namespace. Choose another name. |
| The session stays pending for a long time | The resource class is busy or too large. Start the session with a smaller one. |
| The agent stops partway or you hit a usage limit | Type `continue`, or use the simple template, which needs fewer steps. |
