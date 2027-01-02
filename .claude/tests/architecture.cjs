const fs = require('node:fs')
const { tmpdir } = require('node:os')
const path = require('node:path')
const { test } = require('node:test')
const assert = require('node:assert/strict')
const { spawnSync } = require('node:child_process')

test('architecture checks reject forbidden edges and propagate tool failures', t => {
  const dir = fs.mkdtempSync(path.join(tmpdir(), 'boundaries-'))
  t.after(() => fs.rmSync(dir, { recursive: true, force: true }))
  const script = path.join(__dirname, '../../scripts/sh/architecture.sh')
  fs.writeFileSync(path.join(dir, 'mix'), '#!/bin/sh\nprintf "%s\\n" "$GRAPH"\nexit "$EXIT"\n', { mode: 0o755 })
  function run(graph, status = 0) {
    return spawnSync('sh', [script], { cwd: dir, encoding: 'utf8',
      env: { PATH: dir + ':' + process.env.PATH, GRAPH: graph, EXIT: String(status) } })
  }
  const valid = run("lib/store_web/home.ex\n|-- lib/store/orders.ex (compile)\nlib/store/orders.ex\n`-- lib/store/orders/item.ex")
  assert.equal(valid.status, 0, valid.stderr + valid.stdout)
  for (const graph of ["lib/store/orders.ex\n`-- lib/store_web/login.ex (compile)", "lib/store/cart.ex\n|-- lib/store/orders/item.ex\nlib/store/orders.ex"]) {
    const result = run(graph)
    assert.equal(result.status, 1)
    assert.match(result.stdout + result.stderr, /imports/)
  }
  assert.notEqual(run('', 7).status, 0)
})
