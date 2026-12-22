set -euo pipefail
cd "$(dirname "$0")"
BT=$(ls -d "$ANDROID_HOME"/build-tools/3[4-9]* | sort -V | tail -1); PF=$(ls -d "$ANDROID_HOME"/platforms/android-3[4-9] | sort -V | tail -1)/android.jar
echo "$BT $PF"
rm -rf out && mkdir -p out/assets/lib out/res/values out/res/values-v28 out/res/drawable out/res/mipmap-anydpi-v26 out/cls
# the game as it is online now, with its three libraries packed inside
curl -fsSL --compressed https://roukii59.github.io/apartment-tour/ -o out/in.html
J=https://cdn.jsdelivr.net/npm
curl -fsSL $J/babylonjs@9.40.0/babylon.js -o out/assets/lib/babylon.js
curl -fsSL $J/babylonjs-loaders@9.40.0/babylonjs.loaders.min.js -o out/assets/lib/loaders.js
curl -fsSL $J/three@0.170.0/examples/jsm/libs/draco/gltf/draco_wasm_wrapper.js -o out/assets/lib/draco.js
python3 - <<'PY'
s = open('out/in.html', encoding='utf8').read(); J = 'https://cdn.jsdelivr.net/npm/'
for a, b in (('babylonjs@9.40.0/babylon.js', 'babylon.js'), ('babylonjs-loaders@9.40.0/babylonjs.loaders.min.js', 'loaders.js'), ('three@0.170.0/examples/jsm/libs/draco/gltf/draco_wasm_wrapper.js', 'draco.js')):
    assert f'src="{J}{a}"' in s, a
    s = s.replace(f'src="{J}{a}"', f'src="lib/{b}"')
t = '<script src="lib/babylon.js">'; assert s.count(t) == 1
s = s.replace(t, '<script>if(window.AppShare)navigator.share=async d=>AppShare.text([d.text,d.url].filter(Boolean).join("\\n"))</script>\n' + t)
open('out/assets/index.html', 'w', encoding='utf8').write(s)
PY
cat > out/res/values/s.xml <<'X'
<resources><color name="bg">#1F4A38</color><style name="Game" parent="@android:style/Theme.Material.NoActionBar.Fullscreen"><item name="android:windowBackground">@android:color/black</item></style></resources>
X
cat > out/res/values-v28/s.xml <<'X'
<resources><style name="Game" parent="@android:style/Theme.Material.NoActionBar.Fullscreen"><item name="android:windowBackground">@android:color/black</item><item name="android:windowLayoutInDisplayCutoutMode">shortEdges</item></style></resources>
X
cat > out/res/drawable/fg.xml <<'X'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
<path android:fillColor="#ECDFC8" android:pathData="M54,30 L80,52 L74,52 L74,77 L34,77 L34,52 L28,52 Z"/><path android:fillColor="#D79A52" android:pathData="M48,59 H60 V77 H48 Z"/></vector>
X
cat > out/res/mipmap-anydpi-v26/icon.xml <<'X'
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android"><background android:drawable="@color/bg"/><foreground android:drawable="@drawable/fg"/></adaptive-icon>
X
"$BT/aapt2" compile --dir out/res -o out/res.zip
"$BT/aapt2" link -o out/a.apk -I "$PF" --manifest AndroidManifest.xml -A out/assets --version-code "${GITHUB_RUN_NUMBER:-1}" --version-name "1.${GITHUB_RUN_NUMBER:-0}" out/res.zip
javac -nowarn -source 11 -target 11 -classpath "$PF" -d out/cls MainActivity.java
"$BT/d8" --release --min-api 26 --lib "$PF" --output out $(find out/cls -name '*.class')
(cd out && zip -q a.apk classes.dex)
"$BT/zipalign" -f 4 out/a.apk out/b.apk
keytool -genkeypair -keystore out/k.jks -storepass apartment -alias a -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Apartment tour" 2>/dev/null
"$BT/apksigner" sign --ks out/k.jks --ks-pass pass:apartment --out apartment-tour.apk out/b.apk
"$BT/apksigner" verify apartment-tour.apk && ls -la apartment-tour.apk
