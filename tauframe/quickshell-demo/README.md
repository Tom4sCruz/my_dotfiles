# Tauframe motion demo

    qs -p ~/path/to/quickshell-demo

One normal window with every animation from the concept page. It has no notification server and no layer surfaces, so it can run next to your current shell. It plays by itself until you click something or press N, V, D, or hold P.

Fonts are optional: Archivo (variable, from Google Fonts) and JetBrainsMono Nerd Font. Without them it falls back to RobotoMono Nerd Font. Needs Qt 6.7 or newer.

| File | What it shows |
|---|---|
| `Tokens.qml` | Colours, gap, radius, timings |
| `FloatPanel.qml` | The one panel shape: a loose rounded rectangle |
| `LineIcon.qml`, `icons.js` | One-stroke icons, same paths as the concept page |
| `Assemble.qml` | Block assembly: wrap any panel, pick an `edge`, set `open` |
| `DecodeText.qml` | Title decode |
| `WorkspaceStrip.qml` | Dash with burn-out, one dot per window |
| `BlockButton.qml` | Brackets, press, hold to confirm |
| `LevelBar.qml` | 20-step level with strike |
| `NoteCard.qml` | Notification: countdown line, critical flash |
| `LoadLines.qml` | CPU history, fed from `/proc/stat` in `shell.qml` |
