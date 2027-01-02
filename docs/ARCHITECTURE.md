# How Chud is built

Native Swift (AppKit and SwiftUI), with no dependencies.

## Where things are

| Folder | Responsible for | Start with |
| --- | --- | --- |
| `Sources/Chud/App` | Starting the app, and checking for updates | `ChudApp.swift` |
| `Sources/Chud/Todos` | The list, and saving it to disk | `TodoStore.swift` |
| `Sources/Chud/Label` | What a label is, and its colours | `Label.swift` |
| `Sources/Chud/Notch` | Finding the notch; opening, closing and sizing the window | `NotchPanel.swift` |
| `Sources/Chud/Views` | Everything you see | `PanelView.swift` |
| `Resources` | Icons and app metadata | |

`Todos` knows nothing about the screen, so it can change without touching the UI, and the other way round.

## What happens when you hover

1. `NotchPanel` notices the pointer and sets `PanelState.isOpen`.
2. `PanelView` sees the change and grows the panel out of the notch.
3. Clicking or typing calls `TodoStore`, which updates the list and saves it.
4. `PanelView` redraws, and `NotchPanel` resizes to the new height.

Clicking the menu bar icon, or opening Chud again, pins the panel open until it is closed by hand
(the icon again, or Esc).

## Common changes

- Colours, sizes, animation speed: `Views/Theme.swift`
- Light and dark mode: `Views/Appearance.swift` (the choice) and `Views/Theme.swift` (the colours)
- What a row looks like: `Views/TodoRow.swift`
- Making, editing and choosing labels: `Views/LabelPicker.swift`
- Colours a label can have: `Label/LabelColor.swift` and `Views/LabelChip.swift`
- Icons a label can have: add an SVG to `Resources/Icons/Todo` and its name to `Todos/TodoIcon.swift`
- Where and how often it checks for updates: `App/UpdateChecker.swift`. It compares the latest GitHub release's tag
  with the version in `Resources/Info.plist`, so raise that version before each release.
- Installing an update: `App/UpdateInstaller.swift`. It uses `Chud.dmg` from the latest release, so every release needs
  that file, under that name.
- How quickly it opens and closes: `followPointer` in `Notch/NotchPanel.swift`
- Icons: replace an SVG in `Resources/Icons`. They come from [Dooicons](https://dooicons.vercel.app) (MIT),
  in the Duo Solid style, except `menubar.svg`, which is Chud's own face.

The list is saved in `~/Library/Application Support/Chud/todos.json`, and the labels in `labels.json` beside it.
