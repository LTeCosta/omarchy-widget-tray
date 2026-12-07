# Widget tray

A tray drawer for Omarchy bar widgets alone. Widgets placed in the bar's
`tray` section show in a drawer that slides out of a chevron while the
pointer is over it, the way the system tray's drawer does, without any app
icons. This lets the section sit in a place of its own, such as beside the
clock, apart from the system tray.

- The drawer opens on hover and closes when the pointer leaves.
- Left-click the chevron to keep the drawer open; click again to let it hide.
- It stays open while a widget is dragged along the bar, so the section can
  take the drop, and while a panel is open from one of its widgets.
- With **Show while active** on (the default), it stays open while a widget
  in it reports itself active through an `active` property on its root, such
  as a screen recorder that is recording.

## Install

```sh
omarchy plugin add https://github.com/LTeCosta/omarchy-widget-tray.git
omarchy bar put io.github.ltecosta.widget-tray --section centerBegin
```

The bar draws its tray section in one widget only. If the system tray, or a
clone of it, is on the same bar, it hosts the section too; remove it from the
bar or use a clone that can turn hosting off.

Put widgets in the section by dragging them onto the open drawer, or list
them under `bar.layout.tray` in `~/.config/omarchy/shell.json`:

```json
"tray": [
  { "id": "io.github.ltecosta.screen-recorder" }
]
```

## Settings

| Key | Default | Meaning |
| --- | --- | --- |
| `showWhileActive` | `true` | Keep the drawer open while a widget in it reports itself active. |

## Development

`scripts/check` validates the manifest, runs the Node tests in `tests/` and
parses the QML with `qmllint`.
