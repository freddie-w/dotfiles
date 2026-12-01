# dotfiles

## Fresh install

On a fresh Mac, the first `git` command will prompt you to install the Xcode Command
Line Tools. Click Install and rerun the clone once it finishes.

```
git clone https://github.com/freddie-w/dotfiles ~/.dotfiles
cd ~/.dotfiles
./install
```

`./install` installs Homebrew if missing (using Workbrew's `brew` on work Macs),
everything in the `Brewfile`, links the configs, and installs node via mise.

`./install` also points iTerm2 at `~/.dotfiles/iterm2` for its settings. Quit
and reopen iTerm2 if it was running.

## Update existing installation

```
cd ~/.dotfiles
git pull
./install
```
