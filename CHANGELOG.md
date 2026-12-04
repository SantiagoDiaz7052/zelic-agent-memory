# Changelog

## [0.2.0] — 2026-12-04

### Added
- `tools/memoria-lint.ps1` — validates a memory folder against the protocol rules: dated facts, evidence-backed inferences, the 30-memory cap, file size limits, and no credentials.
- `demo/demo.ps1` — 20-second demo that runs the linter on a healthy folder, injects three realistic mistakes, and catches all three.
- `examples/memoria/` — a filled example folder after three weeks of use, including a retired entry and a logged correction.
- `docs/why.md` — design note on the five failure modes of agent memory and the rule that defends against each.
- `assets/social-preview.png` — preview image for link sharing.
- `CONTRIBUTING.md`.

### Changed
- README rewritten in English, with a Spanish version in `README.es.md`.
- The repository is now named `zelic-agent-memory` (previously `zelic-memoria-asistente`, before that `agente-asistente`). GitHub redirects both old names.

## [0.1.0] — 2026-12-04

### Added
- `skills/memoria` — the persistent memory protocol.
- `skills/asistente` — Windows desktop control with UI Automation and verified screenshots.
- `install.ps1` — installs the skills, creates the memory files, and wires the config. Idempotent, backs up everything it touches.
- `templates/` — the six memory files with no personal data.
- `examples/windows/` — `shot.ps1` and `click.ps1`.
