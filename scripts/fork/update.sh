#!/bin/bash
# Install only tested, fast-forward revisions from the personal fork.
set -euo pipefail
repo=https://github.com/SpatariuRares/gentle-ai.git
cd "$HOME/dev/gentle-ai"
[[ $(git remote) == origin && $(git remote get-url origin) == "$repo" &&
   $(git remote get-url --push origin) == "$repo" &&
   $(git branch --show-current) == main && -z $(git status --porcelain) ]] || {
    echo 'Expected a clean main branch with only the personal fork as origin.' >&2
    exit 1
}
git -c http.followRedirects=false fetch --no-tags --no-recurse-submodules origin refs/heads/main:refs/remotes/origin/main
revision=$(git rev-parse refs/remotes/origin/main)
git merge-base --is-ancestor HEAD "$revision" || { echo 'Refusing divergent history.' >&2; exit 1; }
mkdir -p "$HOME/.local/bin"
stage=$(mktemp -d "$HOME/.local/bin/.gentle-build.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
git archive "$revision" | tar -xf - -C "$stage"
(
    cd "$stage"
    export GOWORK=off GOTOOLCHAIN=local
    go build -mod=readonly -trimpath -ldflags "-X main.version=5.3.1-fork.${revision:0:12}" -o gentle-ai ./cmd/gentle-ai
    sh scripts/fork/check.sh "$stage/gentle-ai"
)
git merge --ff-only "$revision"
mv -f "$stage/gentle-ai" "$HOME/.local/bin/gentle-ai"
"$HOME/.local/bin/gentle-ai" version
