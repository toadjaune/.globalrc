{ pkgs, lib, ... }:

{
  home.packages = [
    # nix language servers
    # pkgs.nil
    pkgs.nixd         # Nix LSP
    pkgs.nixfmt       # Nix formatter (one file at a time)
    pkgs.nixfmt-tree  # Adds a treefmt command that runs nixfmt on all files
  ];

  programs.zed-editor = {
    enable = true;
    # zed uses an OpenGL backend, so, it needs wrapping with nixGL, or it will fail to start (with very little error info)
    # NB: by default, the binary installed is `zed-editor`, whereas the one installed by the official install script is `zed`
    # TODO: It looks like this doesn't install it as a "desktop" application
    package = pkgs.writeScriptBin "zed" "${lib.getExe pkgs.nixgl.nixGLIntel} ${lib.getExe pkgs.zed-editor}";

    # NB: It looks like the way the extensions management works is that :
    # * home-manager injects the extension list in the user configuration
    # * zed installs it at its next startup
    # Which implies that :
    # * extension versions are not pinned, and cannot be rolled back
    # * configuration mistakes cannot be detected at home-manager apply time
    # * we cannot remove an extension with home-manager
    #   * This should in principle be doable by manually configuring https://zed.dev/docs/reference/all-settings#auto-install-extensions instead of generating it with programs.zed-editor.extensions,
    #     but as of 2026-03-31, even explicitly setting an already-installed extension to false with this configuration directive doesn't actually uninstall anything.
    #   * If we ever need to uninstall an existing extension, ideas to explore :
    #     * See if the config then provides a native way to do it
    #     * "Manually" remove the extension dir from ~/.local/share/zed/extensions, either with ansible or home-manager
    # https://zed.dev/docs/extensions/installing-extensions
    extensions = [
      "dockerfile"
      "env" # Highlight for .env and .conf files
      "git-firefly" # language server for gitconfig, gitattributes, gitignore. NB: may require extra configuration to correctly detect some files at unusual paths (https://github.com/zed-extensions/git_firefly/blob/main/README.md)
      "nix"
      "terraform"
      "toml"
    ];

    # Those settings end up in ~/.config/zed/settings.json
    # This file is normally mutable at runtime by zed, through UI.
    # Setting this to false does not prevent making configuration changes through the zed UI, they just won't be persisted.
    # You may want to temporarily switch this to true for experimenting with new settings that are easy to set from the UI, but whose config syntax is hard to understand.
    # The list of options below looks pretty well-documented though, so, this should be fine.
    mutableUserSettings = false;
    # home-manager is very good at dealing with the config file being mutable, notably :
    # * home-manager will properly merge existing settings present in the file with the ones specified here
    #   * including recursively, for configurations with deep structures
    # * it will overwrite any parameter with a value different from what is configured here
    # * ... but not touch any unmanaged config option (probably set through the zed UI)
    #
    # You need to restart zed for external changes to the file to be taken into account (there's no auto-reload, and no action to reload configuration from file)
    # https://zed.dev/docs/reference/all-settings
    userSettings = {

      # Globally disable all AI features. They can still be re-enabled individually if desired.
      disable_ai = true;

      # Global vim mode, that attempts to map zed interface semantics to vim-compatible, or at least vim-like keybindings
      vim_mode = true;
      vim = {
        use_system_clipboard = "never"; # Closer to the original vim behavior; only interact with the system clipboard if I explicitly ask for it with "+
      };

      theme = {
        mode = "system"; # rely on the global system theme, probably via XDG portal
        light = "Ayu Light";
        dark = "Ayu Dark";
      };

      project_panel = {
        dock = "left"; # This is the default, but I accidentally changed it once, so, explicitly specify it
      };

      minimap = {
        show = "auto"; # Only show the minimap if the scrollbars are visible (which seems to be all the time by default, even when the file fits on screen ?)
        # Eventually, we'd like :
        # * disagnostics in minimap https://github.com/zed-industries/zed/pull/51514
        # * probably git status as well
      };
      scrollbar = { }; # Currently left to its default value since it seems sensible so far, but if we want to configure it, it should probably be done alongside minimap config.

      indent_guides.coloring = "indent_aware"; # rainbow indent lines
      indent_guides.background_coloring = "indent_aware"; # rainbow indent background
      colorize_brackets = true; # rainbow brackets/parentheses/etc

      languages = {
        Nix = {
          # zed is completely okay with running concurrently two language servers for the same language, and will do so with the default config.
          # Unless we run into a set of mutually exclusive features, we try to consolidate our use in a single language server.
          # As of 2026-12-05, a (very superficial) research seemed to indicate that nixd was more feature-complete and more actively maintained, so, let's use that for now
          language_servers = [
            "nixd"
            "!nil"
          ];
          # As of 2026-12-05, it doesn't look like any of the existing nix formatters provide an option to align = symbols in assignments :
          # * nixfmt: https://github.com/NixOS/nixfmt/blob/master/standard.md#indentation
          # * alejandra: https://github.com/kamadorueda/alejandra/blob/main/alejandra.toml
          format_on_save = "on";
        };
      };

      # Missing features as of 2026-04-14:
      # * Equivalent of vscode scm.workingSets.enabled (synchronize open tabs with currently checked-out branch (https://github.com/zed-industries/zed/discussions/53885)

      # Things that I need to investigate:
      # *

    };
  };

}
