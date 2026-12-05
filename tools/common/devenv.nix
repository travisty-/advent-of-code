{
  config,
  pkgs,
  ...
}: {
  packages = [
    pkgs.aoc-cli
    pkgs.nushell
  ];

  env = {
    AOC_LANGUAGE = baseNameOf config.devenv.root;
    AOC_YEAR = baseNameOf (dirOf config.devenv.root);
    AOC_TOOLS_DIR = "${config.git.root}/tools";
  };

  scripts.advent.exec = ''nu "$AOC_TOOLS_DIR/scripts/advent.nu" "$@"'';
}
