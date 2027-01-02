<p align="center">
  <img src=".github/assets/icon.png" alt="Chud" width="128">
</p>
<h1 align="center">Chud</h1>
<p align="center">A to-do list that drops down from your MacBook's notch.</p>
<p align="center">
  <a href="https://github.com/joshuagemvicente/chud/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/joshuagemvicente/chud?style=flat-square" /></a>
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/github/license/joshuagemvicente/chud?style=flat-square" /></a>
  <img alt="macOS 14 or later" src="https://img.shields.io/badge/macOS-14%2B-blue?style=flat-square" />
  <img alt="Built with Swift" src="https://img.shields.io/badge/Swift-native-orange?style=flat-square" />
</p>

<picture>
  <source srcset=".github/assets/screenshot-dark.png" media="(prefers-color-scheme: dark)">
  <source srcset=".github/assets/screenshot-light.png" media="(prefers-color-scheme: light)">
  <img src=".github/assets/screenshot-light.png" alt="Chud open under the notch, showing four to-dos">
</picture>

---

### Installation

1. Download **Chud.dmg** from the [latest release](https://github.com/joshuagemvicente/chud/releases/latest).
2. Open it and drag Chud to Applications.
3. Open Chud, then move your pointer into the notch.

Chud needs a Mac with Apple Silicon and macOS 14 or later. Without a notch, it drops down from the top centre of the screen.

> [!NOTE]
> Chud isn't notarized, so macOS blocks it the first time. Allow it in System Settings → Privacy & Security.

### Features

- **Out of the way.** Hover over the notch to open your list. Move away and it's gone.
- **Just a list.** Add, edit, check off and delete. No accounts, folders or due dates.
- **Labels.** Group to-dos with your own labels, each with a colour and one of 44 icons.
- **Stays open when you want it.** Click Chud in the menu bar, and click again or press `Esc` to close it.
- **Updates itself.** When a new version is out, click Update under your list. Chud installs it and reopens.
- **Light and dark.** Follows your Mac, or choose one yourself.
- **Private.** Your list stays in files on your Mac. Chud only goes online to check GitHub for a new version, and to download it when you ask.

### Shortcuts

| To | Do this |
| --- | --- |
| Add a to-do | Type it and press `Enter` |
| Edit a to-do | Hover over it and click the pencil |
| Add, edit or delete labels | Hover over a to-do and click the tag |
| Save or cancel an edit | `Enter` or `Esc` |
| See which version you have | Hover over the count, such as "2 left" |
| Close the panel | `Esc` |

### Build from source

You need Xcode.

```bash
git clone https://github.com/joshuagemvicente/chud.git
cd chud
make run
```

| Command | What it does |
| --- | --- |
| `make run` | Builds and opens the app |
| `make test` | Runs the tests |
| `make installer` | Creates `build/Chud.dmg` (needs [uv](https://docs.astral.sh/uv/)) |
| `make icon` | Redraws the app icon |

To find your way around the code, read [how Chud is built](docs/ARCHITECTURE.md).

---

[MIT](LICENSE) · Icons by [Dooicons](https://dooicons.vercel.app) ([MIT](Resources/Icons/LICENSE))
