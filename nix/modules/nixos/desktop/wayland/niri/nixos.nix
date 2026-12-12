{inputs, ...}: {
	flake.modules.nixos.niri = {pkgs, ...}: {
		imports = with inputs.self.modules.nixos; [polkit noctalia];

		programs.niri.enable = true;

		environment.etc."niri/config.kdl".source = ./system.kdl;

		environment.systemPackages = with pkgs; [
			brightnessctl
			fuzzel
			libnotify
			mako
			pavucontrol
			swayidle
			swaybg
			swaylock
			wl-clipboard
			xwayland-satellite
		];
	};
}
