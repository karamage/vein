#!/bin/zsh
# Builds Vein.app into build/. Usage: scripts/app.sh [--dev | --dist]
# --dist makes the app for other Macs: signed with the Developer ID in SIGN_IDENTITY, and without
# this Mac's compiler path. scripts/release.sh uses it.
set -e
cd "${0:A:h}/.."
blood=$(command -v blood || true)
[ -x .toolchain/blood ] && blood=$PWD/.toolchain/blood
[ -n "$blood" ] || { echo "blood isn't on PATH. See https://blood-lang.org to install it."; exit 1; }
# Built for size: a frame takes a fraction of a millisecond either way, and the app is a third smaller.
if [ "$1" = --dev ]; then how=(--dev); else how=(--opt z --lto thin); fi
"$blood" build $how -o build/vein
app=build/Vein.app
rm -rf build/icon.iconset
rm -rf $app
mkdir -p $app/Contents/MacOS $app/Contents/Resources build/icon.iconset
cp build/vein $app/Contents/MacOS/Vein
# Each picture once: 16 to 512 pixels. A 1024 pixel one would weigh more than all of these together.
icon() { sips -z $1 $1 assets/icon.png --out build/icon.iconset/icon_$2.png >/dev/null; }
icon 16 16x16; icon 32 16x16@2x; icon 64 32x32@2x; icon 128 128x128; icon 256 128x128@2x; icon 512 256x256@2x
iconutil -c icns build/icon.iconset -o $app/Contents/Resources/Vein.icns
version=$(sed -n 's/^ *version: "\(.*\)"$/\1/p' package.blood)
# An app started from the Dock has almost no environment, so it is told where this compiler is.
# On another Mac that path means nothing, and Vein looks for the compiler itself.
env="  <key>LSEnvironment</key><dict><key>VEIN_BLOOD</key><string>$blood</string></dict>"
[ "$1" = --dist ] && env=
cat > $app/Contents/Info.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Vein</string>
  <key>CFBundleDisplayName</key><string>Vein</string>
  <key>CFBundleIdentifier</key><string>dev.vein.editor</string>
  <key>CFBundleExecutable</key><string>Vein</string>
  <key>CFBundleIconFile</key><string>Vein</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
$env
</dict></plist>
PLIST
if [ "$1" = --dist ]; then
  codesign --force --options runtime --timestamp -s "${SIGN_IDENTITY:?}" $app
else
  codesign --force -s - $app 2>/dev/null
fi
echo "built $PWD/$app"
