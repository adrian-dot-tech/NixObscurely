# eog: add a `display-profile` GSettings key (org.gnome.eog.view) so a display ICC profile
# can be set explicitly. Upstream only reads the X11 _ICC_PROFILE atom and assumes sRGB on
# Wayland. With Sway running DP-1 "stretched" (color_profile gamma22, no device primaries),
# pointing this key at the panel's EDID-derived profile lets eog map wide-gamut photos
# (Pixel Display P3 JPEGs) into the full native gamut. color-toggle.sh / hdr-set.sh keep the
# key in step with the output mode; an empty key means sRGB, i.e. upstream behavior.
final: prev: {
  eog = prev.eog.overrideAttrs (old: {
    patches = (old.patches or []) ++ [./display-profile.patch];
  });
}
