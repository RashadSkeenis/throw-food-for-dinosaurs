---
tags: [design, art, approved]
---
# Dino Model Style (Nov 25 — APPROVED)
> "I really like this style… this could be a very good base on what I'm looking for."

Reference model: **Baby T-Rex** in `ReplicatedStorage.DinoModels`.

**Rejected v1:** round LEGO pegs on top only, too many thin layers.

**References:** (1) Roblox thumbnail with brick-built dinos (pink Apatosaurus, red Spinosaurus with toothy mouth) — shape, more expression. (2) Classic Roblox studded scene — real flat rounded-square studs on every face.

**User's picks:** TFFA-style pets with studding; cute but fierce; orange Baby T-Rex; simple eyes; clean.

## Style rules (every dino)
- **Parts in Studio**, Plastic, `SurfaceType.Studs` Top/Front/Back/Left/Right, `Inlet` bottom. Small details SmoothPlastic.
- **Shape:** few big clean blocks on a 1-stud grid; stepped silhouette, no curves, no stray bits.
- **Proportions:** chunky, toy-like; babies big head; short sturdy legs, darker feet, tiny theropod arms.
- **Colors:** bright base, lighter belly/jaw, darker shade for a few clean stripes, feet, brows, nostrils.
- **Face:** white square eye each side, black pupil + white shine; thick dark brow tilted down toward snout.
- **Mouth (meat-eaters):** open, red inside, small white square teeth. Plant-eaters closed or small smile.
- **Setup:** Model named exactly like the dino; invisible `Root` (PrimaryPart); WeldConstraints; anchored; CanCollide/Touch/Query off.
- **Size:** small dinos ≈ player height or smaller. Baby T-Rex built on grid then `ScaleTo(0.55)` → ≈3.3 × 5.2 × 8.3 studs (36 parts).
- **Baby T-Rex colors:** orange (255,128,30), cream (255,214,160), burnt orange (180,70,18), mouth (200,45,50), white (245,245,240), black (15,15,15).

**Foods use this same style** (approved Nov 27, Orange) → [[Food#⭐ Food model style (APPROVED Nov 27) — every food must match]].

Pipeline: [[Model Pipeline]]
