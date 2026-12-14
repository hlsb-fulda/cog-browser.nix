{ stdenv
, fetchurl
, fetchpatch
, meson
, ninja
, pkg-config
, wayland-scanner
, wrapGAppsHook3
, libwpe
, libwpe-fdo
, wpewebkit
, libsoup_3
, libmanette
, libportal
, glib-networking
, wayland
, wayland-protocols
, libxkbcommon
, libdrm
, libinput
, libepoxy
, libgbm
, cairo
, systemd
, lib
, nix-update-script
,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cog-browser";
  version = "0.19.1";

  src = fetchurl {
    url = "https://wpewebkit.org/releases/cog-${finalAttrs.version}.tar.xz";
    sha256 = "sha256-Yzdgumnjbk+8JHV8kn9G+h/bPFJtCmrGqzWiHTWtV7M=";
  };

  patches = [
    (fetchpatch {
      url = "https://patch-diff.githubusercontent.com/raw/igalia/cog/pull/801.patch";
      hash = "sha256-CBYbnfy5XokRemXeWP7MT6VTCuLPwbjZKw7S29b9McA=";
    })
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    wayland-scanner
    wrapGAppsHook3
  ];

  buildInputs = [
    libwpe
    libwpe-fdo
    wpewebkit
    libsoup_3
    libmanette
    libportal
    glib-networking
    wayland
    wayland-protocols
    libxkbcommon
    libdrm
    libinput
    libepoxy
    libgbm
    cairo
    systemd
  ];

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libwpe-fdo ]}
    )
  '';

  passthru.updateScript = nix-update-script {
    attrPath = "cog-browser";
    extraArgs = [
      "--flake"
      "--url"
      "https://github.com/Igalia/cog"
    ];
  };

  meta = with lib; {
    description = "Small, single window launcher for the WebKit WPE port";
    homepage = "https://github.com/Igalia/cog";
    mainProgram = "cog";
    license = licenses.mit;
    maintainers = [ maintainers.fooker ];
    platforms = platforms.linux;
  };
})
