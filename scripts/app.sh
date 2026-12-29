#!/bin/zsh
# Builds Vein.app into build/. Usage: scripts/app.sh [--dev]
set -e
cd "${0:A:h}/.."
blood=$(command -v blood || true)
[ -x .toolchain/blood ] && blood=$PWD/.toolchain/blood
[ -n "$blood" ] || { echo "blood isn't on PATH. See https://blood-lang.org to install it."; exit 1; }
"$blood" build $1 -o build/vein
app=build/Vein.app
mkdir -p $app/Contents/MacOS $app/Contents/Resources build/icon.iconset
cp build/vein $app/Contents/MacOS/Vein
for s in 16 32 128 256 512; do
  sips -z $s $s assets/icon.png --out build/icon.iconset/icon_${s}x$s.png >/dev/null
  sips -z $((s * 2)) $((s * 2)) assets/icon.png --out build/icon.iconset/icon_${s}x$s@2x.png >/dev/null
done
iconutil -c icns build/icon.iconset -o $app/Contents/Resources/Vein.icns
# An app started from the Dock has almost no environment, so it is told where this compiler is.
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
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>LSEnvironment</key><dict><key>VEIN_BLOOD</key><string>$blood</string></dict>
</dict></plist>
PLIST
codesign --force -s - $app 2>/dev/null
echo "built $PWD/$app"
