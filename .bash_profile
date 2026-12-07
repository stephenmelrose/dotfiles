# ~/.bash_profile — login shells only.
#
# Everything lives in ~/.bashrc so that non-login interactive shells
# (subshells, `docker exec`, VS Code terminals, `bash -i`) get the same
# config. This file just forwards to it.

if [ -f ~/.bashrc ]; then
    source ~/.bashrc
fi
