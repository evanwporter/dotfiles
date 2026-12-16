{
    inputs,
    config,
    ...
}:
{
    flake.modules.nixos.nix-settings = { pkgs, ... }: {
        nixpkgs.overlays = [ inputs.self.overlays.default ];
        nixpkgs.config.allowUnfree = true;
        nix.package = pkgs.nixVersions.nix_2_36;
        #          .appendPatches [
        # 	../../../patches/nix-track-ca-deriver.patch
        # ];
        nix.settings.trusted-users = [
            "root"
            "${config.primaryUser}"
        ];
        nix.settings.experimental-features = [
            "nix-command"
            "flakes"
            "dynamic-derivations"
            "ca-derivations"
            "recursive-nix"
        ];
    };
}
