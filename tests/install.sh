#!/usr/bin/env bash
# Exercise the actual installer without sudo, hardware, or a Rust build.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/test user" PATH="$tmp:$PATH" CARGO_TARGET_DIR="$tmp/build"
mkdir -p "$CARGO_TARGET_DIR/release"
cp /bin/false "$CARGO_TARGET_DIR/release/display-widget"
cat > "$tmp/cargo" <<'MOCK'
#!/usr/bin/env bash
set -eu
[[ "$*" == "build --locked --release --target-dir $CARGO_TARGET_DIR" ]]
cp /bin/true "$CARGO_TARGET_DIR/release/display-widget"
MOCK
chmod +x "$tmp/cargo"
ln -s /bin/true "$tmp/sudo"
./install.sh
"$HOME/.local/bin/display-widget"
grep -Fx "Exec=\"$HOME/.local/bin/display-widget\"" "$HOME/.local/share/applications/display-widget.desktop"
