# Project history / Historique du projet

[English](#english) · [Français](#français)

## English

DualB is an independent continuation of the broader effort to run Linux on Apple Silicon — not the author of the original Apple Silicon drivers or boot infrastructure. We credit preceding projects and distinguish historical attempts, released artifacts and hardware demonstrations.

| Date | Event / evidence |
| --- | --- |
| September 2023 | [allamiro/kali-asahi](https://github.com/allamiro/kali-asahi) was created (25 September). It describes modified Ubuntu-Asahi scripts for a native Kali image on M1/M2. |
| February 2024 | The same repository's last recorded push was 10 February 2024; the README labels it work in progress and contains an incomplete hosted-installer URL. No GitHub releases were listed when checked on 31 December 2026. |
| January 2025 | [Noisy Coil's kali-arm fork](https://gitlab.com/NoisyCoil/kali-arm/) records a commit adding Asahi platform support (4 January 2025). This is evidence of additional efforts, not proof of a released end-user installer. |
| December 2026 | DualB development under the original Kali-Aurora name: ARM64 rootfs prototypes and Minimal, XFCE, GNOME profile experiments. |
| Beta 1 | Initial rootfs preparation and packaging experiments. |
| Beta 2 | Kali profiles integrated experimentally with the Aurora macOS installer, with tests and source attribution. |
| Beta 3 | Native Kali 2026.4 boot demonstrated on the maintainer's 13-inch MacBook Air M5 (J813), with 16 KiB pages and 7.4.0-aurora26 on the tested system. |
| 0.7.0 / 0.7.2 | Packaging evolved from an all-in-one installer to three separate testing packages. Source bundle and release artifacts are published. |
| 31 December 2026 | Public [video demonstration](https://youtu.be/thQWATNwq6M). |
| 2027.1 | Planned bug fixes, release trust, reproducibility and hardware testing. |

## What is different?

| Earlier kali-asahi repository | DualB |
| --- | --- |
| Native Kali image build scripts targeting M1/M2 and based on Ubuntu-Asahi. | Kali userspace adapted to Aurora's Apple Silicon platform stack, with a macOS installer and M5-specific validation. |
| README described dual boot, but an installer URL was incomplete and no releases were found at the time of review. | Three 0.7.2 testing packages and a source bundle available in [GitHub Releases](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2); maintainer demonstration published. |
| No hardware-validation claim can be established from the inspected artifacts alone. | Native boot, GPU rendering and compute benchmarks reported on one M5 development machine; broader compatibility remains unverified. |

We do not assert that the earlier project failed or that DualB is the first native Kali port in the world. The reviewed records cannot establish either claim. The demonstrated M5 integration and reproducible public evidence are the concrete milestones.

## Sources

- [Allamiro: kali-asahi repository](https://github.com/allamiro/kali-asahi), [README](https://github.com/allamiro/kali-asahi/blob/main/README.md), [releases](https://github.com/allamiro/kali-asahi/releases).
- [Noisy Coil: kali-arm Asahi fork](https://gitlab.com/NoisyCoil/kali-arm/).
- [Asahi Linux project](https://asahilinux.org/about/) and [Aurora Installer](https://github.com/aurora-silicon/aurora-installer).
- [DualB source branch](https://github.com/keiibin/DualB-Kali-Linux/tree/main), [0.7.2 release](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2), [video demo](https://youtu.be/thQWATNwq6M).

---

## Français

DualB s'inscrit dans les travaux visant à faire fonctionner Linux sur Apple Silicon. Il ne revendique pas la création des pilotes ou de l'infrastructure de démarrage d'origine. Nous créditons les projets antérieurs et distinguons tentatives historiques, livrables et démonstrations matérielles.

| Date | Événement / preuve |
| --- | --- |
| Septembre 2023 | Création de [allamiro/kali-asahi](https://github.com/allamiro/kali-asahi) le 25 septembre. Scripts Ubuntu-Asahi adaptés pour une image Kali native M1/M2. |
| Février 2024 | Dernier push enregistré du dépôt le 10 février 2024. Le README indique un travail en cours et contient une URL d'installateur incomplète. Aucune release GitHub listée lors de la consultation du 31 décembre 2026. |
| Janvier 2025 | Le [fork kali-arm de Noisy Coil](https://gitlab.com/NoisyCoil/kali-arm/) contient un commit daté du 4 janvier 2025 ajoutant la plateforme Asahi. Autre initiative documentée, pas une preuve d'installateur final publié. |
| Décembre 2026 | Développement DualB, initialement Kali-Aurora : prototypes rootfs ARM64 et expériences Minimal, XFCE, GNOME. |
| Beta 1 | Premières constructions rootfs et essais de packaging. |
| Beta 2 | Intégration expérimentale des profils Kali à l'installateur macOS Aurora, avec tests et attribution. |
| Beta 3 | Kali 2026.4 démarre nativement sur le MacBook Air M5 13 pouces du mainteneur (J813), pages de 16 Kio et noyau testé 7.4.0-aurora26. |
| 0.7.0 / 0.7.2 | Passage d'un installateur tout-en-un à trois paquets expérimentaux distincts. Archive source et artefacts publiés. |
| 31 décembre 2026 | [Vidéo publique de démonstration](https://youtu.be/thQWATNwq6M). |
| 2027.1 | Correctifs, confiance des releases, reproductibilité et tests matériels prévus. |

## Qu'est-ce qui change ?

| Projet kali-asahi antérieur | DualB |
| --- | --- |
| Scripts de construction d'image Kali native M1/M2 basés sur Ubuntu-Asahi. | Espace utilisateur Kali adapté à la plateforme Apple Silicon d'Aurora, avec installateur macOS et validation ciblée M5. |
| Le README décrit le dual boot, mais l'URL de l'installateur est incomplète ; aucune release trouvée lors de la consultation. | Trois paquets 0.7.2 testing et une archive source dans les [releases GitHub](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2) ; démonstration publique du mainteneur. |
| Les artefacts consultés ne permettent pas d'établir une validation matérielle. | Démarrage natif, rendu GPU et benchmarks de calcul signalés sur un Mac de développement M5 ; compatibilité plus large non vérifiée. |

Nous n'affirmons ni que le projet précédent a échoué, ni que DualB est le premier portage natif de Kali au monde. Les archives consultées ne permettent pas de prouver ces affirmations. L'intégration M5 démontrée et ses preuves publiques sont les jalons concrets.

## Sources

- [Dépôt kali-asahi d'Allamiro](https://github.com/allamiro/kali-asahi), [README](https://github.com/allamiro/kali-asahi/blob/main/README.md), [releases](https://github.com/allamiro/kali-asahi/releases).
- [Fork kali-arm Asahi de Noisy Coil](https://gitlab.com/NoisyCoil/kali-arm/).
- [Projet Asahi Linux](https://asahilinux.org/about/) et [Aurora Installer](https://github.com/aurora-silicon/aurora-installer).
- [Branche source DualB](https://github.com/keiibin/DualB-Kali-Linux/tree/main), [release 0.7.2](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2), [vidéo](https://youtu.be/thQWATNwq6M).
