#!/bin/sh
# Install or repair this dotfiles checkout.
#
# The repository lives in ~/.config/myconfigs, but its worktree is ~/.config,
# so tracked files are checked out in place. core.worktree is local repo
# config and is NOT cloned, which is why this script exists.
#
# Usage:
#   sh bootstrap.sh
#   REPO_URL=git@github.com:you/dotfiles.git CONFIG_DIR=/path/to/.config sh bootstrap.sh
set -eu

REPO_URL=${REPO_URL:-git@github.com:bnlrnz/myconfigs.git}
CONFIG_DIR=${CONFIG_DIR:-$HOME/.config}
REPO_DIR=$CONFIG_DIR/myconfigs

if [ -e "$REPO_DIR/.git" ]; then
	git -C "$REPO_DIR" config core.worktree "$CONFIG_DIR"
	echo "Repository already present at $REPO_DIR"
	echo "Worktree set to $CONFIG_DIR"
	echo "Check with: git -C $REPO_DIR status"
	exit 0
fi

# --no-checkout is required: without it, git would populate REPO_DIR instead
# of CONFIG_DIR because core.worktree is not set yet.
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
