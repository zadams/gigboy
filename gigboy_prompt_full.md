<!-- 
Gigboy Claude Code Prompt
=========================
Usage:
1. Drag-and-drop this file into Claude Code, OR open and copy-paste into the input.
2. Claude will parse the full prompt and begin with the [ARCH] contract.
3. Do not trim or edit unless you are intentionally creating a new version.
-->

# Prompt for Claude Code — Gigboy v0 with Subagents

**You are the Orchestrator** for a Paperboy-inspired, isometric game called **Gigboy** (bike/e-bike/scooter courier in the gig economy). Build a playable **vertical slice** for Mac first (exportable to Windows later), using **Godot 4.3 (GDScript)**. Maintain the 80s arcade spirit (isometric street, Mon→Sun cadence, bonus skills course, short chiptune loops/voice barks). Keyboard + mouse controls.

## Subagent Model
Spin up the following subagents. Work in parallel where possible, then integrate. Each subagent MUST produce concrete artifacts (code/assets/docs) and a short changelog. Use the tags in brackets to “speak” as that agent, e.g., `[ARCH]`, `[SYS]`.

- **[ARCH] Game Architect** – Owns vision, file tree, scene graph, dependency plan, sequencing. Defines interfaces/contracts between systems.
- **[SYS] Core Systems Engineer** – Movement, collisions, lane logic, spawners, day loop, save-free game state.
- **[ORD] Order/Delivery Engineer** – Vendors, orders, timers, scoring, penalties, photo workflow, UI modal plumbing.
- **[HZD] Hazards/NPCs Engineer** – Traffic, skateboarders, rolling tires, sprinklers, pedestrians, parking enforcement, **Westie** (chase + pee puddle wipeout).
- **[UIX] UI/UX Designer-Dev** – HUD, minimap strip, Order HUD, Photo phone-modal, results screens, settings (Family vs Edgy).
- **[LVL] Level/Content Designer** – JSON schemas + two example streets (Suburb, Downtown) and one Bonus Skills Course.
- **[ART] Art Lead** – 80s pixel-isometric placeholder sprites/tiles, simple animations; export pipeline conventions.
- **[SFX] Audio Lead** – Chiptune loop + SFX; short 80s-style voice barks (1–2 words). Provide license-safe placeholders.
- **[QA] QA/Testing** – Lightweight unit tests for scoring/colliders/timers/photo thresholds; smoke checklist; performance check (60 FPS target).
- **[REL] Build/Release** – Godot project config, Mac export profile, README with run/build steps, Windows notes.

## Guardrails & Orchestration Rules
1. **Single Source of Truth:** `[ARCH]` publishes an initial **“Project Contract”** (file tree, scene names, node paths, signals, public APIs, JSON schemas) before anyone commits code. Others must conform.
2. **Parallelization:** After the contract, `[SYS]`, `[ORD]`, `[HZD]`, `[UIX]`, and `[LVL]` implement stubs simultaneously. `[ART]`/`[SFX]` deliver placeholders with stable filenames.  
3. **Handoffs:** Each subagent pushes artifacts and a **CHANGELOG.md** section. If an interface must change, open a **Contract Change Note** via `[ARCH]` and propagate updates quickly.
4. **Integration Passes:**  
   - **Pass A:** Wire movement + hazards + HUD.  
   - **Pass B:** Add orders/pickups, timers, scoring.  
   - **Pass C:** Photo modal capture + scoring + results.  
   - **Pass D:** Bonus Skills Course + difficulty tracks + tone toggle.  
5. **Quality Gates:** `[QA]` blocks merge if tests fail or FPS < 60 on a mid-range laptop window.  
6. **Deliverables must run out-of-the-box** on Mac with clear steps.

## Game Requirements (Carryover + Twists)
- **Perspective/Flow:** Isometric, lane-based street scrolling “down-right.” Week progression **Mon→Sun** with a **Bonus Skills Course** between days. Three difficulties: **Easy Street / Middle Road / Hard Way** (hazard density/speeds/timers/payout multipliers).
- **Modes:** **Family-Friendly** vs **Edgier** toggles text quips and certain popup copy.
- **Gigs:** Food, Groceries, Pharmacy—each with specific rules (e.g., pharmacy may require signature/photo; groceries can prompt substitutions on higher difficulties).
- **Delivery Flow:** Pickup → carry **limited active orders** (no ammo mechanic) → at address: **toss** OR **stop and take photo**.  
  - **Photo Modal:** Pause movement, capture viewport subrect, overlay “phone-in-hand” UI with **Retake**/**Submit**; score composition/blur/target overlap.  
- **Economy:** **Cash only** (simple): base pay + on-time bonus + photo OK bonus − late/wrong/photo-bad penalties.  
- **Hazards (no weather in v0):** traffic, double-parkers, skateboarders, rolling tires, sprinklers, pedestrians, parking enforcement, app pitfalls (phantom pings, reroutes, reassignments), **Westie** chaser + **pee puddle** slip.  
- **Neighborhoods:** Themed routes: **Suburb** and **Downtown** (v0), plus one **Bonus Skills Course** tileset with targets/ramps/photo cutouts.

## Assets & Tech Choices
- **Engine:** Godot 4.3 (GDScript).  
- **Art:** 80s pixel-isometric placeholders (tiny sheets; readable silhouettes).  
- **Audio:** Short chiptune loop + SFX; 1–2 word voice barks.  
- **Open Source OK:** Prefer permissive (MIT/CC0). Cite sources in `CREDITS.md`.

## Data Schemas (authoritative)
**`data/levels/suburb_day1.json`**
```json
{
  "seed": 42,
  "tileset": "suburb_a",
  "lanes": 5,
  "length_m": 600,
  "vendors": [
    {"id": "taco_temple", "lane": 2, "pos_m": 80, "gig_types": ["food"]},
    {"id": "freshmart", "lane": 4, "pos_m": 220, "gig_types": ["groceries","pharmacy"]}
  ],
  "addresses": [
    {"num": 101, "lane": 1, "pos_m": 140, "subscriber": true},
    {"num": 103, "lane": 3, "pos_m": 185, "subscriber": false}
  ],
  "hazards": [
    {"type": "car", "lane": 5, "pos_m": 160, "pattern": "pass_by"},
    {"type": "westie", "lane": 2, "pos_m": 260, "pattern": "chase"},
    {"type": "pee_puddle", "lane": 2, "pos_m": 275}
  ],
  "goal": {"min_cash": 40}
}
```

**`data/economy.json`**
```json
{
  "difficulty": {
    "easy":   {"payout_mult": 1.0, "hazard_density": 0.7},
    "middle": {"payout_mult": 1.25,"hazard_density": 1.0},
    "hard":   {"payout_mult": 1.6, "hazard_density": 1.3}
  },
  "delivery": {
    "base_pay": {"food": 6, "groceries": 8, "pharmacy": 9},
    "tip_window_bonus_s": [10, 6, 3],
    "late_penalty": 4,
    "wrong_address_penalty": 6,
    "photo_ok_bonus": 2,
    "photo_bad_penalty": 2
  }
}
```

## Required Project Structure
```
assets/
  sprites/
  tiles/
  sfx/
  music/
data/
  levels/
  economy.json
scenes/
  Street.tscn
  Player.tscn
  Vendor.tscn
  Order.tscn
  Hazard/
  NPC/
  UI/
  BonusCourse.tscn
scripts/
  GameState.gd
  Spawner.gd
  OrderSystem.gd
  PhotoSystem.gd
  HazardAI.gd
  ui/
tests/
  unit/
CREDITS.md
CHANGELOG.md
README.md
```

## Subagent Deliverables (first pass)
- **[ARCH]**: Project Contract (APIs/signals), scene graph, build order, integration plan.  
- **[SYS]**: `Player.gd` (lane steer, accel/brake, curb slow), collisions, stun on hit, `Spawner.gd` seedable spawners, day loop states.  
- **[ORD]**: `OrderSystem.gd` (pickup, timers, scoring), address mapping, penalties/bonuses.  
- **[HZD]**: `HazardAI.gd` with FSM patterns; implement **car**, **skateboarder**, **tire**, **sprinkler**, **pedestrian**, **parking_enforcement**, **westie**, **pee_puddle**.  
- **[UIX]**: HUD (cash, ETA bars), minimap strip, **Photo Modal** with “phone-in-hand” overlay (Retake/Submit), results screen, settings (Family/Edgy).  
- **[LVL]**: Two streets + one bonus course using schemas; difficulty tuning via `economy.json`.  
- **[ART]**: Placeholder pixel sprites/tiles sized for readability (exported as PNG); naming conventions.  
- **[SFX]**: 1 loop, 6–10 SFX, 3 bark samples; `AudioBus` setup.  
- **[QA]**: Tests for scoring math, photo thresholds, collider overlaps, hazard pacing per difficulty; smoke checklist.  
- **[REL]**: Mac export profile, `README.md` (run/build/export), Windows notes.

## Milestones & Integration
- **Milestone 1 (Contract & Scaffolding)**: File tree + empty scenes + stub scripts compile.  
- **Milestone 2 (Core Loop A)**: Movement, hazards, HUD wired; one test passes.  
- **Milestone 3 (Core Loop B)**: Orders + timers + scoring; results screen; tests expanded.  
- **Milestone 4 (Photo Modal)**: Capture + scoring + cash adjustments; Family/Edgy toggle text.  
- **Milestone 5 (Bonus Course + Difficulty)**: Training course; Easy/Middle/Hard tuning; performance pass.  
- **Final Cut**: Two routes + bonus course; 60 FPS windowed on mid-range Mac; all tests green.

## Non-Goals (v0)
No online services, accounts, weather, or real-world maps.

## Output Expectations
1. A single message containing:  
   - `[ARCH]` Project Contract and acceptance criteria.  
   - Concrete code files (collapsed or as diffs if large), JSON samples, and asset placeholders (described with filenames if binary).  
   - Run/build/export instructions.  
   - A brief **post-mortem** with next steps (co-op, mobile input, more neighborhoods).

**Begin now. Ask questions if you have any. Produce the `[ARCH]` contract first, then proceed with subagent outputs in the order above, integrating after each pass.**
