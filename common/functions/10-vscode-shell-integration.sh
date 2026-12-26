# 加载 VSCode shell integration
#   - VSCODE_SHELL_INTEGRATION: VSCode的集成脚本执行后会将此变量设置为1
#   - VSCODE_INJECTION: 当设置中 terminal.integrated.shellIntegration.enabled 为 true 时，启动的bash会增加参数“--init-file”，且设置此变量
if [[ $TERM_PROGRAM == "vscode" ]] && [[ -z $VSCODE_SHELL_INTEGRATION ]]; then
	# 此处解决启用了集成，但 --init-file 不知为何没加载的情况
	# 不过，我选择直接不判断是否启用（VSCODE_INJECTION），直接强制加载

	if command -v code-insiders &>/dev/null; then
		_VSC_INIT_SCRIPT=$(code-insiders --locate-shell-integration-path bash 2>/dev/null)
	elif command -v code &>/dev/null; then
		_VSC_INIT_SCRIPT=$(code --locate-shell-integration-path bash 2>/dev/null)
	fi

	# shellcheck source=/dev/null
	source "$_VSC_INIT_SCRIPT"
	unset _VSC_INIT_SCRIPT

	if [[ $VSCODE_SHELL_INTEGRATION != 1 ]]; then
		echo "VSCode shell integration activate failed!" >&2
	fi

	# 默认VSCode导出此变量，并且判断它是否存在来防止重复初始化。
	# 如果想要subshell也启用集成，则必须取消导出，否则subshell运行到上面的source就不起作用了
	export -n VSCODE_SHELL_INTEGRATION
fi
