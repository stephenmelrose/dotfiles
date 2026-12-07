# dotfiles

Bash, git and Sublime Text settings, carried from machine to machine.

## Install

```bash
git clone <this repo> ~/dotfiles
cd ~/dotfiles
./setup.sh
```

`setup.sh` symlinks everything into place and backs up anything already there.
It is safe to re-run.

## What's here

| File | Links to | Notes |
|---|---|---|
| `.bash_profile` | `~/.bash_profile` | Login shells; just sources `.bashrc` |
| `.bashrc` | `~/.bashrc` | All shell config: PATH, history, completion, prompt |
| `.gitconfig` | `~/.gitconfig` | |
| `.gitignore` | `~/.gitignore` | Global excludes (`core.excludesfile`) |
| `.inputrc` | `~/.inputrc` | Readline: completion and history-search keys |
| `sublime-text/` | `~/Library/.../Sublime Text/Packages/User` | |

## Machine-local settings

Anything machine-specific — PATHs, work aliases, API tokens — goes in
`~/.localrc`, which is sourced at the end of `.bashrc` and is **not** in this
repo. Keep it `chmod 600`.

## Recommended extras

Not installed by `setup.sh`, but the config picks them up if present:

```bash
brew install bash bash-completion@2       # bash 5.x + completion
sudo sh -c 'echo /opt/homebrew/bin/bash >> /etc/shells'
chsh -s /opt/homebrew/bin/bash            # macOS still ships bash 3.2
```

`bash-completion@2` requires bash >= 4.2, so install and switch to the
Homebrew bash first — `.bashrc` skips loading it otherwise.
