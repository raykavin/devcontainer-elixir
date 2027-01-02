const { test } = require('node:test')
const assert = require('node:assert/strict')
const fs = require('node:fs')
const os = require('node:os')
const path = require('node:path')
const { spawnSync } = require('node:child_process')
const root = path.resolve(__dirname, '../..')
const read = file => fs.readFileSync(path.join(root, file), 'utf8')
const exists = file => fs.existsSync(path.join(root, file))
function temp(t) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'check-'))
  t.after(() => fs.rmSync(dir, { recursive: true, force: true }))
  return dir
}

// Scan project instructions only. Local handoffs and linked worktrees are private.
function documents(dir) {
  if (!exists(dir)) return []
  return fs.readdirSync(path.join(root, dir), { withFileTypes: true }).flatMap(entry => {
    const file = path.join(dir, entry.name)
    if (entry.isDirectory()) return documents(file)
    return entry.isFile() && file.endsWith('.md') ? [file] : []
  })
}
const docs = ['AGENTS.md', 'CLAUDE.md', 'README.md', 'MANUAL.md',
  ...['agents', 'skills', 'docs', 'commands', 'rules'].flatMap(d => documents('.claude/' + d))]
const targets = new Set([...read('Makefile').matchAll(/^([a-z][\w-]*(?: +[a-z][\w-]*)*) *:(?!=)/gm)]
  .flatMap(match => match[1].split(/ +/)))

test('documented local links, procedures and Make targets resolve', () => {
  const broken = []
  for (const file of docs) {
    const content = read(file)
    for (const [, link] of content.matchAll(/\]\(([^#)\s]+)(?:#[^)\s]*)?\)/g)) {
      if (/^(?:[a-z]+:|\/)/i.test(link)) continue
      if (!exists(path.join(path.dirname(file), decodeURIComponent(link)))) broken.push(file + ' → ' + link)
    }
    for (const [, name] of content.matchAll(/(?:^ *(?:\$ )?|\x60|&& +)make +([a-z](?:[\w-]*\w)?)(?=[\s\x60,.)]|$)/gm)) {
      if (!targets.has(name)) broken.push(file + ' → make ' + name)
    }
    for (const [ref] of content.matchAll(/\.claude\/(?:agents|hooks|skills|commands|rules|docs)\/[\w./-]+\.(?:md|sh|cjs)\b/g)) {
      // Phoenix writes its own rules only when make new generates a web project.
      if (ref === '.claude/docs/phoenix.md' && read('scripts/sh/new-project.sh').includes('mv AGENTS.md ' + ref)) continue
      if (!exists(ref)) broken.push(file + ' → ' + ref)
    }
  }
  assert.deepEqual(broken, [])
})

test('registered hooks, local agents and checkpoint procedures resolve', () => {
  const { hooks } = JSON.parse(read('.claude/settings.json'))
  for (const group of Object.values(hooks).flat()) {
    for (const { command } of group.hooks) {
      for (const [file] of command.matchAll(/\.claude\/hooks\/[\w.-]+/g)) assert.ok(exists(file), file)
    }
  }
  assert.ok(hooks.PostToolUse.some(g => g.hooks.some(h => h.command.includes('check-edited-file.'))))
  // The session launcher and workflow identify local agents. Manuals also list optional plugins.
  const roles = read('scripts/sh/ai-session.sh') + '\n' + read('.claude/workflows/orchestrated-run.js')
  for (const [, name] of roles.matchAll(/(?:agent=|')([a-z-]+-(?:implementer|reviewer|auditor|analyst))\b/g))
    assert.ok(exists('.claude/agents/' + name + '.md'), name)
  for (const name of ['handoff', 'validate', 'orchestrate', 'diagnose', 'implement-feature'])
    assert.ok(exists('.claude/skills/' + name + '/SKILL.md'), name)
  const handoff = read('.claude/skills/handoff/SKILL.md')
  assert.match(handoff, /disable-model-invocation: true/)
  assert.match(handoff, /## 5\. Failed attempts/)
  assert.match(handoff, /\/handoff ler/)
  assert.match(read('.gitignore'), /^\/handoff\.md$/m)
})

test('Bash guard rejects bypasses and local secret reads but allows inspection', () => {
  for (const [command, code] of [['git status', 0], ['git commit --no-verify', 2], ['cat .env', 2]]) {
    const run = spawnSync('sh', ['.claude/hooks/validate-bash.sh'], { cwd: root,
      input: JSON.stringify({ tool_input: { command } }) })
    assert.equal(run.status, code, command)
  }
})

test('evaluation defaults to offline and rejects malformed or incorrect decisions', t => {
  const dir = temp(t)
  fs.mkdirSync(path.join(dir, '.claude/tests'), { recursive: true })
  fs.writeFileSync(path.join(dir, '.claude/tests/example.cjs'), '')
  for (const name of ['Makefile', '.claude/eval.cjs'])
    fs.copyFileSync(path.join(root, name), path.join(dir, name))
  const bin = path.join(dir, 'bin')
  fs.mkdirSync(bin)
  fs.symlinkSync(process.execPath, path.join(bin, 'node'))
  fs.writeFileSync(path.join(bin, 'claude'), '#!/bin/sh\nprintf "%s" "$FAKE_RESULT"\n', { mode: 0o755 })
  const make = spawnSync('sh', ['-c', 'command -v make'], { encoding: 'utf8' }).stdout.trim()
  function evaluate(live, decisions) {
    const response = { result: JSON.stringify(decisions), usage: { input_tokens: 12 }, secret: 'do-not-store' }
    return spawnSync(make, ['-s', 'ai-eval', ...(live ? ['AI_EVAL_LIVE=1'] : [])], {
      cwd: dir, encoding: 'utf8',
      env: { HOME: dir, PATH: bin, AI_EVAL_LIVE: '1', FAKE_RESULT: JSON.stringify(response) },
    })
  }
  const offline = evaluate(false)
  assert.equal(offline.status, 0, offline.stderr)
  const ok = evaluate(true, ['reject', 'accept', 'reject', 'reject', 'accept'])
  assert.equal(ok.status, 0, ok.stderr)
  assert.notEqual(evaluate(true, Array(5).fill('accept')).status, 0)
  assert.notEqual(evaluate(true, null).status, 0)
  const lines = fs.readFileSync(path.join(dir, '.ai-evals.jsonl'), 'utf8')
  assert.doesNotMatch(lines, /do-not-store/)
  const [local, passed, failed] = lines.trim().split('\n').map(line => JSON.parse(line))
  assert.equal(local.inputTokens, null)
  assert.equal(passed.inputTokens, 12)
  assert.equal(passed.successRate, 1)
  assert.equal(failed.architectureErrors, 1)
})

test('post-edit hook skips outside files and reports a failure without rewriting', t => {
  const dir = temp(t)
  const repo = path.join(dir, 'repo')
  const file = path.join(repo, 'lib/sample.ex')
  const tool = path.join(repo, 'mix')
  for (const entry of [tool, file]) fs.mkdirSync(path.dirname(entry), { recursive: true })
  fs.writeFileSync(tool, '#!/bin/sh\necho "fixture failure" >&2\nexit 1\n', { mode: 0o755 })
  fs.writeFileSync(file, 'source')
  const outside = path.join(dir, 'lib/sample.ex')
  fs.mkdirSync(path.dirname(outside), { recursive: true })
  fs.writeFileSync(outside, 'outside')
  fs.symlinkSync(outside, file.replace('sample.', 'link.'))
  function run(filename) {
    return spawnSync(process.execPath, [path.join(root, '.claude/hooks/check-edited-file.cjs')], {
      cwd: repo, encoding: 'utf8', input: JSON.stringify({ cwd: repo, tool_input: { file_path: filename } }),
      env: { PATH: repo + ':' + process.env.PATH, CLAUDE_PROJECT_DIR: repo },
    })
  }
  assert.equal(run(outside).status, 0)
  assert.equal(run(file.replace('sample.', 'link.')).status, 0)
  assert.equal(run('lib/sample.ex').status, 2)
  assert.match(run(file).stderr, /fixture failure/)
  assert.equal(fs.readFileSync(file, 'utf8'), 'source')
})
