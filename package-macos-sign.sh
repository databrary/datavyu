#!/usr/bin/env bash
VERSION_NUMBER=$1
mvn -o -U -X -Pmac -Dmaven.test.skip=true clean jfx:native 

codesign -s "Developer ID Application: Jesse Lingeman (ZBRT6TPG8Y)" target/jfx/native/datavyu.app/Contents/PlugIns/Java.runtime/Contents/Home/jre/lib/server/JavaNativeFoundation --force
codesign -s "Developer ID Application: Jesse Lingeman (ZBRT6TPG8Y)" target/jfx/native/datavyu.app/Contents/Java/libNativeOSXCanvas.jnilib --force


DIST_CERT="Developer ID Application: Jesse Lingeman (ZBRT6TPG8Y)"
function sign() {
  # The DIST_CERT variable is the certificate name from earlier.
  codesign --force --options runtime --timestamp --sign "$DIST_CERT" \
    --entitlements "/Users/jesse/Workspace/datavyu/entitlements.plist" "$1"
}

function sign_jar() {
  # unzip the lib into a temp dir
  mkdir jar
  unzip $1 -d jar/
  pushd jar/
  # sign is the function a little up the page
  for dylib in `find . -name "*.dylib" -o -name "*.jnilib"`; do
	  sign "${dylib}"
  done
  for jar in `find . -name "*.jar"`; do
	pushd `dirname -- "$jar"`
	jarfile=$(basename -- "$jar")
	echo "Found $jar, recursing into $jarfile"
	sign_jar $jarfile
	popd
  done
  rm ../${1}
  zip -r "../${1}" *
  popd
  rm -rf jar/
}

pushd target/jfx/native/datavyu.app/Contents/Java/lib

for lib in `ls *.jar`; do
   sign_jar $lib
done

popd
for f in `find target/jfx/native/datavyu.app/ -type f -name "*.dylib"`; do
	sign $f
done

sign target/jfx/native/datavyu.app/Contents/MacOS/datavyu

#for f in `find target/jfx/native/datavyu.app/Contents/PlugIns/Java.runtime -type f -name "*.jar"`; do
	
#done

mkdir target/jfx/native/Datavyu
cp -r target/jfx/native/datavyu.app target/jfx/native/Datavyu/
ln -s /Applications target/jfx/native/Datavyu/
sudo hdiutil create -fs HFS+ target/jfx/native/Datavyu-$VERSION_NUMBER-OSX.dmg -volname "Datavyu" -srcfolder target/jfx/native/Datavyu
rm -rf target/jfx/native/Datavyu

# --- Notarization ---------------------------------------------------------
# Credentials are NOT stored in this script or the repository. They live in a
# keychain profile created once, interactively, with:
#   xcrun notarytool store-credentials "$NOTARY_PROFILE" \
#       --apple-id "jml654@nyu.edu" --team-id "ZBRT6TPG8Y"
# (you will be prompted for the app-specific password; it is kept in the login
#  keychain, never in git).
NOTARY_PROFILE="${NOTARY_PROFILE:-datavyu-notary}"
DMG="target/jfx/native/Datavyu-$VERSION_NUMBER-OSX.dmg"
if xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait; then
  sudo chown "$USER" "$DMG"
  xcrun stapler staple "$DMG"
else
  echo "WARNING: notarization failed or was skipped." >&2
  echo "  Store a keychain profile first:" >&2
  echo "    xcrun notarytool store-credentials \"$NOTARY_PROFILE\" --apple-id <apple-id> --team-id ZBRT6TPG8Y" >&2
  echo "  The DMG was built but is NOT notarized/stapled." >&2
fi
