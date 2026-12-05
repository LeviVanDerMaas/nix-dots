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
    nintendoSystemAlias = lib.mkEnableOption ''
      Runs a oneshot service that sets the system-alias to `"Nintendo
      ${config.networking.hostname}"`, each time the bluetooth daemon starts.
      This should fix the issue where a Nintendo Switch Pro Controller (or a
      JoyCon) may randomly disconnect while the rumble feature is on; it
      allegdly also fixes some other connection stability issues.

      Basically for some reason if the bluetooth controller's hostname does not
      start with "Nintendo", the controller enters a "sniff" mode where it
      operates at reduced bandwith to save power and only listens for incoming
      keepalive packets rather than sending keepalive pings. It is speculated
      that in this mode, the controller's (lower) bandwith can get overwhelmed
      whenever the device rumbles, causing packet queues to grow and the
      keepalive to be processed too late, causing the controller to drop the
      connection.
      https://github.com/DanielOgorchock/linux/issues/33#issuecomment-2855326528
    '';
  };

  config = lib.mkIf cfg.enable {
    hardware.bluetooth.enable = true;

    systemd.services.bluetoothNintendoSystemAlias = lib.mkIf cfg.nintendoSystemAlias {
      description = "Set Bluetooth adapter system alias to start with 'Nintendo'";
      after = [ "bluetooth.service" ];
      requires = [ "bluetooth.service" ];
      wantedBy = [ "bluetooth.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${config.hardware.bluetooth.package}/bin/bluetoothctl system-alias 'Nintendo ${config.networking.hostName}'";
      };
    };
  };
}
