#!/bin/bash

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
