# Throw Food For Dinosaurs (TFFD) — Roblox game

## Start of every session
1. Read `TFFD Obsidian Vault/TFFD Vault/00 Home.md`, then **`01 Project/Pick Up Here Next Session.md`** — that says what to do next.
2. Open only the vault notes that relate to the task (Home links to all of them). The vault is the main reference for the game; keep it up to date.
3. **Before every task, open `03 Tech/Skill Map.md` in the vault** and load the skills/tools it lists for that kind of task (say which ones in one line). Always use the `tffd-studio-workflow` skill for anything that touches scripts, Rojo, Studio or Blender.
   - **One-time setup:** if `.claude/skills/tffd-studio-workflow/SKILL.md` doesn't exist yet, copy it there from `claude-setup/skills/tffd-studio-workflow/SKILL.md`, then delete the `claude-setup` folder.

## Skills and their priority
- **Project rules win:** this `CLAUDE.md`, the `tffd-studio-workflow` skill and the vault come first. Public skills (e.g. **roblox-dev-skill** by MSayib) are reference for Roblox APIs, security and best practices only.
- Do **not** add `--!strict` or restructure existing scripts just because a public skill says to. Only use strict typing in brand-new files, or when the user asks. Keep changes small and on-schedule.

## How the user wants to work
- **Follow the schedule strictly, in order.** Don't add tasks or ideas that aren't on it. Live sheet: https://claude.ai/artifact/3ua28FqdiDUZWMEhTEem91 (Schedule + Tweaks tabs); copy in `01 Project/Schedule.md`. You can't edit the sheet from here — tell the user which rows to mark Done, and update `Schedule.md`.
- **Ask questions whenever unsure** what the user wants, instead of inventing something.
- The user has **no scripting experience**: plain words, short numbered steps, do the clicks/edits yourself whenever tools allow.
- Style reference: **very close to Throw Food For Animals (TFFA)** in feel, but not an exact copy. Map/details follow TVA's voxel style (see `02 Design/Look/Map Revamp.md`).
- "add to tweaks: …" → add a row to the sheet's Tweaks tab (ask the user) and to `01 Project/Tweaks.md`.
- Foundation first, polish later; looks and numbers are drafts until the tweak/balance days.

## Project layout (this folder)
- `src/server` → ServerScriptService.Server, `src/client` → StarterPlayerScripts.Client, `src/shared` → ReplicatedStorage.Shared — synced into Studio by **Rojo** (`rojo serve`, port 34872). Edit the files here, never only in Studio (Rojo overwrites Studio).
- `assets/models/` — Blender files (`MapProps.blend`, `BabyTRex.blend`) and exports. This folder is approved for Open Cloud uploads.
- `TFFD Obsidian Vault/TFFD Vault/` — design notes, schedule, decisions, TFFA research.
- Place: "Throw food for Dinosaurs", placeId 121981008113618, universe 10778108513, owned by group 13615600. Team Create.

## Rules that never change without the user saying so
- `Workspace.StreamingEnabled = false`.
- Throw distance = Throw Power × meter number ÷ 20.
- Server decides everything that matters (rolls, cash, offline pay, purchases).
- Show-off only: no stealing/trading at launch. No Jurassic Park names/designs.
- Dinos: blocky Parts with real Roblox studs (see `02 Design/Look/Dino Model Style.md`). Map/scenery: smooth voxel cubes, no studs.
- Studio playtests use a separate **test save** (`PlayerData_v1_StudioTest`, added Nov 28 at the user's request; first load copies the real save, read-only). The real save (`PlayerData_v1`) is only changed in the live game. No need to undo test catches/cash any more.

## After each task
Update the relevant vault notes + `Pick Up Here Next Session.md`, tell the user which sheet rows to change, then summarise in 2–3 plain sentences.
