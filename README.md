# QuickQuote

QuickQuote is a tiny QML/Quickshell widget that fetches short quotes (from a gist or JSON API), caches them, and shows a random or "smart" quote on your background.

## Why use it
- Lightweight and simple to integrate with Quickshell/Wayland.
- Fetches quotes from a remote source and keeps a local cache.
- "Smart" selection prefers unused quotes until all have been shown.
- Configurable refresh interval.

## Quick start
1. Drop this folder into your `/home/user/.config/quickshell/` folder.
2. Edit `Config.qml` to set your quote source (`link`) or cache path (`cache`) and theme settings.
3. Run using `qs -c quickquote`

## Customizing
- Change the remote source: update `Config.link` (defaults to a gist).
- Adjust theme and layout: edit `Config.theme` (style, fontSize, maxWidth, margin).

## Notes
- The project uses curl to fetch remote content; ensure curl is available.
- Quotes are split by empty lines in the fetched text; lines starting with `#` are ignored.

## Thanks
Thanks to Alucard (gu.changgee) for the idea.

## License
Feel free to use and modify - no strict license applied here