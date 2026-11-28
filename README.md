# blachniet's dotfiles for macOS

These are blachniet's dotfiles for **macOS**.

If you're looking for dotfiles for another OS, check out the other [branches](https://github.com/blachniet/dotfiles/branches).

## Getting started

1.  Install [Homebrew](https://brew.sh).

    ```bash
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
    ```

1.  Clone this repository.

    ```bash
    git clone --branch macos git@github.com:blachniet/dotfiles.git $HOME/.dotfiles
    ```

1.  Install the Homebrew packages: the shell, system libraries, and apps.

    ```bash
    brew bundle --file=$HOME/.dotfiles/Brewfile
    ```

1.  Link the dotfiles with rcm. This also links `~/.config/mise/config.toml`.

    ```bash
    RCRC=$HOME/.dotfiles/rcrc rcup -v
    ```

1.  Install [mise](https://mise.jdx.dev) to `~/.local/bin`, then install the command-line tools declared in `config/mise/config.toml`.

    ```bash
    curl -fsSL https://mise.run | sh
    ~/.local/bin/mise install
    ```

    Open a new shell afterwards; `config/fish/conf.d/50-integrations.fish` activates mise.

1.  Set up VS Code.

    ```bash
    code --install-extension vscodevim.vim --force
    defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false
    ```

## Updating

```bash
brew bundle --file=$HOME/.dotfiles/Brewfile  # Homebrew packages
mise install                                 # tools newly added to config/mise/config.toml
mise upgrade                                 # newer versions of "latest" tools
```

Command-line tools belong in `[tools]` in `config/mise/config.toml`. The `Brewfile` is for things mise can't manage well: the login shell, git, packages with native libraries or system integration, and casks.

## Resources

- [thoughtbot/dotfiles](https://github.com/thoughtbot/dotfiles)
- Neovim
    - [jessarcher/dotfiles](https://github.com/jessarcher/dotfiles) - nvim
- [baweaver/dotfiles](https://github.com/baweaver)

