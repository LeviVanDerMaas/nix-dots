{ config, pkgs, lib, osConfig ? {}, ... }:

let
  cfg = config.modules.hyprland;
in
{
  config = lib.mkIf cfg.enable {
    modules.noctalia = {
      enable = true;
    };

    modules.hyprland.integrations.grimblast.enable = false; # Let Noctalia handle screenshots.

    # Main config
    wayland.windowManager.hyprland.extraConfig = /* lua */ ''
      hl.on("hyprland.start", function ()
        hl.exec_cmd("noctalia")
      end)
      require("restart-updated-noctalia")

      hl.layer_rule {
        name = "noctalia",
        match = { namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$" },
        no_anim = true,
        blur = true,
        blur_popups = true,
        ignore_alpha = 0.5
      }
      -- The bar's layer, however, will get to slide in and out when its layer is created or removed.
      -- (different from Noctalia's internal bar hiding mechanism, which does not delete the layer).
      hl.layer_rule {
        match = { namespace = "^noctalia-bar-.+$" },
        no_anim = false,
        animation = "slide"
      }

      local function noctBind(keys, cmd, flags)
        hl.bind(keys, DIS.exec_cmd("noctalia msg " .. cmd), flags or {})
      end
      -- Bar on overlay layer while Super_L is held. Hyprland can miss the release, so also poll it.
      local barTimer
      local function barLayer(layer) hl.exec_cmd("noctalia msg bar-layer-set " .. layer) end
      local function barTop() barTimer:set_enabled(false); barLayer("top") end
      barTimer = hl.timer(function()
        if hl.is_key_down("Super_L") then barLayer("overlay") else barTop() end
      end, { timeout = 250, type = "repeat" })
      barTimer:set_enabled(false)
      hl.bind("Super_L", function() barTimer:set_enabled(true) end, { transparent = true })
      hl.bind("Super_L", barTop, { transparent = true, release = true })
      -- UI toggles
      noctBind("SUPER + SPACE", "panel-toggle launcher")
      noctBind("SUPER + ALT + SPACE", "panel-toggle launcher /win")
      noctBind("ALT + TAB", "window-switcher")
      noctBind("SUPER + X", "panel-toggle clipboard")
      -- Screenshots & color picker (the SUPER variant saves each file, the non-SUPER just copies
      noctBind("PRINT", "screenshot-fullscreen --copy-to-clipboard --no-save-to-file")
      noctBind("CTRL + PRINT", "screenshot-fullscreen --copy-to-clipboard --no-save-to-file all")
      noctBind("SHIFT + PRINT", "screenshot-region --freeze-screen --copy-to-clipboard --no-save-to-file")
      noctBind("SUPER + PRINT", "screenshot-fullscreen --copy-to-clipboard --save-to-file")
      noctBind("SUPER + CTRL + PRINT", "screenshot-fullscreen --copy-to-clipboard --save-to-file all")
      noctBind("SUPER + SHIFT + PRINT", "screenshot-region --freeze-screen --copy-to-clipboard --confirm-region --save-to-file")
      noctBind("ALT + PRINT", "color-pick")
      -- Media controls
      noctBind("XF86AudioPlay", "media toggle", { locked = true })
      noctBind("XF86AudioStop", "media stop", { locked = true })
      noctBind("XF86AudioNext", "media next", { locked = true })
      noctBind("XF86AudioPrev", "media previous", { locked = true })
      noctBind("SHIFT + XF86AudioNext", "media next-player", { locked = true })
      noctBind("SHIFT + XF86AudioPrev", "media previous-player", { locked = true })
      -- For the below to v4 had a native IPC call for it, but v5 doesn't as of yet.
      hl.bind("XF86AudioForward", DIS.exec_raw("playerctl position 5+"), { locked = true, repeating = true })
      hl.bind("XF86AudioRewind", DIS.exec_raw("playerctl position 5-"), { locked = true, repeating = true })
      -- System controls
      noctBind("XF86AudioRaiseVolume", "volume-up", { locked = true, repeating = true })
      noctBind("XF86AudioLowerVolume", "volume-down", { locked = true, repeating = true })
      noctBind("XF86AudioMute", "volume-mute", { locked = true })
      noctBind("XF86AudioMicMute", "mic-mute", { locked = true })
      ${
        # If we didn't set brightness binds at the OS level (i.e. for builtin screens), then let Noctalia handle it
        let
          bctl = osConfig.modules.brightnessctl or {};
          osBinds = (bctl.enable or false) && (bctl.brightnessKeys.enable or false);
        in
        lib.optionalString (!osBinds) /* lua */ ''
          noctBind("XF86MonBrightnessUp", "brightness-up", { locked = true, repeating = true })
          noctBind("XF86MonBrightnessDown", "brightness-down", { locked = true, repeating = true })
          noctBind("SHIFT + XF86MonBrightnessUp", "brightness-up \\*", { locked = true, repeating = true })
          noctBind("SHIFT + XF86MonBrightnessDown", "brightness-down \\*", { locked = true, repeating = true })
        ''
      }
    '';

    # Upon config reload, check if the executable of the current running noctalia instance
    # is still at the same location as the one installed by the noctalia module. If not,
    # this implies that noctalia has been updated through Nix, so restart it.
    # NOTE: The reason this is in a seperate file in xdg config is that this lets us avoid
    # rebuilding the full hyprland config everytime Noctalia updates, by importing this
    # file via the config dir instead; then only this file is rebuilt upon noctalia updates.
    xdg.configFile."hypr/restart-updated-noctalia.lua".text =
      let
      restart-updated-noctalia = pkgs.writeShellScript "hyprland-restart-updated-noctalia" ''
        noctaliaPid=$(pidof -s noctalia) || exit 0
        # Gotta do it this cursed way with dirs instead of the executables directly,
        # because the direct executable obtained for the running instance is .noctalia-wrapped
        runningNoctaliaDir=$(dirname $(realpath /proc/"$noctaliaPid"/exe))
        pathNoctaliaDir=${config.programs.noctalia.package}/bin
        if [ "$runningNoctaliaDir" != "$pathNoctaliaDir" ]; then
          hyprctl notify 1 5000 0 "Noctalia: detected updated installation, starting updated executable!"
          kill "$noctaliaPid"
          sleep 1 # Give noctalia enough time to actually properly shutdown
          hyprctl eval "hl.exec_cmd('$pathNoctaliaDir/noctalia -d')"
        fi
        '';
      in
      /* lua */ ''
        hl.on("config.reloaded", function ()
          hl.exec_cmd("${restart-updated-noctalia}")
        end)
      '';
  };
}
