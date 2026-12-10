# typography sync

Move a project's pinned typesail to a newer version in one pass: read the release notes in between, make the changes they call for, regenerate, and check the result. The edits stay uncommitted for the user to review.

## 1. Find the versions

- **Installed**: the version in `node_modules/@klinking/typesail/package.json`, which wrote the generated files. Note it if `package.json` pins anything else, or pins a range.
- **Dist-tag**: the installed version's prerelease name, `alpha` for `1.0.0-alpha.3`, or `latest` for a version without one.
- **Target**: the version the user asked for, or else the one the dist-tag points at, read from `npm view @klinking/typesail dist-tags`. While typesail is in alpha, `latest` holds an old placeholder, so `npm view @klinking/typesail version` and `@latest` point below an alpha project's version.
- **Versions between**: every published version after the installed one, up to and including the target, oldest first (`npm view @klinking/typesail versions --json`).

If the target is the installed version, tell the user the project is current, and stop.

Done when the installed version, the dist-tag, the target and the versions between are known.

## 2. Record the baseline

At the installed version, before changing anything:

1. Run the generate script. If it changes the generated files, they were out of date before the upgrade: tell the user in the report.
2. Copy the four generated files ([Generated files](https://github.com/klink-ing/typesail#generated-files)) to a temporary folder. Step 6 compares against them.
3. Run the lint script, and count typesail's reports (`typesail/…`) by rule, or note that the project has no typesail lint.

Done when the copies exist and the lint counts are noted.

## 3. Write the change list

For each version between, oldest first, read:

- its release notes: `gh release view v<version> --repo klink-ing/typesail`, or `https://github.com/klink-ing/typesail/releases/tag/v<version>`;
- the description of every pull request the notes link: `gh pr view <number> --repo klink-ing/typesail`. A note gives each change one line, and the description spells out the keys, flags and rules it adds or removes, and what now fails. `1.0.0-alpha.4`'s note names only the Panda preset, for one, and its pull request also reserves element and mod names that start with `base-`.

Then diff the example config at the installed version against the target's, `https://raw.githubusercontent.com/klink-ing/typesail/v<version>/example/typography.config.ts`. The example uses every option, so each key added, renamed or removed between the two shows there.

The **change list** has a row for each change: its version and pull request, where it lands in the project (`typography.config.ts`, the generate script and CI step, the project's CSS, the lint config, the tailwind-merge setup, markup, dependencies and the Node version), and one action:

- **Apply** what the project needs to keep generating, linting and building: a key or value that's renamed, removed or newly rejected, a renamed class, variable, flag or export, a raised peer dependency or Node version. Apply, too, what [init](init.md) sets up at the target version and the project lacks ([step 5](init.md#5-write-the-config)'s config keys, [step 6](init.md#6-wire-it-up)'s wiring), such as the CI step for a new flag. Where a release stops writing a value of its own or changes a default, write the old value into the config, so the pages look as they did, unless the notes call the old value a bug. A change to the generated files alone is applied by step 6's regenerate.
- **User** for a change that needs the user's choice, such as a new name for one a release reserved, or a new feature outside init's setup, such as another build target.
- **None** for a change the project doesn't touch. Search the config, CSS and markup for what it renames or rejects before marking it none.

Done when each change named in the notes between, or in the pull requests they link, has a row, none rows included, and a row covers every difference in the example config.

## 4. Upgrade the package

Install the target with the [quick start](https://github.com/klink-ing/typesail#quick-start)'s command, `@<target>` in place of `@alpha`, through the project's package manager. Update any peer dependency or the Node version the change list raises.

A package manager with a minimum release age may refuse a release that new, or write an exception for it, as pnpm does in `minimumReleaseAgeExclude`. Keep the exception, since CI's install needs it too, and add a user row: it can go once the release is older than the minimum.

Done when `package.json`, the lockfile and `node_modules` all have the target version.

## 5. Apply the change list

Make each apply row's change, with the README section for the key, flag or rule it touches ([Configuration](https://github.com/klink-ing/typesail#configuration), [Generated files](https://github.com/klink-ing/typesail#generated-files), [Lint](https://github.com/klink-ing/typesail#lint)). For a row from init's setup, follow init's step for that item. A row you can't make, because it needs a choice or lands outside the repo, becomes a user row with the reason.

Done when every apply row is made, or is a user row with its reason.

## 6. Regenerate and verify

1. Run the generate script. Fix each error ([Errors and warnings](https://github.com/klink-ing/typesail#errors-and-warnings)) and run it again. An error that no row explains is a change the notes missed: add a row that says where you found it. Fix each warning, or note why it stays.
2. Run the generate script's command with `--check` added.
3. Diff the generated files against step 2's copies. Every difference traces to a row. One that doesn't is a change the notes missed: add its row, and apply step 3's rule for defaults and values typesail stopped writing.
4. Run the lint script. It runs without a config error. Compare typesail's reports to the baseline by rule, and trace each change in a count to a row.
5. Build the project.

Done when generate exits 0, the check passes, every difference in the generated files and the lint counts traces to a row, the lint runs, and the build passes.

## 7. Report

Tell the user:

- the installed version, the target and the dist-tag, and each version whose notes you read, with its pull requests;
- the change list: the rows applied, with the files each changed; the user rows, with what each needs from them; and the none rows;
- what changed in the generated files, and whether they were out of date before the upgrade;
- the lint's typesail reports by rule, before and after;
- the results of generate, the check, the lint and the build, and any warning left, with why.

Done when the report is sent.
