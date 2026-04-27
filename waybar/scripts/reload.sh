#!/bin/bash

if ! command -v waybar >/dev/null 2>&1; then
    notify-send "Matugen Not Found" "Please install matugen before running this script"
    exit 1
fi

killall -9 waybar

waybar &