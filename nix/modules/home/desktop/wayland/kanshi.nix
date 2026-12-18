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
                            # {
                            #     criteria = "DP-1";
                            #     status = "enable";
                            #     scale = 1.0;
                            # }
                            {
                                criteria = "Lenovo Group Limited M14 V90BVCTM";
                                status = "enable";
                                scale = 1.25;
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
