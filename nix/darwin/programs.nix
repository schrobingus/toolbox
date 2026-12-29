{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    cocoapods xcodes utm
  ];
}
