{ pkgs, config, lib, ... }:

let
  cfg = config.modules.hyprland.integrations.grimblast;
in
{
  options.modules.hyprland.integrations.grimblast = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Integrates grimblast (screenshots) and hyprpicker (color picker) with Hyprland keybinds.
      '';
    };
  };

  config = lib.mkIf (config.modules.hyprland.enable && cfg.enable) {
    home.packages = with pkgs; [
      grimblast # Officially supported Hyprland screenshot util script (nix wraps this with all of Hyprland btw)
      hyprpicker # Official color picker, also dep for grimblast's --freeze flag.
      wl-clipboard # Dep for both, nix wraps this in already, but this is not technically a required dep so eh.
    ];

    wayland.windowManager.hyprland.extraConfig = /* lua */ ''
      hl.bind("PRINT", DIS.exec_cmd("grimblast copy output"))
      hl.bind("SUPER + PRINT", DIS.exec_cmd("grimblast -no copysave output"))
      hl.bind("SHIFT + PRINT", DIS.exec_cmd("grimblast --freeze copy area"))
      hl.bind("CTRL + PRINT", DIS.exec_cmd("grimblast copy screen"))
      hl.bind("ALT + PRINT", DIS.exec_cmd("hyprpicker -anf hex"))
    '';
  };
}
