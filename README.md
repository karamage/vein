# Vein: an AI code editor for the Blood programming language

Vein is a native macOS code editor (IDE) for [Blood](https://blood-lang.org), written in Blood itself. Its AI coding agent runs on Claude Code or the Claude API, and the Blood compiler checks its edits before you see them as done.

![Vein, a code editor for the Blood programming language, showing an AI agent's edit with passing compiler checks and tests](docs/vein.png)

## Install on macOS

```sh
git clone https://github.com/karamage/vein.git
cd vein
scripts/app.sh          # builds build/Vein.app
open build/Vein.app     # or: build/vein path/to/project
```

You need macOS on Apple silicon and the `blood` compiler (tested with 0.0.26). The app remembers where the compiler was when you built it. `VEIN_BLOOD` overrides that. Started without a path, it opens the project you had last.

## Features

The **AI coding agent (⌘L)** reads and edits the project. When it finishes, Vein runs `blood check` and then the tests. If either fails, the agent gets the message and tries again, up to three times. Every change stays marked in the editor until you keep or undo it, one at a time or all together.

**Edit in place (⌘K)** rewrites the lines you selected, or fills in at the caret, and shows the difference as it is written.

**Tab** takes what is suggested in grey: the missing arms of a `match`, the missing fields of a struct, and the next place to carry on a rename. This works offline. Setting `ai_tab` to `true` adds suggestions from a model.

**Blood language support**: completion that knows the type before the dot, signatures while you type a call, types and docs on hover, errors next to the line, go to definition, find callers, rename across the project, run and test buttons in the code, and an outline.

**The rest**: file and command palettes, several carets, folding, project search and replace, git changes and commits, a terminal, dark and light themes.

⇧⌘P lists every command with its shortcut.

## AI setup: Claude Code or the Claude API

| `ai_backend` | Uses | Needs |
| --- | --- | --- |
| `claude` (default) | the Claude Code command line | `claude` installed and signed in |
| `api` | the Claude API directly | `ANTHROPIC_API_KEY` in the environment Vein starts from |

Change it with *Switch AI Backend* or in the settings file (⌘,). The API backend uses Claude Opus 5.6, which needs 30-day data retention on your organization, and turns on the API's server-side fallback for refused requests.

With the `claude` backend the agent may read and edit files and run `blood check`, `test`, `lint`, `map`, `show` and `guide`. Claude Code refuses other shell commands, apart from the simple file commands its accept-edits mode allows.

Your code is sent to the model only when you use the agent, ⌘K, an AI command, or `ai_tab`.

## Limits

- `blood fmt` doesn't exist yet, so *Tidy Indentation* only fixes indentation.
- Rename and *replace in project* work on whole words, not on meaning. Check the changes when a name is used for two things.
- One window, one project at a time. ⌘O switches to another.

## Working on Vein

```sh
scripts/test.sh                                   # unit tests and whole sessions, no AI account needed
build/vein PROJECT --script FILE.vein             # plays a session in a hidden window
build/vein PROJECT --shot out.png --size 1440x900 # takes a picture
```

State lives in `App` (`src/model.blood`) and changes without touching the outside world. What it wants done goes into a queue that `src/host.blood` carries out. Painting (`src/paint*.blood`) turns the state into a plain list of rectangles and texts, which `src/main.blood` replays into the window.

## License

[MIT](LICENSE)
