# Bootstrapper leve para disponibilizar Gradle 8.13 sem exigir instalação global.
# Compatível com Windows PowerShell 5.1.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$GradleVersion = '8.13'
$CacheRoot = Join-Path $env:USERPROFILE '.gradle\tradutortemporeal-bootstrap'
$InstallDir = Join-Path $CacheRoot "gradle-$GradleVersion"
$GradleBat = Join-Path $InstallDir 'bin\gradle.bat'

# Garante TLS 1.2 para o download no Windows PowerShell 5.1.
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
} catch { }

if (-not (Test-Path -LiteralPath $GradleBat)) {
    New-Item -ItemType Directory -Force -Path $CacheRoot | Out-Null
    $ZipPath = Join-Path $CacheRoot "gradle-$GradleVersion-bin.zip"
    $DownloadUrl = "https://services.gradle.org/distributions/gradle-$GradleVersion-bin.zip"

    Write-Host "Baixando Gradle $GradleVersion (primeira execução)..." -ForegroundColor Cyan
    try {
        Invoke-WebRequest -Uri $DownloadUrl -OutFile $ZipPath -UseBasicParsing
    }
    catch {
        throw "Não foi possível baixar Gradle $GradleVersion. Verifique a internet/proxy. Detalhe: $($_.Exception.Message)"
    }

    Write-Host 'Extraindo Gradle...' -ForegroundColor Cyan
    Expand-Archive -LiteralPath $ZipPath -DestinationPath $CacheRoot -Force
    Remove-Item -LiteralPath $ZipPath -Force -ErrorAction SilentlyContinue
}

if (-not (Test-Path -LiteralPath $GradleBat)) {
    throw "Gradle não encontrado após a extração: $GradleBat"
}

$GradleArguments = @($args)
if ($GradleArguments.Count -eq 0) {
    $GradleArguments = @('--version')
}

# Encaminha a saída nativa pelo CMD para que stderr do Gradle/Java não seja
# interpretado como NativeCommandError pelo PowerShell 5.1.
$commandLine = '"' + $GradleBat + '" ' + ($GradleArguments -join ' ') + ' 2>&1'
& $env:ComSpec /d /c $commandLine | ForEach-Object { Write-Host $_ }
$gradleExitCode = $LASTEXITCODE
exit $gradleExitCode
