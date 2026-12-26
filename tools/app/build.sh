# Packs web/index.html into an Android app. Needs the Android SDK and a signing key (never kept in this repository).
# KEY=<keystore> PASS=<file with password> SDK=<android sdk> bash app/build.sh <index.html> <out.apk>
set -e
A=$(cd "$(dirname "$0")" && pwd); B=$SDK/build-tools/35.0.0; J=$SDK/platforms/android-35/android.jar; W=$(mktemp -d); O=$A/../opt/android
mkdir -p $W/assets $W/c $W/d; cp -r $A/res $W/res; mkdir -p $W/res/values $W/res/mipmap-anydpi-v26
echo '<resources><style name="Game" parent="@android:style/Theme.Material.NoActionBar.Fullscreen"><item name="android:windowBackground">@color/back</item></style><color name="back">#2B2140</color></resources>' > $W/res/values/v.xml
echo '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android"><background android:drawable="@mipmap/icon_back"/><foreground android:drawable="@mipmap/icon_front"/></adaptive-icon>' > $W/res/mipmap-anydpi-v26/icon.xml
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do mkdir -p $W/res/mipmap-$d; cp $O/icons/$d.png $W/res/mipmap-$d/icon.png; cp $O/icons_adaptive/$d.png $W/res/mipmap-$d/icon_front.png; cp $O/icons_adaptivebg/$d.png $W/res/mipmap-$d/icon_back.png; done
cp "$1" $W/assets/index.html
$B/aapt2 compile --dir $W/res -o $W/res.zip
$B/aapt2 link -I $J --manifest $A/AndroidManifest.xml -A $W/assets -o $W/a.apk $W/res.zip
javac -source 11 -target 11 -nowarn -cp $J -d $W/c $(find $A/java -name '*.java') 2>&1 | grep -v warning || true
$B/d8 --release --min-api 24 --lib $J --output $W/d $(find $W/c -name '*.class')
(cd $W/d && zip -q $W/a.apk classes.dex)
$B/zipalign -f -p 4 $W/a.apk $W/b.apk
$B/apksigner sign --ks "$KEY" --ks-key-alias trouser --ks-pass file:"$PASS" --out "$2" $W/b.apk
rm -rf $W
