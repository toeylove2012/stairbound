set -e; cd /tmp/play; J=/tmp/sdk/pl/android-35/android.jar; T=/tmp/sdk/build-tools/35.0.0; rm -rf out; mkdir -p out/c a; rm -rf a/www; cp -r www a/
$T/aapt2 compile --dir res -o out/r.zip; $T/aapt2 link -I $J --manifest AndroidManifest.xml -A a -o out/u.apk --min-sdk-version 24 --target-sdk-version 34 --version-code 1 --version-name "2.0-trial" -0 mp3 -0 webp -0 webm out/r.zip
javac -nowarn --release 11 -cp $J -d out/c $(find src -name '*.java') 2>&1 | grep -v "Picked\|warning\|Note" || true
$T/d8 --release --min-api 24 --lib $J --output out $(find out/c -name '*.class') 2>&1 | grep -v Picked || true
(cd out && zip -q u.apk classes.dex); $T/zipalign -p -f 4 out/u.apk out/al.apk; $T/apksigner sign --ks /tmp/gtb/debug.keystore --ks-pass pass:android --key-pass pass:android --ks-key-alias androiddebugkey --out out/stairbound-play.apk out/al.apk 2>&1 | grep -v Picked || true
$T/apksigner verify -v out/stairbound-play.apk 2>/dev/null | sed -n 1,4p; $T/aapt2 dump badging out/stairbound-play.apk 2>/dev/null | head -6; ls -la out/stairbound-play.apk
