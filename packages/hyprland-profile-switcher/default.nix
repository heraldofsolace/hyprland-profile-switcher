{
  writeShellApplication,
  libnotify,
  ...
}:
writeShellApplication {
  name = "hyprland-profile-switcher";
  runtimeInputs = [libnotify];
  text = builtins.readFile ./hyprland-profile-switcher.sh;
}
