#!/bin/bash

# THIS SCRIPT GENERATES A THEME FOR DIFFERENT PARTS OF DESKTOP ENVIRONMENT #

CONFIG="$HOME/.config/waypaper/config.ini"

# Check if config file exists
if [[ ! -f "$CONFIG" ]]; then
    notify-send "Waypaper Config Missing" "File not found: $CONFIG"
    exit 1
fi

# Extract wallpaper path safely
WALLPAPER=$(grep -E '^wallpaper\s*=' "$CONFIG" | cut -d '=' -f2- | xargs)

# Expand ~ to full path
WALLPAPER="${WALLPAPER/#\~/$HOME}"

# Check if wallpaper path exists
if [[ ! -f "$WALLPAPER" ]]; then
    notify-send "Wallpaper Missing" "File not found: $WALLPAPER"
    exit 1
fi

# STEP 2: Check if matugen exists and then generate a color pallete
if ! command -v matugen >/dev/null 2>&1; then
    notify-send "Matugen Not Found" "Please install matugen before running this script"
    exit 1
fi

# Generate theme (matugen)
matugen image "$WALLPAPER" --source-color-index 0

sleep 0.1

#STEP 3: Extract Colors from matugen.css file
COLORS="$HOME/.config/matugen/colors/matugen.css"

# Check if config file exists
if [[ ! -f "$COLORS" ]]; then
    notify-send "Matugen Colors Missing" "File not found: $CONFIG"
    exit 1
fi

# Extracting color palettes
BACKGROUND=$(grep 'surface' "$COLORS" | head -n1 | grep -o '#[a-fA-F0-9]\{6\}')
SURFACE=$(grep 'surface_bright' "$COLORS" | head -n1 | grep -o '#[a-fA-F0-9]\{6\}')
FOCUSED_SURFACE=$(grep 'surface_variant' "$COLORS" | head -n1 | grep -o '#[a-fA-F0-9]\{6\}')
TEXT=$(grep 'source_color' "$COLORS" | head -n1 | grep -o '#[a-fA-F0-9]\{6\}')
BORDER=$(grep 'primary' "$COLORS" | head -n1 | grep -o '#[a-fA-F0-9]\{6\}')
FOCUSED_BORDER=$(grep 'source_color' "$COLORS" | head -n1 | grep -o '#[a-fA-F0-9]\{6\}')

sleep 0.1

# STEP 4: Create/Write a colors.css file which will be imported to add the css files.
cat > ~/.config/matugen/colors/colors.css <<EOF
/* USE THIS CSS FILE TO THEME DIFFERENT PARTS OF DESKTOP ENVIORNMENT UI */
@define-color cl-bg $BACKGROUND;
@define-color cl-bg-surface $SURFACE;
@define-color cl-bg-surface-focus $FOCUSED_SURFACE;
@define-color cl-text $TEXT;
@define-color cl-border $BORDER;
@define-color cl-border-focus $FOCUSED_BORDER;
EOF

sleep 0.1

# STEP 5: Change the icon svgs colors.
ICON_DIR="$HOME/.config/wlogout/icons"

# Check if icons directory exists
if [[ ! -d "$ICON_DIR" ]]; then
    notify-send "wlogout Icons Missing" "Directory not found: $ICON_DIR"
    exit 1
fi

# Check if there are SVG files
shopt -s nullglob
icons=("$ICON_DIR"/*.svg)

if [[ ${#icons[@]} -eq 0 ]]; then
    notify-send "No SVG Icons Found" "Directory is empty: $ICON_DIR"
    exit 1
fi

# Change colors
for icon in "${icons[@]}"; do
    sed -i -E 's/fill="[^"]*"/fill="'"$TEXT"'"/g' "$icon"
done

sleep 0.1

# STEP 6: Hyprland colors
cat > ~/.config/hypr/splits/colors.conf <<EOF
\$active_border = rgb(${FOCUSED_BORDER#\#})
\$inactive_border = rgb(${BORDER#\#})
\$background = rgb(${BACKGROUND#\#})
\$text = rgb(${TEXT#\#})
EOF

sleep 0.1

# STEP 7: Write fuzzel colors
cat > ~/.config/fuzzel/fuzzel.ini <<EOF
[main]
font=JetBrainsMono Nerd Font:size=15
width=50
lines=12
horizontal-pad=8
vertical-pad=8
inner-pad=8
prompt="  "

[colors]
background=${BACKGROUND#\#}e6
text=${TEXT#\#}ff
match=${FOCUSED_SURFACE#\#}ff
selection=${SURFACE#\#}ff
selection-text=${TEXT#\#}ff
border=${FOCUSED_BORDER#\#}ff
prompt=${TEXT#\#}ff
input=${TEXT#\#}ff

[border]
width=2
radius=4
EOF

sleep 0.1

# Write kitty colors 
cat > ~/.config/kitty/colors.conf <<EOF
background $BACKGROUND
background_opacity 0.9
foreground $TEXT
EOF

sleep 0.1

# RESTART-|-KILL
if pgrep waybar > /dev/null; then
    pkill waybar
    pkill waypaper
    pkill swayosd-server
    hyprctl reload
    sleep 0.1
fi

waybar &
swayosd-server &

echo "$BACKGROUND"