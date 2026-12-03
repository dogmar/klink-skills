---
name: improve-game-architecture
description: Scan a game codebase through an Entity Component System lens for deepening opportunities (shallow systems, implicit schedule ordering, god or shredded components, simulation welded to the engine), present them as a visual HTML report, then grill through the one you pick. Use when the user wants to improve a game's architecture, review an ECS codebase, or plan a move from object hierarchies to ECS.
---

# Improve Game Architecture

The game-dev sibling of `improve-codebase-architecture`: the same loop (explore, HTML report, grilling), seen through ECS. The aim is a simulation that runs headless, is tested by ticking a World, and can be navigated by reading which systems touch which components.

## Two vocabularies

Call the Skill tool with "codebase-design" for the architecture vocabulary (**module**, **interface**, **implementation**, **depth**, **seam**, **adapter**, **leverage**, **locality**) and its principles: the deletion test, "the interface is the test surface", "one adapter = hypothetical seam, two = real".

ECS words keep their ECS meaning, in the engine's own spelling: **entity**, **component**, **system**, **resource**, **query**, **event**, **archetype**, **schedule**, **plugin** (Bevy plugin, Unity system group, Flecs module, or whatever bundles a feature). "Component" always means an ECS data component; for the architecture idea, say **module**. **Locality** means change concentrating in one place; for memory layout, say **cache locality**.

How the two map:

- **A system is a module.** Its interface is its **access set** (the components and resources it reads and writes, the events it consumes and emits) plus its **ordering constraints** in the schedule. An ordering dependency the schedule does not declare is interface leaking across the seam.
- **A plugin is the natural deep module**: a small exported surface of components, events, and resources, with many systems behind it.
- **The World is the test surface**: spawn entities, tick the schedule, assert on components and events. A system you can only verify by playing the game is the wrong shape.

## Process

### 1. Explore

**Scope before you scan.** If the user named a direction (a feature, a plugin, a bug class), take it. Otherwise walk back a good stretch of `git log --oneline` and let the hot spots pull your attention, weighting gameplay code that churns over engine glue that sits still.

**Identify the engine** from the manifests (`Cargo.toml` for bevy/hecs/flecs-rs, `package.json` for bitecs/miniplex/koota/becsy, CMake/vcpkg/conan for EnTT/Flecs, `Packages/manifest.json` with `com.unity.entities`, `project.godot`, Unreal `MassEntity`). No ECS library means an object-hierarchy codebase (inheritance trees, per-object `Update()`/`_process`); there, candidates include moving a slice to ECS.

Read `GLOSSARY.md` and any ADRs in `docs/adr/` for the area.

Then spawn a sub-agent with a fresh context window. Brief it with: the repo path, the engine, the scope, the two-vocabularies section above, and the instruction to read [ECS-LENS.md](ECS-LENS.md) and use its friction catalog as lenses, not a checklist. Ask it to return:

- an **access matrix** for the scope: every system as a row, every component and resource it touches as a column, each cell `R`, `W`, or `RW`, plus declared ordering edges;
- candidates, each with files, the friction it felt, the deletion-test verdict, and the evidence (access set, ordering, call sites).

Done when you hold the access matrix and a candidate list where every candidate has evidence from the code.

### 2. Present candidates as an HTML report

Read `HTML-REPORT.md` in the `improve-codebase-architecture` skill folder (beside this skill's folder in the skills directory) for the scaffold, card structure, style, and top recommendation section. Then read [ECS-REPORT.md](ECS-REPORT.md), which overrides its vocabulary rules and adds the ECS diagram patterns. Every card carries a **game dependency category** tag from [ECS-LENS.md](ECS-LENS.md).

Write the file to `<tmpdir>/game-architecture-review-<timestamp>.html` (`$TMPDIR`, falling back to `/tmp`), open it (`open` on macOS, `xdg-open` on Linux, `start` on Windows), and give the user the absolute path.

**ADR conflicts**: surface a candidate an ADR forbids only when the friction is real enough to reopen the ADR, and mark it in the card ("contradicts ADR-0007, but worth reopening because…").

Propose no interfaces yet. Done when the report is open and you have asked: "Which of these would you like to explore?"

### 3. Grilling loop

Once the user picks a candidate, call the Skill tool with "grilling" and walk the decision tree. Beyond constraints, dependencies, and what sits behind the seam, get answers on:

- **Headless**: which parts of the deepened plugin run with no window, GPU, or audio, and which game dependency category each dependency falls in.
- **The World test**: the setup, ticks, and assertions of the first test at the plugin's interface, and which existing tests it replaces.
- **Timing**: fixed or variable timestep, which schedule stage the plugin runs in, and what it promises about same-frame visibility of its writes.
- **Budget**: entity counts, archetype moves per frame, whether a data split is a deliberate cache-locality choice.
- **Determinism**: whether replays, rollback, or lockstep networking depend on this code.

Call the Skill tool with "domain-modeling" to keep the domain model current as decisions crystallize:

- **Naming a plugin, component, event, or system after a concept not in `GLOSSARY.md`?** Add the term (create the file lazily). Component names are domain words; `Health` beats `HpData`.
- **Sharpening a fuzzy term?** Update `GLOSSARY.md` right there.
- **User rejects the candidate with a load-bearing reason** (a perf budget, a determinism requirement, an engine limitation)? Offer: _"Want me to record this as an ADR so future architecture reviews don't re-suggest it?"_ Skip ephemeral or self-evident reasons.
- **Exploring alternative interfaces?** Use `codebase-design`'s DESIGN-IT-TWICE.md pattern, with these sub-agent constraints in place of its defaults: fewest exported components; event-driven (the plugin's interface is only events in and out); relationship-driven (entity links and hierarchies carry the structure); and the caller's view (make the most common spawn-and-forget case one line).
