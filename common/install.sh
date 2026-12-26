#!/usr/bin/env bash

emit "if [[ -z \${MY_LIBEXEC-} ]]; then
	declare -r MY_LIBEXEC=$MY_LIBEXEC
fi"

emit_file "functions/00-prefix.sh"
emit_file "functions/10-vscode-shell-integration.sh"
emit_file "functions/20-prompt-command.sh"
emit_file "functions/50-cwd.sh"
emit_file "functions/51-user.sh"
emit_file "functions/52-bash-completion.sh"

install_script shared-library

emit_file "advance/environment-file.sh"
emit_file "advance/keyvalue-file.sh"

emit "path-var add /usr/local/bin"

emit_file "bash-config/exclude-list-dll.sh"
emit_file "bash-config/dir-colors.sh"
emit_file "bash-config/history.sh"

emit_file "advance/machine-name.sh"

if [[ $(systemd-detect-virt) == 'wsl' ]]; then
	emit_file "advance/path.wsl.sh"
fi
emit '
export PATH
export EXECIGNORE
'

if is_root; then
	mkdir -p /usr/local/libexec/vscode-wrap
	cp "${HERE}/vscode/vscode-alternative-shell" /usr/local/libexec/vscode-wrap
	chmod a+x /usr/local/libexec/vscode-wrap/vscode-alternative-shell
fi
