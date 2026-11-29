if test (uname) = Darwin
  /opt/homebrew/bin/brew shellenv | source
end

fish_add_path -g ~/.local/bin
fish_add_path -g $CARGO_HOME/bin
