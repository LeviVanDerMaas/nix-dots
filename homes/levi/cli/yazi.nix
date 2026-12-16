{ pkgs, config, lib, fns, ... }:

let
  catppuccin-mocha-flavor = pkgs.fetchFromGitHub {
    owner = "yazi-rs";
    repo = "flavors";
    rev = "c02c804bb7c8873da8182745654fb57dc63b7348";
    hash = "sha256-YbSD+FKNGNfqdhOnCVd7ZC52AVWdSkMurG4fN7xdjCI=";
    rootDir = "catppuccin-mocha.yazi";
  };
in
{
  # Shell integration
  home.shellAliases.yazi = "y";
  programs.yazi = {
    shellWrapperName = "y";
    enableBashIntegration = true;
  };

  programs.yazi = {
    enable = true;

    flavors = { catppuccin-mocha = catppuccin-mocha-flavor; };
    theme = { flavor = { dark = "catppuccin-mocha"; }; };

    settings = {

      mgr = {
        ratio = [1 2 5];
        scrolloff = 8;
        sort_by = "natural";
      };

      # Yazi uses `find` to get MIMEtypes.
      opener = {
        edit = [{ run = "\${EDITOR:-vi} %s"; block = true; desc = "$EDITOR"; }];
        play = [{ run = "vlc %s"; orphan = true; desc = "VLC Media Player"; }];
        extract = [{ run = "ya pub extract --list %s"; desc = "Extract here"; }];
        gui-manager = [{ run = "dolphin %s"; orphan = true; desc = "Dolphin"; }];
        xdg-open = [{ run = "xdg-open %s"; orphan = true; desc = "Open (XDG)"; }];
      };
      open.rules = [ # override defaults, that is they become unset
        { url = "*/"; use = [ "edit" "xdg-open" "gui-manager" ]; } # folders
        { mime = "text/*"; use = [ "edit" "xdg-open" ]; } # Plain text
        # Javascript and JSON may be considered application instead of text MIMEs because reasons.
        { mime = "*/javascript"; use = [ "edit" "xdg-open" ]; }
        { mime = "application/{json,ndjson}"; use = [ "edit" "xdg-open" ]; }
        { mime = "{audio,video}/*"; use = [ "play" ]; } # Media
        { mime = "application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}"; use = [ "extract" "xdg-open" "gui-manager" ]; }

        # Empty file
        { mime = "inode/empty"; use = [ "edit" ]; }
        { mime = "*"; use = [ "xdg-open" ]; }
      ];
    };

    keymap = {
      mgr.prepend_keymap = [ # prepend, so prioritizes but does not override defaults
        # Process
        { on = "q"; run = "quit --no-cwd-file"; desc = "Quit without outputting cwd-file"; }
        { on = "Q"; run = "quit"; desc = "Quit the process"; }
        { on = "<C-c>"; run = "close --no-cwd-file"; desc = "Close the current tab, or quit if it's last"; }
        { on = "e"; run = "shell --orphan -- dolphin ."; desc = "Open directory in Dolphin"; }

        # Navigation
        { on = "K"; run = "seek -10"; desc = "Seek up 10 units in the preview"; }
        { on = "J"; run = "seek 10"; desc = "Seek down 10 units in the preview"; }

        # File searching and jumping
        { on = ["f" "f"]; run = "filter --smart"; desc = "Filter files"; }
        { on = ["f" "d"]; run = "search --via=fd"; desc = "Search files by name via fd"; }
        { on = ["f" "r"]; run = "search --via=rg"; desc = "Search files by content via ripgrep"; }
        { on = ["f" "z"]; run = "plugin fzf"; desc = "Jump to a file/directory via fzf"; }
        { on = "z"; run = "plugin zoxide"; desc = "Jump to a directory via zoxide"; }


        # Selection
        # cannot use shift-space: https://github.com/sxyazi/yazi/issues/4568
        { on = "<C-Space>"; run = [ "toggle" "arrow -1" ]; desc = "Toggle the current selection state (upward)"; }
      ];
    };
  };
}
