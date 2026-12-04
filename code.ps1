Write-Host "Surveillance ciblée du processus OneDrive..." -ForegroundColor Cyan

$idleThresholdIoBytesPerSec = 15360 # ~15 Ko/s d'E/S (lecture/écriture)
$requiredIdleChecks = 4
$idleCount = 0

function Get-OneDriveIoBytesPerSec {
    $procs = Get-Process -Name "OneDrive" -ErrorAction SilentlyContinue
    if (-not $procs) { return $null }

    # Récupère les compteurs IO Data Bytes/sec pour les instances OneDrive
    $samples = (Get-Counter -Counter "\Process(OneDrive*)\IO Data Bytes/sec" -ErrorAction SilentlyContinue).CounterSamples
    if (-not $samples) { return [double]0 }

    return [double](($samples | Measure-Object -Property CookedValue -Sum).Sum)
}

do {
    Start-Sleep -Seconds 15

    $ioRate = Get-OneDriveIoBytesPerSec
    if ($null -eq $ioRate) {
        Write-Host "Le processus OneDrive n'est plus actif." -ForegroundColor Yellow
        break
    }

    if ($ioRate -lt $idleThresholdIoBytesPerSec) {
        $idleCount++
        Write-Host ("OneDrive E/S : {0:N1} Ko/s -> inactif : {1}/{2}" -f ($ioRate / 1024), $idleCount, $requiredIdleChecks)
        if ($idleCount -ge $requiredIdleChecks) {
            Write-Host "Activité de OneDrive stabilisée." -ForegroundColor Green
            break
        }
    } else {
        $idleCount = 0
        Write-Host ("OneDrive E/S : {0:N1} Ko/s -> activité détectée, compteur remis à 0/{1}" -f ($ioRate / 1024), $requiredIdleChecks) -ForegroundColor DarkYellow
    }
} while ($true)

Write-Host "Extinction du PC dans 10 secondes..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Mode test actif : retirez '#' devant Stop-Computer -Force pour activer l'extinction réelle
Stop-Computer -Force
#Write-Host "[TEST] Extinction désactivée : le PC serait éteint ici." -ForegroundColor Green