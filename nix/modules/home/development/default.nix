{
    inputs,
    config,
    ...
}:
{
    flake.modules.homeManager.development = {
        imports = [
            inputs.self.modules.homeManager.direnv
            inputs.self.modules.homeManager.git
            inputs.self.modules.homeManager.neovim
            # inputs.self.modules.homeManager.pi
            # inputs.self.modules.homeManager.omp
        ];
    };

    perSystem =
        { pkgs, ... }:
        let
            neovim = inputs.self.homeConfigurations."${config.primaryUser}".config.dotfiles.neovim.finalPackage;
            neovimDev =
                inputs.self.homeConfigurations."${config.primaryUser}".config.dotfiles.neovim.finalPackage.devMode;
        in
        {
            packages.neovim = neovim;
            apps.neovim = {
                type = "app";
                program = "${neovim}/bin/nvim";
            };
            packages.neovim-dev = neovimDev;
            apps.neovim-dev = {
                type = "app";
                program = "${neovimDev}/bin/nvim";
            };
            devShells.default = pkgs.mkShell {
                packages = [
                    neovimDev
                    pkgs.ghc
                    pkgs.gcc
                    pkgs.cmake
                ];
            };
        };
}
