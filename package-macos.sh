#!/usr/bin/env bash
mvn -o -U -X -Pmac -Dmaven.test.skip=true clean jfx:native

mkdir target/jfx/native/Datavyu
cp -r target/jfx/native/datavyu.app target/jfx/native/Datavyu/
ln -s /Applications target/jfx/native/Datavyu/
codesign -s "Developer ID Application: Jesse Lingeman (ZBRT6TPG8Y)" target/jfx/native/datavyu.app/Contents/PlugIns/Java.runtime/Contents/Home/jre/lib/server/JavaNativeFoundation

echo version number:
read version

sudo hdiutil create -fs HFS+ target/jfx/native/Datavyu-$version-OSX.dmg -volname "Datavyu" -srcfolder target/jfx/native/Datavyu

rm -rf target/jfx/native/Datavyu
