# dotfiles

Personal dotfiles for a development setup.

## Stack

- **Terminal:** Ghostty, Rex
- **Shell:** zsh + Oh My Zsh
- **Prompt and navigation:** Starship, fzf, zoxide, zsh-autosuggestions
- **Multiplexing:** tmux with auto-attach bootstrap and a custom `tmx` session switcher in Ghostty, Rex's built-in multiplexer in Rex
- **Editors:** Neovim, IdeaVim
- **Coding agents:** Pi
- **Runtime managers:** fnm, pyenv, Bun, SDKMAN!
- **CLI tools:** ripgrep, fd, bat, lsd, jq, GitHub CLI, rtk, hf, llama.cpp
- **Fonts:** Nerd Fonts (`JetBrainsMono Nerd Font` for text, `VictorMono Nerd Font` for italics)

## Repository layout

- `zsh/` — shell config, aliases, completions, tool initialization
- `tmux/` — tmux config, bootstrap script, `tmx` session helper
- `ghostty/` — terminal config
- `rex/` — Rex config (vim-style pane shortcuts, `tmx`-like project sessions on `cmd+o` and `shift+cmd+o`)
- `starship/` — prompt config
- `git/` — git config template, aliases, helper scripts
- `idea/` — IdeaVim config
- `ssh/` — SSH setup notes and config template
- `Brewfile` — curated Homebrew bundle for this setup

## Setup

Install Homebrew-managed dependencies:

```sh
brew bundle --file=./Brewfile
```

Then link the configs you want:

```sh
(cd zsh && ./symlink.sh)
(cd tmux && ./symlink.sh)
(cd ghostty && ./symlink.sh)
(cd rex && ./symlink.sh)
(cd starship && ./symlink.sh)
(cd git && ./symlink.sh)
(cd idea && ./symlink.sh)
```

## Notes

- Local machine-specific shell overrides can live in `~/.zshrc.local`.
- SSH setup is documented in [`ssh/README.md`](./ssh/README.md).
- Some tools in this setup may be installed outside Homebrew. The `Brewfile` focuses on the Homebrew-managed part of the setup.
- Fonts come from [Nerd Fonts](https://www.nerdfonts.com/) / [ryanoasis/nerd-fonts](https://github.com/ryanoasis/nerd-fonts). `JetBrainsMono Nerd Font` and `VictorMono Nerd Font` are included in the `Brewfile`.
- Ghostty is configured to use `VictorMono` for italic text.
- Rex does not watch `init.lua` for changes. After editing it, run `rex config reload` or choose Reload Config in Rex's command palette.
- The `Brewfile` is curated for this repo and is not a full machine dump.
