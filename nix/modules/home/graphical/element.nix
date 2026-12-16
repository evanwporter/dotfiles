{ ... }: {
    flake.modules.homeManager.element = { pkgs, ... }: {
        programs.element-desktop.enable = true;
    };
}
