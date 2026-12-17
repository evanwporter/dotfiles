{ inputs, ... }: {
    flake.modules.nixos.default-rice = {
        imports = with inputs.self.modules.nixos; [
            system-desktop
            terminal
            x11
            dwm
            dwl
            ly
        ];
        terminal.default = "st";
    };
}
