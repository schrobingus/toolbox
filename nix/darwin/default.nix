{ ... }:

{
  nix.enable = false; # Let the Nix install sort things out.

  system.stateVersion = 4;

  system.primaryUser = "brent";

  environment.variables.RUSTFLAGS = "-Clinker=/usr/bin/ld";
  environment.variables.MACOSX_DEPLOYMENT_TARGET = "14.0";

  nixpkgs.hostPlatform = "aarch64-darwin";
}
