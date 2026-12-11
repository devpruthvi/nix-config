{pkgs, ...}: {
  home.packages = [(pkgs.callPackage ./package.nix {})];

  # Skill that teaches dsh agents (local Qwen) to use the CLI
  home.file.".dsh/skills/phonon/SKILL.md".source = ./SKILL.md;
}
