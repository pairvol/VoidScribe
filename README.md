# VoidScribe

A minimalist document editor (GJS + GTK4, same stack as `pv-term` and
`native-code-editor`'s GTK front end) with a dark cyberpunk-lofi theme —
built to replace LibreOffice Writer / Microsoft Word for everyday editing,
without becoming a LibreOffice clone.

**Naming note:** VoidScribe is the first app in **VoidWorks**, a planned
office suite. `pv-term`, `native-code-editor`, and `WraithFileManager` are
separate, standalone projects and are not part of VoidWorks or being
renamed — the shared GTK stack is a technical detail, not a suite
membership.

## Quick Install (Ubuntu / Ubuntu Cinnamon)

```sh
curl -fsSL https://raw.githubusercontent.com/pairvol/VoidScribe/main/install-voidscribe.sh | bash
```

Installs GTK4 and `gjs` via `apt`, clones this repo to `~/VoidScribe`, and
installs it — including `pandoc`, which is bundled in this repo (see
below) rather than fetched from anywhere at install time. Safe to re-run
later to update.

## How DOCX/ODT support works

The editor's buffer content is Markdown internally. `.txt`/`.md` files are
read and written as-is. `.docx`/`.odt` files round-trip through `pandoc`
(`pandoc file.docx -t markdown` on open, `pandoc -f markdown -t docx -o
file.docx` on save) — full read/write, not just import.

`pandoc` itself is **vendored, not an apt dependency**: `vendor/pandoc/`
contains the official statically-linked pandoc release (see
`vendor/pandoc/README.md` for the exact version/checksum/license), and
`make install` extracts it straight into the app's own data directory —
no network access needed for this dependency, ever, matching the suite's
goal of installs that don't rely on external servers. The app looks for it
in that installed location first, then a dev-checkout-relative path, then
falls back to a system `pandoc` on `PATH` if you have your own. `.txt`/`.md`
always work regardless of any of this; `.docx`/`.odt` only need the lookup
to succeed.

This also means the buffer is genuinely Markdown, not a proprietary
format — which is what Rich View below builds on directly.

## Rich View

`.md`/`.markdown`/`.docx`/`.odt` files open directly into **Rich View**: a
Word/LibreOffice-style editable view — headings, **bold**/*italic*, bullet
and numbered lists, and code all render live with the Markdown syntax
itself hidden, edited directly via a formatting toolbar that appears above
the document. `Ctrl+Shift+M` (or the toolbar toggle button) switches to
the raw Markdown source and back; both views are independently editable
and stay in sync with each other across a toggle.

Rich View is built by parsing the document through pandoc's native AST
(`pandoc -f markdown -t json`) directly into a tagged `GtkTextBuffer` — no
HTML, no WebKit, nothing beyond GTK's own text engine. Saving reverses
that: the tagged buffer is walked and serialized back to Markdown by hand
(not round-tripped through pandoc's writer), since the buffer's formatting
vocabulary is small and fully known.

**Scope and safety:** Rich View supports headings, paragraphs, bold,
italic, inline code, fenced code blocks, and single-level bullet/numbered
lists. A document with anything outside that (tables, images, links,
blockquotes, nested lists, or raw HTML — pandoc itself sometimes injects a
`<!-- -->` separator when a file has round-tripped through `.docx`, which
also falls outside v1's set) opens in the raw Markdown source view
instead, with a status-bar note explaining why, rather than risk losing
content Rich View can't represent. `.txt` never attempts Rich View at all
— it isn't Markdown by convention, and assuming otherwise would be
surprising.

Two known v1 rough edges: pressing Enter inside a list item doesn't carry
the bullet/number to the new line until you toggle to source and back
(the saved Markdown is unaffected either way); and clicking Bold/Italic/Code
with no text selected arms formatting for the next thing you type, but
doesn't clear itself if you click elsewhere without typing.

## Run

```sh
./bin/voidscribe
```

## Install As A Desktop App

```sh
make install
```

Installs `~/.local/bin/voidscribe` and a desktop entry
(`dev.pairvol.VoidScribe.desktop`) so it shows up in the app launcher and
as an option for opening `.txt`/`.md`/`.docx`/`.odt` files. Run
`make uninstall` to remove it.

## Requirements

GTK4 and `gjs`. `pandoc` is bundled (see above) — nothing else to install
for `.docx`/`.odt` support or Rich View. On Ubuntu/Ubuntu Cinnamon, see
Quick Install above.

## Shortcuts

- `Ctrl+N` / `Ctrl+Shift+T`: new tab
- `Ctrl+W` / `Ctrl+Shift+W`: close tab
- `Ctrl+PageUp` / `Ctrl+PageDown`: switch tabs
- `Ctrl+O`: open
- `Ctrl+S` / `Ctrl+Shift+S`: save / save as
- `Ctrl+Shift+M`: toggle Rich View / Markdown source
- `Ctrl+Shift+P`: preferences
- `Ctrl+Q`: quit

## Scope

Current scope: tabbed plain-text editing with native undo/redo, full
`.docx`/`.odt` read-write round-trip via bundled pandoc, Rich View (see
above) with a raw-source fallback, dirty-state tracking with
confirm-before-close/quit, word/character count, and font
size/word-wrap/writing-mode/theme preferences.

Two writing modes: **General** (fills the window edge to edge) and
**Document** (the default — a centered, Letter-proportioned page with real
margins, like writing on a sheet of paper). Toggle in the toolbar or
Preferences. Dark theme by default, with a Light theme available the same
way — same accent color family in both.

## Planned Features

- Rich View: tables, images, links, blockquotes, nested lists (each
  currently falls back to source editing)
- Rich View: Enter continues the current list item without a manual
  toggle-to-source round-trip
- PDF viewing
- Find and replace
- Spell-check
- Print

## License

MIT. See [LICENSE](LICENSE).
