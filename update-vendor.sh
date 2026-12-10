#!/usr/bin/env bash
# Pull upstream changes into every vendored skill set (git subtree), move the
# vendor/typesail submodule to typesail's latest main, then refresh SKILLS.md
# (new upstream skills appear unticked) and reinstall.
# Commit or stash local work first.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
pull() { git subtree pull --prefix="vendor/$1" "$2" main --squash -m "Update vendor/$1 from upstream"; }
pull mattpocock https://github.com/mattpocock/skills.git
pull t3dotgg    https://github.com/t3dotgg/tstack.git
# typesail squash-merges, so pin only commits on its main (.gitmodules tracks main);
# a PR branch's commits are gone once it merges. Commit the new pin before
# ./install.sh, which checks the submodule out at the committed pin.
git submodule update --init --remote vendor/typesail
git add vendor/typesail
git diff --cached --quiet -- vendor/typesail ||
  git commit -m "Update vendor/typesail from upstream" -- vendor/typesail
./install.sh
