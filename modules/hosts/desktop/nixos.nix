{ withSystem, ... }: {

  flake.nixosModules."desktop/nixos" = withSystem "x86_64-linux" (
    { pkgs, inputs', self', ... }: {

      system.stateVersion = "25.05";

      # Nix Settings
      nixpkgs.config = {
        allowUnfree = true;
      };

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operators"
      ];

      imports = [
        # Include the results of the hardware scan.
        ./_hardware-configuration.nix
      ];

      # Bootloader.
      boot.loader.grub.enable = true;
      boot.loader.grub.device = "/dev/sda";
      boot.loader.grub.useOSProber = true;

      boot.kernelParams = [
        # These help fix an issue with an external
        # drive getting lost after suspends
        "usbcore.autosuspend=-1"
        "xhci_hcd.quirks=270336"
        # Suspend keeps hanging at "PM: suspend entry" with no resume,
        # requiring a hard reset. This logs per-device suspend/resume
        # ordering so the next hang shows which device actually stalled.
        "pm_debug_messages"
      ];

      # Networking
      networking.hostName = "nixos";
      networking.networkmanager.enable = true;

      # Locale
      time.timeZone = "America/Los_Angeles";
      i18n.defaultLocale = "en_US.UTF-8";
      i18n.extraLocaleSettings = {
        LC_ADDRESS = "en_US.UTF-8";
        LC_IDENTIFICATION = "en_US.UTF-8";
        LC_MEASUREMENT = "en_US.UTF-8";
        LC_MONETARY = "en_US.UTF-8";
        LC_NAME = "en_US.UTF-8";
        LC_NUMERIC = "en_US.UTF-8";
        LC_PAPER = "en_US.UTF-8";
        LC_TELEPHONE = "en_US.UTF-8";
        LC_TIME = "en_US.UTF-8";
      };

      # Graphics and Desktop
      services.xserver = {
        enable = true;
        videoDrivers = [ "nvidia" ];
        xkb = {
          layout = "us";
          variant = "";
        };
      };
      hardware.nvidia = {
        # Use the open source drivers
        # Recommended for RTX 20-Series
        open = false;
        modesetting.enable = true;
        powerManagement.enable = true;
        nvidiaSettings = true;
        # Keeps the GPU initialized instead of idling at P8, so CUDA
        # contexts (e.g. ollama) don't take 20-30s to cold-start and
        # blow past ollama's 30s GPU-discovery timeout, falling back to CPU.
        nvidiaPersistenced = true;
      };
      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };

      # For Login screen
      services.displayManager.sddm.enable = true;
      programs.hyprland.enable = true;
      programs.hyprland.withUWSM = true;
      services.dbus.enable = true;
      # For running commands as sudo
      security.polkit.enable = true;

      # Enable for external drive discovery
      # and auto mounting
      services.udisks2.enable = true;
      services.gvfs.enable = true;
      services.devmon.enable = true;

      hardware.logitech.wireless.enable = true;

      programs.fuse.userAllowOther = true;

      # Lets generic dynamically-linked Linux binaries run unpatched
      # (e.g. aapt2 and other prebuilt tools Gradle/Android Studio pull
      # from Google Maven, which aren't built for NixOS).
      programs.nix-ld.enable = true;

      # Enable CUPS to print documents.
      services.printing.enable = true;

      # Enable sound with pipewire.
      services.pulseaudio.enable = false;
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };

      hardware.usb.wakeupDisabled = [
        # Keyboard
        {
          vendor = "04b4";
          product = "0818";
        }
        # Mouse
        {
          vendor = "25a7";
          product = "fa07";
        }
      ];

      # System Packages
      environment.systemPackages = with pkgs; [
        usbutils
        jellyfin
        jellyfin-web
        jellyfin-ffmpeg
        ntfs3g
      ];

      # User Packages
      users.users.jeff = {
        isNormalUser = true;
        description = "Jeff";
        extraGroups = [
          "networkmanager"
          "wheel"
          # For Android Studio
          "kvm"
          "adbusers"
          # For Nvidia
          "video"
          # For autoloading external drives
          "storage"
          # For cryptomator
          "fuse"
          # For paperless
          "paperless"
        ];

        packages = let
          fromNixpkgs = with pkgs; [
            aichat # LLM terminal interface
            age # secrets generation
            android-studio
            android-tools
            cryptomator # encrypted vault manager
            # disabled until I can figure out
            # how to block history for KeePassXC
            # cliphist # Clipboard history
            discord # social app
            grim # Wayland Screenshots
            gnucash # accounting
            hledger # cli accounting
            jq # cli json parsing
            keepassxc # password manager
            libreoffice-qt # office stuff
            lxsession # gui sudoo entry
            musescore # music notation
            # nautilus # file manager separate from gnome
            nil # nix LSP server
            nixfmt-tree # Nix code formatter
            obsidian # notes
            pavucontrol # GUI for audio devices
            rsync # file sync, mainly for playlist sync
            sops # secrets
            slurp # Wayland region selector (screenshots)
            swappy # Screenshot annotator
            ueberzugpp # image rendering in terminal via X11
            vivaldi # web browser
            vlc # media player
            whatsie # whatsapp client
            wf-recorder # Screen recording
            wl-clipboard # Wayland terminal Copy/Pasting command
            wofi-emoji # emoji picker
            zoom-us
          ];
          fromModule = [ self'.packages.quodlibet ];
        in fromNixpkgs ++ fromModule;
      };

      # Fonts
      fonts.packages = with pkgs; [
        nerd-fonts.fira-code
        nerd-fonts.fira-mono
        nerd-fonts.dejavu-sans-mono
      ];


      services.jackett = {
        enable = true;
        package = inputs'.nixpkgs.legacyPackages.jackett;
      };

      services.ollama = {
        enable = true;
        package = pkgs.ollama-cuda;
        loadModels = [
          "qwen3:8b"
          "deepseek-coder:6.7b"
          "embeddinggemma:300m"
        ];
        environmentVariables = {
          LD_LIBRARY_PATH = "/run/opengl-driver/lib:/run/opengl-driver-32/lib";
        };
      };

      services.tailscale.enable = true;
    }
  );
}
