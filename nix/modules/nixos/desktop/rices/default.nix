{ inputs, ... }: {
    flake.modules.nixos.default-rice = {
        imports = with inputs.self.modules.nixos; [
            system-desktop
            terminal
            x11
            dwm
            mango
            ly
        ];
        terminal.default = "st";
    };
}
