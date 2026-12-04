# zelic-agent-memory

**Your coding agent forgets everything between sessions. This fixes that — with files, not a database.**

Two agent skills, zero dependencies, zero cost:

- **`memoria`** — persistent memory that cites its evidence
- **`asistente`** — hands on the Windows desktop: native apps, screenshots, verification

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Dependencies](https://img.shields.io/badge/dependencies-none-brightgreen.svg)](#requirements)
[![Cost](https://img.shields.io/badge/cost-%240-blue.svg)](#requirements)

---

> Most memory systems store everything. This one refuses to store anything without evidence.

---

## The problem

Every session starts from zero. You explain your stack again. The agent suggests a tool you already rejected last week. It asks for your OS for the third time.

The usual answer is a vector database, an embedding model, and fifteen MCP tools injected into every request. That works — for a corpus of thousands of notes. It is absurd overkill for the 50 facts that actually change how an agent behaves.

This takes the opposite approach: **six Markdown files and a written convention.** You can read every memory. You can edit it. You can delete it. And you can audit why the agent believes what it believes.

If you want the design reasoning instead of the pitch — why agent memory rots, and what each rule defends against — read **[docs/why.md](docs/why.md)**.

## Demo — real output, not a mockup

Verbatim from the author's machine, 2026-12-04. The agent starts a new session with no conversation history.

**Session 1** — the user mentions a hardware detail. The agent writes it:

```bash
$ grep "Teléfono" ~/.config/opencode/memoria/hechos.md
- [Hardware] Teléfono: Xiaomi Redmi Note 8, Android 10 máximo oficial (2026-12-04)
```

**Session 2** — new session, empty context:

```
> what phone do I have?
  grep memoria/hechos.md
  → Xiaomi Redmi Note 8, Android 10 (2026-12-04)
```

No re-explaining. No guessing. The answer carries its date, so it is verifiable.

**Session 3** — the user asks whether to install a memory MCP:

```
> should we install an MCP for memory?
  grep memoria/autoconocimiento.md
  → 2026-12-04 - Recommended unnecessary complexity.
    Proposed reviewing MCP memory systems when files and a skill
    already solved the real need.
    Lesson: measure the problem before searching for the tool.
```

That second one is the part almost nobody ships: **the agent quoting its own past mistake back at itself.**

Memory systems store facts about the user. Very few store the agent's failures. A system that only remembers what it knows will happily repeat what it got wrong.

### Try it in 20 seconds

No agent required. The linter is what enforces the rules, so you can watch it work:

```powershell
git clone https://github.com/SantiagoDiaz7052/zelic-agent-memory.git
cd zelic-agent-memory
.\demo\demo.ps1
```

It validates a healthy memory folder, injects three realistic mistakes (an inference with no quote, a fact with no date, a leaked token), and catches all three.

## What's inside

| Skill | What it solves | Where it runs |
|---|---|---|
| **`memoria`** | Retaining decisions, facts, evidence-backed inferences and the agent's own failures across sessions | Any harness, any OS |
| **`asistente`** | Driving native apps, verifying with screenshots, exposing the agent to a phone | Windows (PowerShell + UI Automation) |

They are separate on purpose. Someone who wants memory does not need Windows automation, and someone who wants to control apps does not need a memory protocol. One skill, one job.

## Install

```powershell
git clone https://github.com/SantiagoDiaz7052/zelic-agent-memory.git
cd zelic-agent-memory
.\install.ps1
```

The installer:

1. Copies `memoria` (and `asistente` on Windows) into your OpenCode skills folder.
2. Creates the six memory files from `templates/`, never overwriting your data.
3. Wires `perfil.md` into the `instructions` array of `opencode.jsonc`.
4. Appends the memory rules to `AGENTS.md`.

Every file it touches is backed up first. Running it twice is safe — the second run changes nothing.

```
.\install.ps1 -Force        # replace existing skills and files (backed up first)
.\install.ps1 -SkipWiring   # copy files only, do not touch your config
```

Then open `~/.config/opencode/memoria/perfil.md` and fill in who you are. That file is the one that loads on every request.

## Repository layout

```
skills/memoria/SKILL.md      the protocol the agent reads
skills/asistente/SKILL.md    Windows desktop control
templates/                   empty memory files, used by the installer
examples/memoria/            a filled example, three weeks of use
tools/memoria-lint.ps1       validates a memory folder
demo/demo.ps1                shows the linter catching mistakes
docs/why.md                  design reasoning and failure modes
install.ps1                  installs and wires everything
```

The skill text is in Spanish, because that is the language its author works in. An agent reads it fine either way. An English version is welcome as a pull request.

## How it works

| File | Holds | Cost per request |
|---|---|---|
| `perfil.md` | How to work with you | **~500 tokens, always** |
| `hechos.md` | Objective, verifiable facts | 0 until grepped |
| `relaciones.md` | Inferences about you, with quotes | 0 until grepped |
| `recuerdos.md` | Significant experiences | 0 until grepped |
| `autoconocimiento.md` | The agent's own failures | 0 until grepped |
| `CAMBIOS.md` | Audit log: what changed and why | 0 until grepped |

Total fixed cost: about 500 tokens per request. Compare that with an MCP server that injects a dozen tool definitions into every single message.

## The five rules

These are what make it memory instead of fan fiction:

1. **Evidence is mandatory.** No inference about the user enters without a verbatim quote that supports it. Without evidence it is not memory, it is opinion.
2. **Confidence has states.** Every inference starts as `semilla` (seed). Three reinforcements and it becomes `afianzado` (established). Contradicted, it is removed and the reason is logged.
3. **Fossils get retired.** A seed nobody reinforces in 45 days is deleted. Memory that only grows becomes a landfill.
4. **Identity is protected.** Your name and personal data change only with an explicit correction ("call me X", "stop calling me X"). An incidental mention never overwrites identity.
5. **Failures are recorded.** The agent logs its own mistakes, with the lesson. This is the one that actually changes behavior.

## The rules are checked, not trusted

A protocol that depends on the agent remembering the protocol is a protocol that decays. So the rules are also a script:

```powershell
.\tools\memoria-lint.ps1
```

```
memoria-lint
path: ~/.config/opencode/memoria

  [ok]    all six files present
  [ok]    12 facts, all with dates
  [ok]    8 inferences, all with state and evidence
  [ok]    3 memories (cap 30)
  [ok]    no secrets detected

Memory folder is valid.
```

It fails on: facts without a date, inferences without a verbatim quote, memories over the cap, files over 150 lines, and anything that looks like a credential.

Run it before a long session, or wire it into a hook. Either way, the rules stop depending on discipline.

To see what a memory folder looks like after a few weeks of real use — including a retired entry and a logged correction — look at [`examples/memoria/`](examples/memoria/).

## When this is the wrong tool

Being honest about it:

- **You have thousands of notes and need semantic search.** Use [basic-memory](https://github.com/basicmachines-co/basic-memory). It indexes Markdown with embeddings and a knowledge graph. This project does not do semantic search; it greps.
- **You need production multi-tenant memory for an app.** Use [mem0](https://github.com/mem0ai/mem0) or Zep. This is a single-user, single-machine tool.
- **You want zero setup and a GUI.** This is Markdown files and a PowerShell script.

This project is for the case everyone else optimizes away: **a small number of facts that must be right, with the ability to audit why the agent believes them.**

## Origin: Zelic

The protocol was not invented for a README. It was ported from **Zelic**, a personal AI companion project with its own memory architecture, running in production for months.

→ **[zelic.onrender.com](https://zelic.onrender.com/)** — free demo. It may take ~50 seconds to wake up, and it speaks Spanish.

Zelic keeps four separate stores in SQLite — `hechos`, `relaciones`, `perfil`, `recuerdos` — plus an audit log of every change. Its pipeline has five stages: *interpret → relate → consolidate → reevaluate → use*. Crucially, the decision of what deserves remembering belongs to its consciousness layer, not to the storage module.

What was ported, and what was not:

| Ported | Not ported |
|---|---|
| Mandatory evidence for every inference | SQLite and the five-stage pipeline |
| `semilla` / `afianzado` states with reinforcement | The consciousness layer that decides in real time |
| Fossil retirement by age | Embeddings and vector search |
| Identity protection against incidental mentions | Supabase sync |
| Bounded retrieval with hard caps | Interface and voice |

The version in this repo is deliberately simpler: Markdown files and a written convention. It works in any harness because it does not depend on Zelic for anything.

If you find this useful, the thing worth watching is Zelic itself.

## Requirements

- **`memoria`** — any OS. Nothing but a text editor and an agent that can read files.
- **`asistente`** — Windows 10/11, PowerShell 5.1+. It uses UI Automation and screen capture. No installs, no dependencies.
- **The installer** — PowerShell 5.1+. Works with OpenCode; the skills folder layout is the only OpenCode-specific part.

## Spanish

[Lee esto en español](README.es.md).

## License

MIT. See [LICENSE](LICENSE).
