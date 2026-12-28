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

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "hyprlang";
      systemd.enable = false;
      settings = {
        general = {
          # Remove space around windows
          gaps_out = 0;
          gaps_in = 0;
        };
        monitor = [
          ",preferred,auto,1"
          "monitor=DP-4,2560x1440@169.83,1920x0,1"
        ];
        windowrule = [
          "match:class ^(jetbrains-.*)$ match:title ^(win[0-9]+)$, float 1"
          "match:class ^(jetbrains-.*)$ match:title ^(win[0-9]+)$, no_initial_focus 1"
        ];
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

        bind = let
          perWorkspace = mod: cmd: builtins.map 
            (i: "${mod},${builtins.toString i},${cmd},${builtins.toString i}") 
            [1 2 3 4 5 6 7 8 9];
        in module.config.common-lib.attr-values-flat {
          window = {
            position = [
              "SUPER+SHIFT,H,movewindow,l"
              "SUPER+SHIFT,J,movewindow,d"
              "SUPER+SHIFT,K,movewindow,u"
              "SUPER+SHIFT,L,movewindow,r"
            ];

            focus = [
              "SUPER,H,movefocus,l"
              "SUPER,J,movefocus,d"
              "SUPER,K,movefocus,u"
              "SUPER,L,movefocus,r"
            ];

            size = [
              "SUPER+ALT,H,resizeactive,-50 0"
              "SUPER+ALT,J,resizeactive,0 -50"
              "SUPER+ALT,K,resizeactive,0 50"
              "SUPER+ALT,L,resizeactive,50 0"
            ];

            state = [
              "SUPER,Q,killactive"
              "SUPER,F,togglefloating,"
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
              "SUPER+SHIFT,SPACE,exec, ${windowSwitcher}/bin/window-switcher"
            ];
          };

          launch.application = [
            "SUPER,Return,exec,alacritty"
            "SUPER,SPACE,exec,wofi --show drun"
          ];

          workspace = {
            focus = perWorkspace "SUPER+CTRL" "focusworkspaceoncurrentmonitor" ++ [
              "SUPER+CTRL,H,focusworkspaceoncurrentmonitor,m-1"
              "SUPER+CTRL,L,focusworkspaceoncurrentmonitor,m+1"
              "SUPER+CTRL,mouse_up,focusworkspaceoncurrentmonitor,m+1"
              "SUPER+CTRL,mouse_down,focusworkspaceoncurrentmonitor,m-1"
            ];

            shift = perWorkspace "SUPER+CTRL+SHIFT" "movetoworkspacesilent" ++ [
              "SUPER+CTRL+SHIFT,H,movetoworkspacesilent,r-1"
              "SUPER+CTRL+SHIFT,L,movetoworkspacesilent,r+1"
              "SUPER+SHIFT,mouse_up,movetoworkspacesilent,r+1"
              "SUPER+SHIFT,mouse_down,movetoworkspacesilent,r-1"
              "SUPER,M,movetoworkspacesilent,emptym+1"
            ];
          };

          volume = [
            "CTRL,F6,exec,wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
            "CTRL,F7,exec,wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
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
            "SUPER+CTRL,Q,exec,hyprlock"
            "SUPER+SHIFT+CTRL,Q,exec,${lockscreen}/bin/lock-screen"
            ''SUPER,P,exec,grim -g "$(slurp)" - | swappy -f -''
            "SUPER,code:60,exec,wofi-emoji"
          ];
        };

        bindm = [
          "SUPER,mouse:272,movewindow"
          "SUPER,mouse:273,resizewindow"
        ];

        cursor = {
          # Prevents stutter when customizing
          # the cursor
          no_hardware_cursors = true;
        };

        plugin = {
          hyprexpo = {
            columns = 3;
            gap_size = 5;
            bg_col = "rgb(111111)";
          };
        };

        misc = {
          # Makes resizing windows a bit smoother
          animate_manual_resizes = true;
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
        };

        input = {
          kb_layout = "us";
          kb_options = [ "ctrl:nocaps" ];
          follow_mouse = 1;
          natural_scroll = true;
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
      platformTheme.name = "gtk";
    };

    home.pointerCursor = {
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
