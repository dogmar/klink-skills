# ECS lens

Friction catalog, dependency categories, and testing strategy for deepening game code. Uses the vocabulary in the `codebase-design` skill and the two-vocabularies section of [SKILL.md](SKILL.md).

## Friction catalog

Lenses to look through, not a checklist to fill in. Each entry names the symptom you'll feel, then the deepening it usually points to. Run the deletion test on every suspect before calling it a candidate.

### Schedule and ordering

- **Undeclared ordering.** System B reads what system A writes in the same frame, and nothing in the schedule says A runs first. Symptoms: behaviour one frame late, bugs that appear when systems are reordered or run in parallel, comments like `// must run after movement`. Deepen: put the chain in one plugin or system set with its internal order declared, and expose only "before/after this set" to the rest of the game.
- **Marker relay.** A adds a `NeedsX` marker, B processes and removes it, C checks for its absence. A pipeline of shallow systems talking through tag components, each with archetype churn. Deletion test: merging the relay into one system or one plugin usually concentrates the logic.
- **Deferred-command lag.** Spawns, despawns, and inserts go through command buffers and land next frame, so readers see stale state. The ordering is part of the interface whether or not anyone wrote it down.
- **Scattered registration.** One feature's systems are registered in several places (half in `main`, half in a plugin, one in the UI setup). A locality failure: changing the feature means hunting the registrations.

### Component shape

- **God component.** One component with many fields that most systems write. Every access set overlaps, nothing parallelises, and every change touches every system. Split along the access sets that actually differ.
- **Shredded components.** Every field its own component, queries join six of them, and invariants across them are enforced nowhere. Merge what always changes together. Exception: a deliberate structure-of-arrays split for cache locality in a hot loop; leave it alone without profiler evidence.
- **Behaviour in components.** Components with methods that hold game rules or reach into other entities. The system's declared access set lies about what it touches. Move the rule into a system.
- **State stored twice.** An enum state component and parallel marker components that must agree; or a value and a cached copy kept in sync by a "sync" system. One fact, two homes. A one-line sync system is the tell.
- **Raw entity references.** Entity IDs stored in components with manual back-references and no despawn cleanup. Deepen into the engine's relationship or hierarchy feature, or one module that owns the link.

### System shape

- **Shallow systems.** One-liners that copy, forward, or translate data between components. Deletion test: if deleting the system just moves a line into its neighbour, it was a pass-through.
- **God system.** One system whose access set is most of the game. It may be deep in behaviour, but its interface (the access set) is wide. Splitting it is only a win if each part's access set shrinks and each part passes the deletion test; splitting into a relay of shallow systems is the opposite failure.
- **God resource.** A `GameState`-style resource read and written everywhere. Access sets say "everything", so the coupling is invisible. Break it into resources owned by the plugins that write them.

### Simulation / engine seam

- **Sim reads raw devices or wall-clock time.** Gameplay systems read key codes, mouse deltas, or `Time::now`. Seam: input becomes intent components or events (`MoveIntent`, `Fire`), time becomes a resource the schedule advances. Two adapters make it real: the device in the game, a scripted or replayed source in tests.
- **Sim depends on presentation.** Gameplay systems hold render handles, mesh or material assets, or audio sources, so the simulation cannot run without a window. Seam: the simulation emits events or writes presentation-facing components; presentation systems consume them.
- **Logic in engine callbacks.** Rules live in collision callbacks, animation events, or UI handlers instead of systems, so their access set is invisible and the World cannot test them.
- **Save, network, or replay code knows every component.** Each new component means editing the serializer. Deepen: components opt in at their plugin, and the serializer module stays ignorant of them.

### Object hierarchies (non-ECS or hybrid codebases)

- **Inheritance used for composition.** `Actor > Pawn > Character > Enemy > FlyingEnemy`, and now a flying turret needs behaviour from two branches: copy-paste or diamond. Candidate: move that slice to components and systems.
- **Per-object update with lookups.** `Update()`/`_process` bodies that find other objects by name, path, or global search. Every lookup is a hidden access set.
- **Hybrid sync glue.** ECS data mirrored into scene objects (or the reverse) by bridge code in both directions. Ask where the truth lives; the glue is usually shallow and the deepening is picking one owner.

## Game dependency categories

Extends `codebase-design`'s DEEPENING.md categories to games. Tag every candidate with one.

1. **`pure-sim`** (in-process). Components, systems, resources, events; no engine I/O. Always deepenable. Test with a bare World.
2. **`engine-headless`** (local-substitutable). Needs the engine's runtime but not a window, GPU, or audio: Bevy with `MinimalPlugins`, a Unity Entities world in edit-mode tests, Godot `--headless`, an EnTT or Flecs world with no renderer. Test with the headless world.
3. **`presentation-port`** (ports & adapters). Rendering, audio, input, haptics, camera. The port is the components and events the simulation emits or consumes. Production adapter: the engine's presentation systems. Test adapter: a recorder that captures the events, or a scripted input source.
4. **`platform-mock`** (true external). Storefronts, achievements, console SDKs, backend services, matchmaking. Injected as a port; tests use a mock adapter.

## Testing: the World is the test surface

- **Test a plugin through the World.** Build a World with that plugin and its declared dependencies, spawn entities, tick the schedule N times, assert on components, resources, and emitted events. This is the plugin's interface; tests cross the same seam the game does.
- **Replace, don't layer.** Per-system tests that call helpers directly give way to plugin-level World tests once those exist; delete them.
- **Determinism unlocks replay tests.** With a fixed timestep and seeded randomness, record input, replay it, and compare component snapshots. If the code under review blocks determinism (frame-time-dependent logic, unordered iteration feeding gameplay), say so in the candidate.
- **Performance is part of the interface.** Entity counts, archetype moves per frame, and query cost are facts a caller must know. A deepening that costs frame time names the cost; one that removes marker churn names that win.
