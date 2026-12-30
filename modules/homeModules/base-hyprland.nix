{ lib, ... }: {

  flake.homeModules.base-hyprland = { pkgs, config, ... }: {
    options.hyprland.startupServices = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Modular bucket for adding Hyprland exec-once commands";
    };

    config.wayland.windowManager.hyprland.settings.on = [{
      _args = [
        "hyprland.start"
        (lib.generators.mkLuaInline (
          "function()\n"
          + lib.concatMapStrings
              (cmd: "  hl.exec_cmd(${lib.generators.toLua { } cmd})\n")
              config.hyprland.startupServices
          + "end"
        ))
      ];
    }];
  };
}