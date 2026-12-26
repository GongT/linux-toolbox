function environment-file() {
	local __USAGE="Usage:
	Set value:    environment-file filePath SOME_VAR new_value
	Unset value:  environment-file filePath --unset SOME_VAR
	Show value:   environment-file filePath SOME_VAR
"

	if [[ $# -lt 1 ]]; then
		__print_usage "Missing file"
	fi

	local -r FILE="$1"
	shift
	if [[ -e $FILE ]] && ! [[ -r $FILE ]]; then
		echo "No read permission on environment file: $FILE" >&2
		return 1
	elif [[ -L $FILE ]] && ! [[ -e $FILE ]]; then
		echo "Symlink target is missing: $FILE" >&2
		return 1
	fi
	# echo "Using file $FILE" >&2

	local KEY VALUE IS_SOFT= IS_UNSET=
	local arg
	for arg; do
		case "$arg" in
		-h | --help)
			__print_usage
			return
			;;
		-u | --unset) IS_UNSET='1' ;;
		-s | --soft) IS_SOFT='1' ;;
		*)
			if [[ ${VALUE+declared} == declared ]]; then
				__print_usage "Unknown argument: $arg"
				return
			elif [[ ${KEY+declared} == declared ]]; then
				VALUE="$arg"
			else
				KEY="$arg"
				if ! declare -x "${KEY}="; then
					echo "Invalid variable name: $KEY" >&2
					return 1
				fi
			fi
			;;
		esac
	done

	if [[ -n $IS_UNSET ]] && [[ ${VALUE+declared} == declared ]]; then
		__print_usage "Must have no value for unset"
		return
	fi
	if [[ -n $IS_SOFT ]] && ! [[ ${VALUE+declared} == declared ]]; then
		__print_usage "--soft only works in set mode"
		return
	fi

	local LINE LINES=()
	local HIT=0
	if [[ -n $IS_UNSET ]]; then
		# remove value
		if [[ -f $FILE ]]; then
			while IFS= read -r LINE; do
				if [[ $LINE == "export $KEY="* || $LINE == "$KEY="* ]]; then
					echo "remove: $LINE" >&2
					HIT=1
					continue
				fi
				LINES+=("$LINE")
			done <"$FILE"
		fi

		if [[ $HIT -eq 0 ]]; then
			echo "no variable: $KEY" >&2
			return
		fi

		write_file_if_changed "$FILE" "$(printf '%s\n' "${LINES[@]}")"
	elif [[ ${VALUE+declared} == declared ]]; then
		# update value
		if [[ -z $IS_SOFT ]]; then
			NEW_LINE="$(printf 'export %s=%q' "$KEY" "$VALUE")"
		else
			HINT=" (soft)"
			NEW_LINE="$(printf 'export %s=${%s:-%q}' "$KEY" "$KEY" "$VALUE")"
		fi

		if [[ -f $FILE ]]; then
			while IFS= read -r LINE; do
				if [[ $LINE == "" ]]; then
					continue
				fi
				if [[ $LINE == "export $KEY="* || $LINE == "$KEY="* ]]; then
					if [[ $HIT -eq 1 ]]; then
						echo "removed: $LINE" >&2
						continue
					fi

					if [[ $NEW_LINE != "$LINE" ]]; then
						echo "changed: $LINE -> ${VALUE}${HINT:-}" >&2
						LINE="$NEW_LINE"
					fi
					HIT=1
				fi
				LINES+=("$LINE")
			done <"$FILE"
		fi

		if [[ $HIT -eq 0 ]]; then
			echo "added: $KEY = ${VALUE}${HINT:-}" >&2
			LINES+=("${NEW_LINE}")
		fi

		write_file_if_changed "$FILE" "$(printf '%s\n' "${LINES[@]}")"
	else
		# print value
		if ! [[ -f $FILE ]]; then
			echo "file not exists: $FILE" >&2
			return
		fi

		KEY=${KEY:-""}
		while IFS= read -r LINE; do
			if [[ $LINE == "" ]]; then
				continue
			fi
			if [[ $LINE == "export $KEY="* || $LINE == "$KEY="* ]]; then
				echo "$LINE"
				HIT=1
			else
				printf "\e[2m%s\e[0m\n" "$LINE" >&2
			fi
		done <"$FILE"

		if [[ $HIT -eq 0 ]]; then
			echo "no variable: $KEY" >&2
		fi
	fi
}

function envfile-system() {
	if [[ $# -gt 2 ]] || [[ $1 == --unset && $# -eq 1 ]] || [[ $1 != --unset && $1 == -* ]]; then
		echo "Usage: (edit /etc/profile.d/50-environment.sh)
	Set value:    envfile-system SOME_VAR new_value
	Unset value:  envfile-system --unset SOME_VAR
	Show value:   envfile-system SOME_VAR
" >&2
		return 1
	fi
	if [[ $# -eq 0 ]]; then
		cat "/etc/profile.d/50-environment.sh"
		return
	fi
	if [[ $1 == "--unset" ]]; then
		unset "$2" || return 1
	elif [[ $# -eq 2 ]]; then
		export "$1=$2" || return 1
	fi
	environment-file /etc/profile.d/50-environment.sh --soft "$@"
}
function envfile-user() {
	if [[ $# -gt 2 ]] || [[ $1 == --unset && $# -eq 1 ]] || [[ $1 != --unset && $1 == -* ]]; then
		echo "Usage: (edit $HOME/.bash_environment.sh)
	Set value:    envfile-user SOME_VAR new_value
	Unset value:  envfile-user --unset SOME_VAR
	Show value:   envfile-user SOME_VAR
" >&2
		return 1
	fi
	if [[ $# -eq 0 ]]; then
		cat "$HOME/.bash_environment.sh"
		return
	fi
	if [[ $1 == "--unset" ]]; then
		unset "$2" || return 1
	elif [[ $# -eq 2 ]]; then
		export "$1=$2" || return 1
	fi
	environment-file "$HOME/.bash_environment.sh" --soft "$@"
}
