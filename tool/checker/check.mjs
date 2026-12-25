// Luau's own type checker, kept open for the tool: one line of JSON in, one line out.
import { createInterface } from 'node:readline'
import { WasmAnalysis } from './luau_analysis.js'

const luau = new WasmAnalysis('strict', false, [], 300, 1000)

function answer({ define = [], set = [], drop = [], check = [] }) {
  for (const { names, text } of define) luau.addDefinition(names, text, names)
  for (const { module, text, names } of set) luau.setModule(module, text, 'module', names)
  for (const module of drop) luau.deleteModule(module)
  const found = check.length ? luau.checkModules(check) : []
  return found.flatMap(({ name, result: { diagnostics } }) => diagnostics
    .filter(d => d.module === name && d.kind !== 'lint') // not those of the files that it uses
    // Luau's own mistake, for a loop with one name: for i in ipairs(list) do
    .filter(d => !/expects (\d+) arguments, but \1 are specified/.test(d.message))
    .map(({ message, code, location: { begin, end } }) => ({ module: name, line: begin.line + 1,
      column: begin.column, endLine: end.line + 1, endColumn: end.column, message, code })))
}

for await (const line of createInterface({ input: process.stdin })) {
  let said
  try {
    said = { problems: answer(JSON.parse(line)) }
  } catch (e) {
    said = { error: String(e.message ?? e) }
  }
  process.stdout.write(JSON.stringify(said) + '\n')
}
