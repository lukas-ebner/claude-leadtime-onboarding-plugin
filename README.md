# Leadtime Onboarding & Coach — Claude Plugin

A self-contained Claude **marketplace plugin** that takes a Leadtime customer **from an empty workspace to a fully operational one**, then keeps helping afterwards. It bundles the base Leadtime skills and adds a guided onboarding flow and an on-demand coach.

Everything runs over the **Leadtime MCP connector** (OAuth) — no tokens, no external setup.

> ℹ️ **Interim repo.** This is a standalone snapshot for installing/sharing now. The long-term home for `leadtime-setup` / `leadtime-coach` is the Leadtime monorepo (`libs/integrations/claude-leadtime-plugin`), which generates the official [`workcio/claude-leadtime-plugin`](https://github.com/workcio/claude-leadtime-plugin). The bundled `leadtime` / `leadtime-public-api` skills are MIT snapshots from that repo.

## Skills

| Skill | Purpose |
|---|---|
| **leadtime** | What Leadtime is and how its building blocks fit together; working with the MCP (tasks, projects, workspace data). |
| **leadtime-public-api** | Build scripts, automations, and external integrations against the Leadtime Public API. |
| **leadtime-setup** | Guided, step-by-step onboarding of a fresh workspace along the official video tutorials — Phase 0/1 + chapters A–F + data import (employees, organizations, projects, ticketing & helpdesk, time tracking). Slash command: `/leadtime-setup`. |
| **leadtime-coach** | On-demand help for an existing workspace — configure any module, answer how-to questions, import data, build integrations/migrations, repair data. Slash command: `/leadtime-coach`. |

## Install

**Claude Code:**
```text
/plugin marketplace add lukas-ebner/claude-leadtime-onboarding-plugin
/plugin install leadtime-onboarding@leadtime-onboarding
```

**Claude Cowork / Desktop:** add the marketplace from this repo, then install the **Leadtime Onboarding & Coach** plugin.

On first use of a Leadtime tool, Claude starts the **Leadtime OAuth** browser flow. Personal access tokens are only needed for the Public API (external integrations).

> ⚠️ Don't install this alongside the official `leadtime` plugin — both ship a `leadtime` skill and would collide. This plugin is a superset.

## Layout

```
.claude-plugin/marketplace.json
plugins/leadtime-onboarding/
  .claude-plugin/plugin.json
  .mcp.json                         Leadtime MCP (OAuth)
  commands/                         /leadtime-setup, /leadtime-coach
  skills/
    leadtime/                       base: what Leadtime is + MCP usage
    leadtime-public-api/            base: Public API integrations
    leadtime-setup/                 onboarding conductor
      SKILL.md
      references/                   ablauf-und-phasen, kapitel-a-d, kapitel-e-ticketsystem,
                                    kapitel-f-zeiterfassung, datenimport, altdaten-migration,
                                    erscheinungsbild-und-dokumente
      assets/                       onboarding-steps.json (video map), chapter-overlay.json, templates/
      scripts/sync-onboarding-steps.sh
    leadtime-coach/                 on-demand coach
```

## Maintenance

Refresh the onboarding video map when the help center changes:
```bash
bash plugins/leadtime-onboarding/skills/leadtime-setup/scripts/sync-onboarding-steps.sh
```
Source of truth is the Gleap onboarding collection; only `chapter-overlay.json` is hand-maintained. (Needs Gleap API access; set `GLEAP_API=…`.)

## Validate

```bash
claude plugin validate plugins/leadtime-onboarding --strict
```

---
Built for [Leadtime](https://leadtime.app) · © 2026 Leadtime Labs GmbH · MIT
