final: prev: {
  libcamera = prev.libcamera.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [ prev.elfutils prev.libpisp prev.libtiff ];

    mesonFlags = old.mesonFlags ++ [
      "-Dcam=disabled"
      "-Dgstreamer=disabled"
      "-Dipas=rpi/vc4,rpi/pisp"
      "-Dpipelines=rpi/vc4,rpi/pisp"
      "-Drpi-awb-nn=disabled"
    ];

    src = prev.fetchFromGitHub {
      owner = "raspberrypi";
      repo = "libcamera";
      rev = "v0.8.0+rpt20261104";
      sha256 = "sha256-mw712B2f6nAOdoulJESYIf7+vbLGIafsMX4XXfOP4LI=";
    };
  });
}
