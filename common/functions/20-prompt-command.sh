declare PROMPT_COMMAND_TITLES
declare -A PROMPT_COMMAND_ACTIONS
function __change_state_code() {
	# 运行一个return，来模拟每个命令都可以获取当前结束命令的返回值
	# 这和BASH自己的 PROMPT_COMMAND 数组的逻辑不同
	# BASH的每个命令只能用 $? 拿到上一个命令的结果，而非实际上最近运行的那个命令
	return "$1"
}
function __run-prompt-commands() {
	local EXIT_CODE=$?
	for item in "${PROMPT_COMMAND_ACTIONS[@]}"; do
		__change_state_code "$EXIT_CODE"
		eval "$item"
	done

	# 设置终端窗口标题
	echo -en '\e]0;'

	if [[ -n ${PROMPT_COMMAND_TITLES} ]]; then
		local -a TITLE_ARR
		list to_array PROMPT_COMMAND_TITLES TITLE_ARR
		if [[ ${#TITLE_ARR[@]} -gt 0 ]]; then
			for item in "${TITLE_ARR[@]}"; do
				echo -n "$($item)"
			done
			echo -n " :: "
		fi
	fi

	if [[ ${TERM_PROGRAM-} != "vscode" ]]; then
		echo -n "${_REMOTE_PATH_IN_TITLE}"
	fi
	echo -ne '\007'
}

function set-terminal-title() {
	PROMPT_COMMAND_TITLES=("$@")
}

# PROMPT_COMMAND 是在每次显示提示符前执行命令
# 此处一定在VSCode注册之后运行
if [[ -n ${VSCODE_SHELL_INTEGRATION-} ]]; then # 已注册，检测重复
	if [[ ${PROMPT_COMMAND} == __vsc_prompt_cmd_original ]]; then # vscode发现原有的PROMPT_COMMAND，使用此
		if [[ -n $__vsc_original_prompt_command ]]; then # vscode会保存原来的到这里
			if [[ $__vsc_original_prompt_command != "__run-prompt-commands" ]]; then
				PROMPT_COMMAND_ACTIONS["original"]="$__vsc_original_prompt_command"
				# else 不会发生，如果发生了，当作没有设置PROMPT_COMMAND
			fi
			__vsc_original_prompt_command=""
		else
			echo "VSCode 外壳集成有修改，__vsc_original_prompt_command缺失" >&2
		fi
	elif [[ $PROMPT_COMMAND == __vsc_prompt_cmd ]]; then # vscode发现原来没有PROMPT_COMMAND
		: # 不需要操作
	else
		echo "VSCode 外壳集成有修改，没有设置 PROMPT_COMMAND" >&2
	fi
	PROMPT_COMMAND_ACTIONS["vscode"]="__vsc_prompt_cmd"
else # 不是VSCode
	if [[ -n $PROMPT_COMMAND ]]; then
		PROMPT_COMMAND_ACTIONS["original"]="$PROMPT_COMMAND"
	fi
fi
PROMPT_COMMAND="__run-prompt-commands"
