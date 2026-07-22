@echo off
REM Run EthioAlert mobile against the local API.
REM Preferred for physical phone over USB:

adb devices
adb reverse tcp:3000 tcp:3000

cd /d C:\ethio_alert\apps\mobile
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1
