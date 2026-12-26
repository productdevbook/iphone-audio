import { cpSync, rmSync } from 'node:fs'
import { join } from 'node:path'

const output = join(import.meta.dir, '../.output/public')
const dist = join(import.meta.dir, '../dist')

// Pages serves the HTML directly. Leave out Hamur's runtime data and immutable cache rules.
const unused = /^(200\.html|_headers|_redirects|_version\.json|_payloads?\.json|_hamur\/fn|_hamur\/[^/]+\.json)$/
rmSync(dist, { recursive: true, force: true })
cpSync(output, dist, {
  recursive: true,
  filter: (file) => !unused.test(file.slice(output.length + 1)),
})
