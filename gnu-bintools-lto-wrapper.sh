#! @shell@
set -eu -o pipefail +o posix
shopt -s nullglob

if (("${NIX_DEBUG:-0}" >= 7)); then
	set -x
	echo "LTO: Is active"
fi

exec @prog@ --plugin @plugin@ $@
