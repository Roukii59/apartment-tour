adb root || true; sleep 3; adb wait-for-device
echo start > log.txt
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell cmd overlay enable com.android.internal.display.cutout.emulation.hole >> log.txt 2>&1; sleep 5
adb install -r android/apartment-tour.apk >> log.txt 2>&1
adb shell svc wifi disable; adb shell svc data disable; sleep 3
adb logcat -c
adb shell am start -W -n io.github.roukii59.apartment/.MainActivity >> log.txt 2>&1
shot() { adb exec-out screencap -p > shot$1.png; }
t() { adb shell input tap $(($1*2625/1000)) $(($2*2625/1000)); }
sleep 45; shot 1
adb shell input tap 540 1320; sleep 20; shot 2
# hold the walking circle
adb shell input swipe 220 2168 220 2050 6000; sleep 5; shot 3
# tap something in the middle to open its panel, then Back closes it
adb shell input tap 540 1200; sleep 6; shot 4
adb shell input keyevent BACK; sleep 5; shot 5
# Share at the top (a little lower when there is a camera hole), then the Share button in the panel
t 185 31; sleep 3; t 185 75; sleep 5; shot 6
t 114 722; sleep 8; shot 7
adb shell dumpsys activity activities | grep -iE 'ResumedActivity' >> log.txt
adb logcat -d | grep -iE 'CONSOLE|FATAL|roukii59' | tail -40 >> log.txt
true
