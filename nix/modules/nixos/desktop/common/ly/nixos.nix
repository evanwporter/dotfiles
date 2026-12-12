{
    flake.modules.nixos.ly =
        { pkgs, ... }:
        let
            blackholeAnimation = pkgs.runCommand "ly-blackhole.dur" { } ''
                			cp ${./blackhole.dur} "$out"
                		'';
        in
        {
            services.displayManager.ly = {
                enable = true;
                x11Support = false;
                settings = {
                    animation = "dur_file";
                    dur_file_path = "${blackholeAnimation}";
                    dur_offset_alignment = "center";
                    full_color = true;
                };
            };
        };
}
