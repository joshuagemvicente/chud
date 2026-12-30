# Chud

A to-do list that drops down from the MacBook notch. Native Swift, no dependencies, macOS 14+.

## Install

Download `Chud.dmg` from the latest release, open it, and drag Chud to Applications.
Needs Apple Silicon. The app isn't notarized, so the first time macOS will block it:
allow it in System Settings → Privacy & Security.

## Build

    make run          build and open the app
    make test         run the tests
    make installer    create build/Chud.dmg
    make icon         redraw the app icon from Scripts/MakeIcon.swift

## Where things are

| Folder | Responsible for | Start with |
| --- | --- | --- |
| `Sources/Chud/App` | Starting the app | `ChudApp.swift` |
| `Sources/Chud/Todos` | The list, and saving it to disk | `TodoStore.swift` |
| `Sources/Chud/Notch` | Finding the notch; opening, closing and sizing the window | `NotchPanel.swift` |
| `Sources/Chud/Views` | Everything you see | `PanelView.swift` |
| `Resources` | Icons and app metadata | |

`Todos` knows nothing about the screen, so it can change without touching the UI, and the other way round.

## What happens when you hover

1. `NotchPanel` notices the pointer and sets `PanelState.isOpen`.
2. `PanelView` sees the change and grows the black shape out of the notch.
3. Clicking or typing calls `TodoStore`, which updates the list and saves it.
4. `PanelView` redraws, and `NotchPanel` resizes to the new height.

Clicking the menu bar icon, or opening Chud again, pins the panel open until it is closed by hand
(the icon again, or Esc).

## Common changes

- Colours, sizes, animation speed: `Views/Theme.swift`
- Light and dark mode: `Views/Appearance.swift` (the choice) and `Views/Theme.swift` (the colours)
- What a row looks like: `Views/TodoRow.swift`
- How quickly it opens and closes: `followPointer` in `Notch/NotchPanel.swift`
- Icons: replace an SVG in `Resources/Icons`. They come from [Dooicons](https://dooicons.vercel.app) (MIT),
  in the Duo Solid style, except `menubar.svg`, which is Chud's own face.

The list is saved in `~/Library/Application Support/Chud/todos.json`.
