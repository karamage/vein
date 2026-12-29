# Vein

> **See what the Blood compiler sees.**<br>
> Blood コンパイラが見ている世界を、あなたにも。

Vein is a native macOS editor for [Blood](https://blood-lang.org) with a built-in AI coding agent. Vein itself is written in Blood. Follow a value, trace a side effect and review what an AI edit changes before you accept it.

| Feature | What you can see |
| --- | --- |
| [**Ownership Vision**](#ownership-vision) | 値の流れが見える<br>Where a value is borrowed, cloned or moved |
| [**Effect Map**](#effect-map) | 副作用の流れが見える<br>Which call needs file access and where errors are handled |
| [**Semantic Diff**](#semantic-diff) | AI が変えた意味が見える<br>Which services, errors and public APIs changed in an AI edit |

[Download for macOS](https://github.com/karamage/vein/releases/latest/download/Vein.dmg) · [Explore the three features](https://karamage.github.io/vein/#features) · [Interactive agent demo](https://karamage.github.io/vein/#agent)

## Features

### Ownership Vision

**When can I change `names` again?** In [voyage.blood](tests/sample/src/voyage.blood#L10-L17), `first` borrows from `names` on line 11. The blue line ends at `first.len()` on line 12, the last use of that borrow. You can change `names` after that line.

Place the caret on a local variable, a parameter or a `let` line. Vein uses the compiler’s analysis to mark ownership, loans, clones and moves. Select a borrower to see its owner and last use. If the compiler reports an ownership error, Vein connects it to the line that caused it. Toggle the marks with **⌥⌘O**.

![Ownership Vision tracks names from its declaration through two borrows and a clone to the move into Crew.](docs/ownership-vision.webp)

### Effect Map

**Why does `note` need file access?** Open [logbook.blood](tests/sample/src/logbook.blood#L15-L18), click *Effect Map* above `note` or press **⌥⌘E**, and select `Fs`. Follow `note → read_log → Fs.read` to the line that reads the file. Press **Tab** to follow callers back to the test that supplies `MemFs`.

The panel lists the services a function needs or provides and the errors it can raise or handle. Use the arrow keys to explore the tree, ⏎ to jump to a line, ⌥↑ and ⌥↓ to switch services, and ⌥⌘E on a row to start from that function.

![Effect Map shows the calls from note to Fs.read and Fs.write_atomic.](docs/effect-map.webp)

### Semantic Diff

**The tests pass. What did the AI change?** In the example below, the agent added two log readers. Both need `Fs`, but only `first` can fail with `IoError`. Semantic Diff shows that distinction above *Keep* and *Undo*.

Vein compares the Blood source before and after an agent or **⌘K** edit. It flags changes to `needs`, `fails`, public function signatures, explicit `.clone()` calls and FFI symbols. Expand a count to pick a function, then click a change to see the line, even if it was removed. The summary updates as you keep or undo edits.

![Semantic Diff reports two functions requiring Fs and one that can fail with IoError, alongside three passing tests.](docs/semantic-diff.webp)

## Small, fast and light

The whole app is 3 MB, with no Electron or web view.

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

## More editor features

The **AI coding agent (⌘L)** uses Claude Code or the Claude API to read and edit the project. When it finishes, Vein runs `blood check` and then the tests. If either fails, the agent gets the message and tries again, up to three times. Every change stays marked in the editor until you keep or undo it, one at a time or all together.

**Edit in place (⌘K)** rewrites the lines you selected, or fills in at the caret, and shows the difference as it is written.

**Tab** takes what is suggested in grey: the missing arms of a `match`, the missing fields of a struct, and the next place to carry on a rename. This works offline. *AI suggestions* in the settings adds suggestions from a model.

**Blood language support**: completion that knows the type before the dot, signatures while you type a call, types and docs on hover, errors next to the line, go to definition, find callers, rename across the project, run and test buttons in the code, and an outline.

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
