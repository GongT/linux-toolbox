case "$0" in
*bash*)
	# is BASH, continue
	;;
*)
	return # not using BASH
	;;
esac

# 初始化标记，多个地方可能导入此文件，例如ssh/rc和profile.d，需要避免在同进程重复执行
# 不export，subshell必须重新执行，会在prompt command里unset
if [[ ${__LTBINIT:-no} == "initialized" ]]; then
	return
else
	__LTBINIT="initialized"
fi

case "$-" in
*i*)
	# This shell is interactive, continue
	;;
*)
	# This shell is not interactive
	return
	;;
esac
