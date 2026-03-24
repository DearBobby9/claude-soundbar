# Claude SoundBar 🔔

A macOS menu bar app to switch [Claude Code](https://docs.anthropic.com/en/docs/claude-code) Stop hook notification sounds. Built with [SwiftBar](https://github.com/swiftbar/SwiftBar).

![macOS](https://img.shields.io/badge/macOS-13%2B-blue) ![License](https://img.shields.io/badge/license-MIT-green)

## What it does

When Claude Code finishes a task, it can play a sound via the `Stop` hook. This menu bar plugin lets you:

- **Switch sounds** with one click — updates `~/.claude/settings.json` automatically
- **Preview sounds** before selecting
- **Mute/unmute** notifications
- See which sound is currently active (✓)

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/DearBobby9/claude-soundbar/main/install.sh | bash
```

This installs SwiftBar (if needed), downloads the plugin, and starts it.

### Requirements

- macOS 13+
- [Homebrew](https://brew.sh)
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code)

## Usage

Click the 🔔 icon in your menu bar:

```
🔔
├── Now: Glass              ← current sound
├── ───────────
├──   Basso                 ← click to switch + preview
├──   Blow
├── ✓ Glass                 ← currently selected
├──   Hero
├──   ...
├── ───────────
├── Preview                 ← listen without switching
│   ├── ▶ Basso
│   ├── ▶ Blow
│   └── ...
├── ───────────
└── 🔇 Mute                ← remove sound hook
```

## How it works

The plugin reads and writes the `Stop` hook in `~/.claude/settings.json`:

```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "afplay /System/Library/Sounds/Glass.aiff"
          }
        ]
      }
    ]
  }
}
```

It uses macOS built-in sounds from `/System/Library/Sounds/`. No external dependencies beyond `jq`.

## Uninstall

```bash
# Remove the plugin
rm "$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || echo ~/.swiftbar)/claude-sound.1d.sh"

# Optionally remove SwiftBar
brew uninstall --cask swiftbar
```

## License

MIT
