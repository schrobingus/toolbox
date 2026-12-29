{ lib, pkgs, pkgs-stable, ... }:

let

  # For Emacs 31 on Darwin, Emacs Plus Commit f0aa81d.
  # These are specifically only for Darwin.
  emacsPlusPatches = [
    # COMMUNITY PATCHES
    (pkgs.fetchpatch { # Unfuck the TTY/PTY buffer on macOS with aggressive read buffering.
      url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/f0aa81d334b739e6fc467b1dfa36e8e2bbd36226/community/patches/aggressive-read-buffering/emacs-31.patch";
      sha256 = "sha256-4w8/310XDuLROZfiwxfnqmBWZtinIT3EomcKLh8d58A=";
    })

    # DEFAULT PATCHES
    (pkgs.fetchpatch { # Fix window freezing without cursor pinwheel.
      url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/f0aa81d334b739e6fc467b1dfa36e8e2bbd36226/patches/emacs-31/fix-ns-appdefined-window.patch";
      sha256 = "sha256-OzE5NCneQ1TQwGUMBhW/FSJJsoJ+EiTX0Ot0WSvVxfc=";
    })
    (pkgs.fetchpatch { # Fix the window not focusing on launch.
      url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/f0aa81d334b739e6fc467b1dfa36e8e2bbd36226/patches/emacs-31/fix-ns-launch-focus.patch";
      sha256 = "sha256-l8infGnGXAQxBbRz/D+J1RgcSQupnvUj/wKPEQ6ezmA=";
    })
    (pkgs.fetchpatch { # Fix font lookup crashing during frame layout redisplay.
      url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/f0aa81d334b739e6fc467b1dfa36e8e2bbd36226/patches/emacs-31/fix-ns-layout-crash.patch";
      sha256 = "sha256-pIx1yLiFVxVKFAlejTZaCiJB5pJLAfSJljysdQDlitQ=";
    })
    (pkgs.fetchpatch { # Fix crash related to scrolling on Mac.
      url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/f0aa81d334b739e6fc467b1dfa36e8e2bbd36226/patches/emacs-31/fix-ns-scroll-crash.patch";
      sha256 = "sha256-syC9un5Vy1+bmBWIc+TEwTCM/nfPIxd4IhWYdEfP4qE=";
    })
    (pkgs.fetchpatch { # Refresh x-colors during NS initialization.
      url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/f0aa81d334b739e6fc467b1dfa36e8e2bbd36226/patches/emacs-31/fix-ns-x-colors.patch";
      sha256 = "sha256-oe3DFgEXwp0cZJl+ufWqTonaeWSliikTRsVDNbcy4Yw=";
    })
    (pkgs.fetchpatch { # Provide an undecorated frame with rounded corners.
      url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/f0aa81d334b739e6fc467b1dfa36e8e2bbd36226/patches/emacs-31/round-undecorated-frame.patch";
      sha256 = "sha256-KCMEvJzN1OkwFYoMLpZghvdeoO1Ckcxk3Mo19YAf850=";
    })
    (pkgs.fetchpatch { # Make Emacs aware of light / dark mode changes.
      url = "https://raw.githubusercontent.com/d12frosted/homebrew-emacs-plus/b7f47101868eeda09ec75251eabb0cce7446abb2/patches/emacs-31/system-appearance.patch";
      sha256 = "sha256-4+2U+4+2tpuaThNJfZOjy1JPnneGcsoge9r+WpgNDko=";
    })
  ];

  cflags = lib.concatStringsSep " " ([
    "-O3"                            # Aggressive (build) compilation.
    "-fno-math-errno"                # Don't set errno after math functions.
    "-funsafe-math-optimizations"    # Reorders and transforms float ops.
    "-fno-finite-math-only"          # Still put in safeguards for NaN.
    "-fno-trapping-math"             # Gives more freedom for float operations.
    "-freciprocal-math"              # Calculate x/y as x * 1/y.
    "-fno-rounding-math"             # Assume the rounding mode is round-to-nearest.
    "-fassociative-math"             # Allow float manipulation to be reordered.
    "-fno-signed-zeros"              # Treat -0.0 and +0.0 as identical.
    "-funroll-loops"                 # Unroll loops whose iteration is obvious.
    "-fomit-frame-pointer"           # Don't maintain a frame pointer.

    # Target the CPU the build runs on for optimization, but executables lose portability entirely.
    "-march=native"
    "-mtune=native"
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    "-fno-signaling-nans"    # Disable signaling NaNs.
    "-frename-registers"     # Dependency reduction, great for ARM.
  ]);

  emacsPackage =
    if pkgs.stdenv.hostPlatform.isLinux
    then pkgs-stable.emacs31-pgtk
    else pkgs-stable.emacs31;

in {
  environment.systemPackages = [ (emacsPackage.overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [])
              ++ (lib.optionals pkgs.stdenv.hostPlatform.isDarwin emacsPlusPatches);

    configureFlags = (oldAttrs.configureFlags or []) ++ [
      "--with-native-compilation"    # Enable native compilation for Elisp.
      "--with-modules"               # Enable dynamic module loading.
      "--with-tree-sitter"           # Enable Treesitter.
      "--with-gnutls"                # Enable TLS.
      "--with-json"                  # Enable the Jansson-powered JSON parser.
      "--with-rsvg"                  # Enable SVG rendering.
      "--with-xml2"                  # Enable XML support.
      "--with-wide-int"              # Enable 64-bit integers no matter what.
    ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      # NOTE: Doesn't work on Linux, so it's Darwin only. Supposedly reliant on Nixpkgs PR #365784.
      "--with-xwidgets"              # Enable XWidgets support, including a WebKit buffer.
    ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      "--with-cairo"        # Enable Cairo-based drawing by default.
      "--with-harfbuzz"     # Enable better font rendering with Harfbuzz.
      "--with-dbus"         # Enact desktop protocols such as notifications.
      "--with-sound=yes"    # Enable Alsa sound playback.
    ];

    env = (oldAttrs.env or {}) // {
      NIX_CFLAGS_COMPILE = (oldAttrs.env.NIX_CFLAGS_COMPILE or "") + " " + cflags;
    };
  })) ];
}
