.pragma library

// How many widgets the bar layout puts in its tray section.
function sectionCount(layout) {
  if (!layout || !Array.isArray(layout.tray)) return 0
  return layout.tray.length
}

// Whether the drawer shows the tray section. It opens while the pointer is
// over the widget or the user kept it open, while a widget is dragged along
// the bar or a panel is open from the section, and, unless turned off, while
// a widget in the section reports itself active.
function drawerOpen(state) {
  if (!state) return false
  if (state.hovered === true || state.keptOpen === true) return true
  if (state.dragging === true || state.popoutOpen === true) return true
  return state.showWhileActive === true && state.sectionActive === true
}

// The part of a span from `start`, `length` long along the bar, that a clip
// from `clipStart`, `clipLength` long shows, or null when it shows none of
// it. A gap of up to one pixel counts as touching, so rounding never hides a
// section sitting against the clip's edge.
function shownSpan(clipStart, clipLength, start, length) {
  var from = Math.max(start, clipStart)
  var to = Math.min(start + length, clipStart + clipLength)
  if (to < from) {
    if (from - to > 1) return null
    from = to
  }
  return { start: from, length: to - from }
}
