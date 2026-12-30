![DualB: Kali Linux next to macOS](banner.png)

# DualB

**Install Kali Linux next to macOS on a MacBook Air M5. Pick your Kali, review the plan, install.**

### [⬇ Download DualB 0.7.0 (.pkg, 3.9 GB)](https://sourceforge.net/projects/dualb/files/0.7.0/DualB-0.7.0.pkg/download)

One file with all three editions inside. [All files and checksums](https://sourceforge.net/projects/dualb/files/0.7.0/) · [English](#english) · [Français](#français)

> [!CAUTION]
> **Experimental and unofficial.** DualB resizes your Mac's disk and changes its startup settings. **Make a full backup first.** You use it at your own risk.

## What's new in 0.7.0

DualB now has an English interface, new artwork and a rebuilt Recovery assistant. One installer includes all three editions. Choose the one you want before allocating disk space.

## Choose your Kali

| Kali Minimal | Kali XFCE | Kali GNOME |
|---|---|---|
| ![Text console](Apercu-kali-minimal.png) | ![XFCE desktop](Apercu-kali-xfce.png) | ![GNOME desktop](Apercu-kali-gnome.png) |
| Console only. The lightest. | Classic, light desktop. Kali's default. | Modern desktop with an overview and a dock. |

<sub>The XFCE and GNOME pictures are screenshots of the images inside DualB. The Minimal picture is an illustration.</sub>

## English

### What you need

- A **13-inch MacBook Air with M5**. DualB refuses other Macs for now.
- macOS 27.2 or later and an administrator account.
- About 80 GB free after the download. macOS keeps at least 38 GB of it.
- Internet access and the charger plugged in. A USB Ethernet adapter helps if Wi-Fi doesn't work the first time.

### Install

1. Download `DualB-0.7.0.pkg` and open it. The package isn't signed by Apple yet: if macOS blocks it, go to **System Settings > Privacy & Security > Open Anyway**. Do this only for the file you downloaded from the link above.
2. Open **DualB-Installer** and choose Minimal, XFCE or GNOME.
3. Choose how much space Kali gets and review the plan. Nothing changes until you confirm.
4. When it's done, shut down. Press and hold the power button to start the Mac, choose the new system and follow **Finish Installation**.
5. Kali starts and lets you create your account.

**Back to macOS:** shut down, press and hold the power button, then choose Macintosh HD.

Kali's tools aren't preinstalled: `sudo apt install kali-linux-default`

### Check your download

```sh
shasum -a 256 DualB-0.7.0.pkg
```

It must print `50a02ac6d1185274c91f3894bd6f9d51e4c0d0e494ef03cf885cbecdcae856e9`.

### Status

The maintainer validated audio and webcam support in DualB 0.7.0 on a 13-inch MacBook Air M5. No other Mac models were tested.

| Item | Status |
|---|---|
| DualB 0.6.0 on one MacBook Air M5: installation and sound | Working, reported by the maintainer |
| DualB 0.7.0: new artwork, English app, rebuilt Recovery assistant | Built and tested by software; full installation not confirmed yet |
| Uninstall, Wi-Fi, Bluetooth, sleep, updates | Not confirmed yet |
| Other Mac models | Not supported |

Found a problem? [Open an issue](https://github.com/keiibin/DualB/issues) with your macOS version and the step where it stopped. Never post passwords, recovery keys or serial numbers.

## Français

### [⬇ Télécharger DualB 0.7.0 (.pkg, 3,9 Go)](https://sourceforge.net/projects/dualb/files/0.7.0/DualB-0.7.0.pkg/download)

**Expérimental et non officiel. Une sauvegarde complète est obligatoire.** DualB redimensionne le disque et modifie les réglages de démarrage. Le paquet n’est pas signé par Apple.

### Nouveautés de la version 0.7.0

L’application passe à l’anglais, les visuels changent et l’assistant de récupération a été remanié. Le même paquet contient les trois éditions.

- **Minimal** démarre en console, sans bureau graphique. C’est l’édition la plus légère.
- **XFCE** propose le bureau classique et léger utilisé par défaut dans Kali.
- **GNOME** propose une vue d’ensemble des fenêtres et un dock pour accéder aux applications.

### Installation

- **Mac accepté :** MacBook Air 13" M5 uniquement, avec macOS 27.2 ou plus récent et environ 80 Go libres.
- **Installation :** ouvrez le paquet, choisissez Minimal, XFCE ou GNOME, vérifiez le plan, puis confirmez. Si macOS bloque le fichier : **Réglages Système > Confidentialité et sécurité > Ouvrir quand même**.
- **Fin de l'installation :** éteignez le Mac, rallumez-le en gardant le bouton d'alimentation appuyé, choisissez le nouveau système et suivez « Finish Installation ».
- **Retour à macOS :** même geste, puis Macintosh HD.
- **État :** la 0.6.0 a été installée sur un MacBook Air M5, avec le son. L'installation complète de la 0.7.0 n'est pas encore confirmée.

Le mainteneur a validé le son et la webcam avec DualB 0.7.0 sur un MacBook Air 13″ M5. Aucun autre modèle de Mac n’a été testé.

Étapes détaillées : [docs/INSTALL-fr.txt](INSTALL-fr.txt).

### Crédits et licences

DualB s’appuie sur les installateurs d’Aurora Silicon, d’Asahi Linux et d’Omarchy pour macOS. Merci également aux équipes de Kali Linux et de Debian pour les logiciels distribués. Consultez les [crédits détaillés](CREDITS.md#français), la [licence du projet](LICENSE) et la [licence de l’installateur](Installer-LICENSE).

Le [dépôt Git complet](DualB-0.7.0.gitbundle) contient les sources, les licences et l’historique. Pour l’ouvrir après téléchargement, utilisez la commande ci-dessous.

## Source code

Download the [complete Git bundle](DualB-0.7.0.gitbundle) and run the following command from your download folder to retrieve the source tree, history and release tag.

```sh
git clone -b main DualB-0.7.0.gitbundle DualB
```

| Folder | Content |
|---|---|
| `Installateur/` | macOS app, privileged helper, Recovery assistant and tests (Swift) |
| `Bureaux/outils/` | Scripts that build the XFCE and GNOME images in Docker |
| `Beta3-Finalisee/outils/` | Scripts that finish and check the Minimal image |
| `aurora-scripts/` | Aurora packaging and signing scripts used by the build |
| `construire-0.7.0.sh` | Builds the package |

A build also needs the Kali base image, reference EFI files and a catalog signing key, which aren't in this repository.

The Kali images contain packages from Kali, Debian and Aurora Silicon under their own licenses. Get their source with `apt source PACKAGE` (after enabling `deb-src`) or from [Kali](https://gitlab.com/kalilinux/packages), [Debian](https://sources.debian.org) and [Aurora Silicon](https://github.com/aurora-silicon). If you can't find the source of a package, open an issue.

## Credits

Thanks to the Kali Linux and Debian contributors for the software included in all three editions. DualB builds on [Aurora Silicon](https://github.com/aurora-silicon/aurora-installer), the Asahi Linux installer and the Omarchy macOS installer. See [CREDITS.md](CREDITS.md), [LICENSE](LICENSE) and [Installateur/LICENSE](Installer-LICENSE).

DualB is independent and is not affiliated with or endorsed by OffSec, Apple or Aurora Silicon. KALI LINUX ™ is a trademark of OffSec.
