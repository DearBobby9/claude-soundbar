#!/bin/bash
# Claude SoundBar - One-line installer
# Usage: curl -fsSL https://raw.githubusercontent.com/DearBobby9/claude-soundbar/main/install.sh | bash

set -e

echo "🔔 Installing Claude SoundBar..."

# Check macOS
if [ "$(uname)" != "Darwin" ]; then
  echo "❌ Claude SoundBar requires macOS."
  exit 1
fi

# Check jq
if ! command -v jq &>/dev/null; then
  echo "📦 Installing jq..."
  if command -v brew &>/dev/null; then
    brew install jq
  else
    echo "❌ jq is required. Install Homebrew first: https://brew.sh"
    exit 1
  fi
fi

# Install SwiftBar
if [ ! -d "/Applications/SwiftBar.app" ]; then
  echo "📦 Installing SwiftBar..."
  if command -v brew &>/dev/null; then
    brew install --cask swiftbar
  else
    echo "❌ Homebrew is required. Install: https://brew.sh"
    exit 1
  fi
else
  echo "✓ SwiftBar already installed"
fi

# Detect SwiftBar plugin directory or use default
PLUGIN_DIR=$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || echo "")
if [ -z "$PLUGIN_DIR" ]; then
  PLUGIN_DIR="$HOME/.swiftbar"
  echo "📁 Using default plugin directory: $PLUGIN_DIR"
else
  echo "📁 Found SwiftBar plugin directory: $PLUGIN_DIR"
fi
mkdir -p "$PLUGIN_DIR"

# Download plugin
echo "⬇️  Downloading plugin..."
curl -fsSL https://raw.githubusercontent.com/DearBobby9/claude-soundbar/main/claude-sound.1d.sh \
  -o "$PLUGIN_DIR/claude-sound.1d.sh"
chmod +x "$PLUGIN_DIR/claude-sound.1d.sh"

# Start SwiftBar
echo "🚀 Starting SwiftBar..."
open -a SwiftBar

echo ""
echo "✅ Claude SoundBar installed!"
echo ""
echo "   Click the 🔔 / 🔕 icon in your menu bar to:"
echo "   • Switch Claude Code's stop notification sound"
echo "   • Preview sounds before selecting"
echo "   • Mute notifications"
echo ""
echo "   Note: If SwiftBar asks for a plugin directory,"
echo "   select: $PLUGIN_DIR"
