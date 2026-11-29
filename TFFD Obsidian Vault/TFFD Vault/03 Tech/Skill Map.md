---
tags: [tech, workflow, skills]
---
# Skill Map — which skill/tool to use for which task
Claude Code: **read this at the start of every task**, pick the rows that match, and load those skills before starting. Say in one line which skills you're using.
Order of authority: `CLAUDE.md` → `tffd-studio-workflow` → vault notes → public skills.

## Always
| Situation | Use |
|---|---|
| Any task in this project | **`tffd-studio-workflow`** skill + [[Pick Up Here Next Session]] + this map |
| After editing any script | `stylua <file>` → `selene src` → Rojo sync → playtest (see [[Workflow and Tools]]) |
| Any Roblox API question / "is this the right API?" | **roblox-dev-skill** (offline docs in `~/RobloxDocs`) or Studio skill `rbx-docs-search` |
| Anything about Studio itself (playtest, inspect, run code) | **Roblox Studio MCP** tools |

## By kind of task
| Task | Skills / tools | Vault notes to open |
|---|---|---|
| **Bug fix** (e.g. throw goes backwards) | `tffd-studio-workflow` (playtest loop) · Studio skill `rbx-debug` if prints aren't enough | the feature's note + [[Testing Notes]] |
| **New gameplay script** (shop, training, mutations, eggs) | `tffd-studio-workflow` · **roblox-dev-skill** (networking + security: validate every remote) | [[Food]] / [[Income]] / [[Mutations and Sizes]] / [[Eggs and Twist]] |
| **Saving / data** (ProfileStore, Dec 4) | **roblox-dev-skill** (datastore guide) · ProfileStore wiki | [[Useful GitHub Resources]] · [[AFK and Offline Income]] |
| **Game passes, dev products, codes** (Dec 11–13) | Studio skills **`rbx-open-cloud-usage`** + `rbx-permissions` · **roblox-dev-skill** (monetization + security) | [[Monetization]] · [[Social and Viral]] |
| **UI screens** (and the Figma revamp, Dec 14) | **Figma MCP** (load its `figma-use` skill first) · roblox-dev-skill (UI) · Studio skill `rbx-device-simulator-lua` for phone/console | [[Screen Layout]] · [[UI References]] |
| **Dino models** (Nov 29, Dec 2, Dec 6–7) | **Studio MCP** (build with Parts) · future **`dino-models`** skill | [[Dino Model Style]] · [[Model Pipeline]] · [[Animals by Zone]] |
| **Map / scenery / props** | **Blender MCP** + Studio skill **`rbx-import-asset`** (upload → fix colours + few-degree rotation) · future `map-props` skill | [[Map Revamp]] · [[Map Layout]] · [[Zones]] |
| **Animation** (throw animation, Dec 5) | **Blender MCP** + Blender rig exporter/animation importer (local copy of the place — not Team Create) | [[Useful GitHub Resources]] · [[Throwing]] |
| **Effects, lighting, sky** (Dec 5) | Studio MCP · roblox-dev-skill (performance) | [[Sound and Effects]] · [[Art Direction]] |
| **Lag / performance** | Studio skills **`rbx-perf-profiling`**, `rbx-scene-analysis` | [[Map Layout]] |
| **Balance / pacing** (Dec 17) | future **`balance-check`** skill | [[Income]] · [[Food]] · [[Pen]] |
| **Tests for a module** | Studio skill `rbx-unit-test` | — |
| **Live tuning after launch** | Studio skill `rbx-configs-experimentation` | [[Post-Launch Updates]] |
| **Pre-launch code review** | roblox-dev-skill (security hardening) · `luau-best-practices` (optional) | [[Key Decisions]] |
| **Planning / design questions** | Ask the user; don't invent. Update [[Key Decisions]] | [[TFFA Lessons for TFFD]] |

## Skills to create when their day comes
- **`dino-models`** — before Sun Nov 29, from [[Dino Model Style]]. Fold in the food lessons (Nov 27–28): blocky studded bodies + small details as separate shaped pieces, compare with the Orange + Baby T-Rex, builder script like `assets/models/food_parts.luau`, picture → "accept or change?" (see [[Useful GitHub Resources]] "Claude's recommendations").
- **`map-props`** — Blender → upload → fix → place routine, from [[Map Revamp]].
- **`balance-check`** — before Thu Dec 17, pacing simulation from [[Income]].
When one is made, add it to the table above.

Related: [[Workflow and Tools]], [[Useful GitHub Resources]], [[Build Order]]
