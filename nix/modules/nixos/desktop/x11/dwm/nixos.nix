{
    packagesDir,
    resourcesDir,
    ...
}:
{
    flake.modules.nixos.dwm =
        {
            config,
            pkgs,
            ...
        }:
        let
            wallpaper = resourcesDir + "/wallpaper/wp.png";

            dwm = pkgs.dwm.overrideAttrs (old: {
                src = packagesDir + "/dwm";
                buildInputs = (old.buildInputs or [ ]) ++ [
                    pkgs.libxcb
                    pkgs.libXcursor
                    pkgs.libxrandr
                    pkgs.imlib2
                ];
            });

            # dwm =
            #   pkgs.writeShellScriptBin "dwm" ''
            #       exec /home/evanp/dwm/dwm "$@"
            #   '';

            dwmblocks = pkgs.dwmblocks.overrideAttrs (_: {
                src = packagesDir + "/dwmblocks";
                postPatch = "";
            });

            xhidecursor = pkgs.callPackage (packagesDir + "/xhidecursor/package.nix") { };
            displayManager = pkgs.writeShellApplication {
                name = "dwm-displays";
                runtimeInputs = [
                    pkgs.coreutils
                    pkgs.gawk
                    pkgs.gnugrep
                    pkgs.xrandr
                    pkgs.systemd
                ];
                text = builtins.readFile ./displays.sh;
            };
        in
        {
            services.xserver = {
                windowManager.dwm = {
                    enable = true;
                    package = dwm;
                    extraSessionCommands = ''
                        ${displayManager}/bin/dwm-displays &
                        ${pkgs.feh}/bin/feh --no-fehbg --bg-scale ${wallpaper} &
                        ${dwmblocks}/bin/dwmblocks &
                        ${pkgs.dunst}/bin/dunst &
                        ${xhidecursor}/bin/xhidecursor &
                    '';
                };
            };
        };
}
