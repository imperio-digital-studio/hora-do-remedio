#!/usr/bin/env bash
# Teste no emulador (Hora do Remédio): instala, abre, confere nome/pt-BR,
# área de doação com QR, tema escuro e ausência de crash.
set -euxo pipefail
trap 'echo ===EXIT-INFO===; adb shell dumpsys activity exit-info br.com.imperiodigital.horadoremedio | head -n 60; echo ===CRASH===; adb logcat -d -b crash | tail -n 80; echo ===LOGCAT-APP===; adb logcat -d | grep -iE "horadoremedio|AndroidRuntime" | tail -n 80' ERR
PKG=br.com.imperiodigital.horadoremedio
APK=app/build/outputs/apk/debug/app-debug.apk

adb wait-for-device
adb install -r "$APK" | tee install.txt
adb shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS || true
adb shell am start -W -n "$PKG/m.co.rh.id.a_medic_log.app.MainActivity"
sleep 6
adb shell pidof "$PKG" | tee pid.txt || { adb shell ps -A | grep -i remedio; adb logcat -d | grep -iE "fatal|exception|horadoremedio" | tail -n 60; exit 1; }
adb shell dumpsys activity activities | grep -i -m1 "topResumedActivity" | tee resumed.txt || true
adb exec-out uiautomator dump /dev/tty > ui-inicial.xml || adb shell uiautomator dump /sdcard/ui.xml && adb pull /sdcard/ui.xml ui-inicial.xml
grep -o 'text="[^"]*"' ui-inicial.xml | sort -u | tee textos-inicial.txt
grep -q "Início" textos-inicial.txt
grep -q "Apoiar o app" textos-inicial.txt
adb exec-out screencap -p > tela-inicial-claro.png

# abre a área de doação pelo cartão fixo da tela inicial
python3 - <<'PY'
import re, subprocess, xml.etree.ElementTree as ET
tree = ET.parse("ui-inicial.xml")
for node in tree.iter("node"):
    if "Apoiar o app" in (node.get("text") or ""):
        b = re.findall(r"\d+", node.get("bounds"))
        x, y = (int(b[0])+int(b[2]))//2, (int(b[1])+int(b[3]))//2
        subprocess.run(["adb","shell","input","tap",str(x),str(y)], check=True)
        break
PY
sleep 4
adb shell uiautomator dump /sdcard/ui.xml && adb pull /sdcard/ui.xml ui-doacao.xml
grep -o 'text="[^"]*"' ui-doacao.xml | sort -u | tee textos-doacao.txt
grep -q "Império Digital" textos-doacao.txt
grep -q "Doar agora" textos-doacao.txt
grep -q "QR Code" ui-doacao.xml
adb exec-out screencap -p > tela-doacao.png
adb shell input keyevent 4
sleep 2

# tema escuro do sistema + reabrir
adb shell cmd uimode night yes || adb shell cmd uimode night-mode yes || true
sleep 2
adb shell am start -W -n "$PKG/m.co.rh.id.a_medic_log.app.MainActivity"
sleep 5
adb shell pidof "$PKG"
adb exec-out screencap -p > tela-inicial-escuro.png
adb shell cmd uimode night no || true

# alarmes do app (lembrete) visíveis no sistema, sem crash
adb shell dumpsys alarm | grep -i -A2 -B2 "$PKG" | head -50 | tee alarmes.txt || true
adb logcat -d | grep -i "FATAL EXCEPTION" -A5 > crash.txt || true
if [ -s crash.txt ]; then echo "CRASH ENCONTRADO"; cat crash.txt; exit 1; fi
echo "TESTE EMULADOR OK" | tee resultado.txt
