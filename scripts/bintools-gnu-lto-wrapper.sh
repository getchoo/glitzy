# shellcheck shell=bash
declare -a ltoLDFlags=()

if [[ -z "${disableLTO:-}" ]]; then
	if (("${NIX_DEBUG:-0}" >= 7)); then
		set -x
		echo "LTO: Is active"
	fi

	ltoLDFlags+=("--plugin" "@plugin@")
fi

exec @prog@ "${ltoLDFlags[@]}" $@
