[CmdletBinding()]
param (
    [switch]$DryRun,
    [int]$IdleThresholdKoPerSec = 15,
    [int]$CheckIntervalSec = 15,
    [int]$RequiredIdleChecks = 4,
    [int]$ShutdownDelaySec = 10
)

if (-not $PSBoundParameters.ContainsKey("DryRun")) {
    $answer = Read-Host "Activer le mode simulation (DryRun sans extinction) ? [O/n]"
    $DryRun = ($answer -eq "" -or $answer -match "^[oOyY]")
}

Write-Host "Surveillance conjointe de OneDrive et Google Drive en cours ..." -ForegroundColor Cyan
if ($DryRun) {
    Write-Host "Mode DRY-RUN actif : aucune extinction réelle ne sera effectuée." -ForegroundColor Green
}

$processNames = @("OneDrive", "GoogleDriveFS")
$idleThresholdIoBytesPerSec = [double]$IdleThresholdKoPerSec * 1024
$idleCount = 0

function Get-CombinedCloudIoBytesPerSec {
    param (
        [string[]]$Names
    )

    $activeCount = 0
    $totalIoBytesPerSec = [double]0

    foreach ($name in $Names) {
        $procs = Get-Process -Name $name -ErrorAction SilentlyContinue
        if ($procs) {
            $activeCount++
            $counterPath = "\Process($name*)\IO Data Bytes/sec"
            $samples = (Get-Counter -Counter $counterPath -ErrorAction SilentlyContinue).CounterSamples
            if ($samples) {
                $totalIoBytesPerSec += [double](($samples | Measure-Object -Property CookedValue -Sum).Sum)
            }
        }
    }

    if ($activeCount -eq 0) {
        return $null
    }

    return [PSCustomObject]@{
        ActiveCount   = $activeCount
        IoBytesPerSec = $totalIoBytesPerSec
    }
}

do {
    Start-Sleep -Seconds $CheckIntervalSec

    $status = Get-CombinedCloudIoBytesPerSec -Names $processNames
    if ($null -eq $status) {
        Write-Host "Ni OneDrive ni Google Drive n'est actif." -ForegroundColor Yellow
        break
    }

    $ioRate = $status.IoBytesPerSec
    if ($ioRate -lt $idleThresholdIoBytesPerSec) {
        $idleCount++
        Write-Host ("E/S cumulées ({0} actif(s)) : {1:N1} Ko/s -> inactif : {2}/{3}" -f $status.ActiveCount, ($ioRate / 1024), $idleCount, $RequiredIdleChecks)
        if ($idleCount -ge $RequiredIdleChecks) {
            Write-Host "Activité de OneDrive et Google Drive stabilisée." -ForegroundColor Green
            break
        }
    } else {
        $idleCount = 0
        Write-Host ("E/S cumulées ({0} actif(s)) : {1:N1} Ko/s -> activité détectée, compteur remis à 0/{2}" -f $status.ActiveCount, ($ioRate / 1024), $RequiredIdleChecks) -ForegroundColor DarkYellow
    }
} while ($true)

Write-Host "Extinction du PC dans $ShutdownDelaySec secondes..." -ForegroundColor Yellow
Start-Sleep -Seconds $ShutdownDelaySec

if ($DryRun) {
    Write-Host "[TEST / DRY-RUN] Extinction simulée : Stop-Computer -Force n'a pas été exécuté." -ForegroundColor Green
} else {
    Stop-Computer -Force
}