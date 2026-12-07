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

This repo is public, so nothing machine- or employer-specific lives in it.

| File | Purpose |
|---|---|
| `~/.localrc` | PATHs, work aliases, API tokens. Sourced at the end of `.bashrc`. Keep it `chmod 600`. |
| `~/.gitconfig-work` | Work `user.name` / `user.email` / `user.signingkey`. Pulled in by the `includeIf "gitdir:~/work/"` rule in `.gitconfig`, so repos under `~/work` get the work identity and everything else gets the personal one. Git ignores the include if the file is absent. |

`~/.gitconfig-work` looks like:

```ini
[user]
	name = ...
	email = ...
	signingkey = ...
```

## Recommended extras

Not installed by `setup.sh`, but the config picks them up if present:

```bash
brew install bash bash-completion@2       # bash 5.x + completion
sudo sh -c 'echo /opt/homebrew/bin/bash >> /etc/shells'
chsh -s /opt/homebrew/bin/bash            # macOS still ships bash 3.2
```

`bash-completion@2` requires bash >= 4.2, so install and switch to the
Homebrew bash first — `.bashrc` skips loading it otherwise.
