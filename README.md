<div align="center">
  <img src="assets/icon.png" alt="Vein logo" width="120" height="120">

  <h1>Vein</h1>

  <h3>See what the Blood compiler sees.</h3>
  <p>A native macOS editor for <a href="https://blood-lang.org">Blood</a> with a built-in AI coding agent — written in Blood itself. Follow values across borrows and moves, trace side effects call by call, and review what an AI edit semantically changed before you accept it.</p>

  <p>
    <a href="https://github.com/karamage/vein/releases/latest/download/Vein.dmg"><strong>Download for macOS</strong></a> ·
    <a href="https://karamage.github.io/vein/#features">Explore the three features</a> ·
    <a href="https://karamage.github.io/vein/#agent">Interactive agent demo</a> ·
    <a href="README.ja.md">日本語</a>
  </p>
  <p>
    <img src="https://img.shields.io/badge/macOS-15%2B_(Apple_silicon)-000000?logo=apple&logoColor=white" alt="macOS 15+ Apple silicon">
    <img src="https://img.shields.io/badge/Written_in-Blood-C83232" alt="Written in Blood">
    <img src="https://img.shields.io/badge/App_Size-3.0_MB-2ea44f" alt="App Size 3.0 MB">
    <img src="https://img.shields.io/badge/Claude_Code_%2F_API-optional-555555" alt="Claude Code or API optional">
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="MIT License"></a>
  </p>

  <p><a href="https://karamage.github.io/vein/">Website</a> · <a href="https://github.com/karamage/vein/releases/latest">Releases</a></p>

  <p>⭐ <strong>If Vein helps you read, write, or review Blood code faster, a star helps other engineers find it.</strong><br>
  Follow <a href="https://x.com/kara_mage">@kara_mage</a> on X for updates and early access to new tools.</p>
</div>

<p align="center">
  <a href="https://karamage.github.io/vein/">
    <img src="docs/social.jpg" alt="Vein — See what the Blood compiler sees. Ownership Vision, Effect Map, and Semantic Diff." width="960">
  </a>
</p>

> [!NOTE]
> Vein is an independent open-source project and is not affiliated with, endorsed by, or sponsored by Anthropic. Claude is a trademark of Anthropic, PBC.

## 🌟 Overview

[Blood](https://blood-lang.org) is a statically typed systems language with ownership and an explicit effect system (`needs` for services, `fails` for typed errors). In a typical editor, those guarantees stay hidden behind compiler error messages — and when an AI agent edits your codebase, passing tests alone do not tell you whether a function quietly started needing file access, raising a new error, cloning data, or changing a public API.

**Vein** brings the compiler's own understanding directly into a **3.0 MB native macOS editor** (no Electron, no web view), written in Blood itself:

| Feature | What you can see |
| --- | --- |
| [**Ownership Vision**](#1-ownership-vision) | Where a value is owned, borrowed, cloned or moved — and when a borrow ends |
| [**Effect Map**](#2-effect-map) | Which call needs file access or another service, and where errors are raised or handled |
| [**Semantic Diff**](#3-semantic-diff) | Which `needs`, `fails`, public APIs, `.clone()` calls and FFI symbols changed in an AI edit |
| [**Compiler-Verified Agent (`⌘L` / `⌘K`)**](#4-ai-coding-agent-and-inline-edit) | Edits checked automatically with `blood check` and `blood test`, kept in inline review until you Keep or Undo |

## 🆚 How it differs

| | Vein | General-purpose editors (VS Code / Cursor) | CLI coding agents alone |
| --- | --- | --- | --- |
| Ownership & borrows | **Ownership Vision** draws live owner, borrow, clone and move rails from compiler analysis | Diagnostics appear only after you hit a compile error | No inline visual trace while reading code |
| Side effects & errors | **Effect Map** traces `needs`, `provide`, `fails` and error handlers down to calls and up to callers | Text search across files to guess where an effect originates | Requires asking the agent or reading call chains by hand |
| Reviewing AI edits | **Semantic Diff** flags changed effects, errors, public signatures, `.clone()` and FFI right above *Keep / Undo* | Line-by-line text diffs only; semantic impact is easy to miss | Terminal diffs with no interactive per-hunk review in the editor |
| Compiler verification loop | Runs `blood check` and `blood test` automatically after agent edits, feeding errors back up to 3 times | Manual setup or ad-hoc prompts | Depends on agent instructions and manual verification |
| Footprint & responsiveness | **3.0 MB** native Blood app, 0.27 s launch, 0.3 ms/keystroke in 20,000 lines, 0.1% idle CPU | Hundreds of MB to GB of RAM (Electron / Chromium) | Lightweight CLI, but no visual editing, outline or hover |

<sub>The other columns describe typical workflows; individual setups differ.</sub>

## 📋 Table of Contents

- [🌟 Overview](#-overview)
- [🆚 How it differs](#-how-it-differs)
- [✨ Features](#-features)
  - [1. Ownership Vision](#1-ownership-vision)
  - [2. Effect Map](#2-effect-map)
  - [3. Semantic Diff](#3-semantic-diff)
  - [4. AI Coding Agent and Inline Edit](#4-ai-coding-agent-and-inline-edit)
  - [5. Offline Tab Completion & Blood Language Support](#5-offline-tab-completion--blood-language-support)
  - [6. Vim Mode, Settings & Everyday Editing](#6-vim-mode-settings--everyday-editing)
- [⚡ Small, fast and light](#-small-fast-and-light)
- [🚀 Install on macOS](#-install-on-macos)
  - [Build it yourself](#build-it-yourself)
- [📖 Usage](#-usage)
  - [Quick walkthrough with the bundled sample](#quick-walkthrough-with-the-bundled-sample)
  - [Keyboard shortcuts](#keyboard-shortcuts)
  - [Settings & environment variables](#settings--environment-variables)
  - [CLI & headless scripting](#cli--headless-scripting)
- [AI setup: Claude Code or the Claude API](#ai-setup-claude-code-or-the-claude-api)
- [🏗 How it works](#-how-it-works)
- [🔒 Security & privacy](#-security--privacy)
- [🚧 Limits](#-limits)
- [🛠 Working on Vein](#-working-on-vein)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)
- [🙏 Acknowledgments](#-acknowledgments)

## ✨ Features

<a id="ownership-vision"></a>
### 1. Ownership Vision

**When can I change `names` again?** In [voyage.blood](tests/sample/src/voyage.blood#L10-L17), `first` borrows from `names` on line 11. The blue line ends at `first.len()` on line 12, the last use of that borrow. You can change `names` after that line.

- **Compiler-backed value tracking**: place the caret on a local variable, a parameter or a `let` line. Vein queries the Blood compiler’s analysis to mark ownership (`● owned`), loans (`├ lent to`), last uses (`└ last use`), explicit copies (`◆ cloned`) and moves (`→ moved`).
- **Reverse lookup from borrowers**: select a borrowing variable (or a borrowed parameter) to see who owns it and where its borrow ends.
- **Error-linked diagnostics**: when the compiler reports an ownership error, Vein connects it directly to the line that moved or borrowed the value.
- **Instant toggle**: press **⌥⌘O** (or change *Ownership Vision* in Settings) to show or hide the marks at any time.

<p align="center">
  <img src="docs/ownership-vision.webp" alt="Ownership Vision tracks names from its declaration through two borrows and a clone to the move into Crew." width="880">
  <br>
  <sub>Ownership Vision — tracks <code>names</code> in <code>voyage.blood</code> from its declaration through two borrows and a clone to the move into <code>Crew</code>.</sub>
</p>

<a id="effect-map"></a>
### 2. Effect Map

**Why does `note` need file access?** Open [logbook.blood](tests/sample/src/logbook.blood#L15-L18), click *Effect Map* above `note` or press **⌥⌘E**, and select `Fs`. Follow `note → read_log → Fs.read` to the line that reads the file. Press **Tab** to switch direction and follow callers back up to the test that supplies `MemFs`.

- **Services and errors in one panel**: lists every service a function `needs` or `provides`, and every error it `fails` with or `handles`.
- **Two-way exploration**: trace *Why it is needed* (downward through calls to concrete service operations and `fail` sites) or *Who it reaches* (upward through callers to `provide` layers and error handlers).
- **Keyboard-first navigation**: use arrow keys to walk the tree, **⏎** to jump to a call line, **⌥↑** / **⌥↓** to switch services or errors, **Tab** to flip direction, and **⌥⌘E** on any row to re-root the map at that function.

<p align="center">
  <img src="docs/effect-map.webp" alt="Effect Map shows the calls from note to Fs.read and Fs.write_atomic." width="880">
  <br>
  <sub>Effect Map — traces file access from <code>note</code> in <code>logbook.blood</code> down to <code>Fs.read</code> and <code>Fs.write_atomic</code>, or flips upward with Tab to see where <code>MemFs</code> is provided.</sub>
</p>

<a id="semantic-diff"></a>
### 3. Semantic Diff

**The tests pass. What did the AI change?** In the example below, the agent added two log readers. Both need `Fs`, but only `first` can fail with `IoError`. Semantic Diff highlights that distinction right above *Keep* and *Undo*.

- **Beyond text diffs**: compares the Blood source before and after an agent (**⌘L**) or inline (**⌘K**) edit across every modified file, even tabs you have not opened yet.
- **Six semantic signals**: flags added, changed or removed `needs` services, `fails` errors, public function signatures, types that became or stopped being `@sealed`, explicit `.clone()` calls in changed hunks, and named FFI imports/exports (`extern service` and `@export`).
- **Interactive jump & live updates**: expand a grouped count to pick a function, click any item to jump straight to the line (including removed lines), and watch the summary recalculate as you keep or undo individual hunks.

<p align="center">
  <img src="docs/semantic-diff.webp" alt="Semantic Diff reports two functions requiring Fs and one that can fail with IoError, alongside three passing tests." width="880">
  <br>
  <sub>Semantic Diff — surfaces two new functions needing <code>Fs</code> and one that can fail with <code>IoError</code> right above Keep / Undo, alongside three passing tests.</sub>
</p>

### 4. AI Coding Agent and Inline Edit

- **Built-in AI coding agent (`⌘L`)**: works in edit mode or read-only Q&A mode using either **Claude Code** or the **Claude API**. Attach the current selection with **⇧⌘A** or run targeted commands like *Fix Problem with AI* (**⇧⌘.**), *Explain Selection*, *Write Tests for Selection*, or *Write Commit Message with AI*.
- **Automatic compiler & test verification**: once the agent finishes editing, Vein runs `blood check` and `blood test`. If either fails, the exact compiler diagnostics or failing test details are handed back to the agent automatically, up to **3 rounds**.
- **Safe inline review & full rollback**: every modified file is snapshotted before the agent runs and stays highlighted with per-hunk *Keep* / *Undo* controls (**⌘⏎** to accept all, **⌘⌫** to reject all, or *Restore Files from Before the Last Agent Run* at any time).
- **Edit in place (`⌘K`)**: select lines — or place the caret to generate new code — describe the change, watch the diff stream in place, and inspect its Semantic Diff before accepting.

<p align="center">
  <img src="docs/vein.png" alt="Vein editor with the AI coding agent adding Vec2.unit, automatically fixing a compiler refusal, passing 3 tests, and awaiting Keep or Undo." width="880">
  <br>
  <sub>Compiler-verified agent loop — Claude adds <code>Vec2.unit</code>, Vein catches the compiler refusal, Claude fixes <code>len</code> → <code>length</code>, all 3 tests pass, and the edit waits for Keep / Undo.</sub>
</p>

### 5. Offline Tab Completion & Blood Language Support

- **Instant offline Tab suggestions**: press **Tab** to accept grey ghost text computed locally with zero network calls — missing arms of a `match`, missing fields of a struct literal, and the next site to carry on an edit or rename. Enable *AI suggestions* in Settings to layer model completions on top.
- **Blood-aware Tab**: Tab also offers the code Blood asks for next. Where there is more than one way, the choices stand beside the line: **⇧Tab** goes to the next one, a click picks one, **Esc** puts them away.

  | While you are… | Tab offers |
  | :--- | :--- |
  | calling a function that `fails` | `?`, a default with `??`, or a `try … catch` around the call |
  | writing a `catch` | arms for the errors and variants it doesn't handle yet |
  | using a service the function doesn't declare | the service in the function's `needs` (and errors passed on with `?` in its `fails`) |
  | holding a `linear` value | a `defer` that gives it back, when Vein can tell which function does |
  | starting an `impl` of a trait | the methods still missing |
  | storing a borrowed value in a field that owns | `.to_owned()`, `.to_vec()` or `.clone()`, by type |
  | writing `@derive(` | the derives this type can have, in the completion list |
  | writing `@` above a type | `derive` and `sealed`, where they fit, in the completion list |
- **Derive Peek (`⌥⌘P`)**: click `@derive` to read the code the compiler generates for a type right below it. Open only the implementations you want, copy one, and close it to return to where you were. After an unsaved edit it says that it shows the file as saved.
- **Clone Lens (`⌥⌘C`)**: see where values are copied and where they are only borrowed — `◆ explicit copy`, `◆ may copy` for calls such as `Vec.get`, `○ borrows`, and `◇ plain copy` for numbers and other values that own no memory. The *Copies* panel lists the copies made in loops. Where the compiler accepts the code without the copy, one click takes it out or puts a borrow in its place. Off until you turn it on.
- **Failure Replay (`⌥⌘R` / `⌥⌘T`)**: click *Fuzz* above a test that takes `(seed: u64, mut t: std.Tape)`, and Vein searches for an input it fails on. The *Tests* panel keeps that input, made smaller by the compiler, also after a restart.
  - *Replay* runs the test on exactly that input again. After a fix it says whether this input passes, which isn't the same as the whole test passing.
  - *Trace* follows the failing run line by line. The panel lists the lines that ran with their values, and the values also appear next to the code. This also works for failing tests without an input.
  - *Keep as Test* writes a test with the input fixed below the original, and *Fix with AI* hands the agent the reason, the input, the command that runs it again, and the traced lines.
- **Test Playground (`⌥⌘G`)**: click *Try* above a function to call it with services that aren't real. Vein reads what the function `needs` and offers the test layers that fit, such as `MemFs`, `Clock.Fixed`, `Env.Test` or `Log.Sim`, along with your own.
  - Fill in the arguments, write the files and environment variables it should find, and untick one to see what happens when it is missing.
  - *Run* shows the value or the failure, what was printed and logged, `mut` arguments afterwards, and the files that were changed. *Expect This* next to a file or a log entry makes it a check. It works on a temporary copy of the project and includes unsaved edits.
  - Under *Should Hold*, Vein suggests a check from what just happened. Change it or add your own, such as `result == 1` or `fails std.sys.IoError { kind: .NotFound, .. }`. *Save as Test* writes a test with `provide` below the function.
- **Full Blood language support**:
  - Type-aware dot completion derived from the compiler’s symbol map (`blood map`)
  - Signature help while typing calls, plus types and docs on hover (**⌃K**)
  - Inline compiler diagnostics next to lines (**F8** / **⇧F8** to step through problems)
  - Go to definition (**F12**), find callers (**⇧F12**), navigation history (**⌃-** / **⌃⇧-**), project-wide rename (**F2**), outline view, and inline *Run* / *Test* code lenses (**⌘R**, **⌘U**, **⌥⌘U**)

### 6. Vim Mode, Settings & Everyday Editing

- **First-class Vim mode**: enable in Settings or via *Toggle Vim Mode* in **⇧⌘P**. Supports normal, insert, visual and visual line modes, motions, operators (`d`, `c`, `y`, `<`, `>`, `gu`, `gU`, `g~`, `gc`), text objects (`iw`/`aw`, quotes, brackets, paragraphs), counts, registers (`"+` for system clipboard), `.` repeat, `/` and `?` search, folds (`za`/`zo`/`zc`/`zM`/`zR`), jump list (`⌃O`/`⌃I`), and common `:` commands alongside Vein’s `⌘` shortcuts. Normal/visual commands bypass the macOS IME so they work smoothly even with Japanese input enabled.
- **One-screen Settings (`⌘,`)**: adjust theme (Dark / Light), text size, font family (a monospace `.ttf/.ttc` path or family name, or empty for system mono), word wrap, Vim mode, Ownership Vision, Clone Lens, AI backend, model, agent verification, and AI suggestions with instant live apply. Stored as plain JSON in `~/.config/vein/settings.json` (*Open Settings File* opens it directly).
- **Complete native workbench**: file management by right-click in the sidebar (new file or folder, rename, move to Trash, copy path, reveal in Finder), fuzzy file palette (**⌘P**), command palette (**⇧⌘P**), symbol search in file (**⇧⌘O**) and project (**⌘T**), multiple carets (**⌥⌘↑/↓**, **⌘D**, **⇧⌘L**), code folding (**⌥⌘[** / **⌥⌘]**), project search & replace (**⇧⌘F**), Git changes / diff comparison / staging / commits (**⌃⇧G**), and a built-in PTY terminal (**⌃`**).

## ⚡ Small, fast and light

The whole app is **3.0 MB**, with no Electron and no web view.

| Metric | Result |
| --- | --- |
| **App size** | 3.0 MB (1.6 MB zipped) |
| **Typing** | 0.3 ms to lay out and paint a keystroke in a 20,000-line file |
| **Scrolling** | 0.03 ms per frame in the same 20,000-line file |
| **Cold start** | 0.27 s from launch to the first frame |
| **Idle** | 0.1% CPU — when nothing changes, nothing is drawn |
| **Memory** | 95 MB with Vein's own source open (~58 MB of it is the window's Retina buffers) |

Measured on an Apple M1 with macOS 26 in a 1440 × 900 window. Typing and scrolling measurements cover Vein's own layout and display-list work before GPU submission. Run `scripts/bench.sh` to repeat the measurements on your Mac.

The Blood compiler's language server (`blood lsp`) runs as a separate process with its own memory footprint (~340 MB when Vein's own source is open).

## 🚀 Install on macOS

### Download release (recommended)

**[Download Vein for macOS (`Vein.dmg`)](https://github.com/karamage/vein/releases/latest/download/Vein.dmg)**, open the disk image, and drag **Vein** into **Applications**. Release builds are signed with a Developer ID and notarized by Apple, so they open without Gatekeeper warnings.

### Prerequisites

- **macOS 15 or later** on **Apple silicon**
- **[`blood` compiler](https://blood-lang.org)** (tested with `0.0.30`) — Vein finds it on `PATH` and in common locations such as `~/.blood/bin`, `~/.local/bin`, `/opt/homebrew/bin`, or `.toolchain/blood`. Set `VEIN_BLOOD` to point to a specific binary.
- **[Claude Code](https://claude.com/claude-code)** (`claude`) or **`ANTHROPIC_API_KEY`** — *optional*; only needed if you use the AI coding agent, `⌘K`, AI commands, or *AI suggestions*.

### Build it yourself

```sh
git clone https://github.com/karamage/vein.git
cd vein
scripts/app.sh          # builds build/Vein.app (size-optimized with --opt z --lto thin)
open build/Vein.app     # or launch directly: build/vein path/to/project
```

- `package.blood` pins the compiler that builds Vein to `0.0.30`.
- Pass `--dev` (`scripts/app.sh --dev`) for faster debug builds during development.
- An app built locally embeds the compiler path (`VEIN_BLOOD`) in its `Info.plist` so launching from Finder or the Dock works without extra shell setup.
- Started without a path, Vein reopens the project you had open last.

> [!IMPORTANT]
> Locally built `.app` bundles are ad-hoc signed. If macOS prompts on first launch, allow it in **System Settings → Privacy & Security → Open Anyway**, or run `build/vein path/to/project` directly from the terminal.

## 📖 Usage

```
Open a Blood project → Trace values (⌥⌘O) & effects (⌥⌘E) → Ask agent (⌘L) or edit inline (⌘K) → Review Semantic Diff → Keep or Undo
```

### Quick walkthrough with the bundled sample

Vein ships with a small Blood sample project (`tests/sample`, **Orbit**) so you can try all three compiler-powered views right away:

```sh
build/vein tests/sample
# or open the tests/sample folder from Vein via ⌘O
```

1. **Try Ownership Vision**: open [tests/sample/src/voyage.blood](tests/sample/src/voyage.blood#L10-L17) and place the caret on `names` on line 10. Follow its lifecycle from `● owned` through `├ lent to 'first'` and `◆ cloned` to `→ moved` into `Crew`.
2. **Try Effect Map**: open [tests/sample/src/logbook.blood](tests/sample/src/logbook.blood#L15-L18), click *Effect Map* above `note` (or press **⌥⌘E**), pick `Fs`, and step through `note → append / read_log → Fs.read / Fs.write_atomic`. Press **Tab** to trace callers back up to the test that supplies `MemFs`.
3. **Try the verified AI agent & Semantic Diff**: open [tests/sample/src/vec2.blood](tests/sample/src/vec2.blood), press **⌘L**, and ask *"Add a unit method to Vec2"*. Watch Vein run `blood check` and `blood test`, surface any new public APIs or effects in Semantic Diff, and let you *Keep* (**⌘⏎**) or *Undo* (**⌘⌫**).

> [!TIP]
> Press **⇧⌘P** at any time to browse every command together with its keyboard shortcut.

### Keyboard shortcuts

| Action | Shortcut | Action | Shortcut |
| --- | --- | --- | --- |
| Show All Commands | **⇧⌘P** | Go to File | **⌘P** |
| Toggle Ownership Vision | **⌥⌘O** | Show Effect Map | **⌥⌘E** |
| Toggle Derive Peek | **⌥⌘P** | Toggle Clone Lens | **⌥⌘C** |
| Toggle Agent | **⌘L** | Edit with AI (inline) | **⌘K** |
| Accept Suggestion | **Tab** | Next Choice | **⇧Tab** |
| Accept All AI Changes | **⌘⏎** | Reject All AI Changes | **⌘⌫** |
| Fix Problem with AI | **⇧⌘.** | Add Selection to Chat | **⇧⌘A** |
| Run Program | **⌘R** | Check Project | **⇧⌘C** |
| Run All Tests | **⌘U** | Run Test at Caret | **⌥⌘U** |
| Replay Failure | **⌥⌘R** | Trace Failure | **⌥⌘T** |
| Try Function in Playground | **⌥⌘G** | | |
| Go to Definition / Callers | **F12** / **⇧F12** | Show Type and Docs | **⌃K** |
| Rename Symbol | **F2** | Next / Prev Problem | **F8** / **⇧F8** |
| Search in Project | **⇧⌘F** | Show Git Changes | **⌃⇧G** |
| Toggle Sidebar / Panel | **⌘B** / **⌘J** | Toggle Terminal | **⌃`** |
| Open Folder | **⌘O** | Settings | **⌘,** |

### Settings & environment variables

Settings live in `~/.config/vein/settings.json` (editable in the **⌘,** Settings card or directly via *Open Settings File*):

```json
{
  "theme": "dark",
  "font_size": 13.0,
  "font_family": "",
  "word_wrap": false,
  "vim_mode": false,
  "ownership_vision": true,
  "clone_lens": false,
  "ai_backend": "claude",
  "ai_model": "",
  "ai_tab": false,
  "tab_model": "claude-haiku-5-5",
  "verify_agent": true
}
```

| Environment variable | Purpose |
| --- | --- |
| `VEIN_BLOOD` | Explicit path to the `blood` compiler binary |
| `VEIN_CLAUDE` | Explicit path to the `claude` CLI binary |
| `ANTHROPIC_API_KEY` | API key used when `ai_backend` is set to `"api"` |
| `VEIN_HOME` | Override home directory used for `~/.config/vein/` (handy for isolated testing) |
| `VEIN_CURL` | Override `curl` binary path used by the API backend (default: `/usr/bin/curl`) |

### CLI & headless scripting

The `vein` binary supports launching directly into a project or file, as well as headless automation for tests and screenshots:

```sh
# Open a project folder (or a specific file inside its Blood project)
build/vein path/to/project
build/vein path/to/project/src/main.blood

# Replay an automated session script in a hidden headless window (exits 1 on failed assertions)
build/vein tests/sample --script tests/e2e/ownership.vein

# Replay a script visibly in a real window
build/vein tests/sample --script tests/e2e/ownership.vein --live

# Capture a screenshot at a specific window size
build/vein tests/sample --shot out.png --size 1440x900
```

## AI setup: Claude Code or the Claude API

| `ai_backend` | Uses | Needs |
| --- | --- | --- |
| `claude` (default) | The Claude Code CLI (`claude -p --safe-mode`) | `claude` installed and signed in |
| `api` | The Anthropic Messages API directly via `curl` | `ANTHROPIC_API_KEY` in the environment Vein starts from |

Switch backends in Settings (**⌘,**) or with *Switch AI Backend* in **⇧⌘P**. If `claude` is not installed but `ANTHROPIC_API_KEY` is set, Vein automatically defaults to `api`.

- **Models**: the API backend defaults to **Claude Opus 5.6** (`claude-opus-5-6`), with **Sonnet 5.6** (`claude-sonnet-5-6`) and **Haiku 5.5** (`claude-haiku-5-5`) selectable in Settings (*AI suggestions* defaults to Haiku 5.5 for low latency). Opus 5.6 requires 30-day data retention on your organization and enables the API's server-side fallback for refused requests.
- **Tool restrictions**:
  - With the `claude` backend in edit mode, the agent can read and edit files and run `blood check`, `test`, `lint`, `map`, `show` and `guide`. Other shell commands are refused apart from the basic file operations allowed by Claude Code's `acceptEdits` mode. In read-only chat mode, write/edit tools are removed entirely.
  - With the `api` backend, Vein runs its own tool loop offering `read_file`, `list_files`, `search`, `blood` (restricted to `check`, `test`, `lint`, `map`, `show`, `guide`), plus `edit_file` and `write_file` in edit mode — all confined inside the open project directory.

Your code is sent to the model only when you use the agent, **⌘K**, an AI command, or enable *AI suggestions*.

## 🏗 How it works

Vein follows a strict **pure-state + single-threaded event loop** architecture with zero threads and zero locks:

```
Vein.app (~3.0 MB native Blood binary + AppKit menu shim)
├── Window & Main Loop (src/main.blood, mac/menu.m)
│   ├── Replays pure Canvas display lists into native macOS views (ui / ui.app)
│   ├── Drives the same code headlessly for --script and --shot
│   └── Integrates native macOS menu bar & IME cursor control
├── Pure Application State (src/model.blood, src/update.blood, src/buffer.blood)
│   ├── All editor state lives in App without touching the filesystem or processes
│   ├── Emits side-effect requests into a Req queue and folds Ev responses back in
│   └── Multi-caret UTF-8 rope/line buffer with grouped undo & Vim state machine (src/vim.blood)
├── Compiler Intelligence
│   ├── Ownership Vision (src/sight.blood) — probes blood lsp with synthetic move checks & canary
│   ├── Effect Map (src/effects.blood) — builds call/effect graph from blood show --callers & signatures
│   ├── Semantic Diff (src/semantic.blood) — compares Blood source signatures, effects, clones & FFI
│   ├── Derive Peek (src/peek.blood) — reads generated code from blood show --expanded
│   ├── Clone Lens (src/copies.blood) — reads resolved signatures from blood lsp & tries borrows on copies of a function
│   ├── Failure Replay (src/replay.blood) — keeps failing inputs from blood test --fuzz & traces them in a marked copy of the project
│   ├── Test Playground (src/play.blood) — picks test layers for a function's needs, runs it in a copy of the project & writes the test
│   └── Offline Completion (src/complete.blood, src/flow.blood, src/offers.blood) — type-aware dot completion, ghost text & Blood-aware Tab
├── AI Backends (src/ai.blood, src/agent.blood)
│   ├── Streaming parser for Claude Code stream-json and Anthropic SSE
│   └── Compiler-in-the-loop verification (blood check → blood test, up to 3 retry rounds)
├── Immediate-Mode Canvas Painter (src/canvas.blood, src/paint*.blood, src/rows.blood)
│   └── Produces a flat list of rects, texts, icons and hit targets once per state change
└── Host Runtime (src/host.blood)
    └── Polls child processes (blood lsp, blood CLI, git, claude/curl), PTY shell (pty/vt), and atomic file I/O
```

## 🔒 Security & privacy

1. **No telemetry or background network calls**: Vein never phones home or sends analytics. Network requests happen only when you explicitly invoke the AI agent, **⌘K**, an AI command, or turn on *AI suggestions*.
2. **Project-scoped tool sandbox**: in the `api` backend, every file tool path is normalized and checked with `inside_root` so paths escaping the open project directory are rejected; the `blood` tool permits only `check`, `test`, `lint`, `map`, `show`, and `guide`. In the `claude` backend, `--safe-mode` and explicit `--tools` / `--allowedTools` restrict capabilities.
3. **API key never exposed in process arguments**: the `api` backend passes `ANTHROPIC_API_KEY` to `curl` via `--variable %ANTHROPIC_API_KEY --expand-header`, keeping the key out of command-line arguments visible to other processes.
4. **Atomic writes & pre-agent snapshots**: file saves use atomic write-and-rename so crashes cannot leave half-written files. Before an AI agent run modifies anything, Vein snapshots the project files in memory so you can undo individual hunks or restore every file cleanly.
5. **Programs it starts**: Vein runs `blood`, `git`, `grep`, `cp` (for the temporary copies of a project), `open` (for links and *Reveal in Finder*), `trash` (for *Move to Trash*) and, for AI features, `claude` or `curl`. Each gets its arguments as a list. Vein never builds a shell command from text. The only shell is your own login shell in the built-in terminal.
6. **Native code**: Vein's own is [`mac/menu.m`](mac/menu.m), which adds *Settings* to the menu bar and shows the folder dialog. Of its dependencies, `ui` and `ui.app` need native code for the window, `pty` for the terminal, `watch` and the `walk` it uses for noticing changed files, and `diff` for its C interface. All are Blood's own packages, locked in `package.lock`.

To report a vulnerability, see [SECURITY.md](SECURITY.md).

## 🚧 Limits

- `blood fmt` doesn't exist yet, so *Tidy Indentation* only fixes indentation.
- Rename and *replace in project* work on whole words, not on meaning. Check the changes when a name is used for two things.
- Ownership Vision asks about names from `let` and parameters of top-level functions and tests, not about those from patterns, loops and closure parameters. The file has to be part of the open project and free of errors; if not, Vein says so at the caret. In very long functions it asks about some of the statements only.
- Clone Lens shows where a copy can happen, not how often one does or what it costs; `blood profile --alloc` measures that. It covers `.clone()`, `.to_owned()`, calls into the standard library and `let` from an index, in the file in front. Borrows are tried in top-level functions and tests of a file without errors, one at a time.
- Failure Replay only finds inputs for tests that take a seed. Tests that need files, the clock or other host services can't be fuzzed or shrunk, so Vein tries 500 seeds instead. The compiler's trace names functions but no lines. For those, Vein runs the test in a temporary copy of the project with `dbg` marks, which is deleted afterwards. The trace covers the test and up to 40 functions that Vein finds by name, shows the last 400 lines, and leaves out values of types without `Show`. If the copy doesn't compile, for example because of a relative `.Path` dependency, only the functions are listed.
- Test Playground calls top-level functions and methods written with their full name, each of which gets up to 20 seconds. Only layers without parameters can be chosen, and the standard library's layers that reach the real machine are left out. A service without a test layer has to get one before the function can be tried. Of what a function logs, up to 200 entries are read and the first 12 are shown; logging needs the compiler from 0.0.29 on. Arguments and checks are Blood code. Values are shown as code where Vein knows the parts of their type, else through `Show`; without either, only the type is named. A check is suggested for short values that can be compared with `==`. If the copy of the project doesn't compile, for example because of a relative `.Path` dependency, nothing runs.
- Blood-aware Tab works from signatures and from what the compiler reports for the text as it stands, so additions to `needs` and `fails` and conversions of borrowed values appear a moment after you stop typing. The values it fills in (`0`, `""`, …) are placeholders to type over. It stays quiet where it can't tell, such as an error type it has no declaration for. A type that another namespace has `@sealed` gets no fields, methods or patterns, since the compiler would refuse them; in a `catch`, `_` takes its place.
- Effect Map reads the files as saved. Who calls whom comes from the compiler; the line of a call is the first in the function that fits its name. Calls inside the libraries aren't followed, and an error passed on with `?` from a `Result` is not traced to its source.
- Semantic Diff compares Blood source within each file. It matches top-level functions and methods by name, so a rename or a move between files can appear as a removal and an addition. It counts explicit clone calls in changed lines and named FFI imports and exports in `extern service` and `@export`. It does not resolve aliases or infer runtime copies.
- Vim mode has no block selection, macros or marks, and `/` and `:s` look for plain text, not patterns.
- One window, one project at a time. **⌘O** switches to another.

## 🛠 Working on Vein

### Tech stack

- **Language**: [Blood](https://blood-lang.org) (`package.blood`)
- **Blood packages**: `ui`, `ui.app`, `ui.tokens`, `vt`, `pty`, `syntax`, `fuzzy`, `diff`
- **Native macOS shim**: minimal Objective-C AppKit bridge for the menu bar and the folder dialog (`mac/menu.m`)

### Project structure

```
vein/
├── package.blood              # Package manifest, FFI bridge & Blood dependencies
├── src/
│   ├── main.blood             # Window loop, CLI args, headless --script / --shot runner
│   ├── model.blood            # Pure App state, Req / Ev definitions
│   ├── update.blood           # Event folding, timers, settings & session persistence
│   ├── host.blood             # Non-blocking process poller, PTY shell, atomic file I/O
│   ├── buffer.blood           # Multi-caret UTF-8 text engine with grouped undo
│   ├── vim.blood              # Vim modal editing parser & executor
│   ├── sight.blood            # Ownership Vision (compiler move-probe analysis)
│   ├── effects.blood          # Effect Map (call & service/error graph)
│   ├── semantic.blood         # Semantic Diff (effects, errors, pub API, clones, FFI)
│   ├── peek.blood             # Derive Peek (code generated for @derive)
│   ├── copies.blood           # Clone Lens (copies, borrows & borrow trials)
│   ├── replay.blood           # Failure Replay (fuzzing, replays, traces & kept tests)
│   ├── play.blood             # Test Playground (layers, files, runs & saved tests)
│   ├── offers.blood           # Blood-aware Tab (failures, services, defer, impls, derives)
│   ├── ai.blood               # AI agent, ⌘K inline edit, Tab suggestions & streaming
│   ├── agent.blood            # Messages API tool loop & project-root path sandbox
│   ├── lsp.blood              # blood lsp client
│   ├── complete.blood         # Type-aware dot completion
│   ├── flow.blood             # Offline ghost-text suggestions (match arms, fields, renames)
│   ├── canvas.blood           # Pure display list & hit-test layer model
│   ├── paint*.blood           # Frame, code, panels, and Semantic Diff painters
│   ├── settings.blood         # In-app Settings screen
│   ├── cmd.blood              # Command registry & macOS shortcut table
│   └── *_test.blood           # Blood unit tests (buffer, sight, effects, semantic, peek, copies, offers, replay, play, vim, settings, host, logic)
├── mac/menu.m                 # Native AppKit menu bar and folder dialog
├── tests/
│   ├── sample/                # Orbit sample Blood project (voyage, logbook, vec2, main)
│   ├── e2e/*.vein             # End-to-end headless session scripts (28 suites)
│   └── stub/                  # Deterministic claude / curl stubs for offline E2E tests
├── scripts/
│   ├── app.sh                 # Build build/Vein.app (--dev or size-optimized release)
│   ├── test.sh                # Run unit tests + parallel headless E2E session suites
│   ├── bench.sh               # Measure size, frame time, startup, idle CPU & memory
│   └── release.sh             # Build signed & Apple-notarized dist/Vein-VERSION.dmg
├── assets/icon.png            # Source app icon
└── docs/                      # GitHub Pages site & README screenshots
```

### Commands

```sh
scripts/test.sh                                   # unit tests and 20 E2E sessions (no AI account needed)
scripts/bench.sh                                  # size, speed and memory of the built app
scripts/app.sh --dev                              # fast debug build of build/Vein.app
build/vein PROJECT --script FILE.vein             # play a session in a hidden window
build/vein PROJECT --shot out.png --size 1440x900 # take a screenshot
NOTARY_PROFILE=vein-notary scripts/release.sh     # build signed and notarized dist/Vein-VERSION.dmg
```

## 🤝 Contributing

Issues and pull requests are welcome. Before opening a PR, please run `scripts/test.sh` and make sure all unit tests and headless E2E sessions pass cleanly.

Areas where help is especially welcome:
- 🐛 Bug reports and Blood code edge cases for Ownership Vision, Effect Map, or Semantic Diff
- ⌨️ Additional Vim motions/commands and editor ergonomics
- 🧪 New headless `.vein` E2E test scenarios
- 📖 Documentation improvements (English and Japanese)

## 📄 License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## 🙏 Acknowledgments

- [Blood](https://blood-lang.org) — the self-hosted systems language, compiler, and native UI stack powering Vein
- [Claude Code](https://claude.com/claude-code) and the Anthropic Messages API — powering Vein's built-in AI coding agent
- [CC Harness Studio](https://github.com/karamage/cc-harness-studio) — for README structure inspiration

---

<div align="center">
  <a href="https://github.com/karamage/vein/issues">Report Bug</a>
  ·
  <a href="https://github.com/karamage/vein/issues">Request Feature</a>
</div>
