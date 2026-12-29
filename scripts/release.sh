#!/bin/zsh
# Makes dist/Vein-VERSION.dmg, signed with a Developer ID and notarized by Apple, so it opens on any Mac.
# Usage: NOTARY_PROFILE=name scripts/release.sh
# The profile is one saved with: xcrun notarytool store-credentials
# SIGN_IDENTITY picks a certificate; by default it is the first Developer ID Application one.
set -e
cd "${0:A:h}/.."
: "${NOTARY_PROFILE:?name a notarytool keychain profile}"
export SIGN_IDENTITY=${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application:[^"]*\)".*/\1/p' | head -1)}
[ -n "$SIGN_IDENTITY" ] || { echo "no Developer ID Application certificate in the keychain"; exit 1; }
# Before the build, so that a wrong name doesn't cost one.
xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null

# Waits for Apple's answer and shows its log when that is no. notarytool can end with 0 either way.
notarize() {
  local out id
  out=$(xcrun notarytool submit $1 --keychain-profile "$NOTARY_PROFILE" --wait 2>&1) || true
  echo $out
  [[ $out == *"status: Accepted"* ]] && return
  id=$(echo $out | sed -n 's/^ *id: //p' | head -1)
  [ -n "$id" ] && xcrun notarytool log $id --keychain-profile "$NOTARY_PROFILE"
  return 1
}

scripts/app.sh --dist
app=build/Vein.app
version=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' $app/Contents/Info.plist)
dmg=dist/Vein-$version.dmg
codesign --verify --deep --strict $app
stage=$(mktemp -d)
trap 'rm -rf $stage' EXIT

# The app gets a ticket of its own, so it also opens offline once it is out of the disk image.
ditto -c -k --keepParent $app $stage/Vein.zip
notarize $stage/Vein.zip
xcrun stapler staple $app

mkdir -p dist $stage/dmg
ditto $app $stage/dmg/Vein.app
ln -s /Applications $stage/dmg/Applications
hdiutil create -volname Vein -srcfolder $stage/dmg -fs HFS+ -format UDZO -ov $dmg >/dev/null
codesign --force --timestamp -s "$SIGN_IDENTITY" $dmg
notarize $dmg
xcrun stapler staple $dmg

spctl --assess --type execute -v $app
spctl --assess --type open --context context:primary-signature -v $dmg
shasum -a 256 $dmg
