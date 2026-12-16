{ inputs, ... }: {
    flake.modules.homeManager.mango = { lib, pkgs, ... }: {
        imports = with inputs.self.modules.homeManager; [ noctalia ];
        xdg.configFile = {
            "mango/config.conf".source = ./config.conf;
            # The shared bar uses widgets that only receive data from Rill.
            "noctalia/config.toml".source = lib.mkForce (pkgs.writeText "noctalia-mango.toml" (
                builtins.replaceStrings
                    [ "start  = [\"rill_workspaces\"]" "center = [\"rill_scroll\"]" "enabled = [\"rill/workspaces\"]" "[widget.workspaces]\nscale = 1.1" "font_family           = \"sans-serif\"" ]
                    [ "start  = [\"workspaces\"]" "center = [\"taskbar\"]" "enabled = []" "[widget.workspaces]\nscale = 1.1\nhide_when_empty = true\n\n[widget.taskbar]\nonly_active_workspace = true\nshow_window_title = true" "font_family           = \"JetBrainsMonoNL Nerd Font\"" ]
                    (builtins.readFile ../../../../desktop/wayland/noctalia/config.toml)
            ));
        };
    };
}
