$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$workspaceRoot = Split-Path -Parent (Split-Path -Parent $projectRoot)
$workRoot = Join-Path $workspaceRoot 'work'
$flutterLocal = Join-Path $workRoot 'flutter-sdk/flutter/bin/flutter.bat'
if (Test-Path $flutterLocal) {
    $flutter = $flutterLocal
    $env:LOCALAPPDATA = Join-Path $workRoot 'localappdata'
    $env:APPDATA = Join-Path $env:LOCALAPPDATA 'Roaming'
    $env:PUB_CACHE = Join-Path $workRoot 'pub-cache'
$env:GRADLE_USER_HOME = Join-Path $workRoot 'gradle-cache'
$env:ANDROID_USER_HOME = Join-Path $workRoot 'android-user-home'
    $env:GIT_CONFIG_COUNT = '1'
    $env:GIT_CONFIG_KEY_0 = 'safe.directory'
    $env:GIT_CONFIG_VALUE_0 = (Join-Path $workRoot 'flutter-sdk/flutter').Replace('\','/')
} else { $flutter = (Get-Command flutter -ErrorAction Stop).Source }
$androidLocal = Join-Path $workRoot 'android-sdk'
if (Test-Path $androidLocal) { $env:ANDROID_HOME = $androidLocal; $env:ANDROID_SDK_ROOT = $androidLocal }
$jdkLocal = Join-Path $workRoot 'jdk/jdk-17.0.21.1+2'
if (Test-Path $jdkLocal) { $env:JAVA_HOME = $jdkLocal }
Push-Location $projectRoot
try {
    if (-not (Test-Path (Join-Path $projectRoot 'android'))) {
        & $flutter create --no-pub --platforms=android --project-name gota_a_gota .
        if ($LASTEXITCODE -ne 0) { throw 'Falha ao gerar os arquivos Android do projeto.' }
    }
    & $flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao resolver as dependencias Flutter.' }
    & $flutter build apk --release --verbose
    if ($LASTEXITCODE -ne 0) { throw 'A compilacao do APK falhou.' }
    $builtApk = Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-release.apk'
    $deliveryApk = Join-Path (Split-Path -Parent $projectRoot) 'app_sustentabilidade.apk'
    Copy-Item -LiteralPath $builtApk -Destination $deliveryApk -Force
    Write-Output ('APK pronto: ' + $deliveryApk)
}
finally { Pop-Location }
