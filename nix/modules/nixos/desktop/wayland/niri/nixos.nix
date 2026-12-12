{ inputs, ... }: {
    flake.modules.nixos.niri = { lib, pkgs, ... }: {
        imports = with inputs.self.modules.nixos; [
            polkit
            noctalia
        ];

        programs.niri.enable = true;

        environment.etc."niri/config.kdl".source = ./system.kdl;

        # The shared shell configuration uses Rill-specific workspace widgets.
        home-manager.sharedModules = [
            {
                xdg.configFile."noctalia/config.toml".source = lib.mkForce (
                    pkgs.writeText "noctalia-niri.toml" (
                        builtins.replaceStrings
                            [ "start  = [\"rill_workspaces\"]" "center = [\"rill_scroll\"]" "enabled = [\"rill/workspaces\"]" ]
                            [ "start  = [\"workspaces\"]" "center = []" "enabled = []" ]
                            (builtins.readFile ../noctalia/config.toml)
                    )
                );
            }
        ];

        environment.systemPackages = with pkgs; [
            brightnessctl
            fuzzel
            libnotify
            mako
            pavucontrol
            swayidle
            swaybg
            swaylock
            wl-clipboard
            xwayland-satellite
        ];
    };
}
