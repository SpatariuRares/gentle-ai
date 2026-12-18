# Personal Gentle AI build for macOS

Use a clean clone of https://github.com/SpatariuRares/gentle-ai.git at
`~/dev/gentle-ai` with only the fork as origin. Run
`bash ~/dev/gentle-ai/scripts/fork/update.sh` to fetch main, build that
revision, test two isolated Codex syncs and replace the local binary.
Keep `~/.local/bin` first on PATH. The installer leaves real profiles alone.

Run `gentle-ai sync --agent codex --dry-run` before applying changes with
`gentle-ai sync --agent codex`. Sync uses embedded files and does not pull.
Update and upgrade exclude Gentle AI itself. Other tools have their own sources.
Review upstream changes manually before merging them into the fork.
Keep personal data outside Git. Put new managed defaults in the fork and
extend the isolated check before updating. Arbitrary edits inside generated
sections can still be replaced.
