#!/bin/bash
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
#
# Claude SoundBar - SwiftBar plugin for switching Claude Code Stop hook sounds
# https://github.com/DearBobby9/claude-soundbar

SETTINGS="$HOME/.claude/settings.json"
SOUNDS_DIR="/System/Library/Sounds"

# Get current sound from settings.json Stop hook
current_sound=""
if [ -f "$SETTINGS" ]; then
  current_cmd=$(jq -r '.hooks.Stop[0].hooks[] | select(.command | test("afplay")) | .command' "$SETTINGS" 2>/dev/null)
  if [ -n "$current_cmd" ]; then
    sound_path=$(echo "$current_cmd" | sed 's|.*afplay ||')
    current_sound=$(basename "$sound_path" .aiff)
  fi
fi

# Handle sound selection
if [ "$1" = "set" ] && [ -n "$2" ]; then
  sound_file="$SOUNDS_DIR/$2.aiff"

  # Preview
  afplay "$sound_file" &

  # Check if settings.json exists and has Stop hooks
  if [ ! -f "$SETTINGS" ]; then
    echo '{}' > "$SETTINGS"
  fi

  has_stop=$(jq 'has("hooks") and (.hooks | has("Stop"))' "$SETTINGS" 2>/dev/null)
  has_afplay=0

  if [ "$has_stop" = "true" ]; then
    has_afplay=$(jq '.hooks.Stop[0].hooks | map(select(.command | test("afplay"))) | length' "$SETTINGS" 2>/dev/null)
  fi

  if [ "$has_stop" != "true" ]; then
    # Create Stop hook from scratch
    jq --arg cmd "afplay $sound_file" '
      .hooks = (.hooks // {}) |
      .hooks.Stop = [{"matcher": "", "hooks": [{"type": "command", "command": $cmd}]}]
    ' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
  elif [ "$has_afplay" -gt 0 ] 2>/dev/null; then
    # Update existing afplay hook
    jq --arg cmd "afplay $sound_file" '
      .hooks.Stop[0].hooks |= map(
        if (.command | test("afplay")) then .command = $cmd else . end
      )' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
  else
    # Add new afplay hook to existing Stop hooks
    jq --arg cmd "afplay $sound_file" '
      .hooks.Stop[0].hooks += [{"type": "command", "command": $cmd}]
    ' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
  fi
  exit 0
fi

# Handle mute
if [ "$1" = "mute" ]; then
  jq '
    .hooks.Stop[0].hooks |= map(select(.command | test("afplay") | not))
  ' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
  exit 0
fi

# Handle preview only
if [ "$1" = "preview" ] && [ -n "$2" ]; then
  afplay "$SOUNDS_DIR/$2.aiff" &
  exit 0
fi

# --- Menu Bar Display ---
if [ -n "$current_sound" ]; then
  echo "🔔"
else
  echo "🔕"
fi
echo "---"

# Current status
if [ -n "$current_sound" ]; then
  echo "Now: $current_sound | color=systemBlue size=13"
else
  echo "Sound Off | color=systemGray size=13"
fi
echo "---"

# Sound list
for f in "$SOUNDS_DIR"/*.aiff; do
  name=$(basename "$f" .aiff)
  if [ "$name" = "$current_sound" ]; then
    echo "✓ $name | bash='$0' param1=set param2=$name terminal=false refresh=true color=systemBlue"
  else
    echo "  $name | bash='$0' param1=set param2=$name terminal=false refresh=true"
  fi
done

echo "---"

# Preview submenu
echo "Preview | size=12 color=systemGray"
for f in "$SOUNDS_DIR"/*.aiff; do
  name=$(basename "$f" .aiff)
  echo "-- ▶ $name | bash='$0' param1=preview param2=$name terminal=false"
done

echo "---"
if [ -n "$current_sound" ]; then
  echo "🔇 Mute | bash='$0' param1=mute terminal=false refresh=true color=systemRed"
fi
