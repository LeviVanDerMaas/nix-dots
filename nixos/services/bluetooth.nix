{ config, lib, ... }:

let
  cfg = config.modules.bluetooth;
in
{
  options.modules.bluetooth = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
    };
    systemAlias = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        If not null, sets up a oneshot service that runs after the
        bluetooth service starts that sets the system-alias to the specified
        string. This somewhat roundabout way of doing it is because in
        most setups this cannot be directly set by a static config file.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.bluetooth.enable = true;

    systemd.services.bluetoothSetSystemAlias = lib.mkIf (cfg.systemAlias != null) {
      description = "Set Bluetooth adapter system alias to '${cfg.systemAlias}'";
      after = [ "bluetooth.service" ];
      requires = [ "bluetooth.service" ];
      wantedBy = [ "bluetooth.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${config.hardware.bluetooth.package}/bin/bluetoothctl system-alias ${lib.escapeShellArg cfg.systemAlias}";
      };
    };
  };
}
