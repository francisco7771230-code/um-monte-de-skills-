---
name: lihfolk-stud-voxel
description: 'LihFolk Stud Voxel: build stud/LEGO-style voxel models for Roblox in headless Blender. Critters and pets (box rig, bones + clips exported to Luau) and rigged bosses, mobs, machines, vehicles, buildings, props, weapons and terrain (brick pipeline, GLB). Default look for new mobs and bosses is DETAILED BRIGHT like the minotaur brute (tall fine-grid sculpt ~110-130 bricks, bright colours, a palette and glow unique to each creature, never all green); the coarse green grim voxel look (swamp zombie) only on request. 30 creature/vehicle examples that rebuild exactly (9 chibi critters, 14 animal bosses such as rhino, wolf, minotaur, dragon, kraken, T-rex; 6 non-animal enemies incl. a swamp zombie; a train). Use for any stud, voxel, blocky or LEGO-style animal, creature, pet, mob, boss, vehicle or prop, "make a duck / fox / rhino / train", "like the rhino", "bicho/boss voxel", "estilo LEGO", or matching a voxel reference image, even if Blender or Roblox is not named.'
---

> **Aviso:** este repositório não inclui scripts/, examples/, references/ e assets/. Se um passo depender desses ficheiros, diz isso ao utilizador e segue apenas as regras deste documento.
# LihFolk Stud Voxel: critters, bosses and builds in studs

Made by LihFolk (LihFolk Studios). Part of the LihFolk pack. Related pack skills, when installed: `lihfolk` (vault: "53 Voxel Modelling Deep Dive", "18 Rigs and Skeletons"), `roblox-asset-import` (getting the GLB into Studio), `roblox-performance-audit` (tri and draw-call budget).

## 1. Pick the look, then the method

**Look.** Every new brick model (mob, enemy, boss, monster) uses the **DETAILED BRIGHT** look (section 4), like `minotaur_brick.py` (the brute) and, for critters, `bear_cub.py`. The user rejected the coarse grim look as a default on 2026-11-23 ("os modelos estão muito baixos e tudo tá muito igual, verde... quero que seja diferente, como aquele do urso, do brutamonte"): low-res and one shared green palette made every model look the same. The **GRIM VOXEL** look (section 5, swamp zombie) is now opt-in: use it only when the user asks for grim / zombie / swamp / "like the zombie".

**Variety is a requirement, not a nicety.** Each creature gets its own palette family and glow colour chosen from what it is (section 4, "Palette by identity"), and consecutive models in a session must differ in main hue AND glow colour. Before picking colours, look at what was built last (the user's folder or this session) and pick something else.

Every model uses the **default Roblox square stud as a texture** (`assets/roblox_square_studs.png`); never round or modelled studs. Always start from the closest example and edit it, because the examples carry many fixes from past review rounds.

| Method | For | Start | Build | Details |
|---|---|---|---|---|
| Brick pipeline | mobs, bosses, big creatures, vehicles, reference matches | `scripts/new_model.ps1 <folder> <Name> [-From <example>]` (default: minotaur) | `powershell -File scripts/run_brick.ps1 <file.py>` | `references/brick_pipeline.md`, `references/rig_animation.md` |
| Box rig | critters, pets, small chibi mobs | copy `examples/<critter>.py` | `powershell -File scripts/run.ps1 <file.py> [render\|all\|export\|video]` | `references/box_rig.md` |
| Builds (`bld.py`) | buildings, props, weapons, terrain | copy `examples/brick/shop/tower/gate/props/terrain_brick.py` | `blender -b --factory-startup --python <file.py> -- render [Piece]` (NOT `run_brick.ps1`) | `references/builds.md` |

Read the matching reference file before writing code: SKILL.md holds the look and the review loop, the reference files hold the APIs and the lessons from past models.

## 2. Catalogue (copy the closest)
`minotaur_brick.py` is the default template (detailed bright look, `bright.py`). The other fine-grid creatures (~100-130 bricks tall) have the right resolution and anatomy but older, darker colour settings: copy one for its body plan and port it to the bright look (`references/brick_pipeline.md` §3, 3 swaps). `swamp_zombie_brick.py` is the grim template, only on request.

| Example | Copy it for | Notes |
|---|---|---|
| **minotaur** (default) | ANY biped brute/boss, beast-headed humanoid, held axe/polearm; start point for every new brick model | ~130 bricks tall, sculpted muscle, digitigrade hoofed legs, bull head + horns, bearded double axe + `AXE_TEST`, fist with fingers + thumb, war paint + gold accents, neck mane, `GLOW_CELLS` print, clips Idle/Walk/Attack (axe chop)/Roar (`Minotaur_walk.gif`, `Minotaur_clips.png`) |
| swamp_zombie (grim, opt-in) | humanoid undead in the coarse grim look, only when asked | integer `B()` boxes, ~55 bricks tall, coat + ribcage, drips, hand with finger bones, clip functions incl. `claws()` (worth copying into any model) |
| duck / penguin / owl | biped birds | owl: round eyes = 2 crossed boxes per layer |
| arctic_fox / red_panda / bunny | quadruped critters | bunny sits upright, big pom tail |
| bear_cub | bears, chunky round critters | round half-disc ears, warm cream muzzle/chest, tapered legs, Stand/Sit clips |
| tabby_cat | cats, striped/patterned critters | chamfered round head, tabby stripes, side-offset upright tail |
| axolotl | low crawler, gill fringes | each gill its own bone |
| war_rhino | heavy quadruped boss | eyes, hide folds, hooves |
| dire_wolf (rough) | canine/feline boss, mane, back shards | first-pass quality: brow, mane and legs still need work |
| frost_mammoth | huge furry boss, tusks | |
| swamp_croc | long low reptile, jaws and teeth | |
| scorpion_king / venom_widow | arthropods: jointed legs, pincers, fangs | widow: head pushed forward of the abdomen |
| tyrant_rex | biped boss, big head, stripes | chevron stripe bands, few big fangs |
| ember_dragon | winged boss, ~540k bricks | wings = finger bones + scalloped glow band |
| storm_griffin | winged hybrid | wings = 3 shingled rows of separate feather blocks |
| bone_hydra | multi-neck boss | necks fanned wide from the shoulders |
| kraken | tentacle boss in water | tentacles = tapered curves, water ring, own `kraken_post.py` |
| abyssal_angler | floating fish boss | no `GLOW: strong`; point lights only |
| volcano_tortoise | shell/terrain boss, smoke | shell = one volcanic mound |
| arcane_train | vehicles | primitives on the grid |
| war_mech | robots, machines with limbs | reverse-joint legs, gatling, claw, rivets |
| living_armor | armoured humanoid knight | rounded plates, cape, held sword, ghost-fire |
| lich_king | floating robed caster | robe tatters into flames, staff, orb |
| scarecrow_king | lanky humanoid, cloth + straw | coat strips, glowing carved head, scythe |
| mimic_chest | object-creature on legs | open lid jaw, teeth, coins kept by ground contact |

Results: `examples/previews/<Name>_sheet.png` for every example; concept-driven bosses also have `examples/concepts/<Name>_concept.jpg` + `examples/previews/<Name>_vs_concept.png`; box-rig critters have `<Name>_walk.gif`; the zombie has `SwampZombie_walk.gif`. `WarRhino_user_ref.png` is an extra hand-picked rhino reference.

## 3. Workflow
1. Note what it is, 2-4 signature traits, and the clips (default Idle, Walk, an Attack/action, an emote when it fits).
2. A user reference image is the spec: match its silhouette, markings, colours, glow. Otherwise sample 2-3 images online first.
3. New boss without a reference: make a concept sheet in ChatGPT (browser): "Generate an image: a character concept/turnaround sheet for <creature> for a Roblox game. Style: chunky stud voxel / LEGO-brick look, detailed stepped bricks with studs, bold black silhouette outline, bright flat cel colours, <palette family from section 4> with saturated accents (war paint, metal, cloth). NOT chibi, NOT cute: a real, menacing boss with heroic anatomy and an aggressive stance. <traits>. Front, side, back, 3/4 views on light grey plus a face close-up." (Grim only on request: swap the style sentence for coarse cubes, muted palette, moss and drips.) Save as `<Name>_concept.jpg` next to the model.
4. Scaffold (`new_model.ps1`), rewrite the model part, build. Keep the model folder on a short path such as `C:\vox\<name>`: Blender cannot save renders past Windows' 260-char path limit and `run_brick.ps1` stops early when the path is too long.
5. Read `out_<file>/sheet.png`, run the pre-flight checklist below, list defects, patch (Python edits with `encoding='utf8'`), rebuild. Compare to the reference side by side: full views, face, hands, feet (`compare.py` for silhouette IOU). The Read tool caches images by path, so copy a re-rendered image to a new name before re-reading it.
6. Send `sheet.png` + the Walk GIF (brick: also `clips_sheet.png`) with SendUserFile. No MP4s or Studio install unless asked.

`run_brick.ps1` already prints the numbers the checklist needs: `GLOW_CELLS` (warns if a glow kind has 0 bricks), `FLOAT_DROPPED`, `PALETTE`, `RIG_OK` (warns if missing), `CLIPS_OK`, and `BRIGHT[look]` for the rest views against the right target. The look comes from a `# LOOK: grim|bright` header line (no line = bright).

### Pre-flight checklist (every first render, before showing anything)
Fix every "no" before sending; the user has had to point out each of these at least once.

All models:
- Front view: does anything rise between the ears or above the head that isn't the head (tail, spikes, shards)? Static views use the rest pose.
- Value: at least 3 clearly different tones (light top, main, dark underside)? Any cream patch reading grey?
- Thin parts (ears, fins, horns, brims): >= 2 boxes / 5 bricks deep from the 3/4 view?
- Fur, manes, feathers: separate tufts or blocks, never one disc or flat sheet?
- Light slabs (brow, belt, trim): none reads as goggles or a stripe across the face?
- Back view: not a flat wall (dorsal stripe, straps, scars, plates, moss, tears)?
- Brightness: `BRIGHT[...] OK` on the rest views.

Detailed bright models (default brick) and box-rig critters:
- Resolution: a humanoid boss is ~110-130 bricks tall (critters: the box-rig scale), with sculpted muscle, plates and folds visible, not a few big crates?
- Identity: is the main hue different from the last models built (not green unless it's a swamp/plant creature)? Does the glow colour fit the creature and differ from the last model?
- Colour: accents (paint, metal, cloth, gem) ~15-20% of the surface in 2-3 hues; mean brightness >= .55.
- Head: not a plain cube or ellipsoid: chamfered edges, a brow and a crown step.

Grim models (opt-in):
- ~45-60 bricks tall, muted palette with ONE glow colour, moss + drips, hand palm facing the thigh (section 5).

Brick models (both looks):
- Eyes visibly glow in the face close-up; `GLOW_CELLS` > 0 for every kind.
- Pose: free hand doing something, knees bent, feet apart, slight lean; a boss never stands like a mannequin.
- Motion: Idle, Walk and Attack exist; `clips_sheet.png` shows every part moving (fingers, jaw, tail), no limbs through the body or floor.
- Fists on held weapons show separate fingers and a thumb wrapping the shaft.

## 4. Detailed bright look (DEFAULT for brick models)
Template `minotaur_brick.py` (preview `examples/previews/Minotaur_sheet.png`); for critters `bear_cub.py` (`BearCub_sheet.png`). Full technique: `references/brick_pipeline.md` (§1 grid, §3 bright helpers, §4 anatomy lessons).
- **Height and detail:** fine grid, a humanoid boss ~110-130 bricks tall (quadrupeds ~70-100 tall at the shoulder hump, big bosses more). Sculpt forms with blended ellipsoids (`sd_ell` + `smin`), then add plates, folds, muscle separation, carved seams. At this resolution a model reads as a sculpture made of bricks; at ~55 it reads as a crate, which is what the user rejected. `brick_rig.S` keeps the default (2.5 studs per brick) unless the boss would be absurdly big in game; then lower it, never the brick count.
- **Bright colours from the palette:** `shade` + `snap_bright` + `bright_lights` from `bright.py` (put `# LOOK: bright` in the header). Target `BRIGHT[bright]` mean >= .55, dark share <= 15 %.
- **Palette by identity (variety):** pick ONE family from what the creature is, then build 3-4 tones of the main colour + 2-3 accent hues + metal + one glow colour. Starting points (vary them, don't copy them blindly):

  | Creature theme | Main | Accents | Glow |
  |---|---|---|---|
  | beast / brute (bull, bear, ape, boar) | warm brown, tan, cream muzzle | red war paint, gold, steel | red or orange |
  | fire / volcanic | charcoal + rust orange | yellow, black iron | orange-yellow |
  | ice / frost | pale blue, white | deep navy, silver | cyan |
  | undead / necro | bone, violet-grey | purple cloth, gold | violet |
  | desert / sand | sand, terracotta | turquoise, gold | turquoise |
  | storm / sky | slate blue, white | gold, deep blue | electric yellow |
  | ocean / deep | teal, navy | coral, pearl | aqua |
  | forest / beast-folk | bark brown, moss green | autumn orange, bone | amber |
  | machine / construct | gunmetal, brass | hazard yellow, red | blue or red |
  | royal / knight | steel, white | crimson or royal blue cloth, gold | white-gold |
  | slime / swamp (only these are green) | lime, olive | purple, bone | lime |

  Two models in a row never share a theme row unless the user asks for a set.
- **Accents ~15-20% of the surface:** war paint or markings, metal trim (armlets, rings, caps), cloth in a strong hue with a thin trim band, one pop colour (gem, charm). Keep trims thin (1-2 brick bands).
- **Heroic proportions:** big chest and shoulders, readable head pushed up off the traps (chin clears the chest by >= 3 bricks), tapered limbs, big hands/fists with separate fingers and a thumb, an aggressive pose. Not chibi, not hunched.
- **Glow:** eyes (+ a core or weapon edge if it fits) in the creature's glow colour; `# GLOW: strong` when it doesn't tint the surface, else `subtle` + point lights.
- **Porting an older fine-grid example** (wolf, rhino, mammoth...): keep its body, apply the 3 bright swaps from `references/brick_pipeline.md` §3, then recolour it with its theme row.

## 5. Grim voxel look (OPT-IN: only when the user asks for grim / zombie / swamp / "like the zombie")
Ref `examples/concepts/style_refs/voxel_zombie_style_ref.png`, template `swamp_zombie_brick.py` (`new_model.ps1 ... -From swamp_zombie -Look grim`). Compare every first render to the style ref side by side.
- **Coarse, readable cubes:** ~45-60 bricks tall for a humanoid (scale up for bigger bosses, but keep cubes readable: one stud per brick, `brick_rig.UVD = 8`, stud overlay factor ~.6 so the texture is subtle). Set `brick_rig.S` so the mob is a sensible size in studs (.3 -> ~16 studs for 55 bricks; ~.4-.6 for a boss).
- **Integer boxes:** body parts are rectilinear blocks (box head, box torso, box limbs, chunky boots) with stepped edges, not smooth ellipsoids. Use `B(x0, x1, y0, y1, z0, z1)` inclusive on integer centres (`lo` ends in .5 on every axis) so a 1-cell mask never selects zero bricks. Stepping, bevels of 1 brick and overhangs keep boxes from reading as plain stacked crates.
- **Proportions:** big head (~1/4 of height, ~15 wide), wide shoulders, big hands with long separate fingers + thumb, heavy boots with a dark sole.
- **Palette:** muted, mid-to-dark values, 16 colours max, NO lift (plain nearest-palette snap, never `snap_bright`). Zombie set: teal-green skin in 3 tones, grey-teal cloth, dark brown/charcoal leather and hat, moss green 2 tones, bone/cream, one pop colour (mushroom red), near-black for sockets and interiors. +-5 % per-brick value jitter so cubes read hand-painted. For a non-swamp creature keep the structure (3-tone skin, 2 cloth/hide tones, moss or its equivalent such as frost, ash or rust, bone, one pop, near-black) and swap hues.
- **ONE glow colour (lime `a8ff2c` by default) on few places only:** recessed slit eyes, the mouth interior behind bone teeth, one wound/core, the tips of a few drips. Everything else is solid. `# GLOW: subtle` plus small point lights (~40-60 W) at each glow spot.
- **Age and decay:** moss on every top face (shoulders, brim, cuffs, collar), 1-4 brick slime/moss strands under edges with a glowing tip on ~20-40 %, ragged hems (each strip its own length, moss tips), torn holes showing dark interior + bone, mushrooms on the hat or shoulder.
- **Hands (user: "não gostei da mão", then "a mão tá bugada, tá virada pra frente"):** orient the hand by the arm pose. On a HANGING arm the palm faces the thigh (thin in x, ~2 x 4 x 7 bricks), never forward (a forward palm reads as broken). 4 fingers lined front-to-back with 1-brick gaps, each 2 segments: straight down, then the tip curls INWARD with a dark nail; middle fingers longer; knuckle row darker; thumb on the FRONT edge pointing down-forward. A reaching arm turns the palm down. Skin-toned, never near-white (reads as a glove); straight 1-brick columns read as a fork. Copy the hand block in `swamp_zombie_brick.py`.
- **Silhouette breakers:** a wide hat brim or horns, coat tails, shoulder bulges, dangling strands. The back gets moss creeping from the collar, a tear and patches.
- **Brightness:** `BRIGHT[grim]` target mean .38-.52, dark share <= 32 % (the approved zombie: front .45 / 24 %, 3/4 .43 / 29 %). If the body reads as one blob, raise the skin/cloth mid tones, never add more glow.
- **Converting an old fine-grid example:** keep its anatomy ideas (see `references/brick_pipeline.md` §4), rebuild at ~half the resolution in boxes, swap its palette for the muted one, drop the `bright.py` lift, add moss/decay + one glow colour, and copy the zombie's pipeline tail (palette snap, jitter, mesh, render, rig, clips).

## 6. Rig and animation (every brick model)
A static rig is not done (user: "falta de movimento dos modelos"; "achei as mãos sem movimento"). Every brick model ends with `brick_rig.export(...)` with `clips=CLIPS` holding at least Idle, Walk and Attack, and fingers/thumb/jaw/tail on their own bones. Full rules, axis conventions and Studio import: `references/rig_animation.md`.

## 7. Scripts
| Script | Job |
|---|---|
| `new_model.ps1` | scaffold `<name>_brick.py` from an example (default minotaur, bright): sets ID, absolute skill paths, `# LOOK:` |
| `run_brick.ps1` | brick: build + render, clip GIFs, outline/glow (`post_glow.py`), `sheet.png` (`brick_sheet.py`), glow/rig warnings, brightness by look. `# GLOW: strong` = wide eye halo + surface tint; other values = soft halo |
| `run.ps1` -> `studlib.py` + `post.py` | box rig: build, render, Luau export, outline, sheet, loop GIF (`video` = one MP4 per clip) |
| `brick_rig.py` | rig + GLB export, always last in a brick model; `clips=` renders clip frames + writes `<ID>Clips.luau` |
| `clip_gif.py` | clip frames -> `<ID>_<Clip>.gif` + `clips_sheet.png` (called by `run_brick.ps1`) |
| `bld.py` | grid helper for buildings, props, weapons, terrain |
| `bright.py` | bright look helpers (`snap_bright`, `shade`, `bright_lights`, `GLOW_EMIT`); grim models import only `shade`/`bright_lights` for seams and lights |
| `brightness.py` | `py brightness.py [--look grim\|bright] <render.png>...` mean / dark share on model pixels (default `bright`) |
| `compare.py` | silhouette overlay concept vs render, prints IOU: `py scripts/compare.py <concept> <render.png> <out.png> [--flip] [--crop x0,y0,x1,y1]` |
| `trace_ref.py` | trace a flat reference picture into an `.npz` for `Grid.trace` |
| `references/roblox/*.luau` | Studio side: `BrickAnimator` (brick clips on Bones), `ModelBuild` + `ModelAnimator` (box rig) |

Outputs (next to the model file): brick -> `out_<file name>/` (`sheet.png`, `clips_sheet.png`, `<ID>_<Clip>.gif`, `<ID>_rig.glb`, `<ID>Clips.luau`); box rig -> `out/<NAME>/`; bld builds -> `out_<ID>/`. Needs Blender 4.2+ (newest in `C:\Program Files\Blender Foundation`, or `$env:BLENDER_EXE`; headless only) and `py` with Pillow + numpy (`video` mode also needs ffmpeg or `imageio-ffmpeg`).

Many models at once: one background agent per model with `BRIEF.md` filled in; review each side-by-side and send targeted fixes (gains stop after ~10 rounds).

## 8. Rejected (don't repeat)
Low-res coarse models as the default (user: "muito baixos") · every model green / the same palette and glow as the last one (user: "tudo tá muito igual, verde") · round or modelled studs · overlay on white models · plain undetailed stacked crates · smooth-mesh bosses · hunched golem proportions · chibi enemies · small bosses · covered or protruding eyes · per-part strokes · heavy bloom or several glow colours on grim models · square armour tiles on creatures · lone glowing cubes as lights or gems.
