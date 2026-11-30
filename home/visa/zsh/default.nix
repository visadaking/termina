{ config, ... }:
let
  homeDir = config.home.homeDirectory;
  aliases = import ./aliases.nix { inherit homeDir; };
  functions = import ./functions.nix { inherit homeDir; };
  # TokyoNight Storm-ish shell colors
  tn = {
    fg = "#c0caf5";
    comment = "#565f89";
    cyan = "#7dcfff";
    blue = "#7aa2f7";
    green = "#9ece6a";
    magenta = "#bb9af7";
    red = "#f7768e";
    yellow = "#e0af68";
    orange = "#ff9e64";
  };
in
{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    enableCompletion = true;
    historySubstringSearch.enable = true;

    history = {
      size = 100000;
      save = 100000;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      share = true;
      extended = true;
    };

    initContent = ''
      # Better navigation/completion behavior
      setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
      setopt INTERACTIVE_COMMENTS
      setopt COMPLETE_IN_WORD
      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
      zstyle ':completion:*' menu select
      zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"

      # TokyoNight-themed syntax highlighting / autosuggestions
      typeset -A ZSH_HIGHLIGHT_STYLES
      ZSH_HIGHLIGHT_STYLES[default]="fg=${tn.fg}"
      ZSH_HIGHLIGHT_STYLES[unknown-token]="fg=${tn.red}"
      ZSH_HIGHLIGHT_STYLES[reserved-word]="fg=${tn.magenta}"
      ZSH_HIGHLIGHT_STYLES[alias]="fg=${tn.cyan}"
      ZSH_HIGHLIGHT_STYLES[builtin]="fg=${tn.blue}"
      ZSH_HIGHLIGHT_STYLES[function]="fg=${tn.blue}"
      ZSH_HIGHLIGHT_STYLES[command]="fg=${tn.green}"
      ZSH_HIGHLIGHT_STYLES[precommand]="fg=${tn.green},italic"
      ZSH_HIGHLIGHT_STYLES[commandseparator]="fg=${tn.magenta}"
      ZSH_HIGHLIGHT_STYLES[path]="fg=${tn.fg},underline"
      ZSH_HIGHLIGHT_STYLES[path_pathseparator]="fg=${tn.comment}"
      ZSH_HIGHLIGHT_STYLES[globbing]="fg=${tn.cyan}"
      ZSH_HIGHLIGHT_STYLES[single-quoted-argument]="fg=${tn.yellow}"
      ZSH_HIGHLIGHT_STYLES[double-quoted-argument]="fg=${tn.yellow}"
      ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]="fg=${tn.yellow}"
      ZSH_HIGHLIGHT_STYLES[assign]="fg=${tn.orange}"
      ZSH_HIGHLIGHT_STYLES[comment]="fg=${tn.comment},italic"
      ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=${tn.comment}"

      ${functions}
    '';
    shellAliases = aliases;
  };

  # Useful shell tools
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
  };

  programs.bash = {
    enable = true;
    enableCompletion = true;
    shellAliases = aliases;
    initExtra = ''
      ${functions}
    '';
  };
}
