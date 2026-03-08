# Emberlight Chronicle — Vertical Slice Development Plan

## Context

You're a solo software developer (new to game dev) building a playable vertical slice of Emberlight Chronicle — a top-down action-adventure/Metroidvania in **Godot 4 (GDScript)**. The goal is 15 minutes of polished gameplay covering the Verdant Reach region, the Verdant Spire temple, core combat, the Bloom Tether tool, and the Thornmother boss fight. Art will use placeholders initially, with commissioned assets later.

**Time budget:** 5-10 hrs/week → ~13-18 months total
**Source of truth:** `docs/emberlight-chronicle-gdd.md`

---

## Phase 0: Foundations & Learning (Weeks 1-2, ~15-20 hrs)

**Deliverable:** A colored rectangle moving around a test scene with correct project settings.

- [ ] Install Godot 4.3+ (latest stable)
- [ ] Complete the official "Your First 2D Game" tutorial (non-negotiable — covers node hierarchy, signals, GDScript basics)
- [ ] Create project with correct settings:
  - Display: 480x270 base resolution, stretch mode `canvas_items`, aspect `expand`
  - Renderer: Forward+
  - Physics: 60 ticks/sec
- [ ] Set up folder structure: `scenes/`, `scripts/`, `assets/`, `resources/`, `autoloads/` with subfolders for `player/`, `enemies/`, `world/`, `ui/`, `effects/`, `systems/`
- [ ] Configure Input Map: `move_up/down/left/right`, `attack_light`, `attack_heavy`, `dodge`, `use_tool`, `interact`, `heal`, `pause`
- [ ] Create a `CharacterBody2D` with `ColorRect` placeholder that moves with WASD + controller

**Key concepts to learn:** Node2D, CharacterBody2D, `_ready()`, `_process(delta)`, `_physics_process(delta)`, scene tree composition

---

## Phase 1: Player Character & Core Movement (Weeks 3-6, ~30-40 hrs)

**Deliverable:** Sola moves, attacks (3-hit combo + heavy), and dodges with good game feel in a test scene.

- [ ] Build a reusable **State Machine** system:
  - Base `State` class (extends Node): `enter()`, `exit()`, `update(delta)`, `physics_update(delta)`, `handle_input(event)`
  - `StateMachine` node managing state transitions
  - States: `Idle`, `Run`, `Dodge`, `AttackLight1/2/3`, `AttackHeavy`, `Hurt`, `Death`
- [ ] 8-directional movement with acceleration/deceleration curves (~120 px/sec)
- [ ] Dodge roll: fixed distance, ~0.3s duration, i-frames (disable collision), cannot interrupt attacks
- [ ] Light attack combo: 3-hit chain with **input buffering** (queue next hit during current animation)
  - Hitbox as `Area2D` child, enabled/disabled per frame via `AnimationPlayer`
- [ ] Heavy attack: hold-to-charge (0.5s), longer range/damage, longer recovery, cancelable into dodge
- [ ] Placeholder art: colored rectangles per state OR free sprites from itch.io
- [ ] Test scene with walls (`StaticBody2D`) and a dummy target that prints damage

**Player scene tree:** `CharacterBody2D` > `Sprite2D` + `CollisionShape2D` + `StateMachine` (Node with State children) + `AnimationPlayer` + `Hurtbox` (Area2D) + `Hitbox` (Area2D) + `PointLight2D` + `Camera2D`

---

## Phase 2: Health, Damage & Game Loop (Weeks 7-9, ~20-30 hrs)

**Deliverable:** Sola takes damage, heals with flasks, dies, and respawns. The core loop works.

- [ ] **Health component** (reusable for enemies too): tracks HP, emits `health_changed`/`died` signals, 0.5s invincibility after hit with flashing sprite
- [ ] **Hearth Gauge**: 5 base HP, low health dims Sola's `PointLight2D` radius (GDD mechanic)
- [ ] **Ember Flasks**: 2 flasks, restore 3 HP each, 1s use animation (interruptible by damage)
- [ ] **Damage system**: hitbox/hurtbox `area_entered` signals, knockback, **hit pause** (freeze 2-3 frames via `Engine.time_scale`), screen shake on `Camera2D`
- [ ] **Basic HUD** (`CanvasLayer`): Hearth Gauge flame icons, flask counter, Ember Burst meter (3-segment, empty for now)
- [ ] **Death & respawn**: light extinguish animation -> fade to black -> respawn at last shrine, full health/flask restore, area enemies reset
- [ ] **Wayfire Shrine (basic)**: interactable `Area2D`, restore health/flasks, set respawn point, save to JSON via `FileAccess`

---

## Phase 3: Dynamic Lighting (Weeks 10-13, ~30-40 hrs)

**Deliverable:** The twilight world feels real. This is THE visual feature that defines Emberlight Chronicle.

- [ ] `CanvasModulate` to dark twilight color (`Color(0.08, 0.06, 0.12)`) — world is dark by default
- [ ] Sola's `PointLight2D`: warm amber glow, radial gradient texture, radius ~80-120px
- [ ] **Shadow casting**: `LightOccluder2D` on wall tiles, configured in TileSet (auto-generated occluder polygons)
- [ ] **Environmental lights**: bioluminescent flora (cyan/green `PointLight2D` with pulse tween), lanterns (warm orange with flicker)
- [ ] **Health-responsive light**: full HP = radius 120 + energy 1.0; low HP = radius 60 + energy 0.5 (smooth lerp)
- [ ] **Ember Burst light effect**: radial light explosion (120->400 scale over 0.3s), screen flash, ember particles
- [ ] **Test scene**: dark room with walls, occluders, multiple light sources, dark corridor to demonstrate low-health visibility

**Key Godot nodes:** `PointLight2D`, `LightOccluder2D`, `CanvasModulate`, `GPUParticles2D`

---

## Phase 4: Tilemap World Building & Camera (Weeks 14-18, ~35-45 hrs)

**Deliverable:** The Verdant Reach overworld is explorable — 4-6 screens of connected space with lighting and secrets.

- [ ] **TileSet** (32x32 placeholder tiles):
  - Ground: grass, dirt, stone path (terrain set for auto-tiling)
  - Walls: tree trunks, rock walls, vegetation (physics layer + `LightOccluder`)
  - Decoration: flowers, mushrooms, roots (no collision, foreground layer)
  - Water: custom data marking tiles as "water"
- [ ] **Camera system**: `Camera2D` with smooth follow, camera bounds per area (`limit_left/right/top/bottom`), screen shake, slight lookahead in movement direction (~20px)
- [ ] **Verdant Reach layout** (single large TileMap scene with camera limit regions):
  - Entry area: safe zone, Wayfire Shrine, tutorial feel
  - Forest path: denser trees, first enemies, bioluminescent lighting
  - Clearing/settlement: where Lira NPC will be, multiple exits
  - Path to Verdant Spire entrance: more challenging
  - 1-2 secret/optional areas: visible but inaccessible (future Bloom Tether gates)
- [ ] **Gated content markers**: gaps too wide to jump, organic anchor points (non-functional until tether acquired)
- [ ] Room/scene transitions: `Area2D` triggers -> 0.5s fade out -> load -> fade in

---

## Phase 5: Enemy AI & Combat Encounters (Weeks 19-24, ~40-50 hrs)

**Deliverable:** 2-3 enemy types with distinct behaviors populate the Verdant Reach.

- [ ] **Enemy base class**: `CharacterBody2D` + state machine (same pattern as player), reusable `HealthComponent`/`HitboxComponent`/`HurtboxComponent`
  - States: `Idle`, `Patrol`, `Chase`, `Attack`, `Hurt`, `Death`
  - Detection via `Area2D` radius
  - Pathfinding via `NavigationAgent2D`
  - Drop system: health orbs, ember energy on death
- [ ] **Emberfang (bioluminescent wolf)**: patrol path -> charge on detection (0.5s telegraph with glow increase) -> stagger after charge (vulnerable window). HP: 3 light / 1 heavy
- [ ] **Fungal Beetle**: stationary until close -> slow pursuit -> melee lunge. Explodes on death (spore cloud `Area2D` damages nearby). HP: 2 light / 1 heavy
- [ ] **Vine Sentinel** (stretch goal): stationary turret, seed projectiles, must be flanked (front root shield). HP: 4 light from behind
- [ ] **Ember Burst**: meter fills on dealing damage (small), taking damage (small), killing enemies (larger). 1 segment = small radial burst; 3 segments = full burst + "Kindled" debuff (2x damage for 5s)
- [ ] Place enemies in Verdant Reach: sparse near entry, denser toward Spire
- [ ] **Tuning check**: can a player fight 2 wolves simultaneously and win without damage if played well?

---

## Phase 6: Verdant Spire Temple & Bloom Tether (Weeks 25-32, ~50-60 hrs)

**Deliverable:** The complete Verdant Spire dungeon with puzzles and the Bloom Tether tool.

**Temple rooms (5-7):**
- [ ] Room 1 (Entry): observe vine growth/decay cycles (no interaction yet)
- [ ] Room 2 (First puzzle): redirect light to trigger phototropic vine growth -> forms bridge
- [ ] Room 3 (Tool room): acquire Bloom Tether on pedestal, tutorial grapple across a gap
- [ ] Room 4 (Mastery 1): chain 2 grapple points + pull a movable block into position
- [ ] Room 5 (Mastery 2): combine tether with combat (pull enemy from defended position) + complex environmental puzzle
- [ ] Room 6 (Pre-boss): Wayfire Shrine, Lira dialogue warning about Thornmother
- [ ] Room 7: Thornmother arena (built in Phase 7)

**Bloom Tether tool:**
- [ ] New player state: `UseTool_BloomTether`
- [ ] Aim direction -> fire -> raycast/Area2D detects valid anchor (`is_in_group("tether_anchor")`)
- [ ] Pull Sola toward anchor with momentum (curve-based movement)
- [ ] Launch off anchor point with carried momentum
- [ ] Combat: pull small enemies toward Sola, pull Sola to large enemies
- [ ] Visual: `Line2D` vine texture from Sola to anchor, glow on nearby anchor points

**Plant cycle system:**
- [ ] Vines grow (3s) -> stay (5s) -> retract (3s) -> dormant (5s)
- [ ] Collision enabled only when fully grown
- [ ] Some plants grow toward nearest `PointLight2D` (phototropic)

**NPC dialogue:**
- [ ] Install **Dialogic 2** addon
- [ ] Lira NPC at temple entrance + pre-boss room (2-3 dialogue exchanges)
- [ ] Interact prompt ("Press E to talk") via `Area2D`

---

## Phase 7: Thornmother Boss Fight (Weeks 33-38, ~35-45 hrs)

**Deliverable:** A complete 3-phase boss fight — the climax of the vertical slice.

**Arena:** Large room (2-3x viewport), circular layout, root network on floor, hanging vine anchors around perimeter, dim ambient with sickly green boss glow.

- [ ] **Phase 1 — The Canopy:** Thornmother at center, fires seed volleys (spread + aimed). Use Bloom Tether to redirect seeds into 3 glowing root nodes -> canopy retracts -> 5s melee window. 2 cycles to trigger Phase 2.
- [ ] **Phase 2 — The Roots:** Thornmother submerges. Ground tremor indicators (1s warning) -> roots erupt as damaging columns. 3 root clusters must each be hit twice during 5s vulnerability windows between eruption waves.
- [ ] **Phase 3 — The Bloom:** Thornmother airborne, toxic spore clouds rising from floor (expanding damage `Area2D`). Vine platform anchors appear -> chain Bloom Tether swings upward -> grapple onto Thornmother -> strike sequence. 2 grapple-strikes ends fight.
- [ ] Boss health bar at screen bottom with name
- [ ] Phase transition cutscenes (2-3s dramatic camera zoom)
- [ ] Death animation: wither -> light erupts -> fragment floats to Sola
- [ ] **Fragment recovery**: screen flash, permanent light radius increase, narrative beat, Verdant Reach brightens (adjust `CanvasModulate`), new Bloom Tether anchors activate in overworld

**Design rule:** Every attack survivable on first sight. Difficulty from sustained execution, not surprise kills.

**Fallback:** If Phase 3 (airborne) proves too complex, simplify to a 2-phase boss. Each phase is independently testable.

---

## Phase 8: UI, Audio & Save System (Weeks 39-43, ~30-35 hrs)

**Deliverable:** Complete UI flow, sound effects, ambient audio, reliable save/load.

- [ ] **Complete HUD**: animated Hearth Gauge flames, flask vial icons, Ember Burst bar, tool quick-select icon, boss health bar
- [ ] **Menu system**: Title screen (New Game / Continue / Settings) -> Pause menu -> Settings (volume, controls) -> Game Over screen ("Your Light Has Faded")
- [ ] **Save/load**: JSON with player position, health, flasks, tools, shrines activated, temple progress, story flags. Save on shrine interaction + auto-save on area entry.
- [ ] **SFX**: footsteps (vary by terrain), attack swooshes, dodge whoosh, hurt grunt, heal shimmer, tether snap, enemy sounds, UI sounds. Source: freesound.org, jsfxr, sonniss GDC packs
- [ ] **Ambient audio**: Verdant Reach (wind, birds, insects, water), Temple (echo, dripping, vine creak, hum). Positional via `AudioStreamPlayer2D`
- [ ] **Music**: royalty-free placeholder tracks (or commission early)
- [ ] **Screen transitions**: fade out/in via `AnimationPlayer` on `ColorRect` in `CanvasLayer`

---

## Phase 9: Polish, Juice & Game Feel (Weeks 44-50, ~40-50 hrs)

**Deliverable:** The vertical slice feels polished — not a prototype, but a compelling demo.

- [ ] **Replace placeholder art**: commission Sola sprite sheet + tileset + enemy sprites + boss sprite ($500-2000 budget) OR use curated free assets from itch.io
- [ ] **Particle effects**: attack slash trails, dodge dust, kill ember bursts, healing glow, Bloom Tether vine particles, environmental (pollen, fireflies, water ripples)
- [ ] **Animation**: 8-12 frames per action for Sola, distinct enemy animation personalities
- [ ] **Game feel tuning**: hit stop (3-4 frames dealing, 5-6 taking damage), screen shake scaling, camera zoom on boss transitions, controller rumble, sprite flash white on hit
- [ ] **Lighting polish**: tune every light source, add volumetric-like particles in light cones, color variation (warm near settlements, cool in forest, sickly in temple)
- [ ] **Difficulty tuning**: full playtest, track deaths/time per area, adjust telegraphs/damage/healing
- [ ] **Assist options**: extended i-frames, extra flasks, boss damage reduction (toggleable per-boss)

---

## Phase 10: Integration Testing & Delivery (Weeks 51-56, ~30-40 hrs)

**Deliverable:** A complete, shippable vertical slice someone can pick up and play.

- [ ] **Complete flow test**: New Game -> Verdant Reach -> explore -> fight -> shrine -> Verdant Spire -> puzzles -> Bloom Tether -> more puzzles -> Thornmother -> fragment -> return to overworld -> END SLICE
- [ ] **Edge cases**: death during boss retry, save mid-temple reload, backtracking, controller disconnect
- [ ] **Performance**: stable 60fps throughout, profile with Godot's built-in profiler, no frame drops during boss fight
- [ ] **Export**: PC builds (Windows + macOS + Linux), test exported builds (not just editor)
- [ ] **Distribute**: itch.io page with description and screenshots
- [ ] **Playtesting**: share with 5-10 people, observe first playthroughs, 1-2 weeks of iteration
- [ ] **Documentation**: README with controls, known issues, "what's next" roadmap preview

---

## Timeline Summary

| Phase | Name | Weeks | Hours |
|-------|------|-------|-------|
| 0 | Foundations & Learning | 2 | 15-20 |
| 1 | Player Character & Movement | 4 | 30-40 |
| 2 | Health, Damage & Game Loop | 3 | 20-30 |
| 3 | Dynamic Lighting | 4 | 30-40 |
| 4 | Tilemap World & Camera | 5 | 35-45 |
| 5 | Enemy AI & Combat | 6 | 40-50 |
| 6 | Verdant Spire & Bloom Tether | 8 | 50-60 |
| 7 | Thornmother Boss Fight | 6 | 35-45 |
| 8 | UI, Audio & Save System | 5 | 30-35 |
| 9 | Polish & Game Feel | 7 | 40-50 |
| 10 | Integration & Delivery | 6 | 30-40 |
| **Total** | | **~56 weeks** | **~355-455 hrs** |

**At 7.5 hrs/week:** ~13-14 months | **At 5 hrs/week:** ~17-18 months | **At 10 hrs/week:** ~10-11 months

---

## Top Risks

| Risk | Mitigation |
|------|-----------|
| Scope creep | Ruthlessly stick to phase deliverables. If it's not in the vertical slice definition, it waits. |
| Art bottleneck | Commission art by Phase 7. Don't let art block programming. |
| Bloom Tether feels bad | Prototype in isolation before integrating. Budget extra tuning time. |
| Boss too complex for first game | Build phase by phase. Cut Phase 3 (airborne) if needed. |
| Burnout over 12+ months | "Playable at every stage" keeps motivation up. Share progress. Take breaks. |
| Godot breaking changes | Pin your Godot version. Don't upgrade mid-project. |

---

## Verification

After each phase, verify with:
1. **Run the game** — does the new feature work end-to-end?
2. **Playtest the flow** — can you play from the start through all completed content without breaks?
3. **Performance check** — 60fps maintained? (Godot profiler: Debug -> Monitors)
4. **Save/load test** (Phase 2+) — save, quit, reload. Is state preserved?

Final verification: Have 5-10 people play the complete slice blind. Observe, don't guide.
