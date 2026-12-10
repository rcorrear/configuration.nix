{ inputs, ... }:
{
  flake-file.inputs.sekka.url = "git+https://github.com/bitemyapp/sekka?shallow=1";

  den.aspects.aizome.nixos =
    { pkgs, ... }:
    let
      upstream = inputs.sekka.lib.components.aizome.packages.${pkgs.stdenv.hostPlatform.system}.aizome;
    in
    {
      imports = [ inputs.sekka.nixosModules.aizome ];

      programs.aizome = {
        enable = true;
        # The upstream launcher passes POSIX shell syntax to $SHELL, which
        # fails when the user's login shell is fish. Keep the cached package
        # and patch only the launcher until upstream handles non-POSIX shells.
        package = pkgs.symlinkJoin {
          name = "aizome-fix-login-shell";
          paths = [ upstream ];
          passthru = { inherit (upstream) chanoma; };
          postBuild = ''
            rm "$out/bin/aizome-session"
            cp ${upstream}/bin/aizome-session "$out/bin/aizome-session"
            chmod u+w "$out/bin/aizome-session"
            substituteInPlace "$out/bin/aizome-session" \
              --replace-fail 'exec "$SHELL" -l -c' 'exec "${pkgs.bash}/bin/bash" -l -c'
          '';
        };
      };

      nix.settings = {
        extra-substituters = [ "https://cache.sekka.computer" ];
        extra-trusted-public-keys = [
          "cache.sekka.computer-1:JJsOkmRt3iCwjvJrol8x2a7euU+kMV7iHaDSFzofA+Y="
        ];
      };
    };
}
