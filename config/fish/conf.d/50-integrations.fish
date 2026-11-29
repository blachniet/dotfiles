if status is-interactive
  mise activate fish | source
  starship init fish | source
  atuin init fish | source
  fzf --fish | source
  zoxide init fish | source
else
  # Non-interactive shells (fish -c, scripts, ssh host cmd) skip the prompt hook, so expose tools via shims.
  mise activate fish --shims | source
end
