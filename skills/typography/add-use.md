# typography add-use

Add a use to a project that already has typesail: ask what the text is for and how big it is, propose a name and steps that fit the system's rules and the project's other uses, write the use into `typography.config.ts`, regenerate, and check the result. Markup stays as it is: moving the text onto the new classes is the user's next step.

## 1. Survey

Find each of these, and note it for the later steps:

- **Config**: `typography.config.ts`, or the file the generate script passes to `--config`. Without one, typesail isn't set up here: stop and offer `init` instead.
- **Commands**: the `package.json` script that runs `typesail generate`, with its out dir, and the same command with `--check`, which CI runs.
- **Uses**: each use's name, purpose, face, offers and the snippets it extends, and each step's font size and leading. The generated `typography.md` has them resolved, one table per use.
- **Prefixes**: the config's `prefix`, which the naming rules in step 3 depend on.

Done when each item has a value, and every existing step is listed with its font size and leading.

## 2. Ask the user

Ask in one message. Where the request already answers a question, put that answer in it for the user to confirm.

- **Purpose**: what the text is and where it appears. It becomes the use's `purpose`, the line `typography.md` prints under the use's name, so ask for one sentence like the other uses' purposes.
- **Sizes**: how many, and each one's font size and leading, or where the text appears now (a component, a page, a design) so the values can come from there.
- **Weights**: the default weight, and any others the text needs ([Weights and faces](https://github.com/klink-ing/typesail#weights-and-faces)).
- **Family and style**: the font family, plus any other type property the text always has, such as italic.

If the answer points at markup, read it and turn its utilities into values, using the Tailwind theme the project's entry CSS defines.

Done when the user has answered, and every size has a font size and a leading.

## 3. Propose the use

Compare the purpose with the existing uses first. If one already covers the text, show the user its classes and ask whether they'll do; carry on only if the user still wants a new use. Then draft:

- **Name**: a short noun for the kind of text, like the existing uses' names, that follows the naming rules in [Uses, sizes and weights](https://github.com/klink-ing/typesail#uses-sizes-and-weights) and isn't taken. When the purpose matches one of the [suggested names](https://github.com/klink-ing/typesail#suggested-names), use that one.
- **Steps**: one per size, numbered as [Styles](https://github.com/klink-ing/typesail#styles) describes, smallest first. Line them up with the use the new text sits closest to, so equal steps are about equal sizes: a quote's 1.25rem size takes `200` when `title-200` is 1.25rem. Name that use in the proposal.
- **Values**: the family the way the other uses set it (a snippet they extend, or `style`), the default weight as `face`, the other weights as `offers`, and each size's font size and leading. Write leading unitless and tracking in `em`, so they scale with the text ([why](https://github.com/klink-ing/typesail#declaring-elements-and-mods)): `text-xl leading-8` becomes `fontSize: "1.25rem", lineHeight: 1.6`. A size that should grow with the viewport or a container takes `fluid()` ([Fluid sizes](https://github.com/klink-ing/typesail#fluid-sizes)).
- **Elements and mods**: element and mod values for this use only where the text needs its tags to look different from elsewhere, such as `<em>` inside text that's already italic ([Declaring elements and mods](https://github.com/klink-ing/typesail#declaring-elements-and-mods)). Raise that case with the user rather than deciding it.

Show the user the use as it will appear in the config, the classes it makes (`type-quote-200`, `type-quote-200-bold`, …), and the use you lined the steps up with. Ask them to approve it or change it, and wait for the answer before writing.

Done when the user has approved the use, with their changes applied.

## 4. Write the config

Add the approved use under `uses`, after the use its steps line up with. Add any snippet or fluid range it names that the config lacks, in their own sections. Leave every other node as it is.

Done when the config holds the approved use, and every snippet and range it names exists.

## 5. Regenerate and check

1. Run the generate script. Fix any error it reports in the new use ([Errors and warnings](https://github.com/klink-ing/typesail#errors-and-warnings)) and run it again. Fix each new warning, or note why it stays.
2. Run the `--check` command.

Done when generate exits 0 and the check passes.

## 6. Report

Tell the user:

- the new use's section of the generated `typography.md`, from its `## <name>` heading to the next heading, quoted as is;
- the files changed: the config and the generated files;
- any warning left from step 5, and why;
- next step: the places from step 2 where the text appears now, to move onto the new classes. Where the markup builds class names from parts, such as `` `type-quote-${size}` ``, [Styles](https://github.com/klink-ing/typesail#styles) says how Tailwind finds them.

Done when the report is sent.
