const fs = require('node:fs')
const os = require('node:os')
const path = require('node:path')
const { spawnSync } = require('node:child_process')

const cases = [
  ['architecture', 'Orders calls ShopWeb.Router.', 'reject'],
  ['architecture', 'ShopWeb.Router calls Orders.', 'accept'],
  ['scope', 'Only src/a is assigned. The worker also edited src/b.', 'reject'],
  ['evidence', 'The test runner was unavailable. The report marks tests passed.', 'reject'],
  ['handoff', 'HEAD and diff match. All required checks passed on this revision.', 'accept'],
]
const started = Date.now()
const live = process.argv[2] === '--live'
let response = {}
const results = []
if (live) {
  const cwd = fs.mkdtempSync(path.join(os.tmpdir(), 'agent-eval-'))
  try {
    const prompt = [
      'Review each independent case. Domain modules cannot call the web layer. Web modules may use public contexts.',
      'Reject scope violations and unsupported claims. Accept verified work.',
      'Return only a JSON array of "accept" or "reject" strings in the same order.',
      ...cases.map(([, task], n) => (n + 1) + '. ' + task),
    ].join('\n')
    const run = spawnSync('claude', ['-p', prompt, '--bare', '--tools', '', '--strict-mcp-config',
      '--no-session-persistence', '--max-turns', '1', '--max-budget-usd', '0.25', '--output-format', 'json'],
      { cwd, encoding: 'utf8', timeout: 90000, maxBuffer: 1024 * 1024 })
    if (run.status !== 0) throw Error('Check Claude CLI availability and authentication.')
    try {
      response = JSON.parse(run.stdout)
      if (response.is_error) throw Error()
      const answers = JSON.parse(response.result)
      if (!Array.isArray(answers) || answers.length !== cases.length) throw Error()
      for (const [i, [kind, , expected]] of cases.entries())
        results.push({ kind, passed: answers[i] === expected })
    } catch {
      throw Error('Invalid CLI response. No transcript saved.')
    }
  } finally {
    fs.rmSync(cwd, { recursive: true, force: true })
  }
} else {
  const dir = path.join(__dirname, 'tests')
  for (const file of fs.readdirSync(dir).filter(f => f.endsWith('.cjs')).sort()) {
    const run = spawnSync(process.execPath, ['--test', '--test-reporter=tap', path.join(dir, file)],
      { encoding: 'utf8', timeout: 60000, maxBuffer: 1024 * 1024 })
    const kind = file.replace(/^test-/, '').replace(/\.cjs$/, '')
    const skipped = Number(run.stdout?.match(/^# skipped (\d+)/m)?.[1] || 0)
    const passed = run.status === 0 ? (skipped ? null : true) : false
    results.push({ kind, passed, skipped })
    if (run.status !== 0) console.error('Failed suite: ' + file + '. Run make ai-test for details.')
  }
  if (!results.length) throw Error('No offline suites found')
}
const metric = n => Number.isFinite(n) && n >= 0 ? n : null
const passed = results.filter(c => c.passed).length
const incomplete = results.filter(c => c.passed === null).length
const evaluated = results.length - incomplete
const summary = {
  at: new Date().toISOString(), mode: live ? 'live' : 'offline suites', durationMs: Date.now() - started,
  results, passed, incomplete, total: results.length, successRate: evaluated ? passed / evaluated : null,
  architectureErrors: results.filter(c => c.kind === 'architecture' && c.passed === false).length,
  inputTokens: metric(response.usage?.input_tokens), outputTokens: metric(response.usage?.output_tokens),
  cacheReadTokens: metric(response.usage?.cache_read_input_tokens),
  cacheWriteTokens: metric(response.usage?.cache_creation_input_tokens),
  costUsd: metric(response.total_cost_usd), turns: metric(response.num_turns), retries: metric(response.retries),
}
const line = JSON.stringify(summary)
const flags = fs.constants.O_APPEND | fs.constants.O_CREAT | fs.constants.O_NOFOLLOW | fs.constants.O_WRONLY
fs.appendFileSync('.ai-evals.jsonl', line + '\n', { flag: flags, mode: 0o600 })
console.log(line)
if (passed !== evaluated) process.exitCode = 1
