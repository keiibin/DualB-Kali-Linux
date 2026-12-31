![DualB: Kali Linux next to macOS](banner.png)

[DualB installation guide and downloads](https://keiibin.github.io/DualB-Kali-Linux/) · [Guide et téléchargements en français](https://keiibin.github.io/DualB-Kali-Linux/fr.html)

[▶ DualB on YouTube · Voir la vidéo (6 min 48 s)](https://www.youtube.com/watch?v=thQWATNwq6M)

> [!CAUTION]
> **Experimental and unofficial. A full backup is mandatory.** DualB resizes your disk and changes startup settings. The packages are not signed by Apple. Proceed at your own risk.
>
> **Expérimental et non officiel. Sauvegarde complète obligatoire.** DualB redimensionne le disque et modifie les réglages de démarrage. Les paquets ne sont pas signés par Apple. Vous procédez à vos propres risques.

# DualB 0.7.2 · Testing

**13-inch MacBook Air M5 only · MacBook Air 13" M5 uniquement**  
Install Kali Linux alongside macOS. Choose one edition.  
Installez Kali Linux à côté de macOS. Choisissez une seule édition.

## Choose your Kali / Choisissez votre édition

| [Kali Minimal](editions/Kali-Minimal.md) | [Kali XFCE](editions/Kali-XFCE.md) | [Kali GNOME](editions/Kali-GNOME.md) |
|---|---|---|
| [![Kali Minimal](Apercu-kali-minimal.png)](editions/Kali-Minimal.md) | [![Kali XFCE](Apercu-kali-xfce.png)](editions/Kali-XFCE.md) | [![Kali GNOME](Apercu-kali-gnome.png)](editions/Kali-GNOME.md) |
| Console only, no graphical desktop. The lightest edition. | Classic, light desktop. Kali’s default. | Modern desktop with an overview and a dock. |
| Console seule, sans bureau graphique. | Bureau léger par défaut de Kali. | Bureau avec vue d’ensemble et dock. |
| **[Choose / Choisir Minimal →](editions/Kali-Minimal.md)** | **[Choose / Choisir XFCE →](editions/Kali-XFCE.md)** | **[Choose / Choisir GNOME →](editions/Kali-GNOME.md)** |

<sub>Minimal is an illustration. XFCE and GNOME are screenshots. / Minimal est une illustration. XFCE et GNOME sont des captures d’écran.</sub>

[English](#english) · [Français](#français) · [Release / Préversion](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2)

## English

### Install DualB 0.7.2

You need macOS 27.2 or later, an administrator account, about 80 GB free, Internet access and the charger plugged in.

1. Make a full backup. Open the [Minimal](editions/Kali-Minimal.md), [XFCE](editions/Kali-XFCE.md) or [GNOME](editions/Kali-GNOME.md) page and download its package.
2. Run the SHA-256 command on that page in your download folder. If the hash differs, do not install the package.
3. Open the verified package, then **DualB-Installer**. Choose how much space to allocate to Kali and review the plan before confirming.
4. When the installer finishes, shut down. Hold the power button, select the new system and follow **Finish Installation**. Create your account when Kali starts.

To return to macOS, shut down, hold the power button and choose **Macintosh HD**.

## Français

### Installer DualB 0.7.2

Prévoyez macOS 27.2 ou plus récent, un compte administrateur, environ 80 Go libres, une connexion Internet et le chargeur branché.

1. Faites une sauvegarde complète. Ouvrez la page [Minimal](editions/Kali-Minimal.md), [XFCE](editions/Kali-XFCE.md) ou [GNOME](editions/Kali-GNOME.md) et téléchargez son paquet.
2. Dans le dossier du téléchargement, exécutez la commande SHA-256 indiquée sur cette page. Si l’empreinte diffère, ne lancez pas l’installation.
3. Ouvrez le paquet vérifié puis **DualB-Installer**. Choisissez l’espace à attribuer à Kali et vérifiez le plan avant de confirmer.
4. Une fois l’installation terminée, éteignez le Mac. Maintenez le bouton d’alimentation enfoncé, choisissez le nouveau système et suivez **Finish Installation**. Créez votre compte au démarrage de Kali.

Pour revenir à macOS, éteignez le Mac, maintenez le bouton d’alimentation enfoncé et choisissez **Macintosh HD**.

## Source code / Code source

[DualB-0.7.2-source.gitbundle](https://github.com/keiibin/DualB-Kali-Linux/releases/download/v0.7.2/DualB-0.7.2-source.gitbundle) · [SHA256SUMS](https://github.com/keiibin/DualB-Kali-Linux/releases/download/v0.7.2/SHA256SUMS) · [Report a problem / Signaler un problème](https://github.com/keiibin/DualB-Kali-Linux/issues)

<sub>Previous all-in-one package / Ancienne version complète — [DualB 0.7.0 · SourceForge](https://sourceforge.net/projects/dualb/files/0.7.0/DualB-0.7.0.pkg/download)</sub>

### Crédits et licences

DualB s’appuie sur les installateurs d’Aurora Silicon, d’Asahi Linux et d’Omarchy pour macOS. Merci également aux équipes de Kali Linux et de Debian pour les logiciels distribués. Consultez les [crédits détaillés](CREDITS.md#français), la [licence du projet](LICENSE) et la [licence de l’installateur](Installer-LICENSE).

The Kali images contain packages from Kali, Debian and Aurora Silicon under their own licenses. Get their source with `apt source PACKAGE` (after enabling `deb-src`) or from [Kali](https://gitlab.com/kalilinux/packages), [Debian](https://sources.debian.org) and [Aurora Silicon](https://github.com/aurora-silicon). If you can't find the source of a package, open an issue.

## Credits

Thanks to the Kali Linux and Debian contributors for the software included in all three editions. DualB builds on [Aurora Silicon](https://github.com/aurora-silicon/aurora-installer), the Asahi Linux installer and the Omarchy macOS installer. See [CREDITS.md](CREDITS.md), [LICENSE](LICENSE) and [Installateur/LICENSE](Installer-LICENSE).

DualB is independent and is not affiliated with or endorsed by OffSec, Apple or Aurora Silicon. KALI LINUX ™ is a trademark of OffSec.
