self: {
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.wayland.windowManager.hyprland;
in
  with lib; {
    options.wayland.windowManager.hyprland = {
      hyprland-profile-switcher = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Enable the Hyprland profile Switcher module.";
        };

        profiles = with types; let
          valueType =
            nullOr (oneOf [
              bool
              int
              float
              str
              path
              (attrsOf valueType)
              (listOf valueType)
            ])
            // {
              name = "Hyprland configuration value";
            };
        in
          mkOption {
            type = listOf (submodule {
              options = {
                name = mkOption {
                  type = types.str;
                  description = "Name of the profile.";
                };
                settings = mkOption {
                  type = valueType;
                  description = "Settings for this profile.";
                };
              };
            });
            default = [];
            description = "List of profiles, each with a name and settings.";
          };
      };
    };

    config = mkIf cfg.enable {
      assertions = [
        {
          assertion = let
            names = map (w: w.name) cfg.hyprland-profile-switcher.profiles;
            defaultCount = builtins.length (lib.filter (n: n == "default") names);
          in
            defaultCount == 1;
          message = "The profiles must have exactly one set with name 'default'.";
        }
        {
          assertion = let
            names = map (w: w.name) cfg.hyprland-profile-switcher.profiles;
          in
            names == lib.unique names;
          message = "All profile names must be unique.";
        }
      ];
      # Add your configuration here, for example:
      home.packages = with pkgs; [
        (callPackage ../../packages/hyprland-profile-switcher {})
      ];

      wayland.windowManager.hyprland.settings.source = [
        "./profile.conf"
      ];


      xdg = {
        configFile = builtins.listToAttrs (
          map (
            profile: {
              name = "hypr/profiles/" + profile.name + ".conf";
              value = {
                text = lib.hm.generators.toHyprconf {
                  attrs = profile.settings // {"$profile_NAME" = profile.name;};
                };
              };
            }
          )
          cfg.hyprland-profile-switcher.profiles
        );
      };
    };
  }
