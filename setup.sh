#!/bin/bash
#
# Symlinks the dotfiles in this repo into place, backing up anything already
# there. Safe to re-run.

set -u

scriptFolder="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

function linkFile {
  sourceFile="${sourceFolder}/${1}"
  destFile="${destFolder}/${1}"
  dateStr=$(date +%Y-%m-%d-%H%M)

  if [ ! -e "${sourceFile}" ]; then
    echo "Skipping, no such source file: ${sourceFile}"
    return
  fi

  if [ "$(readlink "${destFile}" 2>/dev/null)" = "${sourceFile}" ]; then
    # Already pointing where we want it
    echo "Already linked: ${destFile}"
    return

  elif [ -h "${destFile}" ]; then
    # Existing symlink
    echo "Removing existing symlink: ${destFile}"
    rm "${destFile}"

  elif [ -f "${destFile}" ] || [ -d "${destFile}" ]; then
    # Existing file or dir
    echo "Backing up existing path: ${destFile}"
    mv "${destFile}"{,.${dateStr}}
  fi

  echo "Creating new symlink: ${destFile}"
  mkdir -p "${destFolder}"
  ln -s "${sourceFile}" "${destFile}"
}

# Home dotfiles
sourceFolder="${scriptFolder}"
destFolder="${HOME}"

linkFile .bash_profile
linkFile .bashrc
linkFile .gitconfig
linkFile .gitignore
linkFile .inputrc

# Sublime Text user settings
sourceFolder="${scriptFolder}/sublime-text"
destFolder="${HOME}/Library/Application Support/Sublime Text/Packages/User"

if [ -d "$(dirname "${destFolder}")" ]; then
  shopt -s nullglob
  for i in "${sourceFolder}"/*; do
    linkFile "${i##*/}"
  done
  shopt -u nullglob
else
  echo "Skipping Sublime Text settings, not installed at: ${destFolder}"
fi

echo
echo "Done. Open a new shell, or run: source ~/.bashrc"
