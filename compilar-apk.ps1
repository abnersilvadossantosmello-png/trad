#requires -Version 5.1
[CmdletBinding()]
param(
    [switch]$PularTestes,
    [switch]$NaoAbrirPasta,
    [switch]$SemPausa
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$LogDirectory = Join-Path $ProjectRoot 'logs'
$LogPath = Join-Path $LogDirectory ("build-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
$TranscriptStarted = $false
$BuildSucceeded = $false

# PowerShell 5.1 trata stderr de programas nativos como NativeCommandError.
# java -version escreve sua versão em stderr; por isso capturamos stdout/stderr
# em arquivos, sem deixar ErrorActionPreference interromper a validação.
function Get-JavaVersionText([string]$JavaPath) {
    $stdoutFile = [System.IO.Path]::GetTempFileName()
    $stderrFile = [System.IO.Path]::GetTempFileName()
    try {
        $null = Start-Process -FilePath $JavaPath -ArgumentList '-version' -NoNewWindow -Wait -PassThru `
            -RedirectStandardOutput $stdoutFile -RedirectStandardError $stderrFile -ErrorAction Stop
        $stdoutText = [System.IO.File]::ReadAllText($stdoutFile)
        $stderrText = [System.IO.File]::ReadAllText($stderrFile)
        return ($stdoutText + "`n" + $stderrText).Trim()
    }
    finally {
        Remove-Item -LiteralPath $stdoutFile -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $stderrFile -Force -ErrorAction SilentlyContinue
    }
}

function Write-Step([string]$Message) {
    Write-Host "`n================================================================" -ForegroundColor DarkGray
    Write-Host ("==> {0}" -f $Message) -ForegroundColor Cyan
    Write-Host "================================================================" -ForegroundColor DarkGray
}

function Find-Jdk17 {
    $candidates = @()
    if ($env:JAVA_HOME) { $candidates += $env:JAVA_HOME }
    if ($env:ProgramFiles) {
        $candidates += (Join-Path $env:ProgramFiles 'Android\Android Studio\jbr')
        $candidates += (Join-Path $env:ProgramFiles 'Java\jdk-17')
        $candidates += (Join-Path $env:ProgramFiles 'Eclipse Adoptium\jdk-17*')
        $candidates += (Join-Path $env:ProgramFiles 'Microsoft\jdk-17*')
    }
    if ($env:LOCALAPPDATA) {
        $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\Eclipse Adoptium\jdk-17*')
        $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\Microsoft\jdk-17*')
    }

    foreach ($candidatePattern in ($candidates | Select-Object -Unique)) {
        if (-not $candidatePattern) { continue }
        $resolvedCandidates = @(Get-Item -Path $candidatePattern -ErrorAction SilentlyContinue)
        foreach ($candidateItem in $resolvedCandidates) {
            $candidate = $candidateItem.FullName
            $java = Join-Path $candidate 'bin\java.exe'
            if (Test-Path -LiteralPath $java) {
                $versionText = Get-JavaVersionText -JavaPath $java
                if ($versionText -match '(?i)version\s+"17\.') { return $candidate }
            }
        }
    }

    $pathJava = Get-Command java.exe -ErrorAction SilentlyContinue
    if ($pathJava) {
        $javaPath = $pathJava.Source
        $pathVersion = Get-JavaVersionText -JavaPath $javaPath
        if ($pathVersion -match '(?i)version\s+"17\.') {
            return (Split-Path -Parent (Split-Path -Parent $javaPath))
        }
    }
    return $null
}

function Find-AndroidSdk {
    $candidates = @()
    if ($env:ANDROID_SDK_ROOT) { $candidates += $env:ANDROID_SDK_ROOT }
    if ($env:ANDROID_HOME) { $candidates += $env:ANDROID_HOME }
    if ($env:LOCALAPPDATA) { $candidates += (Join-Path $env:LOCALAPPDATA 'Android\Sdk') }

    foreach ($candidate in ($candidates | Select-Object -Unique)) {
        if ($candidate -and (Test-Path -LiteralPath (Join-Path $candidate 'platforms\android-36\android.jar'))) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }
    return $null
}

try {
    if (-not (Test-Path -LiteralPath (Join-Path $ProjectRoot 'settings.gradle.kts'))) {
        throw 'Pasta incorreta: não encontrei settings.gradle.kts. Extraia o ZIP e execute o compilador dentro da pasta TradutorTempoReal.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $ProjectRoot 'gradlew.bat'))) {
        throw 'Não encontrei gradlew.bat. O ZIP do projeto pode ter sido extraído incompletamente.'
    }

    New-Item -ItemType Directory -Force -Path $LogDirectory | Out-Null
    try {
        Start-Transcript -Path $LogPath -Force | Out-Null
        $TranscriptStarted = $true
    }
    catch {
        Write-Host "Aviso: não foi possível iniciar o log: $($_.Exception.Message)" -ForegroundColor Yellow
    }

    Set-Location -LiteralPath $ProjectRoot
    Write-Host 'TradutorTempoReal - compilador de APK' -ForegroundColor White
    Write-Host "Projeto: $ProjectRoot"
    Write-Host "Log: $LogPath"

    Write-Step 'Verificando JDK 17'
    $jdk17 = Find-Jdk17
    if (-not $jdk17) {
        throw 'JDK 17 não encontrado. Instale o JDK 17 ou configure JAVA_HOME para ele. No Android Studio, verifique o caminho do JDK usado pelo Gradle.'
    }
    $env:JAVA_HOME = $jdk17
    $env:PATH = (Join-Path $jdk17 'bin') + ';' + $env:PATH
    Write-Host "JDK encontrado: $jdk17" -ForegroundColor Green
    $javaVersion = Get-JavaVersionText -JavaPath (Join-Path $jdk17 'bin\java.exe')
    Write-Host $javaVersion

    Write-Step 'Verificando Android SDK Platform 36'
    $sdk = Find-AndroidSdk
    if (-not $sdk) {
        throw 'Android SDK Platform 36 não encontrada. Abra Android Studio > Tools > SDK Manager > SDK Platforms e instale Android 16 / API 36. Confira também Android SDK Build-Tools e Platform-Tools.'
    }
    $env:ANDROID_SDK_ROOT = $sdk
    $env:ANDROID_HOME = $sdk
    $sdkForGradle = $sdk.Replace('\', '/')
    Set-Content -LiteralPath (Join-Path $ProjectRoot 'local.properties') -Value "sdk.dir=$sdkForGradle" -Encoding ASCII
    Write-Host "Android SDK encontrado: $sdk" -ForegroundColor Green

    Write-Step 'Preparando compilação limpa'
    $gradleArgs = @('--no-daemon', '--no-build-cache', '--console=plain', '--stacktrace', 'clean')
    if (-not $PularTestes) {
        $gradleArgs += ':app:testDebugUnitTest'
    }
    $gradleArgs += ':app:assembleDebug'

    Write-Host 'Executando Gradle. A primeira compilação pode baixar dependências e exigir internet.' -ForegroundColor Yellow

    # Executa o .bat via CMD com stderr redirecionado para stdout. Isso evita
    # que o Windows PowerShell 5.1 confunda avisos nativos com erros fatais.
    $gradlewBat = Join-Path $ProjectRoot 'gradlew.bat'
    $gradleCommand = '"' + $gradlewBat + '" ' + ($gradleArgs -join ' ') + ' 2>&1'
    & $env:ComSpec /d /c $gradleCommand | ForEach-Object { Write-Host $_ }
    $gradleExitCode = $LASTEXITCODE
    if ($gradleExitCode -ne 0) {
        throw "Gradle terminou com código $gradleExitCode. Consulte o primeiro erro do Gradle e o log indicado no início."
    }

    $apk = Join-Path $ProjectRoot 'app\build\outputs\apk\debug\app-debug.apk'
    if (-not (Test-Path -LiteralPath $apk)) {
        throw "A compilação terminou sem gerar o APK esperado: $apk"
    }

    $dist = Join-Path $ProjectRoot 'dist'
    New-Item -ItemType Directory -Force -Path $dist | Out-Null
    $finalApk = Join-Path $dist 'TradutorTempoReal-v1.4.0-debug.apk'
    Copy-Item -LiteralPath $apk -Destination $finalApk -Force
    $hash = (Get-FileHash -LiteralPath $finalApk -Algorithm SHA256).Hash

    Write-Step 'COMPILAÇÃO CONCLUÍDA'
    Write-Host "APK: $finalApk" -ForegroundColor Green
    Write-Host "SHA-256: $hash" -ForegroundColor Green
    $BuildSucceeded = $true

    if (-not $NaoAbrirPasta) {
        try { Invoke-Item -LiteralPath $dist }
        catch { Write-Host "Não foi possível abrir a pasta automaticamente: $($_.Exception.Message)" -ForegroundColor Yellow }
    }
}
catch {
    Write-Host "`nFALHA NA COMPILAÇÃO" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "`nDetalhes do erro:" -ForegroundColor Yellow
    Write-Host ($_ | Out-String) -ForegroundColor DarkYellow
}
finally {
    if ($TranscriptStarted) {
        try { Stop-Transcript | Out-Null } catch { }
    }

    Write-Host ''
    if ($BuildSucceeded) {
        Write-Host 'Resultado: SUCESSO' -ForegroundColor Green
        Write-Host 'O APK está na pasta dist.' -ForegroundColor Green
    }
    else {
        Write-Host 'Resultado: FALHOU' -ForegroundColor Red
        Write-Host 'O log completo está na pasta logs do projeto.' -ForegroundColor Yellow
        Write-Host 'Envie esse arquivo .log para identificar a próxima causa.' -ForegroundColor Yellow
    }

    if (-not $SemPausa) {
        Write-Host ''
        try { Read-Host 'A janela ficará aberta. Pressione ENTER para fechar' | Out-Null }
        catch { }
    }
}

if ($SemPausa -and -not $BuildSucceeded) { exit 1 }
if ($SemPausa -and $BuildSucceeded) { exit 0 }
