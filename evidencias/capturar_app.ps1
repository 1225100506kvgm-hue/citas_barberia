# Toma 2 capturas de la app que esta corriendo en el emulador.
$proy = Split-Path $PSScriptRoot -Parent
$sdk = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk", "$env:USERPROFILE\.android\Sdk") |
  Where-Object { $_ -and (Test-Path "$_\platform-tools\adb.exe") } | Select-Object -First 1
if (-not $sdk) { Write-Host "No encontre el SDK de Android."; exit 1 }
$adb = "$sdk\platform-tools\adb.exe"

$pasos = @{
  'image-18.png' = 'Entra como cliente, pon tu nombre, elige un servicio y deja a la vista el calendario y las horas'
  'image-19.png' = 'Reserva la cita, regresa, entra como barbero y deja a la vista la lista de citas'
}
foreach ($archivo in 'image-18.png', 'image-19.png') {
  [void](Read-Host "$($pasos[$archivo]) y presiona ENTER")
  & $adb -e shell screencap -p /sdcard/captura.png
  & $adb -e pull /sdcard/captura.png (Join-Path $proy $archivo)
}
