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

## Per-machine directories

New iTerm2 windows open in your home directory. New tabs and split panes
inherit the current session's directory.

`frepo` uses `~/Projects` if it exists, or the current directory otherwise.
`fcp` uses the same fallback after checking its directory argument, the
current repository's main checkout, and `FCP_ROOT`. To set a different
project root, add this to `~/.zshrc.local`:

```zsh
PROJECTS_DIR="$HOME/path/to/projects"
```

To also start iTerm2 login shells in that directory whenever they open in
your home directory, add this after the assignment:

```zsh
if [[ -o login && $TERM_PROGRAM == iTerm.app && $PWD == "$HOME" && -d $PROJECTS_DIR ]]; then
  cd -- "$PROJECTS_DIR"
fi
```

## Update existing installation

```
cd ~/.dotfiles
git pull
./install
```
