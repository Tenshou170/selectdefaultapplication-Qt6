{ lib,
  stdenv,
  cmake,
  ninja,
  qtbase,
  qtwayland,
  wrapQtAppsHook
}:

stdenv.mkDerivation {
  pname = "selectdefaultapplication-qt6";
  version = "2.1";

  src = lib.cleanSource ../.;

  nativeBuildInputs = [
    cmake
    ninja
    wrapQtAppsHook
  ];

  buildInputs = [
    qtbase
    qtwayland
  ];

  meta = with lib; {
    description = "Modern Qt6 GUI tool for managing default applications on Linux";
    mainProgram = "sda-qt6";
    license = licenses.gpl3Only;
    platforms = platforms.linux;
  };
}

