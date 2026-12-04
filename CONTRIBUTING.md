# Contributing

Thanks for looking. This project is small on purpose, and that is the constraint that matters most.

## The one rule

**Simplicity beats features.** Every addition is measured against this question: does it work with six Markdown files and PowerShell, or does it need a database, a server, or a model download? If it needs those, it belongs in another project.

## What is welcome

| Kind | Examples |
|---|---|
| **Translations** | The skill text is in Spanish. An English version of `skills/memoria/SKILL.md` is the single most useful contribution right now. |
| **New checks for the linter** | A rule that can be verified mechanically, not a rule that requires judgement. |
| **Ports of `asistente`** | A macOS or Linux equivalent of the desktop scripts, in its own folder. |
| **Bug reports** | With the command you ran and its output. "It doesn't work" is not a report. |
| **Corrections to `docs/why.md`** | If a failure mode is wrong or missing, that is worth discussing. |

## What is not welcome

- Turning this into a plugin, an MCP server, or a service. There are good projects for that; this is the opposite.
- Vector search, embeddings, or "semantic memory" as a core feature.
- Adding dependencies to `install.ps1`. It must keep working with the PowerShell that ships with Windows.
- Features that store more. The interesting problem is storing less.

## Submitting

1. Fork and create a branch.
2. Keep the change to one thing.
3. Run the linter and the demo, and paste the output in the PR description:
   ```powershell
   .\tools\memoria-lint.ps1 -Path .\examples\memoria
   .\demo\demo.ps1
   ```
4. If you changed a template or the installer, run `.\install.ps1 -ConfigRoot <temp folder>` twice and confirm the second run changes nothing.

## Style

- Markdown files: no line length rules, but keep paragraphs short.
- PowerShell: PowerShell 5.1 compatible. No `&&`, no ternary, no `??`.
- Everything the agent reads must be readable by a human first.

## A note on the memory itself

If you contribute, the maintainer's agent may write a line about it in a private memory folder. That is not this repository. No contributor data is stored here.
