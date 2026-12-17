{
    inputs,
    packagesDir,
    resourcesDir,
    ...
}:
{
    flake.modules.nixos.dwl =
        { pkgs, ... }:
        let
            wallpaper = resourcesDir + "/wallpaper/wp.png";
            dmenu-wayland = pkgs.dmenu-wayland.overrideAttrs (old: {
                patches = (old.patches or [ ]) ++ [ ./return-early.patch ];
            });
            powerMenu = pkgs.writeShellApplication {
                name = "powermenu";

                runtimeInputs = with pkgs; [
                    dmenu-wayland
                    systemd
                ];

                text = builtins.readFile ./powermenu.sh;
            };

            launcher = pkgs.writeShellApplication {
                name = "dwl-launcher";
                runtimeInputs = with pkgs; [
                    j4-dmenu-desktop
                    dmenu-wayland
                ];
                text = ''
                    exec j4-dmenu-desktop --dmenu='dmenu-wl -i -r -p Run: -h 36 -fn "JetBrainsMonoNL NFP Bold 20" -nb "#282828" -nf "#ebdbb2" -sb "#e78a3e" -sf "#fbf1c7"'
                '';
            };

            dwlUnwrapped =
                (pkgs.dwl.override {
                    enableXWayland = true;
                    wlroots_0_20 = pkgs.wlroots_0_19;
                }).overrideAttrs
                    (old: {
                        src = packagesDir + "/dwl";

                        buildInputs = old.buildInputs ++ [
                            pkgs.fcft
                            pkgs.libdrm
                        ];
                    });

            dwmblocks = pkgs.dwmblocks.overrideAttrs (_: {
                src = packagesDir + "/dwmblocks";
                postPatch = "";
                makeFlags = [
                    "CFLAGS=-DNO_X"
                    "LDFLAGS="
                ];
                installPhase = "install -Dm755 dwmblocks $out/bin/dwmblocks";
            });

            # TODO: I'd wrather we just overwrite the dwl application and add it to the path yk that way
            # we always spawn the dwmBlocks and background and stuff.

            startup = ''
                ${pkgs.swaybg}/bin/swaybg -i ${wallpaper} &

                ${pkgs.dbus}/bin/dbus-update-activation-environment \
                    --systemd \
                    WAYLAND_DISPLAY \
                    XDG_CURRENT_DESKTOP \
                    XDG_SESSION_DESKTOP

                ${pkgs.systemd}/bin/systemctl --user start dwl-session.target;
            '';

            # TODO: what is this?
            dwl = pkgs.writeShellApplication {
                name = "dwl";
                runtimeInputs = [ pkgs.coreutils ];
                text = ''
                    export PATH="${powerMenu}/bin:$PATH"
                    export PATH="${launcher}/bin:$PATH"
                    statusDir=$(mktemp -d)

                    # Create two named pipes. These are pipes that can be accessed via the filesystem path.
                    # They are for facilitating communication between two programs.
                    mkfifo "$statusDir/raw" "$statusDir/filtered"

                    # Launch dwmblocks in the background and redirect its output to the `raw` pipe
                    ${dwmblocks}/bin/dwmblocks -p > "$statusDir/raw" &

                    # Stores the PID of dwmblocks so I can terminate it later
                    blocksPid=$!

                    # This takes the output of `raw` and strips out control characters (stuff from the x11 module)
                    # and places the resulting text into filtered
                    ${pkgs.gnused}/bin/sed -u 's/[[:cntrl:]]//g' < "$statusDir/raw" > "$statusDir/filtered" & 

                    # PID of sed
                    filterPid=$!

                    cleanup() {
                        # Terminates dwmblocks and sed.
                        kill "$blocksPid" "$filterPid" 2>/dev/null || true

                        # Waits for those processes to terminate.
                        wait "$blocksPid" "$filterPid" 2>/dev/null || true

                        # Deletes the temporary directory containing the pipes.
                        rm -r "$statusDir"

                        # Stops the systemd desktop session target.
                        ${pkgs.systemd}/bin/systemctl --user stop dwl-session.target
                    }

                    # Register the cleanup function to run whenever the shell exits
                    trap cleanup EXIT

                    startupCommand=${pkgs.lib.escapeShellArg startup}
                    if [ "''${1:-}" = -s ]; then
                        startupCommand="$startupCommand
                    $2"
                        shift 2
                    fi

                    startupCommand="$startupCommand
                    wait"

                    ${dwlUnwrapped}/bin/dwl -s "$startupCommand" "$@" < "$statusDir/filtered"
                '';
            };
        in
        {
            imports = with inputs.self.modules.nixos; [
                polkit
            ];

            home-manager.sharedModules = [
                inputs.self.modules.homeManager.kanshi
                inputs.self.modules.homeManager.swaylock
                { services.kanshi.systemdTarget = "dwl-session.target"; }
            ];

            # environment.sessionVariables = {
            # 	XCURSOR_THEME = "Adwaita";
            # 	XCURSOR_SIZE = "24";
            # };

            environment.systemPackages = with pkgs; [
                bemenu
                brightnessctl
                foot
                fuzzel
                grim
                libnotify
                mako
                pavucontrol
                slurp
                somebar
                swaybg
                swayidle
                swaylock
                wl-clipboard
            ];

            programs.dwl = {
                enable = true;
                package = dwl;
            };

            security.pam.services.swaylock = { };

            xdg.portal = {
                enable = true;
                extraPortals = with pkgs; [
                    xdg-desktop-portal-gtk
                    xdg-desktop-portal-wlr
                ];
                config.common.default = [ "gtk" ];
                config.dwl = {
                    "org.freedesktop.impl.portal.Screencast" = [ "wlr" ];
                    "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
                };
            };
        };
}
