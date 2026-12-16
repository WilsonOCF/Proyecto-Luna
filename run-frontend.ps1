# Levanta Luna en el emulador con el Client ID de Spotify ya configurado.
# Uso: .\run-frontend.ps1   (desde la carpeta lueur-diu)
Set-Location "$PSScriptRoot\frontend"
flutter run -d emulator-5554 `
  --dart-define=APP_ENV=development `
  --dart-define=SPOTIFY_CLIENT_ID=173b6df50de8497c9ebb052567a58c91 `
  --android-skip-build-dependency-validation
