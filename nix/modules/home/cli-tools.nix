{ ... }: {
    flake.modules.homeManager.cli = { pkgs, ... }: {
        home.packages = with pkgs; [
            # terminal tools
            ripgrep
            fd
            fzf
            curl
            wget
            unzip
            zip
            tree
            tmux
            bat
            eza
            dust
            yazi
            zoxide
            file
            glow
            erdtree

            codex
            # opencode
            # pi-coding-agent
            # rtk

            # useful libs/tools
            cmake
            gcc
            openssl
            zlib
        ];
    };
}
