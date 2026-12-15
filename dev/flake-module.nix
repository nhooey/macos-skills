{
  inputs,
  ...
}:
{
  imports = [
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    { pkgs, system, ... }:
    let
      # This repository's lint and test commands (scripts/macos-skills),
      # with shellcheck, bats and yq (which the description tests parse
      # the skills' frontmatter with) on its PATH. The dev shell's menu
      # and `checks.scripts` both run it, so they lint and test the same
      # way.
      macos-skills = pkgs.writeShellApplication {
        name = "macos-skills";
        runtimeInputs = [
          pkgs.bats
          pkgs.git
          pkgs.shellcheck
          pkgs.yq-go
        ];
        text = builtins.readFile ../scripts/macos-skills;
      };
    in
    {
      devshells.default = {
        name = "macos-skills";
        motd = ''
          {bold}{14}🚀 Entering macos-skills dev shell{reset}
          Run {bold}menu{reset} to list available commands.
        '';
        commands = [
          {
            category = "dev";
            package = macos-skills;
            help = "Lint the skills' scripts with shellcheck and run the bats suites (lint | test | all)";
          }
        ];
      };

      # The skills' scripts and scripts/: shellcheck, and the bats suites
      # under tests/, which stub the macOS commands so they run on any
      # system.
      checks.scripts =
        pkgs.runCommand "macos-skills-scripts"
          {
            nativeBuildInputs = [ macos-skills ];
          }
          ''
            cp -r ${../skills} skills
            cp -r ${../scripts} scripts
            cp -r ${../tests} tests
            chmod -R u+w .
            patchShebangs skills scripts tests
            macos-skills --root . all
            touch $out
          '';

      # `nix fmt` runs nixfmt and nixf-diagnose over `.nix`, yamlfmt over
      # `.yaml` / `.yml`, and markdown-sentence-per-line over `.md`;
      # `nix flake check` fails on any unformatted or diagnosed file.
      treefmt = {
        projectRootFile = "flake.nix";
        programs = {
          nixf-diagnose = {
            enable = true;
            autoFix = false;
            ignore = [ "sema-primop-removed-prefix" ];
          };
          nixfmt.enable = true;
          yamlfmt.enable = true;
        };
        settings.formatter.markdown-sentence-per-line = {
          command = pkgs.lib.getExe inputs.document-skills.packages.${system}.markdown-sentence-per-line;
          includes = [ "*.md" ];
        };
      };
    };
}
