{ config, lib, ... }:

let
  settings = config.services.hanix.hanixapp.resume;
in {
  options.services.hanix.hanixapp.resume.package = lib.mkOption {
    type = lib.types.package;
    default = null;
  };

  config = lib.mkIf settings.enabled {
    assertions = [
      {
        assertion = settings.package != null;
        message = "enabled HaNix resume app requires its package";
      }
    ];
    users.groups.resume = { };
    users.users.resume = {
      isSystemUser = true;
      group = "resume";
    };
    networking.firewall.allowedTCPPorts = [ 8092 ];
    systemd.services.resume = {
      description = "Public resume website";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = lib.mkForce [ ];
      serviceConfig = {
        ExecStart = "${settings.package}/bin/resume --host 0.0.0.0 --port 8092";
        User = "resume";
        Group = "resume";
        Restart = "no";
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
      };
    };
  };
}
