{ inputs, ... }: {
  flake.homeModules.nvf = { pkgs, lib, ... }: {

    imports = [ inputs.nvf.homeModules.default ];

    programs.nvf =
      let
        mxw-prolog = {
          package = pkgs.vimUtils.buildVimPlugin {
            pname = "mxw-prolog";
            version = "1.0";
            src = pkgs.fetchFromGitHub {
              owner = "mxw";
              repo = "vim-prolog";
              rev = "093235a78012032b7d53b0e06757bf919380bf3b";
              sha256 = "sha256-+g/McJ1YpjsBjFd6/Uojyl4p9pCCxUo2zQNxlEmJsYY=";
            };
          };
        };
      in
      {
        enable = true;
        defaultEditor = true;
        settings = {
          vim = {
            theme = {
              enable = true;
              default = "gruvbox";
              themes.gruvbox = {
                enable = true;
                setupOpts.style = "dark";
              };
            };
            viAlias = true;
            vimAlias = true;
            lsp.enable = true;
            statusline.lualine.enable = true;
            telescope.enable = true;
            autocomplete.nvim-cmp.enable = true;
            languages = {
              enableTreesitter = true;
              nix.enable = true;
              rust.enable = true;
            };

            options = {
              tabstop = 2;
              smartindent = true;
              shiftwidth = 2;
            };

            extraPlugins = {
              inherit mxw-prolog;
            };
          };
        };
      };
  };
}
