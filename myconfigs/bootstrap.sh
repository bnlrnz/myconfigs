#!/bin/sh
# Install this dotfiles repo in place under ~/.config.
#
# The repo lives at ~/.config/myconfigs, but its worktree is ~/.config, so
# tracked files are checked out where applications expect them.
# core.worktree is local repo config and is not cloned, hence this script.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/bnlrnz/myconfigs/main/myconfigs/bootstrap.sh | sh
#   REPO_URL=git@github.com:you/dotfiles.git CONFIG_DIR=/path/to/.config sh bootstrap.sh
set -eu

REPO_URL=${REPO_URL:-git@github.com:bnlrnz/myconfigs.git}
RAW_URL=${RAW_URL:-https://raw.githubusercontent.com/bnlrnz/myconfigs/main/myconfigs/bootstrap.sh}
CONFIG_DIR=${CONFIG_DIR:-$HOME/.config}
REPO_DIR=$CONFIG_DIR/myconfigs

if [ -e "$REPO_DIR" ] && [ ! -e "$REPO_DIR/.git" ]; then
	echo "$REPO_DIR exists but is not a git repository; move it aside first." >&2
	exit 1
fi

if [ -e "$REPO_DIR/.git" ]; then
	# A plain `git clone` checks tracked files out into REPO_DIR. Detect that
	# layout before touching the worktree: tracked top-level entries (except
	# myconfigs/, which is this repo's own directory) sitting in REPO_DIR.
	for path in $(git -C "$REPO_DIR" ls-tree --name-only --full-tree HEAD); do
		[ "$path" = myconfigs ] && continue
		if [ -e "$REPO_DIR/$path" ]; then
			cat >&2 <<EOF
$REPO_DIR was cloned without --no-checkout, so the files were checked out
in the wrong place. Delete it and install again with:

  rm -rf "$REPO_DIR"
  curl -fsSL $RAW_URL | sh
EOF
			exit 1
		fi
	done

	git -C "$REPO_DIR" config core.worktree "$CONFIG_DIR"
	echo "Repository already present at $REPO_DIR"
	echo "Worktree set to $CONFIG_DIR"
	echo "Check with: git -C $REPO_DIR status"
	exit 0
fi

mkdir -p "$CONFIG_DIR"

# --no-checkout is required: without it, git populates REPO_DIR instead of
# CONFIG_DIR because core.worktree is not set until after the clone.
git clone --no-checkout "$REPO_URL" "$REPO_DIR"
git -C "$REPO_DIR" config core.worktree "$CONFIG_DIR"

branch=$(git -C "$REPO_DIR" symbolic-ref --short HEAD)
# Checking out the branch populates CONFIG_DIR. Git refuses to overwrite
# existing untracked files, so this fails safe on a non-empty config dir.
if ! git -C "$REPO_DIR" checkout "$branch"; then
	echo "Checkout stopped because existing files conflict; nothing was overwritten." >&2
	echo "Move those files aside, then finish with:" >&2
	echo "  git -C $REPO_DIR checkout $branch" >&2
	exit 1
fi

echo "Installed: tracked files checked out under $CONFIG_DIR"
echo "Check with: git -C $REPO_DIR status"
