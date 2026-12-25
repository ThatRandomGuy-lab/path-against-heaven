# PAH-P1-00 — establish a reliable baseline

## Objective
Execute Phase 1 section 1.0 of the existing repository review only.

## References
- Path-Against-Heaven-Claude-Code.md
- Existing root and nested repository instructions, PROGRESS, ROADMAP and DESIGN.

## Scope
- Record branch, revision, Godot version, platform, available test runner and export target.
- Discover the repository's existing test commands and run the relevant baseline suites, then the full baseline where available.
- Distinguish pre-existing failures from new failures. Recheck historical failures only if applicable to the current revision.
- Use disposable test saves; never modify the player's existing saves.
- Report test commands, exit status and reproducibility. If Godot or another dependency is missing, report the blocker; do not silently install it.

## Acceptance criteria
- A reproducible baseline report with exact commands and outcomes.
- Clearly identified pre-existing failures and missing runtime coverage.
- No unrelated changes, no feature implementation, no Phase 2 work.
- Stop and await the owner before selecting another task.
