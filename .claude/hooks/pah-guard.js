// Enforces the pah-* agents' limits in Claude Code (port of the `permissions:` blocks in .opencode/agents/).
// Usage (PreToolUse hook): node pah-guard.js <default-role>
const fs = require('fs');
const path = require('path');

let input;
try {
  input = JSON.parse(fs.readFileSync(0, 'utf8'));
} catch (e) {
  console.error('pah-guard: could not read the hook input: ' + e.message);
  process.exit(2);
}

// The lead's hooks may also fire for calls made by its executor, so trust agent_type first.
const role = /^pah-/.test(input.agent_type || '') ? input.agent_type : process.argv[2];
const args = input.tool_input || {};

function decide(permissionDecision, permissionDecisionReason) {
  console.log(JSON.stringify({
    hookSpecificOutput: { hookEventName: 'PreToolUse', permissionDecision, permissionDecisionReason },
  }));
  process.exit(0);
}

// Path relative to its checkout of this repo (main folder or a worktree); null if outside.
function repoPath(file) {
  const full = path.resolve(input.cwd || process.cwd(), file);
  for (let dir = path.dirname(full); ; dir = path.dirname(dir)) {
    if (fs.existsSync(path.join(dir, '.opencode/agents/pah-orchestrator.md'))) {
      return path.relative(dir, full).replace(/\\/g, '/').toLowerCase();
    }
    if (dir === path.dirname(dir)) return null;
  }
}

const file = args.file_path || args.notebook_path;
if (file) {
  const rel = repoPath(file);
  const isPlan = rel !== null && (/^design\//.test(rel) || rel === 'roadmap.md' || rel === 'progress.md');
  const isInk = rel !== null && /^project\/ink\//.test(rel);
  if (role === 'pah-orchestrator' && !isPlan && !isInk) {
    decide('deny', 'The lead edits only DESIGN/, ROADMAP.md, PROGRESS.md and project/ink/. Send this to pah-executor.');
  }
  if (role === 'pah-executor' && isPlan) {
    decide('deny', 'DESIGN/, ROADMAP.md and PROGRESS.md belong to the lead. Put the change in your report.');
  }
}

const command = args.command || '';
if (role === 'pah-executor' && /\bgit(\.exe)?(\s+-\S+(\s+\S+)?)*?\s+(commit|push)\b/.test(command)) {
  decide('deny', 'The executor never commits or pushes. The lead commits after its final review.');
}
if (/civitai_gen\.py["']?\s+run\b/.test(command)) {
  decide('ask', 'This generates art and costs Buzz. Approve only if you have seen the dry-run cost.');
}
