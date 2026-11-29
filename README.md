# blachniet's dotfiles

These are blachniet's dotfiles.

## Getting started

[mise](https://mise.jdx.dev) bootstraps systems from `config/mise`: it links `~/.config/mise` to this checkout, installs the tools, and runs `rcup` to link the rest of the dotfiles.

### macOS

1.  Install [Homebrew](https://brew.sh).

    ```bash
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
    ```

1.  Clone this repository.

    ```bash
    git clone --branch macos https://github.com/blachniet/dotfiles.git $HOME/.dotfiles
    ```

1.  Install the Homebrew packages: the shell, rcm, system libraries, and apps.

    ```bash
    brew bundle --file=$HOME/.dotfiles/Brewfile
    ```

1.  Install mise to `~/.local/bin`, then bootstrap from the checkout.

    ```bash
    curl -fsSL https://mise.run | sh
    ~/.local/bin/mise bootstrap --yes --from 'https://github.com/blachniet/dotfiles.git?ref=macos' --from-dir ~/.dotfiles --config-dir config/mise
    ```

    Open a new shell afterwards; `config/fish/conf.d/50-integrations.fish` activates mise.

### Linux

1.  Install curl and git.

    ```bash
    sudo apt update && sudo apt install -y curl git
    ```

1.  Install mise to `~/.local/bin`, then bootstrap.

    ```bash
    curl -fsSL https://mise.run | sh
    ~/.local/bin/mise bootstrap --yes --from 'https://github.com/blachniet/dotfiles.git?ref=macos' --from-dir ~/.dotfiles --config-dir config/mise
    ```

    Open a new shell afterwards; `config/fish/conf.d/50-integrations.fish` activates mise.

## Updating

```bash
brew bundle --file=$HOME/.dotfiles/Brewfile  # macOS: Homebrew packages
mise bootstrap                               # link dotfiles, install new packages and tools, apply settings
mise upgrade                                 # newer versions of "latest" tools
```

## Resources

- [thoughtbot/dotfiles](https://github.com/thoughtbot/dotfiles)
- Neovim
    - [jessarcher/dotfiles](https://github.com/jessarcher/dotfiles) - nvim
- [baweaver/dotfiles](https://github.com/baweaver)

