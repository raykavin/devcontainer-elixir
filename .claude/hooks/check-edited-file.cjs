// Inspect only the edited file inside the project or a registered Git worktree.
const fs = require('node:fs')
const path = require('node:path')
const { spawnSync } = require('node:child_process')
const skip = () => process.exit(0)
let root, file
try {
  const { cwd, tool_input } = JSON.parse(fs.readFileSync(0, 'utf8'))
  root = fs.realpathSync(process.env.CLAUDE_PROJECT_DIR || process.cwd())
  file = fs.realpathSync(path.resolve(cwd || root, tool_input.file_path))
  const stat = fs.statSync(file)
  if (!stat.isFile() || stat.size > 1024 * 1024) skip()
} catch { skip() }

const options = { encoding: 'utf8', timeout: 8000, maxBuffer: 2 * 1024 * 1024 }
const git = spawnSync('git', ['worktree', 'list', '--porcelain', '-z'], { ...options, cwd: root })
const dirs = (git.stdout || '').split('\0').filter(s => s.startsWith('worktree ')).map(s => s.slice(9))
const tree = [root, ...dirs].filter(d => file.startsWith(d + path.sep)).sort((a, b) => b.length - a.length)[0]
if (!tree) skip()
const rel = path.relative(tree, file)
if (/(^|\/)(\.|vendor\/|node_modules\/|deps\/|target\/|_build\/|dist\/|build\/)/.test(rel)) skip()

function check(tool, args, cwd, input) {
  const result = spawnSync(tool, args, { ...options, cwd, input })
  if (result.error?.code === 'ENOENT') skip()
  if (result.status !== 0) {
    const reason = result.error?.code || result.stderr || result.stdout || 'Check failed'
    console.error(path.basename(tool) + ' · ' + rel + '\n' + reason.split('\n').slice(0, 15).join('\n').slice(0, 1600))
    process.exit(2)
  }
  return result.stdout
}

if (!/\.exs?$/.test(rel)) skip()
check('mix', ['format', '--check-formatted', './' + rel], tree)
