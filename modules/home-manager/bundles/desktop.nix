# Convenience bundle: the full set of opt-in GUI/desktop apps. Import this
# (alongside common) on machines that want "everything", or skip it and import
# individual programs/* modules to pick and choose.
#
# macOS-only modules (aerospace, jankyborders, sketchybar) self-guard on
# stdenv.hostPlatform.isDarwin, so importing this bundle on Linux is a no-op for those.
{...}: {
  imports = [
    ../programs/brave
    ../programs/vivaldi
    ../programs/qutebrowser
    ../programs/vscode
    ../programs/wezterm
    ../programs/ghostty
    # Disabled: switched to OmniWM. Re-enable to fall back to Aerospace.
    # ../programs/aerospace
    ../programs/jankyborders
    # Disabled: sketchybar removed for now. Re-enable to bring it back.
    # ../programs/sketchybar
  ];
}
