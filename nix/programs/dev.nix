{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    uv ty # jupyter marimo
    rustc cargo clippy rust-analyzer
    go gopls
    nodejs_26
    ghc stack cabal-install haskell-language-server
    gfortran fortran-language-server
    luajit luarocks
    # NOTE: should use devenv flake instead of nixpkgs equivalent
    # devenv # gnumake gcc
    cmake pkg-config meson ninja
    openjdk17 jdt-language-server gradle maven
    kotlin kotlin-language-server
    dart flutter
    android-tools heimdall
    qemu
  ];

  # programs.java.enable = true;
  environment.variables = {
    JAVA_HOME = "${pkgs.javaPackages.compiler.openjdk17.home}";
  };
}
