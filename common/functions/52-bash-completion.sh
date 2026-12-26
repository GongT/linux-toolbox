if [[ -z ${BASH_COMPLETION_VERSINFO} ]]; then
	# fix some systems not having bash-completion loaded in /etc/bash.bashrc
	if ! shopt -oq posix; then
		if [[ -f /usr/share/bash-completion/bash_completion ]]; then
			. /usr/share/bash-completion/bash_completion
		elif [[ -f /etc/bash_completion ]]; then
			. /etc/bash_completion
		fi
	fi
fi
