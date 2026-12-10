---
name: typography
description: Set up and maintain typesail (@klinking/typesail), the typography system for Tailwind v4, in a project. Use when the user wants to set typesail up, upgrade it, check a project's type against it, or add a kind of text to its config.
---

# Typography

typesail turns one `typography.config.ts` into a project's type classes, its styles for `<strong>`, links and other inline tags, its rich text presets, and the data its lint reads. This skill drives typesail's CLI and lint, and makes its changes in the user's repo as ordinary edits the user reviews.

## The README is the reference

[typesail's README](https://github.com/klink-ing/typesail#readme) holds every rule of the system: what each config key means and accepts, the CSS import order, the generated files, and the lint's setup and rules. Each step in a mode links the sections it depends on: read them before acting on the step. Where this skill and the README seem to disagree, follow the README.

Once typesail is installed, read the copy that matches the project's version, `node_modules/@klinking/typesail/README.md`. Its headings, and so the links' anchors, are the same.

Run typesail through the project's package manager, the one whose lockfile is in the repo: `pnpm typesail …`, `npx typesail …`, `yarn typesail …` or `bunx typesail …`.

## Modes

The request names a mode (`typography init`), or pick the one that fits what the user asked. Each mode's steps are in its own file beside this one: read that file and follow it.

- **`init`**: set typesail up in a project that doesn't have it yet. [init.md](init.md)
- **`sync`**: move the project's pinned typesail to a newer version, and make the changes its release notes call for. [sync.md](sync.md)
- **`audit`**: report how far a project is from typesail's rules, changing nothing. [audit.md](audit.md)
- **`add-use`**: add a use, a new kind of text with its sizes and weights, to a project that has typesail. [add-use.md](add-use.md)
