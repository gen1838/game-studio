// Permission guard. Claude Code runs this before every file or shell tool call (see .claude/settings.json).
// Subagents that step outside their role are refused. In the main session the owner is asked instead.
import { existsSync, readFileSync, realpathSync } from 'node:fs';
import { basename, dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = realpathSync(resolve(dirname(fileURLToPath(import.meta.url)), '..'));
const readJson = (path, fallback) => (existsSync(join(root, path)) ? JSON.parse(readFileSync(join(root, path), 'utf8')) : fallback);

// Follows links for the part of the path that exists, so a link cannot lead out of scope.
function real(path) {
  return existsSync(path) ? realpathSync(path) : dirname(path) === path ? path : join(real(dirname(path)), basename(path));
}
export function projectPath(path, cwd = root) {
  return relative(root, real(resolve(cwd, path))).replaceAll('\\', '/');
}
export const inside = (path, scopes) => scopes.some((s) => {
  const [p, scope] = [path.toLowerCase(), s.toLowerCase()];
  return scope.endsWith('/') ? p.startsWith(scope) : p === scope || p.startsWith(scope + '/');
});

export function decide(call, roster, state) {
  const main = !call.agent_type;
  const role = roster.roles.find((r) => r.id === (call.agent_type ?? 'producer'));
  const refuse = (reason) => ({ decision: main ? 'ask' : 'deny', reason: `Studio guard: ${reason}` });
  const input = call.tool_input ?? {};
  // Built-in helpers such as Explore may read, but only studio roles may write or run commands.
  const writes = role?.writes ?? [], commands = role?.commands ?? ['git status', 'git diff', 'git log', 'ls'];
  const name = role?.id ?? call.agent_type;

  if (['Read', 'Grep', 'Glob'].includes(call.tool_name)) {
    const path = projectPath(input.file_path ?? input.path ?? '.', call.cwd);
    if (inside(path, ['evaluation/']) || path === 'evaluation' || /evaluation/i.test(`${input.pattern && call.tool_name === 'Glob' ? input.pattern : ''}${input.glob ?? ''}`)) {
      return refuse('the evaluation exercises are hidden from the agents they test.');
    }
    return null;
  }
  if (call.tool_name === 'Bash' || call.tool_name === 'PowerShell') {
    const command = (input.command ?? '').trim();
    if (/[;&|<>`$\n\\]|\.\.|--output|--ext-diff|--no-index/.test(command)) return refuse('run one plain command, with no chaining, redirects or substitutions.');
    const ok = commands.some((c) => command === c || command.startsWith(c.endsWith('/') ? c : c + ' '));
    if (!ok) return refuse(`${name} may only run: ${commands.join(', ')}.`);
    if (/evaluation/i.test(command)) return refuse('the evaluation exercises are hidden from the agents they test.');
    // History and wide diffs would show the hidden exercises too.
    if (!main && /^git log\b/.test(command) && !/^git log( (--oneline|--stat|--name-only|-n \d+|-\d+))*$/.test(command)) return refuse('git log may only list commits, for example "git log --oneline -20".');
    if (!main && /^git diff\b/.test(command) && !/^git diff( (--stat|--name-only|--cached))+$/.test(command) && !/^git diff( --cached)? -- [\w./-]*\w[\w./-]*$/.test(command)) return refuse('name what to compare, for example "git diff -- game/src".');
    return null;
  }
  const target = input.file_path ?? input.notebook_path;
  if (!target) return refuse(`${call.tool_name} did not name a file.`);
  const path = projectPath(target, call.cwd);
  if (path.startsWith('..') || /^[a-z]:/i.test(path)) return refuse('that file is outside the project.');
  // Every role may file its own research for review. Its playbook and lessons stay protected.
  if (role && inside(path, [`knowledge/${role.id}/study/`])) return null;
  if (inside(path, roster.protected)) return refuse(`${path} is protected. Only the studio owner may change it.`);
  if (!inside(path, writes)) return refuse(`${name} may only write to: ${writes.join(', ') || 'nothing'}.`);
  if (role.needs_ticket && !path.startsWith('project/')) {
    const held = Object.values(state.tickets).filter((t) => t.status === 'active' && t.owner === role.id);
    if (!held.length) return refuse(`${name} has no active ticket. Run "node studio/studio.mjs start <ticket>" first.`);
    if (!held.some((t) => inside(path, t.edit_scope))) return refuse(`${path} is outside the ticket scope: ${held.flatMap((t) => t.edit_scope).join(', ')}.`);
  }
  return null;
}

if (process.argv[1] && realpathSync(process.argv[1]) === realpathSync(fileURLToPath(import.meta.url))) {
  try {
    const call = JSON.parse(readFileSync(0, 'utf8'));
    const result = decide(call, readJson('studio/roster.json'), readJson('studio/state/state.json', { tickets: {} }));
    if (result) {
      console.log(JSON.stringify({ hookSpecificOutput: { hookEventName: 'PreToolUse', permissionDecision: result.decision, permissionDecisionReason: result.reason } }));
    }
  } catch (error) {
    // If the guard breaks, block the call.
    console.error('Studio guard could not check this call: ' + error.message);
    process.exit(2);
  }
}
