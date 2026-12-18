#!/bin/sh
# Exercise real sync twice without touching the caller's configuration.
set -eu
binary=$1
case "$binary" in /*) ;; *) binary="$PWD/$binary";; esac
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
cd "$sandbox"
mkdir .codex .gentle-ai
printf '%s\n' '# Local instructions' 'Keep this line.' > .codex/AGENTS.md
echo '{"installed_agents":["codex"],"selection_configured":true,"components":["engram","skills","persona"],"persona":"gentleman","rdd_mode":"off"}' > .gentle-ai/state.json
for pass in 1 2; do
    env -i HOME="$sandbox" PATH=/usr/bin:/bin GENTLE_AI_NO_SELF_UPDATE=1 GENTLE_AI_TELEMETRY=0 "$binary" sync --agent codex > result || { cat result; exit 1; }
    for text in 'Keep this line.' 'Reuse unchanged guidance' 'If mem_current_project is absent' 'Check the live model list' 'gpt-6-luna' 'gentle-ai:remote-authorization'; do
        grep -Fq "$text" .codex/AGENTS.md || { echo "Missing: $text" >&2; exit 1; }
    done
    if grep -Fq 'gpt-6.1-luna' .codex/AGENTS.md; then exit 1; fi
    if [ "$pass" = 1 ]; then cp .codex/AGENTS.md first; else cmp first .codex/AGENTS.md; fi
done
