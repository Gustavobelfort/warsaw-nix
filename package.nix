{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  dbus,
  nss,
  at-spi2-atk,
  libxcursor,
  libxft,
}:
stdenv.mkDerivation {
  pname = "warsaw";
  version = "2.21.3-1";

  src = fetchurl {
    url = "https://guardiao.itau.com.br/warsaw/warsaw_setup_64.deb";
    sha256 = "0bim8182ycp3nsl35cmnjxix9padp6vk0bipd5gc6zlibzqyhzkv";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
  ];

  buildInputs = [
    dbus
    nss
    at-spi2-atk
    libxcursor
    libxft
  ];

  dontBuild = true;
  dontConfigure = true;

  unpackPhase = ''
    dpkg-deb -x $src .
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/warsaw/{bin,lib,etc}
    cp -r usr/local/bin/warsaw/* $out/warsaw/bin/
    cp -r usr/local/lib/warsaw/* $out/warsaw/lib/
    cp -r usr/local/etc/warsaw/* $out/warsaw/etc/

    mkdir -p $out/share/fonts/truetype
    cp usr/local/share/fonts/truetype/dbldwrsw.ttf $out/share/fonts/truetype/

    runHook postInstall
  '';

  meta = {
    description = "Warsaw/Guardião — Diebold Nixdorf banking security module";
    homepage = "https://guardiao.itau.com.br/";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
  };
}
