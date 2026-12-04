# OneDrive Idle Shutdown

Script PowerShell permettant de surveiller l'activité du processus **OneDrive** afin de déclencher l'extinction automatique du PC lorsque l'activité descend sous un seuil défini pendant plusieurs contrôles consécutifs.

## Fonctionnement

Le script vérifie périodiquement si le processus `OneDrive` est actif, puis mesure son débit d'E/S (`\Process(OneDrive*)\IO Data Bytes/sec`) via `Get-Counter` :

1. Tant que le débit mesuré reste inférieur au seuil (`$idleThresholdIoBytesPerSec`), le compteur d'inactivité s'incrémente (`1/4`, `2/4`, etc.).
2. Si un pic d'activité dépasse le seuil, le compteur est remis à `0`.
3. Une fois le nombre de contrôles inactifs requis atteint (`$requiredIdleChecks`), le script lance la procédure d'extinction (ou affiche un message de simulation en mode test).
4. Si le processus `OneDrive` n'est plus actif, la boucle s'interrompt et passe à l'étape suivante.

## Prérequis

- **Système :** Windows 10 / Windows 11
- **Shell :** Windows PowerShell (`5.1`+)
- **Droits :** Droits suffisants pour exécuter `Stop-Computer` en mode production

## Installation et utilisation

1. Enregistrez le script sous le nom `code.ps1` (par exemple dans `C:\Users\<utilisateur>\Desktop\code.ps1`) avec l'encodage **UTF-8 avec BOM** pour conserver l'affichage correct des caractères accentués dans la console.
2. Créez un raccourci Windows pointant vers :

```text
C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -File ".\code.ps1"
