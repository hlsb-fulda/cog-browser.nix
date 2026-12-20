{ addDriverRunpath
, at-spi2-core
, bison
, bubblewrap
, cairo
, cmake
, expat
, fetchpatch
, fetchurl
, flex
, fontconfig
, freetype
, gettext
, gi-docgen
, glib
, gobject-introspection
, gperf
, gst_all_1
, harfbuzz
, hyphen
, icu
, lcms2
, lib
, libavif
, libdrm
, libedit
, libepoxy
, libgbm
, libgcrypt
, libgpg-error
, libinput
, libjpeg
, libjxl
, libpng
, libseccomp
, libsoup_3
, libsysprof-capture
, libtasn1
, libwebp
, libwpe
, libwpe-fdo
, libxkbcommon
, libxml2
, libxslt
, mesa
, ninja
, nix-update-script
, p11-kit
, pcre2
, perl
, pkg-config
, python3
, replaceVars
, ruby
, sqlite
, stdenv
, clangStdenv
, systemd
, testers
, unifdef
, wayland
, wayland-protocols
, wayland-scanner
, woff2
, xdg-dbus-proxy
, zlib
,
}:

clangStdenv.mkDerivation (finalAttrs: {
  pname = "wpewebkit";
  version = "2.54.5";

  outputs = [
    "out"
    "dev"
    "devdoc"
  ];

  outputBin = "dev";

  src = fetchurl {
    url = "https://wpewebkit.org/releases/wpewebkit-${finalAttrs.version}.tar.xz";
    hash = "sha256-+bi60Z0oc6WkM7LWmHcxmtHZEMsQ/OfTXirorEL293w=";
  };

  patches = [
    # Bind the nix store (and driver paths) into the bubblewrap sandbox,
    # otherwise no sandboxed helper (e.g. xdg-dbus-proxy) can be executed.
    # Taken from nixpkgs' webkitgtk.
    (replaceVars ./fix-bubblewrap-paths.patch {
      inherit (builtins) storeDir;
      inherit (addDriverRunpath) driverLink;
    })

    (fetchpatch {
      url = "https://github.com/WebKit/WebKit/commit/97b45927eca5408ac86edc492f6116af436bd3d4.patch";
      hash = "sha256-/g3g7a0O41SVINzTeXcwxLZGyf1qG9T4CUJsyCaH19k=";
    })
  ];

  nativeBuildInputs = [
    bison
    cmake
    flex
    gettext
    gi-docgen
    gobject-introspection
    gperf
    libsysprof-capture
    ninja
    perl
    pkg-config
    python3
    ruby
    unifdef
    wayland-protocols
    wayland-scanner
  ];

  buildInputs = [
    at-spi2-core
    bubblewrap
    cairo
    expat
    fontconfig
    freetype
    glib
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-base
    gst_all_1.gstreamer
    icu
    (harfbuzz.override { withIcu = true; })
    hyphen
    lcms2
    libavif
    libdrm
    libedit
    libepoxy
    libgbm
    libgcrypt
    libgpg-error
    libinput
    libjpeg
    libjxl
    libpng
    libseccomp
    libsoup_3
    libtasn1
    libwebp
    libwpe
    libwpe-fdo
    libxkbcommon
    libxml2
    libxslt
    mesa
    p11-kit
    pcre2
    sqlite
    systemd
    wayland
    woff2
    xdg-dbus-proxy
    zlib
  ];

  cmakeFlags = [
    (lib.cmakeFeature "PORT" "WPE")
    (lib.cmakeBool "ENABLE_DOCUMENTATION" true)
    (lib.cmakeBool "ENABLE_INTROSPECTION" true)
    (lib.cmakeBool "ENABLE_MINIBROWSER" true)
    (lib.cmakeBool "ENABLE_SPEECH_SYNTHESIS" false)
    (lib.cmakeBool "ENABLE_WPE_PLATFORM" true)
    (lib.cmakeBool "USE_LIBBACKTRACE" false)
  ];

  postFixup = ''
    moveToOutput "share/doc" "$devdoc"
  '';

  passthru.updateScript = nix-update-script {
    attrPath = "wpewebkit";
    extraArgs = [
      "--flake"
      "--url"
      "https://github.com/WebKit/WebKit"
      "--version-regex"
      "^wpewebkit-(2\\.[0-9]*[02468]\\.[0-9]+)$"
    ];
  };

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };

    simple-compilation = stdenv.mkDerivation {
      name = "wpewebkit-test-simple-compilation";

      nativeBuildInputs = [ pkg-config ];
      buildInputs = [
        finalAttrs.finalPackage
        glib
        libwpe
        libsoup_3
      ];

      dontUnpack = true;

      buildPhase = ''
        cat > test.c <<EOF
        #include <wpe/webkit.h>
        #include <stdio.h>

        int main(void) {
            printf("WPE WebKit version: %d.%d.%d\n",
                   webkit_get_major_version(),
                   webkit_get_minor_version(),
                   webkit_get_micro_version());
            return 0;
        }
        EOF

        $CC test.c -o test $(pkg-config --cflags --libs wpe-webkit-2.0)
      '';

      installPhase = ''
        mkdir -p $out/bin
        install -m755 test $out/bin/wpewebkit-test
      '';
    };
  };

  meta = {
    description = "WPE WebKit port optimized for embedded devices";
    homepage = "https://wpewebkit.org";
    license = lib.licenses.bsd2;
    maintainers = [
      {
        name = "Eval Exec";
        email = "execvy@gmail.com";
        github = "eval-exec";
      }
    ];
    platforms = lib.platforms.linux;
    pkgConfigModules = [ "wpe-webkit-2.0" ];
  };
})
