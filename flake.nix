{
  description = "Jacob Moss resume website as a HaNix application";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      package = pkgs.writeShellApplication {
        name = "resume";
        runtimeInputs = [ pkgs.python3 ];
        text = ''exec python3 ${./server.py} "$@"'';
      };
    in {
      packages.${system}.default = package;
      nixosModules.default = ./module.nix;
      hanixApps.resume = {
        schemaVersion = 1;
        appId = "hanix.resume";
        instanceId = "resume";
        version = "0.1.0";
        systems = [ system ];
        capabilities = { web = true; sso = false; storage = false; vip = true; };
        module = self.nixosModules.default;
        inherit package;
        units = [ "resume.service" ];
        mainUnit = "resume.service";
        port = 8092;
        readiness = "http";
        readinessPath = "/health";
        startupTimeout = 20;
        shutdownTimeout = 10;
        resources = { cpuShares = 50; memoryBytes = 67108864; };
        dependencies = [ ];
        storage = [ ];
      };
      checks.${system}.application = pkgs.runCommand "hanix-resume-application" {
        nativeBuildInputs = [ pkgs.python3 ];
      } ''
        cp -r ${./site} site
        cmp site/Jacob-Moss-Resume.html ${./site}/Jacob-Moss-Resume.html
        python3 -m py_compile ${./server.py}
        test -x ${package}/bin/resume
        touch $out
      '';
    };
}
