# Vein: a fast, lightweight AI code editor for the Blood programming language

Vein is a native macOS code editor (IDE) for [Blood](https://blood-lang.org), written in Blood itself. The whole app is 3 MB, with no Electron and no web view. Its AI coding agent runs on Claude Code or the Claude API, and the Blood compiler checks its edits before you see them as done.

[Website and interactive demo](https://karamage.github.io/vein/) · [Download for macOS](https://github.com/karamage/vein/releases/latest/download/Vein.dmg)

![Vein, a code editor for the Blood programming language, showing an AI agent's edit with passing compiler checks and tests](docs/vein.png)

## Small, fast and light

| | |
| --- | --- |
| **App size** | 3.0 MB, or 1.6 MB zipped |
| **Typing** | 0.3 ms to lay out and paint a keystroke in a 20,000-line file |
| **Scrolling** | 0.03 ms a frame in the same file |
| **Start** | 0.27 s from launch to the first frame |
| **Left open** | 0.1% CPU: when nothing changes, nothing is drawn |
| **Memory** | 95 MB with Vein's own source open, about 58 MB of it the window's Retina buffers |

Measured on an Apple M1 with macOS 26 and a 1440 × 900 window. The typing and scrolling times are Vein's own work, before the GPU's. `scripts/bench.sh` repeats the measurements on your Mac.

The Blood compiler's language server runs as a separate process with memory of its own, about 340 MB for Vein's source.

## Install on macOS

**[Download Vein for macOS](https://github.com/karamage/vein/releases/latest/download/Vein.dmg)**, open the disk image and drag Vein to Applications. It is signed and notarized by Apple.

You need macOS 15 or later on Apple silicon, and the [`blood` compiler](https://blood-lang.org) (tested with 0.0.26). Vein looks for it on your `PATH` and in the usual places, such as `~/.blood/bin`. `VEIN_BLOOD` names another one.

### Build it yourself

```sh
git clone https://github.com/karamage/vein.git
cd vein
scripts/app.sh          # builds build/Vein.app
open build/Vein.app     # or: build/vein path/to/project
```

An app you build remembers where the compiler was. Started without a path, Vein opens the project you had last.

## Features

The **AI coding agent (⌘L)** reads and edits the project. When it finishes, Vein runs `blood check` and then the tests. If either fails, the agent gets the message and tries again, up to three times. Every change stays marked in the editor until you keep or undo it, one at a time or all together.

**Edit in place (⌘K)** rewrites the lines you selected, or fills in at the caret, and shows the difference as it is written.

**Semantic Diff** appears above Keep and Undo when the agent or ⌘K changes a function’s `needs` or `fails`, a public function signature, an explicit `.clone()` call or an FFI symbol. Click a change to see the line, including a line that was removed. If several functions gained the same service, expand the count to pick one. The summary updates as you keep or undo changes.

**Tab** takes what is suggested in grey: the missing arms of a `match`, the missing fields of a struct, and the next place to carry on a rename. This works offline. *AI suggestions* in the settings adds suggestions from a model.

**Blood language support**: completion that knows the type before the dot, signatures while you type a call, types and docs on hover, errors next to the line, go to definition, find callers, rename across the project, run and test buttons in the code, and an outline.

**Ownership Vision (⌥⌘O turns it off and on)** answers why a value can't be changed here. Rest the caret on a local or a parameter, or anywhere on its `let` line, and Vein marks where it is owned, lent, cloned and moved, with a rail along the lines a loan lasts. On a borrower it shows whose value it is and where its last use is. An ownership error is joined to the line it comes from. All of it is what the compiler says about your code; where that isn't certain, Vein makes no claim.

**Effect Map (⌥⌘E)** answers why a function needs a service. Click *Effect Map* above a function that has `needs` or `fails`, and the panel lists what it needs, provides, fails with and handles. Pick `Fs`, and a tree leads call by call to the operation that touches a file; turn it around, and it leads to the callers, up to the `provide` that supplies the layer or the function that handles the error. Every row goes to its line. ↑↓←→ walk the tree, ⏎ goes there, ⇥ turns it around, ⌥↑ and ⌥↓ pick another service, and ⌥⌘E on a row starts over from that function.

**Settings (⌘,, the gear, or *Vein ▸ Settings…* in the menu bar)**: theme, text size, word wrap, Vim mode, Ownership Vision, the AI backend and its models, on one screen. Changes apply at once and are kept in `~/.config/vein/settings.json`, which *Open Settings File* opens.

**Vim mode**: turn it on in the settings, or with *Toggle Vim Mode* in ⇧⌘P. Motions, operators, text objects, counts, registers (`"+` is the clipboard), visual and visual line mode, `.`, `/` and the common `:` commands work in the editor, next to Vein's ⌘ shortcuts. Commands go past the input method, so they work with Japanese input switched on.

**The rest**: file and command palettes, several carets, folding, project search and replace, git changes and commits, a terminal, dark and light themes.

⇧⌘P lists every command with its shortcut.

## AI setup: Claude Code or the Claude API

| `ai_backend` | Uses | Needs |
| --- | --- | --- |
| `claude` (default) | the Claude Code command line | `claude` installed and signed in |
| `api` | the Claude API directly | `ANTHROPIC_API_KEY` in the environment Vein starts from |

Change it in the settings (⌘,) or with *Switch AI Backend*. The API backend uses Claude Opus 5.6, which needs 30-day data retention on your organization, and turns on the API's server-side fallback for refused requests.

With the `claude` backend the agent may read and edit files and run `blood check`, `test`, `lint`, `map`, `show` and `guide`. Claude Code refuses other shell commands, apart from the simple file commands its accept-edits mode allows.

Your code is sent to the model only when you use the agent, ⌘K, an AI command, or *AI suggestions*.

## Limits

- `blood fmt` doesn't exist yet, so *Tidy Indentation* only fixes indentation.
- Rename and *replace in project* work on whole words, not on meaning. Check the changes when a name is used for two things.
- Ownership Vision asks about names from `let` and parameters of top-level functions and tests, not about those from patterns, loops and closure parameters. The file has to be part of the open project and free of errors; if not, Vein says so at the caret. In very long functions it asks about some of the statements only.
- Effect Map reads the files as saved. Who calls whom comes from the compiler; the line of a call is the first in the function that fits its name. Calls inside the libraries aren't followed, and an error passed on with `?` from a `Result` is not traced to its source.
- Semantic Diff compares Blood source within each file. It matches top-level functions and methods by name, so a rename or a move between files can appear as a removal and an addition. It counts explicit clone calls in changed lines and named FFI imports and exports in `extern service` and `@export`. It does not resolve aliases or infer runtime copies.
- Vim mode has no block selection, macros or marks, and `/` and `:s` look for plain text, not patterns.
- One window, one project at a time. ⌘O switches to another.

## Working on Vein

```sh
scripts/test.sh                                   # unit tests and whole sessions, no AI account needed
scripts/bench.sh                                  # size, speed and memory of the built app
build/vein PROJECT --script FILE.vein             # plays a session in a hidden window
build/vein PROJECT --shot out.png --size 1440x900 # takes a picture
NOTARY_PROFILE=vein-notary scripts/release.sh     # signed and notarized dist/Vein-VERSION.dmg
```

State lives in `App` (`src/model.blood`) and changes without touching the outside world. What it wants done goes into a queue that `src/host.blood` carries out. Painting (`src/paint*.blood`) turns the state into a plain list of rectangles and texts, which `src/main.blood` replays into the window.

## License

[MIT](LICENSE)
