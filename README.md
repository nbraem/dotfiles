dotfiles
========

Shell and tool configs, managed with [GNU Stow](https://www.gnu.org/software/stow/).
`home/` mirrors the home folder: `home/.bashrc` becomes `~/.bashrc`,
`home/.config/herdr/config.toml` becomes `~/.config/herdr/config.toml`, and so on.
The Vim config lives in a separate repo, [dotvim](https://github.com/nbraem/dotvim), with the same layout.

Install
-------

Needs `git` and `stow`. This clones both repos into
`~/.config/dotfiles` and links them into the home folder:

    curl -fsSL https://raw.githubusercontent.com/nbraem/dotfiles/master/dotinstall.sh | bash

Or by hand:

    git clone --recurse-submodules git@github.com:nbraem/dotfiles.git ~/.config/dotfiles/dotfiles
    git clone --recurse-submodules git@github.com:nbraem/dotvim.git ~/.config/dotfiles/dotvim
    stow -d ~/.config/dotfiles/dotfiles -t ~ home
    stow -d ~/.config/dotfiles/dotvim -t ~ home

Stow refuses to replace existing files. Move them aside first, for example the
distribution's default `~/.bashrc`; the script lists any that are in the way.

Then start tmux and press prefix + `I` to install the tmux plugins (tpm is a submodule).

Apps
----

`Brewfile` lists the Homebrew packages and Flatpaks I installed myself. Restore them with:

    brew bundle --file=~/.config/dotfiles/dotfiles/Brewfile

After installing or removing apps, regenerate it with `./brewfile-dump.sh`. It runs
`brew bundle dump` and leaves out what the OS installs by itself, using the OS's own
preinstall lists in `/usr/share/flatpak/preinstall.d` and
`/usr/share/ublue-os/homebrew/preinstall.d` (where they exist).

Adding a config
---------------

Move the file to the same path under `home/`, then restow:

    mkdir -p ~/.config/dotfiles/dotfiles/home/.config/foo
    mv ~/.config/foo/config.toml ~/.config/dotfiles/dotfiles/home/.config/foo/
    stow -d ~/.config/dotfiles/dotfiles -t ~ --restow home

If the app's folder also holds runtime files (sockets, logs, sessions, as with herdr),
make sure the folder exists in `~` before stowing. Stow then links only the file. Otherwise
it links the whole folder into the repo, and the runtime files end up in git.

Contents
--------

- bash: `.bashrc`, `.inputrc`, `.dircolors`
- git: `.gitconfig`, `.gitignore`
- tmux: `.tmux.conf`, plugins via tpm
- herdr: `.config/herdr/config.toml`
- misc: `.ackrc`, `.agignore`, `.ctags`, `.gemrc`, `.pylintrc`, `.sshrc`, `.toprc`, `.Xdefaults`

Secrets don't belong here: this repo is public. SSH keys live in 1Password, and
`~/.ssh/config` is kept out of it because it lists internal hosts.
