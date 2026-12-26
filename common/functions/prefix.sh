#!/bin/bash

case "$0" in
*bash*)
	# is BASH, continue
	;;
*)
	return # not using BASH
	;;
esac

if [[ ${LINUX_TOOLBOX_INITED:-no} == "yes" ]]; then
	return
else
	declare -r LINUX_TOOLBOX_INITED=yes
fi

if [[ -e ~/.bash_environment.sh ]]; then
	source ~/.bash_environment.sh
fi

if [[ $TERM_PROGRAM == "vscode" ]]; then
	PROMPT_COMMAND="_run-prompt-commands"
	if ! [[ "$VSCODE_SHELL_INTEGRATION_SHELL_SCRIPT" ]]; then
		if command -v code-insiders &>/dev/null; then
			VSCODE_SHELL_INTEGRATION_SHELL_SCRIPT=$(code-insiders --locate-shell-integration-path bash 2>/dev/null)
		elif command -v code &>/dev/null; then
			VSCODE_SHELL_INTEGRATION_SHELL_SCRIPT=$(code --locate-shell-integration-path bash 2>/dev/null)
		fi
	fi

	if [[ -e $VSCODE_SHELL_INTEGRATION_SHELL_SCRIPT ]]; then
		# shellcheck source=/dev/null
		source "$VSCODE_SHELL_INTEGRATION_SHELL_SCRIPT"
		export VSCODE_SHELL_INTEGRATION_SHELL_SCRIPT
	else
		unset VSCODE_SHELL_INTEGRATION_SHELL_SCRIPT
	fi
fi

case "$-" in
*i*)
	# This shell is interactive
	;;
*)
	# This shell is not interactive
	return
	;;
esac

if [[ -f ~/.bash_aliases ]]; then
	. ~/.bash_aliases
fi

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

__print_usage() {
	if [[ -z ${__USAGE:-} ]]; then
		echo "MISSING __USAGE VARIABLE" >&2
	else
		echo "${__USAGE%%+([[:space:]])}" >&2
	fi
	if [[ $# -gt 0 ]]; then
		echo "" >&2
		echo "Error: $*" >&2
		return 1
	fi
}
