{ pkgs, lib, config, ... }:

let
  cfg = config.modules.hyprland;
in
lib.mkIf cfg.enable {

  xdg.portal.extraPortals = with pkgs; [ xdg-desktop-portal-gtk ];
  modules.kdeConfig.xdg-desktop-portal-kde.enable = true;
  xdg.portal.config.hyprland = {
    default = "hyprland;kde;gtk";
  };
}
