{
  config,
  lib,
  mylib,
  pkgs,
  ...
}:
with lib; let
  # lspRoot = "${config.xdg.dataHome}/nvim/mason/bin";
  cfg = config.programs.opencode;
  jsonFormat = pkgs.formats.json {};
in {
  options.programs.opencode = {
    my-settings = mkOption {
      inherit (jsonFormat) type;
      default = {};
    };
  };

  config = mkIf cfg.enable {
    programs.opencode = {
      my-settings = {
        "$schema" = "https://opencode.ai/v2/cli.json";
        plugins = [
          "opencode-wakatime"
          "superpowers@git+https://github.com/obra/superpowers.git"
        ];
        keybinds = {
          leader = "ctrl+o";
          "input.visual.line.end" = "none";
          "prompt.editor" = "ctrl+g";
        };
      };
    };

    home.activation = mkMerge [
      (mkIf (cfg.my-settings != {}) {
        opencodeConfig =
          lib.hm.dag.entryAfter ["linkGeneration"]
          (mylib.mkJSONMutableConfig {
            value = cfg.my-settings;
            dest = "${config.xdg.configHome}/opencode/cli.json";
          });
      })
    ];

    xdg.configFile."fish/completions/opencode.fish".source = pkgs.runCommand "opencode.fish" {} ''
      export HOME="$TMPDIR"
      ${cfg.package}/bin/opencode --completions fish > $out
    '';
  };
}
