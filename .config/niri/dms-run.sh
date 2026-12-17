#!/usr/bin/env bash
# Launch DMS from a patched copy of its embedded UI.
#
# WHY A COPY: since 1.6 the QML lives inside /usr/bin/dms and is unpacked to
# $XDG_RUNTIME_DIR/dms-shell/<hash> (danklinux-shell/<hash> before 2.0) on every
# launch, so editing /usr/share/quickshell/dms is no longer possible.
# `dms run -c <dir>` is the supported way to run your own UI dir instead.
#
# WHY IT CAN'T GO STALE: the copy is tagged with `dms version`. When the binary
# changes, DMS starts stock, this harvests the UI it unpacks, re-applies the
# patches and swaps over (one short reload, once per update). If a patch's
# anchor text is gone because upstream rewrote that code, the build is abandoned
# and DMS just stays stock - nothing breaks, you only lose that patch until it's
# updated here. Check $XDG_RUNTIME_DIR/dms-run.log for that.
#
# Force a rebuild: rm ~/.local/share/dms-patched-ui/.dms-version
#
# Patches:
#   fullscreen-overlay  Popouts, the launcher and modals use the wlr overlay
#             layer only while the active window of their screen's current
#             workspace is fullscreen, and the top layer otherwise. Top keeps
#             them inside the connected frame (one seamless glass surface);
#             overlay keeps them above fullscreen windows, which niri draws over
#             the top layer. The old always-overlay env vars (DMS_POPOUT_LAYER /
#             DMS_MODAL_LAYER) split panels off the frame and left a seam.
#
#   fullscreen-blur  Those overlay panels skip their own background blur. Their
#             blur region is only cleared after the surface is already hidden,
#             so niri kept drawing it over the fullscreen window after the panel
#             closed: a rounded square of blurred wallpaper where it had been.
#
# Dropped in 2.0: no-pause. Upstream's setActivePlayer no longer pauses the
# player you switch away from.

set -u

RUN="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
UI="${XDG_DATA_HOME:-$HOME/.local/share}/dms-patched-ui"
LOG="$RUN/dms-run.log"

log() { printf '%s %s\n' "$(date +%T)" "$*" >>"$LOG"; }

ver=$(dms version 2>/dev/null | awk '{print $2}')

if [ -n "$ver" ] && [ -f "$UI/shell.qml" ] && [ "$(cat "$UI/.dms-version" 2>/dev/null)" = "$ver" ]; then
    exec dms run -c "$UI"
fi

log "no patched UI for ${ver:-unknown dms version}; starting stock and rebuilding"
dms run &

# Wait for the stock launch to unpack a UI matching this binary.
src=
for _ in $(seq 1 60); do
    for v in "$RUN"/dms-shell/*/VERSION "$RUN"/danklinux-shell/*/VERSION; do
        [ -f "$v" ] && [ "$(cat "$v")" = "$ver" ] && src=${v%/VERSION} && break 2
    done
    sleep 0.5
done
if [ -z "$src" ]; then
    log "embedded UI for $ver never appeared; staying stock"
    wait
    exit
fi

tmp="$UI.tmp"
rm -rf "$tmp"
cp -r "$src" "$tmp" && chmod -R u+w "$tmp"

if ! python3 - "$tmp" >>"$LOG" 2>&1 <<'EOF'
import pathlib, sys

root = pathlib.Path(sys.argv[1])
FS = "CompositorService.dotfilesFullscreenOnScreen"
patches = [
    # Helper for the fullscreen patches below. Upstream's fullscreenToplevelOnScreen
    # requires the fullscreen window to be focused - but opening a panel takes
    # keyboard focus from it, which flipped the panel straight back under it. On
    # niri this mirrors niri's own rule instead: the top layer is hidden only while
    # the workspace's active window is fullscreen. A fullscreen window scrolled out
    # of view doesn't count, and active_window_id survives a panel taking focus.
    ("fullscreen-overlay helper", "Services/CompositorService.qml",
     "    function fullscreenToplevelOnScreen(screenOrName) {\n",
     "    // dotfiles-patch fullscreen-overlay (see dms-run.sh)\n"
     "    function dotfilesFullscreenOnScreen(screenOrName) {\n"
     "        const screenName = _screenName(screenOrName);\n"
     "        if (!screenName || !ToplevelManager.toplevels?.values)\n"
     "            return false;\n"
     "        if (isNiri) {\n"
     "            const ws = NiriService.allWorkspaces.find(w => w.output === screenName && w.is_active);\n"
     "            if (!ws || ws.active_window_id === null || ws.active_window_id === undefined)\n"
     "                return false;\n"
     "            const active = NiriService.windows.filter(w => w.id === ws.active_window_id);\n"
     "            return NiriService._matchAndEnrichToplevels(ToplevelManager.toplevels.values, active).some(t => t.sourceToplevel?.fullscreen);\n"
     "        }\n"
     "        const onScreen = ToplevelManager.toplevels.values.filter(t => _toplevelOnScreen(t, screenName));\n"
     "        return filterCurrentWorkspace(onScreen, screenName).some(t => t?.fullscreen);\n"
     "    }\n\n"
     "    function fullscreenToplevelOnScreen(screenOrName) {\n"),

    # fullscreen-overlay: always-overlay splits panels off the connected frame,
    # leaving a visible seam; always-top buries them under fullscreen windows.
    ("fullscreen-overlay popouts", "Widgets/DPopoutHost.qml",
     'LayerShell.fromEnv("DMS_POPOUT_LAYER", root.triggerUsesOverlayLayer ? WlrLayer.Overlay : WlrLayer.Top, {',
     f'LayerShell.fromEnv("DMS_POPOUT_LAYER", (root.triggerUsesOverlayLayer || {FS}(root.screen)) ? WlrLayer.Overlay : WlrLayer.Top, {{'),
    ("fullscreen-overlay launcher", "Modals/DLauncherV2/DLauncherV2ModalHost.qml",
     'LayerShell.fromEnv("DMS_MODAL_LAYER", root.usesOverlayLayer ? WlrLayer.Overlay : WlrLayer.Top, {',
     f'LayerShell.fromEnv("DMS_MODAL_LAYER", (root.usesOverlayLayer || {FS}(root.effectiveScreen)) ? WlrLayer.Overlay : WlrLayer.Top, {{'),
    ("fullscreen-overlay modals", "Modals/Common/DModalHost.qml",
     'root.useOverlayLayer ? WlrLayer.Overlay : LayerShell.fromEnv("DMS_MODAL_LAYER", WlrLayer.Top, {',
     f'(root.useOverlayLayer || {FS}(root.effectiveScreen)) ? WlrLayer.Overlay : LayerShell.fromEnv("DMS_MODAL_LAYER", WlrLayer.Top, {{'),

    # fullscreen-blur: no own blur for a panel lifted over a fullscreen window
    # (see the header). One per WindowBlur in each host.
    ("fullscreen-blur popout connected", "Widgets/DPopoutHost.qml",
     "                blurEnabled: !root.frameOwnsConnectedChrome && (!root.usesConnectedSurfaceChrome || Theme.connectedSurfaceBlurEnabled)\n",
     f"                blurEnabled: !root.frameOwnsConnectedChrome && (!root.usesConnectedSurfaceChrome || Theme.connectedSurfaceBlurEnabled) && !(root.effectivePopoutLayer === WlrLayer.Overlay && {FS}(root.screen))\n"),
    ("fullscreen-blur popout", "Widgets/DPopoutHost.qml",
     "                targetWindow: contentWindow\n"
     "                surfaceColor: Theme.readableSurface\n",
     "                targetWindow: contentWindow\n"
     f"                blurEnabled: !(root.effectivePopoutLayer === WlrLayer.Overlay && {FS}(root.screen))\n"
     "                surfaceColor: Theme.readableSurface\n"),
    ("fullscreen-blur launcher connected", "Modals/DLauncherV2/DLauncherV2ModalHost.qml",
     "                blurEnabled: !root.frameOwnsConnectedChrome\n"
     "                surfaceColor: root.backgroundColor\n",
     f"                blurEnabled: !root.frameOwnsConnectedChrome && !(root.effectiveLauncherLayer === WlrLayer.Overlay && {FS}(root.effectiveScreen))\n"
     "                surfaceColor: root.backgroundColor\n"),
    ("fullscreen-blur launcher", "Modals/DLauncherV2/DLauncherV2ModalHost.qml",
     "                targetWindow: contentWindow\n"
     "                surfaceColor: root.backgroundColor\n"
     "                readonly property real s: Math.min(1, modalContainer.publishedScale)\n",
     "                targetWindow: contentWindow\n"
     f"                blurEnabled: !(root.effectiveLauncherLayer === WlrLayer.Overlay && {FS}(root.effectiveScreen))\n"
     "                surfaceColor: root.backgroundColor\n"
     "                readonly property real s: Math.min(1, modalContainer.publishedScale)\n"),
    ("fullscreen-blur modals", "Modals/Common/DModalHost.qml",
     "            blurEnabled: !root.frameOwnsConnectedChrome\n"
     "            surfaceColor: root.effectiveBackgroundColor\n",
     f"            blurEnabled: !root.frameOwnsConnectedChrome && !(root.effectiveModalLayer === WlrLayer.Overlay && {FS}(root.effectiveScreen))\n"
     "            surfaceColor: root.effectiveBackgroundColor\n"),
]
for name, rel, old, new in patches:
    path = root / rel
    text = path.read_text()
    if text.count(old) != 1:
        sys.exit(f"patch {name}: anchor not found in {rel}")
    path.write_text(text.replace(old, new))
EOF
then
    log "patching failed; staying stock"
    rm -rf "$tmp"
    wait
    exit
fi

echo "$ver" >"$tmp/.dms-version"
rm -rf "$UI" && mv "$tmp" "$UI"
log "built patched UI for $ver; switching over"

dms kill >/dev/null 2>&1
for _ in $(seq 1 30); do pgrep -x qs >/dev/null 2>&1 || break; sleep 0.2; done
exec dms run -c "$UI"
