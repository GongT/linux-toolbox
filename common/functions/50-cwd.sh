# 保存初始cwd
INITIAL_PWD="${PWD}"
if [[ -z ${INITIAL_PWD} ]]; then
	INITIAL_PWD="$(pwd)"
fi
declare -r INITIAL_PWD
