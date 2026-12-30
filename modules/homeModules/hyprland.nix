module: {

  flake.homeModules.hyprland = { pkgs, config, ... }: {

    programs.kitty.enable = true;

    hyprland.startupServices = [
      "waybar"
      "mako"
      "nm-applet"
      "hyprpaper"
      "blueman-applet"
      # For password prompts
      "lxsession"
    ];

    wayland.windowManager.hyprland = let
      lib = pkgs.lib;
      lua = lib.generators.mkLuaInline;
      toLua = lib.generators.toLua { };
      # hl.bind(key, dispatcher[, opts])
      bind = key: dsp: { _args = [ key (lua dsp) ]; };
      exec = key: cmd: bind key "hl.dsp.exec_cmd(${toLua cmd})";
    in {
      enable = true;
      # Hyprland >= 0.55 only reads hyprland.lua
      configType = "lua";
      systemd.enable = false;
      settings = {
        monitor = [
          { output = ""; mode = "preferred"; position = "auto"; scale = 1; }
          { output = "DP-4"; mode = "2560x1440@169.83"; position = "1920x0"; scale = 1; }
        ];

        window_rule = [
          {
            name = "jetbrains-popups";
            match = { class = "^(jetbrains-.*)$"; title = "^(win[0-9]+)$"; };
            float = true;
            no_initial_focus = true;
          }
        ];

        config = {
          general = {
            # Remove space around windows
            gaps_out = 0;
            gaps_in = 0;
          };

          decoration = {
            # https://wiki.hypr.land/Configuring/Variables/#blur
            blur = {
              enabled = true;
              size = 6;
              new_optimizations = true;
              xray = true;
              popups = true;
            };
          };

          cursor = {
            # Prevents stutter when customizing
            # the cursor
            no_hardware_cursors = true;
          };

          misc = {
            # Makes resizing windows a bit smoother
            animate_manual_resizes = true;
            disable_hyprland_logo = true;
            disable_splash_rendering = true;
          };

          input = {
            kb_layout = "us";
            kb_options = "ctrl:nocaps";
            follow_mouse = 1;
            natural_scroll = true;
          };
        };

        bind = let
          perWorkspace = mod: dsp: builtins.map
            (i: let n = builtins.toString i; in bind "${mod} + ${n}" (dsp n))
            [1 2 3 4 5 6 7 8 9];
          focusWs = ws: "hl.dsp.focus({ workspace = ${toLua ws}, on_current_monitor = true })";
          moveWs = ws: "hl.dsp.window.move({ workspace = ${toLua ws}, follow = false })";
        in module.config.common-lib.attr-values-flat {
          window = {
            position = [
              (bind "SUPER + SHIFT + H" ''hl.dsp.window.move({ direction = "left" })'')
              (bind "SUPER + SHIFT + J" ''hl.dsp.window.move({ direction = "down" })'')
              (bind "SUPER + SHIFT + K" ''hl.dsp.window.move({ direction = "up" })'')
              (bind "SUPER + SHIFT + L" ''hl.dsp.window.move({ direction = "right" })'')
            ];

            focus = [
              (bind "SUPER + H" ''hl.dsp.focus({ direction = "left" })'')
              (bind "SUPER + J" ''hl.dsp.focus({ direction = "down" })'')
              (bind "SUPER + K" ''hl.dsp.focus({ direction = "up" })'')
              (bind "SUPER + L" ''hl.dsp.focus({ direction = "right" })'')
            ];

            size = [
              (bind "SUPER + ALT + H" "hl.dsp.window.resize({ x = -50, y = 0, relative = true })")
              (bind "SUPER + ALT + J" "hl.dsp.window.resize({ x = 0, y = -50, relative = true })")
              (bind "SUPER + ALT + K" "hl.dsp.window.resize({ x = 0, y = 50, relative = true })")
              (bind "SUPER + ALT + L" "hl.dsp.window.resize({ x = 50, y = 0, relative = true })")
            ];

            state = [
              (bind "SUPER + Q" "hl.dsp.window.close()")
              (bind "SUPER + F" ''hl.dsp.window.float({ action = "toggle" })'')
            ];

            switch = let 
              windowSwitcher = pkgs.writeShellApplication {
                name = "window-switcher";
                runtimeInputs = with pkgs; [
                  jq
                  wofi
                  hyprland
                ];
                text = builtins.readFile ./hyprland/scripts/_window-switch.sh;
              };
            in [
              (exec "SUPER + SHIFT + SPACE" "${windowSwitcher}/bin/window-switcher")
            ];
          };

          launch.application = [
            (exec "SUPER + Return" "alacritty")
            (exec "SUPER + SPACE" "wofi --show drun")
          ];

          workspace = {
            focus = perWorkspace "SUPER + CTRL" focusWs ++ [
              (bind "SUPER + CTRL + H" (focusWs "m-1"))
              (bind "SUPER + CTRL + L" (focusWs "m+1"))
              (bind "SUPER + CTRL + mouse_up" (focusWs "m+1"))
              (bind "SUPER + CTRL + mouse_down" (focusWs "m-1"))
            ];

            shift = perWorkspace "SUPER + CTRL + SHIFT" moveWs ++ [
              (bind "SUPER + CTRL + SHIFT + H" (moveWs "r-1"))
              (bind "SUPER + CTRL + SHIFT + L" (moveWs "r+1"))
              (bind "SUPER + SHIFT + mouse_up" (moveWs "r+1"))
              (bind "SUPER + SHIFT + mouse_down" (moveWs "r-1"))
              (bind "SUPER + M" (moveWs "emptym+1"))
            ];
          };

          volume = [
            (exec "CTRL + F6" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
            (exec "CTRL + F7" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+")
          ];
          misc = let 
            lockscreen = pkgs.writeShellApplication {
              name = "lock-screen";
              runtimeInputs = with pkgs; [
                hyprlock
              ];
              text = builtins.readFile ./hyprland/scripts/_lock-screen.sh;
            };
          in [
            (exec "SUPER + CTRL + Q" "hyprlock")
            (exec "SUPER + SHIFT + CTRL + Q" "${lockscreen}/bin/lock-screen")
            (exec "SUPER + P" ''grim -g "$(slurp)" - | swappy -f -'')
            (exec "SUPER + code:60" "wofi-emoji")
          ];

          mouse = [
            { _args = [ "SUPER + mouse:272" (lua "hl.dsp.window.drag()") { mouse = true; } ]; }
            { _args = [ "SUPER + mouse:273" (lua "hl.dsp.window.resize()") { mouse = true; } ]; }
          ];
        };
      };
    };

    programs.wofi.enable = true;

    programs.hyprlock = {
      enable = true;
      settings = {
        general = {
          hide_cursor = true;
        };
        background = [
          {
            color = "rgba(0,0,0,1.0)";
            blur_passes = 0;
          }
        ];
        input-field = [
          {
            size = "200, 50";
            position = "0m -80";
            dots_center = true;
            fade_on_empty = false;
            font_color = "rgb(202, 211, 245)";
            inner_color = "rgb(91, 96, 120)";
            outer_color = "rgb(24, 25, 38)";
            outline_thickness = 5;
          }
        ];
      };
    };

    services.mako.enable = true;

    services.wlsunset = {
      enable = true;
      latitude = 34.03;
      longitude = -118.35;
    };

    dconf = {
      enable = true;
      settings = {
        "org/gnome/desktop/interface" = {
          gtk-theme = "catppuccin-macchiato-mauve-compact";
          color-scheme = "prefer-dark";
        };
      };
    };

    qt = {
      enable = true;
      platformTheme.name = "gtk3";
    };

    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 12;
    };

    gtk = {
      enable = true;
      iconTheme = {
        package = pkgs.catppuccin-papirus-folders.override {
          flavor = "macchiato";
          accent = "lavender";
        };
        name = "Papirus-Dark";
      };
      theme = {
        name = "catppuccin-macchiato-mauve-compact";
        package = pkgs.catppuccin-gtk.override {
          accents = [ "mauve" ];
          variant = "macchiato";
          size = "compact";
        };
      };
      gtk3.extraConfig = {
        Settings = ''
          gtk-application-prefer-dark-theme=1
        '';
      };
      gtk4.extraConfig = {
        Settings = ''
          gtk-application-prefer-dark-theme=1
          gtk-overlay-scrolling=true
        '';
      };
      gtk4.theme = config.gtk.theme;
    };

  };
}
