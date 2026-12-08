# xdrive-idle-shutdown

Utilitaire léger pour Windows permettant de surveiller l'activité d'entrée/sortie disque (`IO Data Bytes/sec`) de **Microsoft OneDrive** et **Google Drive pour ordinateur (`GoogleDriveFS`)**, et d'éteindre automatiquement le PC une fois la synchronisation stabilisée.

## Fonctionnement

L'outil interroge à intervalle régulier les compteurs de performance Windows (`\Process(OneDrive*)\IO Data Bytes/sec` et `\Process(GoogleDriveFS*)\IO Data Bytes/sec`) et additionne leur débit global :

1. Tant que le débit cumulé reste supérieur ou égal au seuil défini (par défaut **15 Ko/s**), le compteur d'inactivité est maintenu à `0`.
2. Dès que le débit repasse sous le seuil, le compteur de vérifications consécutives s'incrémente (par défaut **4 contrôles** espacés de **15 secondes**, soit environ 1 minute de calme).
3. Une fois l'activité stabilisée (ou si aucun des deux clients n'est actif), un compte à rebours de sécurité (par défaut **10 secondes**) précède l'extinction du PC.

## Prérequis

- **Windows 10 / 11**
- **Microsoft OneDrive** et/ou **Google Drive pour ordinateur** (`GoogleDriveFS.exe`)

## Utilisation

Téléchargez `xdrive-idle-shutdown.exe` depuis la page [Releases](../../releases) (ou utilisez directement le script `xdrive-idle-shutdown.ps1`).

### Exécution

Lancer xdrive-idle-shutdown.exe
