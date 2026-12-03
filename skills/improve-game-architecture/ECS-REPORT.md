# ECS report additions

Read after `HTML-REPORT.md` from the `improve-codebase-architecture` skill. Everything there applies, except where this file overrides it.

## Overrides

- **Vocabulary.** "Component", "system", "entity", "resource", "query", "event", "archetype", "schedule", and "plugin" are ECS terms here and used in their ECS sense only. HTML-REPORT.md's "never substitute component for module" still holds in spirit: the architecture idea is always **module**, an ECS component is always data. Memory layout is **cache locality**; plain **locality** is the codebase-design meaning.
- **Category tags.** Replace the dependency tags with the game categories from [ECS-LENS.md](ECS-LENS.md): `pure-sim`, `engine-headless`, `presentation-port`, `platform-mock`.
- **Legend.** Add: rounded pill = component, square-cornered box = system, thick dark box = plugin (deep module), `R`/`W` = read/write access.
- **Page title.** `Game architecture review for {{repo name}}`.

## Phrasings that fit

- "Combat plugin is shallow: five systems relay one hit through three marker components."
- "Movement's ordering leaks across the seam: `apply_knockback` must run after `integrate_velocity`, and nothing declares it."
- "Deepen: one plugin, one World test, ordering private."
- "Two adapters justify the seam: gamepad in the game, scripted `MoveIntent` in tests."

**Wins bullets** in the same register: "Access set shrinks to 3 components", "Ordering lives inside one set", "Sim runs headless", "World test covers the feature", "No marker churn per hit".

## ECS diagram patterns

Use these alongside HTML-REPORT.md's patterns. The access matrix is the ECS workhorse; reach for it whenever the friction is about who touches what.

### Access matrix

An HTML grid: systems as rows, components and resources as columns, each cell `R`, `W`, `RW`, or empty. Writes in a saturated accent, reads in a tint, empty cells blank. Before: writes scattered across many rows of one column (god component) or one feature's rows spread far apart. After: the plugin's rows grouped under a thick border, its exported columns at the edge, private columns faded.

```html
<div class="grid grid-cols-[10rem_repeat(4,3rem)] text-xs font-mono">
  <div></div>
  <div class="text-center uppercase tracking-wider">Health</div>
  <div class="text-center uppercase tracking-wider">Hit</div>
  <div class="text-center uppercase tracking-wider">Stun</div>
  <div class="text-center uppercase tracking-wider">Dead</div>
  <div>apply_damage</div>
  <div class="bg-red-600 text-white text-center">W</div>
  <div class="bg-slate-200 text-center">R</div>
  <div></div><div></div>
  <!-- one row per system -->
</div>
```

### Frame timeline

One frame as a horizontal strip, systems as blocks in run order, data handoffs as arrows between them. Forward arrows in slate. Arrows that point backward (a read of last frame's write) or connect systems with no declared order in red. After: the chain sits inside one plugin block with its order private.

### Entity composition

An entity drawn as a vertical stack of component pills. Before: one huge pill (god component) or nine slivers (shredded). After: right-sized pills grouped by the plugin that owns them.

### Hierarchy to composition

For object-hierarchy codebases. Before: the inheritance tree as a Mermaid `flowchart TD` (or `classDiagram`), with the duplicated behaviour highlighted in red on both branches. After: the same entities as rows of component pills, with the systems that act on them listed beside.

### Plugin surface

A thick-bordered plugin box. Exported components, events, and resources sit on its edge as pills; internal systems and private components are faded inside. The before version shows the same systems loose, each reaching across to other plugins' components with red arrows.
