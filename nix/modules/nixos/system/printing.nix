{
    flake.modules.nixos.printing = { pkgs, ... }: {
        # From https://wiki.nixos.org/wiki/Printing

        # I may want to move this to a seperate module if I ever need it for
        # something other than printing
        services.avahi = {
            enable = true;
            nssmdns4 = true;
            openFirewall = true;
        };

        services.printing = {
            enable = true;
            drivers = with pkgs; [
                cups-filters
                cups-browsed
            ];
        };
    };
}
