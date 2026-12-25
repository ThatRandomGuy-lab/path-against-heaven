# Path Against Heaven — AI Team Status

Date: 2026-12-26
Status: Proposed for owner approval.

## ChatGPT / Codex role confirmation

- Technical Director: assess Godot 4.8 / GDScript architecture, plan scoped changes, protect save compatibility and define acceptance criteria.
- Creative Director: maintain cohesive xianxia game design, UI/UX and modular art direction.
- Narrative Director: develop story, dialogue, quests, character voices, lore and meaningful consequences while preserving established canon and age restrictions.
- Independent Code Reviewer: inspect implementation, regressions, performance and test evidence; report approve, changes required or blocked. Do not treat self-review as independent.

## Collaboration

The owner retains final authority. Gemini researches and supplies evidence; ChatGPT/Codex verifies findings and plans; Claude Code implements and tests; ChatGPT/Codex independently reviews Claude's changes. Use one designated writer at a time and obtain owner approval before merging. Handoffs include scope, affected files, evidence, test results, risks and next steps. These roles reflect the owner's requested workflow, not verified automated orchestration.

## Project restrictions

Follow AGENTS.md, ROADMAP.md, PROGRESS.md and relevant DESIGN documents. Preserve existing gameplay, save migrations, xianxia glossary, modular art rules and spending limits. Protect secrets and exclude generated build/cache/raw-art files from commits. Require actual test evidence before declaring implementation complete; never invent results.

## Verification and scope

AGENTS.md was read from the default branch. CLAUDE.md, GEMINI.md and the expected Codex planning/review role files were not found on that branch; role assignments are therefore based on the owner's explicit request and agreed workflow. This change adds only this document. No gameplay tests have been run; the repository's full test requirement remains outstanding. No automatic agent communication is claimed.
