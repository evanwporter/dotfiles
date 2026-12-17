{ resourcesDir, ... }:
{
    flake.modules.homeManager.swaylock = { ... }: {
        programs.swaylock = {
            enable = true;
            settings = {
                no-unlock-indicator = true;
                image = resourcesDir + "/wallpaper/gruvbox-rainbow-nix.png";
                scaling = "fill";
            };
        };
    };
}
