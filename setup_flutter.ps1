param([string]$Destination = (Join-Path $PSScriptRoot '..\rsna_research_app'))
$ErrorActionPreference = 'Stop'
if (Test-Path $Destination) {
    throw 'Destination already exists. Choose a new folder with -Destination; existing projects are never overwritten.'
}
& flutter create --platforms=android,web,windows --org uk.ac.dissertation --project-name rsna_research_app $Destination
if ($LASTEXITCODE -ne 0) { throw 'flutter create failed.' }
Copy-Item (Join-Path $PSScriptRoot 'pubspec.yaml') $Destination -Force
Copy-Item (Join-Path $PSScriptRoot 'analysis_options.yaml') $Destination -Force
Copy-Item (Join-Path $PSScriptRoot 'lib\*') (Join-Path $Destination 'lib') -Recurse -Force
Copy-Item (Join-Path $PSScriptRoot 'test\*') (Join-Path $Destination 'test') -Recurse -Force
# Cleartext HTTP is allowed for development builds only, for the local research server.
$manifest = @'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application android:usesCleartextTraffic="true" />
</manifest>
'@
$manifest | Set-Content (Join-Path $Destination 'android\app\src\debug\AndroidManifest.xml') -Encoding UTF8
Push-Location $Destination
try {
    & flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed.' }
    & dart format lib test
    if ($LASTEXITCODE -ne 0) { throw 'Dart formatting failed.' }
    & flutter analyze
    if ($LASTEXITCODE -ne 0) { throw 'Flutter analysis failed.' }
    & flutter test
    if ($LASTEXITCODE -ne 0) { throw 'Flutter tests failed.' }
} finally { Pop-Location }
Write-Host "Flutter source prepared and local checks passed: $Destination"
Write-Host 'Start the Python server, then run flutter run from that folder.'
