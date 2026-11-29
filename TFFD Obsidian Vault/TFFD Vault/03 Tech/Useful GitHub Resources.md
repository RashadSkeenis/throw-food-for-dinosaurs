---
tags: [tech, resources]
---
# Useful GitHub Resources (researched Nov 26)
Picked for **this** game and schedule. ✅ = use it · 🟡 = maybe later · ⛔ = skip for now.
Rule: our own `CLAUDE.md`, the `tffd-studio-workflow` skill and the vault win over anything here.

## Already using
| Resource | What it is | Notes |
|---|---|---|
| **Rojo** — github.com/rojo-rbx/rojo | Syncs `src/` files into Studio | ✅ Our core workflow ([[Workflow and Tools]]). |
| **Roblox Studio MCP** — github.com/Roblox/studio-rust-mcp-server | Lets Claude drive Studio | ✅ The old standalone repo is no longer developed; Roblox now recommends the **MCP server built into Studio**, which is what we use. For Claude Code: `claude mcp add` (see repo README). |

## Use soon (on the schedule)
| Resource | What it is | When | Verdict |
|---|---|---|---|
| **ProfileStore** (loleris) — github.com/MadStudioRoblox/ProfileStore | DataStore wrapper with **session locking** (stops two servers overwriting a save). Successor to ProfileService; Apache-2.0. | **Fri Dec 4** (planned switch) | ✅ The standard choice. Not for leaderboards/global data (leaderboards are optional anyway). Its wiki covers safe **developer product** handling → useful on Dec 11–12 too. |
| **Rokit** — github.com/rojo-rbx/rokit | Installs/pins tools (Rojo, Selene, StyLua…) per project. Roblox's docs recommend it. | Any time | 🟡 We already use **Aftman** (same job). Only switch if Aftman gives trouble. |
| **Selene** — github.com/Kampfkarren/selene | Luau linter for Roblox: catches bugs before playtests | Setup day in Claude Code | ✅ Cheap, big win. Needs `selene.toml` with `std = "roblox"` or every Roblox global looks undefined. |
| **StyLua** — github.com/JohnnyMorganz/StyLua | Auto-formatter (Roblox style guide) | Same day | ✅ Keeps files consistent for Claude edits. |
| **luau-lsp** — github.com/JohnnyMorganz/luau-lsp | VS Code autocomplete + type checking for Roblox | Same day | ✅ Turn on its Studio-plugin bridge so Studio parts autocomplete. |

## Animation (Sat Dec 5 — throw animation in Blender)
| Resource | What it is | Verdict |
|---|---|---|
| **Blender rig exporter / animation importer** (Roblox plugin + Blender add-on, DevForum thread 34729) | Export an R15 rig to Blender, animate, send keyframes back to Studio | ✅ The standard path. Known gotchas: **doesn't like Team Create places** (our place is Team Create → do it in a local copy), Blender 4.x needs the community fork, and rigs/joint versions must match. |
| **Roblox-IK-R15** — github.com/TK-DZ/Roblox-IK-R15 | Ready R15 rig with IK in Blender, step-by-step export | 🟡 Helpful starting rig; check it uses the **new** R15 joints. |

## Learning / examples
| Resource | Verdict |
|---|---|
| **thegamerbay/simple-roblox-game** — open-source template: Rojo + Wally + Aftman, server-validated shop, DataStore auto-save, OrderedDataStore leaderboard, Trove for leaks, TestEZ | 🟡 Good reference when building the **food shop (Nov 27)**. Read, don't copy wholesale. |
| **sleitnick's modules** (Signal, Trove) | 🟡 Small, safe helpers if a script starts leaking connections. |
| **ZonePlus** | 🟡 Detects players entering areas — could help training stations / hub zones. |
| **TopbarPlus** | 🟡 Top-bar buttons; maybe for the UI revamp (Dec 14). |
| **awesome-roblox** lists (github.com/awesome-roblox/awesome-roblox and others) | 🟡 Browse when looking for something specific. |

## Claude Code skills (community, see [[Workflow and Tools]])
| Skill | Verdict |
|---|---|
| `roblox-luau` (gamedev-skills/awesome-gamedev-agent-skills) — most-installed Roblox skill; server-authoritative remotes | ✅ Install just this one skill. |
| `roblox-datastores` (same repo) | 🟡 For the ProfileStore day. |
| `luau-best-practices` (dig1t/skills) | 🟡 Pre-launch code review. |
| roblox-animation / roblox-vfx / roblox-gui skills | 🟡 Check around Dec 5 and Dec 14. |

### roblox-dev-skill (MSayib) — INSTALLED for Claude Code Nov 26 ✅ (with offline Roblox API docs in `~/RobloxDocs`)
- github.com/MSayib/roblox-dev-skill · MIT · 36★ · skill v2.17.0, checked against Studio/Luau 0.742 (Oct 11).
- Markdown-only skill (no tools): Luau, client/server, security, DataStores, UI, performance, monetization, legacy-API migration, Studio MCP. A routing table opens only the 1 of 14 reference guides a task needs.
- Install (Windows PowerShell, in any folder): `irm https://raw.githubusercontent.com/MSayib/roblox-dev-skill/master/install.ps1 | iex` → pick **Claude Code** in its menu → restart Claude Code. (Or ask Claude Code to install it.)
- ⚠️ It tells the agent to always write `--!strict`. **Our rule:** don't convert existing scripts; strict only in new files or if the user asks (written in `CLAUDE.md`). Project rules beat this skill.
- Useful days: **Fri Nov 27 food shop** (validating remote arguments), **Dec 4 ProfileStore** (DataStore guide), **Dec 11–13 passes/products/codes** (monetization + security).

## Claude's recommendations (Nov 28) — "make Claude strong and optimized"
User asked for plugins / GitHubs / agents for the whole development. Short answer: **few new tools; mostly setup tidy-up + our own skills.** In order:
1. **Turn off connectors this game doesn't use** (biggest speed-up: every loaded tool takes up Claude's memory each message). From the user's Settings → Plugins screen (Nov 28):
   | Connector / plugin | Keep? |
   |---|---|
   | **blender** (Local dev, local MCP server) | ✅ Keep — this is the one Claude uses (`mcp__blender__*`). |
   | **Blender** (Desktop extension) | ⛔ Turn off — duplicate of the one above. |
   | **Roblox_Studio** (Local dev) | ✅ Keep — Studio MCP. |
   | **GitHub** (built-in) | ✅ Fine to keep. |
   | **Figma** | ⏸ Off until the UI revamp (Mon Dec 14). |
   | **Higgsfield** (ads, videos, AI images) | ⛔ Turn off — not used for the game. |
   | **Claude in Chrome** | 🟡 Optional — the app's built-in browser does the same job. |
   | **animation-studio** plugin (2D cartoon videos) | ⛔ Turn off — makes videos, not Roblox animations. Maybe again for TikToks around launch. |
   | **marketing** / **design** plugins | ⛔ Off for now; marketing maybe back for the launch (Dec 18–19). |
2. **Test save for Studio playtests** — playtests would use a separate save so the real save is never touched (no more undoing catches; the $15.5K Welcome Back was lost Nov 27). ✅ **User said yes (Nov 28) → added** in `DataSave.server.lua` (store `PlayerData_v1_StudioTest`, first load copies the real save read-only).
3. **Our own skills** (already planned in [[Skill Map]]): **`dino-models`** first (before Sun Nov 29), with the food lessons folded in — blocky studded bodies, small details as their own shaped pieces (not cubes), check each model next to the Orange + Baby T-Rex, builder script like `assets/models/food_parts.luau`, show a picture → "accept or change?". Then `map-props` and `balance-check` on their days.
4. **Reference pictures before each model** — the picture is what helped most on the foods. User saves the food concept sheet into `assets/references/food/`, and a reference for each dino before it's built.
5. **GitHub tools** — already set up: Rojo, StyLua, Selene, roblox-dev-skill, Studio + Blender MCP. Still to add (both already above): **luau-lsp** (VS Code autocomplete + typo catching) and **ProfileStore** (Fri Dec 4).
6. **Agents** — don't add more. One session following the schedule works best. Use the built-in **`/code-review`** before launch (security + saving mistakes).

## Skip for now ⛔
- **Big frameworks** (Knit, Nevermore, Weaver): would mean rewriting working scripts 3 weeks before launch.
- **Wally packages / roblox-ts / React-lua / Fusion**: extra complexity we don't need.
- **All-in-one "game studio" skill bundles**: their rules fight ours.
- **rproj / Luumen** project scaffolders: great for new projects; ours already exists.

Related: [[Workflow and Tools]], [[Build Order]], [[Schedule]]
