{ ... }: {
    flake.modules.homeManager.kanshi = { ... }: {
        services.kanshi = {
            enable = true;
            settings = [
                {
                    profile = {
                        name = "docked";
                        outputs = [
                            {
                                criteria = "eDP-1";
                                status = "disable";
                            }
                            {
                                criteria = "DP-1";
                                status = "enable";
                                scale = 1.0;
                            }
                        ];
                    };
                }
                {
                    profile = {
                        name = "laptop";
                        outputs = [
                            {
                                criteria = "eDP-1";
                                status = "enable";
                                scale = 1.75;
                            }
                        ];
                    };
                }
            ];
        };
    };
}
