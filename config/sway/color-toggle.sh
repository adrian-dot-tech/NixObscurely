#!/usr/bin/env sh
# Mod+F8 / quick settings: accurate (EDID primaries) <-> stretched (panel-native) on DP-1.
# No-op during HDR. State marker is written BEFORE the swaymsg call so the eww `displays`
# listener (re-run on sway's output event) reads the new state.
# eog follows the mode: in stretched mode it maps images to the panel's native profile
# itself (patched eog, org.gnome.eog.view display-profile); in accurate mode it emits sRGB
# and Sway does the mapping. The key is written via dconf because the eog schema is not on
# the standalone gsettings CLI's search path under NixOS.
out=DP-1
state="${XDG_RUNTIME_DIR:-/tmp}/sway-stretch-$out"
icc="${XDG_CONFIG_HOME:-$HOME/.config}/sway/mo32u24-native.icc"
eog_profile() { dconf write /org/gnome/eog/view/display-profile "'$1'" 2>/dev/null; }
if [ "$(swaymsg -t get_outputs | jq -r ".[] | select(.name==\"$out\") | .hdr")" = true ]; then
	notify-send -t 2000 "Color: HDR active" "toggle ignored on $out"
	exit 0
fi
if [ -f "$state" ]; then
	rm -f "$state"
	swaymsg "output $out color_profile --device-primaries gamma22"
	eog_profile ""
	notify-send -t 2000 "Color: accurate" "$out"
else
	: >"$state"
	swaymsg "output $out color_profile gamma22"
	eog_profile "$icc"
	notify-send -t 2000 "Color: stretched" "$out (eog: native gamut)"
fi
