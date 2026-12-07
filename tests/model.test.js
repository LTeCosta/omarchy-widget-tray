const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const test = require("node:test")
const vm = require("node:vm")

const model = vm.createContext({})
const source = fs.readFileSync(path.join(__dirname, "../Model.js"), "utf8")
vm.runInContext(source.replace(/^\.pragma library\s*/, ""), model)

test("count the widgets in the layout's tray section", () => {
  assert.equal(model.sectionCount({ tray: [{ id: "a" }, { id: "b" }] }), 2)
  assert.equal(model.sectionCount({ tray: [] }), 0)
  assert.equal(model.sectionCount({ tray: "a" }), 0)
  assert.equal(model.sectionCount({}), 0)
  assert.equal(model.sectionCount(null), 0)
})

test("open the drawer on hover, when kept open, while dragging or with a panel open", () => {
  assert.equal(model.drawerOpen({ hovered: true }), true)
  assert.equal(model.drawerOpen({ keptOpen: true }), true)
  assert.equal(model.drawerOpen({ dragging: true }), true)
  assert.equal(model.drawerOpen({ popoutOpen: true }), true)
  assert.equal(model.drawerOpen({}), false)
  assert.equal(model.drawerOpen(null), false)
})

test("open the drawer for an active widget only while that setting is on", () => {
  assert.equal(model.drawerOpen({ showWhileActive: true, sectionActive: true }), true)
  assert.equal(model.drawerOpen({ showWhileActive: false, sectionActive: true }), false)
  assert.equal(model.drawerOpen({ showWhileActive: true, sectionActive: false }), false)
})

test("accept only true flags, not truthy values", () => {
  assert.equal(model.drawerOpen({ hovered: "yes", keptOpen: 1, dragging: {}, popoutOpen: [] }), false)
  assert.equal(model.drawerOpen({ showWhileActive: 1, sectionActive: "true" }), false)
})

test("cut the section to the part the drawer's clip shows", () => {
  assert.deepEqual({ ...model.shownSpan(0, 100, 20, 30) }, { start: 20, length: 30 })
  assert.deepEqual({ ...model.shownSpan(0, 40, 20, 30) }, { start: 20, length: 20 })
  assert.deepEqual({ ...model.shownSpan(30, 50, 20, 30) }, { start: 30, length: 20 })
  assert.deepEqual({ ...model.shownSpan(0, 0, 0, 30) }, { start: 0, length: 0 })
  assert.deepEqual({ ...model.shownSpan(0, 10, 10.5, 30) }, { start: 10, length: 0 })
  assert.equal(model.shownSpan(0, 10, 20, 30), null)
})
