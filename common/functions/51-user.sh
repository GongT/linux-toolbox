# 加载用户定义环境变量，此机制基本已不再使用，通常用 envfile-xxx
if [[ -e ~/.bash_environment.sh ]]; then
	set -a
	# shellcheck source=/dev/null
	source ~/.bash_environment.sh
	set +a
fi

# 加载用户定义 alias
if [[ -f ~/.bash_aliases ]]; then
	# shellcheck source=/dev/null
	. ~/.bash_aliases
fi
