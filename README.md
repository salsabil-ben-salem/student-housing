# Student Housing (Flutter + Dart Frog + PostgreSQL)

## 1. Base de données (une seule fois)
    psql -U postgres -c "CREATE DATABASE student_housing;"
    psql -U postgres -d student_housing -f database/schema.sql
    psql -U postgres -d student_housing -f database/migrations/002_photos_coords.sql

## 2. Backend (terminal 1, laisser ouvert)
    cd backend
    dart pub get
    $env:DB_PASSWORD="TON_MOT_DE_PASSE"      # PowerShell
    dart_frog dev                            # http://localhost:8080

## 3. App sur téléphone (terminal 2)  -- même wifi que le PC
    cd frontend
    flutter pub get
    flutter run -d <id_telephone> --dart-define=API_HOST=<IP_DU_PC>

## 4. APK à installer sans câble
    cd frontend
    flutter build apk --release --dart-define=API_HOST=<IP_DU_PC>
    -> build\app\outputs\flutter-apk\app-release.apk
L'APK parle au backend sur <IP_DU_PC> : le backend doit tourner et le téléphone être sur le même wifi.
