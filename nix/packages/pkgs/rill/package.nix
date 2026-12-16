{
    lib,
    stdenv,
    fetchFromCodeberg,

    # nativeBuildInputs
    pkg-config,
    zig_0_17,

    # buildInputs
    libxkbcommon,
    wayland,
    wayland-protocols,
    wayland-scanner,

    # passthru
    nix-update-script,
}:
let
    zig = zig_0_17;
in
stdenv.mkDerivation (finalAttrs: {
    pname = "rill";
    version = "0.8.0-dev";

    strictDeps = true;
    __structuredAttrs = true;

    src = fetchFromCodeberg {
        owner = "lzj15";
        repo = "rill";
        rev = "bc96e73ca16d7845acf381a1bc78c91a3274d35e";
        hash = "sha256-3ZqbbWdxtx7JWOy0WV55Kb2HsZiI7hiVRaAQAYj0PiQ=";
    };

    zigDeps = zig.fetchDeps {
        inherit (finalAttrs) src pname version;
        fetchAll = true;
        hash = "sha256-ftVyZBIJz7FgYbdbW9NZ9OtTLWG8EeH0pXtGm+s7xQc=";
    };

    postConfigure = ''
        ln -s ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
    '';

    nativeBuildInputs = [
        pkg-config
        zig
    ];

    buildInputs = [
        libxkbcommon
        wayland
        wayland-protocols
        wayland-scanner
    ];

    passthru.updateScript = nix-update-script { };

    meta = {
        description = "Minimalist scrolling window manager for river";
        homepage = "https://codeberg.org/lzj15/rill";
        changelog = "https://codeberg.org/lzj15/rill/src/branch/${finalAttrs.src.rev}/CHANGELOG.md";
        license = lib.licenses.mit;
        maintainers = with lib.maintainers; [
            evanwporter
            yiyu
        ];
        inherit (wayland.meta) platforms;
        mainProgram = "rill";
    };
})
