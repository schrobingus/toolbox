{ config, lib, pkgs, inputs, ... }:

let
  llama-cpp-prism = pkgs.llama-cpp.overrideAttrs (oldAttrs: {
    src = pkgs.fetchFromGitHub {
      owner = "PrismML-Eng";
      repo = "llama.cpp";
      rev = "41c86f7d6d0ab27c5d0529958d7ee7aa3091309f";
      hash = "sha256-TBd1hyqHp4BuQrMUb8+tuO7pAb4OE47NPcz9mbOotac=";
    };
    cmakeFlags = (oldAttrs.cmakeFlags or []) ++ [
      "-DLLAMA_BUILD_UI=BOOL=TRUE"
      "-DLLAMA_USE_PREBUILT_UI=BOOL=FALSE"
    ];
    npmRoot = "tools/ui";
    npmDepsHash = "sha256-XLtEZsSFdk+2SyfXzBp8HQ2e27PQPpDCn1YjePU1/9w=";
    doCheck = false;
  });
  mlx-lm-metal = (pkgs.python314Packages.overrideScope (final: prev: {
    mlx-lm = prev.mlx-lm.overridePythonAttrs (oldAttrs: {
      doCheck = false;
      dependencies = (
        builtins.filter
	  (dep: dep.pname != "mlx")
          (oldAttrs.dependencies or []))
      ++ [ final.mlx-bin ];
    });
  })).mlx-lm;
  vllm-metal = inputs.nix-strix-halo.packages.aarch64-darwin.vllm-metal;
  opencode-compat = pkgs.writeShellApplication {
    # For older hardware.
    name = "opencode-compat";
    text = ''
        exec ${pkgs.nodejs}/bin/npx opencode-ai@latest "$@"
      '';
  };
in {
  environment.systemPackages = with pkgs; [
    huggingface-cli
    # llama-cpp-prism
    llama-cpp
    opencode
    pi-coding-agent
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    vllm-metal
    mlx-lm-metal
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    vllm
    opencode-compat
  ];
}
