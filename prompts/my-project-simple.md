Use the Renku MCP tools to set up my research project on RenkuLab.
List the available tools first; never guess tool names.
Before creating anything, show me a short plan and wait for my "go".

## My project
- Name: <project name>
- Namespace: <"my own" | a group slug, e.g. my-lab>
- Visibility: <private | public>
- Description: <one sentence, or "based on the repository">

## Code
- Repository URL: <https://github.com/...>
→ Link it to the project.

## Data (optional)
- <a DOI from Zenodo or EnviDat, e.g. 10.5281/zenodo.1234567, or the name of an existing data connector, or "none">
→ Link it to the project. Never ask me for passwords or keys: tell me to add them in the RenkuLab UI.

## Software
- Environment: <"build from my repository" | "a global Python environment" | "a global R environment">
→ Create a session launcher with it. If you build from the repository: tell me which dependency files you found,
  wait for the build and report whether it succeeded; if it failed, show me the reason from the build logs.

## When done
Give me the project URL, what you created (✓/✗), and what I still need to do in the RenkuLab UI.
