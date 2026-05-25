# shellcheck shell=bash
declare -a ltoCFlags=()

if [[ -z "${disableLTO:-}" ]]; then
	if (("${NIX_DEBUG:-0}" >= 7)); then
		set -x
		echo "LTO: is active"
	fi

	ltoCFlags+=("-flto=$NIX_BUILD_CORES" "-fuse-linker-plugin")
fi
