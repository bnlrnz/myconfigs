if status is-interactive
	# Commands to run in interactive sessions can go here
end

# Start Hyprland at login
if status --is-login
	if test -z "$DISPLAY"
		if set -q XDG_VTNR
			if test $XDG_VTNR = 1
				if test (hostname) = "nix-test"
					exec xinit -- :0 vt1 > /dev/null 2>&1
				else
					exec start-hyprland
				end
			end
		end
	end
end

set -gx TERM xterm-256color
set -gx EDITOR nvim
set -gx VISUAL nvim

alias vi="nvim"
alias vim="nvim" 
alias ll="eza --icons -l -b -o -g -M"
alias l="eza --icons -l -a -b -o -g -M"
alias du="dust"
alias cat="bat -p --paging=never"
alias less="bat --paging=always"
alias x11="env -u WAYLAND_DISPLAY"
alias gdb="gef"
alias nmapwn="nmap -sV -sS -T4 -A -p- --script all"

fish_ssh_agent
fish_config theme choose Tomorrow\ Night\ Bright

function y
	set tmp (mktemp -t "yazi-cwd.XXXXXX")
	command yazi $argv --cwd-file="$tmp"
	if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
		builtin cd -- "$cwd"
	end
	command rm -f -- "$tmp"
end

function hermes --wraps hermes
    set -lx SHELL /run/current-system/sw/bin/bash
    set -lx BASH /run/current-system/sw/bin/bash
    command hermes $argv
end

# Hermes Agent — ensure ~/.local/bin is on PATH
fish_add_path "$HOME/.local/bin"

# Added by LM Studio CLI (lms)
set -gx PATH $PATH /home/ben/.lmstudio/bin
# End of LM Studio CLI section

bind ctrl-backspace backward-kill-path-component

# opencode
fish_add_path /home/ben/.opencode/bin
