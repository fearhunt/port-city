#!/bin/sh
# Builds port-city and installs it for the current user. Run it again to update.
#
#   ./install.sh                         install to ~/.local/bin
#   BIN_DIR=/some/directory ./install.sh   install somewhere else
set -eu

fail() {
    echo "install: $1" >&2
    exit 1
}

[ "$(uname -s)" = Darwin ] || fail "port-city only supports macOS for now"
command -v blood >/dev/null 2>&1 ||
    fail "blood is not on your PATH; install it from https://github.com/anomalyco/blood"

bin_dir=${BIN_DIR:-$HOME/.local/bin}
mkdir -p "$bin_dir"
bin_dir=$(cd "$bin_dir" && pwd)
cd "$(dirname "$0")"

# Build beside the target, then swap it in, so a failed build keeps the installed version.
tmp=$(mktemp -d "$bin_dir/.port-city.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
blood build -o "$tmp/port-city"
mv -f "$tmp/port-city" "$bin_dir/port-city"
echo "Installed $bin_dir/port-city"

# A background service started from this copy keeps running the old version until restarted.
job=$HOME/Library/LaunchAgents/local.port-city.plist
if [ -f "$job" ] && grep -qF "<string>$bin_dir/port-city</string>" "$job"; then
    launchctl kickstart -k "gui/$(id -u)/local.port-city" && echo "Restarted the background service"
fi

case ":$PATH:" in
    *":$bin_dir:"*) echo "Run: port-city" ;;
    *)
        echo "$bin_dir is not on your PATH. For zsh, add it with:"
        echo "  echo 'export PATH=\"$bin_dir:\$PATH\"' >> ~/.zshrc"
        echo "Then open a new terminal and run: port-city"
        ;;
esac
