# myconfigs

Dotfiles tracked in place: the repo lives at `~/.config/myconfigs`, but its
worktree is `~/.config`, so tracked files stay where applications expect them.
A whitelist `.gitignore` in `~/.config` decides what is tracked; add a new
app there before committing its config.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/bnlrnz/myconfigs/main/myconfigs/bootstrap.sh | sh
```

That clones the repo into `~/.config/myconfigs` without checking anything out,
points `core.worktree` at `~/.config`, and checks out the tracked files there.
It is safe to re-run. If an existing file would be overwritten, it stops and
leaves everything untouched.

To read it before running:

```sh
curl -fsSL https://raw.githubusercontent.com/bnlrnz/myconfigs/main/myconfigs/bootstrap.sh | less
```

Or clone manually with `--no-checkout`:

```sh
git clone --no-checkout git@github.com:bnlrnz/myconfigs.git ~/.config/myconfigs
git -C ~/.config/myconfigs config core.worktree ~/.config
git -C ~/.config/myconfigs checkout main
```

`--no-checkout` matters: without it, files are checked out into
`~/.config/myconfigs` instead of `~/.config`, and the repo reports every
tracked file as deleted. Don't fix that up after the fact; delete
`~/.config/myconfigs` and install again. `core.worktree` is local repo config
and is not cloned, which is why `bootstrap.sh` exists. The script detects the
wrong-clone layout and tells you to reinstall rather than pretending it worked.

## Everyday use

```sh
git -C ~/.config/myconfigs status
git -C ~/.config/myconfigs add fish/config.fish   # paths relative to ~/.config
git -C ~/.config/myconfigs commit -m "..."
```

## Color Schemes / Icons
- [Dracula](https://draculatheme.com/) (Theme)
- [Dracula](https://draculatheme.com/) (Icons)
- [Phinger](https://github.com/phisch/phinger-cursors) (Cursor)
- dconf-editor -> /org/gnome/desktop/interface/color-scheme prefer-dark
- xfce4-appearance-settings
- themechanger
- nwg-look
- AstroVim for nvim
