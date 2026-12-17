#!/usr/bin/env bash
# Build niri with the glow patch and make the session run it.
#
# WHY: niri gradients have two stops (from -> to), so a side border can't be
# brightest at mid-height and fade towards both ends. The patch folds every
# gradient around its midpoint (border.frag, gradient_color): `from` sits at both
# ends and `to` peaks in the middle, eased with smoothstep. Solid colours are
# from == to, so they're unaffected. The border / focus-ring gradients in
# config.kdl are written for this - on stock niri they fade one way only.
#
# HOW IT RUNS: the binary goes to ~/.local/bin/niri-glow and a user drop-in for
# niri.service starts it instead of the packaged niri - no sudo, and pacman never
# overwrites it. If the binary is missing the drop-in falls back to stock niri.
# Takes effect at the next login. A broken shader can't lock you out either:
# niri only warns and draws plain borders.
#
# AFTER A niri-git UPDATE: the session keeps running the old patched build until
# you rerun this. It always builds the commit of the installed package, so the
# compositor and `niri msg` match again.
#
# Undo: rm ~/.local/bin/niri-glow, then log out and back in.

set -euo pipefail

SRC="${XDG_CACHE_HOME:-$HOME/.cache}/niri-build/niri"
BIN="$HOME/.local/bin/niri-glow"
DROPIN="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/niri.service.d/glow.conf"

ver=$(pacman -Q niri-git | awk '{print $2}')   # e.g. 26.04.r204.gf51d761-1
commit=${ver##*.g}
commit=${commit%%-*}

[ -d "$SRC/.git" ] || git clone --filter=blob:none https://github.com/niri-wm/niri.git "$SRC"
cd "$SRC"
git checkout -q -- .
git cat-file -e "$commit^{commit}" 2>/dev/null || git fetch -q origin
git checkout -q "$commit"

python3 - <<'EOF'
import pathlib, sys

path = pathlib.Path("src/render_helpers/shaders/border.frag")
old = ("    frac = clamp(frac, 0.0, 1.0);\n"
       "    return color_mix(color_from, color_to, frac);\n")
new = ("    frac = clamp(frac, 0.0, 1.0);\n"
       "    // dotfiles-patch glow: fold the gradient around its midpoint and ease it, so\n"
       "    // color_from sits at both ends and color_to peaks smoothly in the middle.\n"
       "    frac = smoothstep(0.0, 1.0, 1.0 - abs(2.0 * frac - 1.0));\n"
       "    return color_mix(color_from, color_to, frac);\n")
text = path.read_text()
if text.count(old) != 1:
    sys.exit("glow patch: anchor not found in border.frag - upstream changed, update this script")
path.write_text(text.replace(old, new))
EOF

cargo build --release --locked
"$SRC/target/release/niri" validate -c "${XDG_CONFIG_HOME:-$HOME/.config}/niri/config.kdl"
install -Dm755 "$SRC/target/release/niri" "$BIN"

mkdir -p "${DROPIN%/*}"
cat >"$DROPIN" <<'EOF'
# niri-glow-build.sh: run the glow-patched niri when it's built, stock niri otherwise.
[Service]
ExecStart=
ExecStart=/bin/sh -c 'if [ -x %h/.local/bin/niri-glow ]; then exec %h/.local/bin/niri-glow --session; else exec niri --session; fi'
EOF
systemctl --user daemon-reload

echo "niri-glow built from $commit -> $BIN. Log out and back in to switch."
