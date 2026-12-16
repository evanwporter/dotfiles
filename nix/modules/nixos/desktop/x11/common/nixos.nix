{
    inputs,
    packagesDir,
    resourcesDir,
    ...
}:
{
    flake.modules.nixos.x11 =
        {
            lib,
            pkgs,
            ...
        }:
        let
            lockscreenBackground = resourcesDir + "/wallpaper/gruvbox-rainbow-nix.png";

            slock = pkgs.slock.overrideAttrs (old: {
                src = packagesDir + "/slock";
                buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.imlib2 ];
            });

            dmenu = pkgs.dmenu.overrideAttrs (_: {
                src = packagesDir + "/dmenu";
            });

            xhidecursor = pkgs.callPackage (packagesDir + "/xhidecursor/package.nix") { };
        in
        {
            imports = with inputs.self.modules.nixos; [
                powermenu
                picom
                xidlehook
            ];

            services.displayManager.ly.x11Support = lib.mkForce true;

            programs.slock = {
                enable = true;
                package = slock;
            };

            services.xserver = {
                enable = true;
                # Use standard DPI for the external 1080p display.
                dpi = 96;
                xkb.layout = "us";
            };

            services.libinput = {
                enable = true;
                touchpad.naturalScrolling = true;
            };

            environment.sessionVariables = {
                XCURSOR_SIZE = "24";
            };

            environment.etc."slock/bg.png".source = lockscreenBackground;

            home-manager.sharedModules = with inputs.self.modules.homeManager; [
                cursor
                x11
            ];

            environment.systemPackages = with pkgs; [
                brightnessctl
                dmenu
                dunst
                feh
                networkmanagerapplet
                libinput-gestures
                flameshot
                font-awesome
                pulseaudio
                xidlehook
                xdotool
                libx11
                libXcursor
                libxcb
                nautilus
                pavucontrol
                j4-dmenu-desktop
                xhidecursor
            ];
        };
}
