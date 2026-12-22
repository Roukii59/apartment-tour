adb root || true; sleep 3; adb wait-for-device
echo start > log.txt
adb install -r android/apartment-tour.apk >> log.txt 2>&1
adb shell svc wifi disable; adb shell svc data disable; sleep 3
adb logcat -c
adb shell am start -W -n io.github.roukii59.apartment/.MainActivity >> log.txt 2>&1
sleep 60; adb exec-out screencap -p > shot1.png
S=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1); W=${S%x*}; H=${S#*x}; echo "$S" >> log.txt
adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; adb shell cat /sdcard/u.xml | tr '>' '\n' | grep -iE 'text="(Enter|Menu|Share|Wait|Close)' >> log.txt
B=$(adb shell cat /sdcard/u.xml | tr '>' '\n' | grep 'text="Enter"' | grep -oE '\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]' | tr '][,' '   ' | head -1)
set -- $B; [ -n "${4:-}" ] && X=$((($1+$3)/2)) && Y=$((($2+$4)/2)) || { X=$((W/2)); Y=$((H*55/100)); }
echo "tap $X $Y" >> log.txt; adb shell input tap $X $Y; sleep 25; adb exec-out screencap -p > shot2.png
adb shell input swipe $((W*2/10)) $((H*89/100)) $((W*2/10)) $((H*80/100)) 4000; sleep 8; adb exec-out screencap -p > shot3.png
adb logcat -d | grep -iE 'chromium|AndroidRuntime|FATAL' | tail -60 >> log.txt
true
