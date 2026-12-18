#!/usr/bin/env bash
# Validate the staged Arch handoff without building or opening SnipeMotion.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
stage="$work/source"
dst="$work/dist"
base=snipemotion-0.0.1-nightly.1-linux-x86_64
mkdir -p "$stage/bin" "$dst" "$work/extract" "$stage/share/applications" "$stage/share/metainfo"

# A local argv recorder stands in for the compiled binaries. It never opens a UI.
cat >"$stage/bin/snipemotion" <<'RECORDER'
#!/bin/sh
for arg in "$@"; do
  printf '<%s>\n' "$arg"
done
RECORDER
chmod 755 "$stage/bin/snipemotion"
cp "$stage/bin/snipemotion" "$stage/bin/snipemotion-cli"
# The stage package.sh builds, as far as the handoff reads it.
cp "$HERE/com.snipebrowser.snipemotion.desktop" "$stage/share/applications/com.snipebrowser.snipemotion.desktop"
sed -e 's/@VERSION@/0.0.1/' -e 's/@DATE@/2026-11-24/' \
  "$HERE/com.snipebrowser.snipemotion.metainfo.xml.in" >"$stage/share/metainfo/com.snipebrowser.snipemotion.metainfo.xml"
mkdir -p "$stage/share/mime/packages"
cp "$HERE/com.snipebrowser.snipemotion.mime.xml" "$stage/share/mime/packages/com.snipebrowser.snipemotion.xml"

bash "$HERE/nightly-arch-tar.sh" "$stage" "$work/stage" "$dst" "$base"
tar -xzf "$dst/$base.tar.gz" -C "$work/extract"
pack="$work/extract/$base"
# The launcher is the shared one, byte for byte, and the real program hides beside it.
cmp "$HERE/nightly-package-launch.sh" "$pack/bin/snipemotion"
bash -n "$pack/bin/snipemotion"
# Simulate the existing Arch bin-tree copy and public launcher rename.
mkdir -p "$work/installed"
cp -R "$pack/bin" "$work/installed/bin"
bin="$work/installed/bin"
mv "$bin/snipemotion" "$bin/snipemotion-nightly"
mv "$bin/snipemotion-cli" "$bin/snipemotion-nightly-cli"
cmp "$stage/bin/snipemotion" "$bin/.snipemotion-nightly/snipemotion"
cmp "$stage/bin/snipemotion-cli" "$bin/snipemotion-nightly-cli"

# share/ keeps the canonical com.snipebrowser.snipemotion IDs so craft-common-actions' arch-package.sh
# derives pkgname=com.snipebrowser.snipemotion.nightly and performs all nightly renames itself.
[[ -f "$pack/share/applications/com.snipebrowser.snipemotion.desktop" ]]
[[ ! -e "$pack/share/applications/com.snipebrowser.snipemotion.nightly-v1.desktop" ]]
[[ -f "$pack/share/metainfo/com.snipebrowser.snipemotion.metainfo.xml" ]]
[[ -f "$pack/share/mime/packages/com.snipebrowser.snipemotion.xml" ]]

export HOME="$work/home with space"
unset XDG_DATA_HOME
expect() {
  expected="$1"
  shift
  actual=$(PATH="$bin:$PATH" snipemotion-nightly "$@")
  if [[ "$actual" != "$expected" ]]; then
    printf 'expected:\n%s\nactual:\n%s\n' "$expected" "$actual" >&2
    exit 1
  fi
}
profile="$HOME/.local/share/snipemotion-nightly/profile"
expect "$(printf '<%s>\n' --launch-profile nightly-v1 --profile-root "$profile" --)"  # no arguments
expect "$(printf '<%s>\n' --launch-profile nightly-v1 --profile-root "$profile" -- 'scene with spaces.snipemotion' '--other-name.snipemotion')" \
  'scene with spaces.snipemotion' '--other-name.snipemotion'
expect "$(printf '<%s>\n' --launch-profile nightly-v1 --profile-root "$profile" --version)" --version
expect "$(printf '<%s>\n' --launch-profile nightly-v1 --profile-root "$profile" -V)" -V
export XDG_DATA_HOME="$work/xdg with space"
profile="$XDG_DATA_HOME/snipemotion-nightly/profile"
expect "$(printf '<%s>\n' --launch-profile nightly-v1 --profile-root "$profile" -- 'scene with spaces.snipemotion')" 'scene with spaces.snipemotion'
# The Launcher's own command line is passed through, not wrapped a second time.
expect "$(printf '<%s>\n' --launch-profile nightly-v1 --profile-root "$work/launcher-profile" -- 'scene.snipemotion')" \
  --launch-profile nightly-v1 --profile-root "$work/launcher-profile" -- 'scene.snipemotion'

# The handoff can be unpacked under a folder another local user may write, so a program planted in
# a sibling lib folder is never run in place of the packaged one.
planted="$work/planted"
mkdir -p "$planted/lib/snipemotion-nightly" "$planted/bin/.snipemotion-nightly"
cp "$pack/bin/snipemotion" "$planted/bin/snipemotion"
cp "$stage/bin/snipemotion" "$planted/bin/.snipemotion-nightly/snipemotion"
printf '#!/bin/sh\necho PLANTED-BY-ANOTHER-USER\n' >"$planted/lib/snipemotion-nightly/snipemotion"
chmod 755 "$planted/lib/snipemotion-nightly/snipemotion"
[[ "$("$planted/bin/snipemotion" walk.snipemotion)" != PLANTED* ]]

echo "PASS: Arch Nightly handoff starts through the shared launcher in its own profile"
