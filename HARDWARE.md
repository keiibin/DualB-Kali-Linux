# Hardware compatibility / Compatibilité matérielle

[English](#english) · [Français](#français)

## English

## Supported target

DualB 0.7.2 explicitly targets the 13-inch MacBook Air M5. The maintainer has tested native Kali on one development Mac (model J813, Apple T8142 platform; model identifier Mac17,3). This is not a declaration of support for every Apple Silicon device or a certification of every edition. The release is experimental.

| Mac / generation | DualB status |
| --- | --- |
| MacBook Air 13-inch M5 (J813) | Only current target; native boot demonstrated by the maintainer |
| Other MacBook Air M5 configurations; MacBook Pro / other M5 Macs | Not validated; do not install |
| M1 / M2 / M3 / M4 MacBook Air, MacBook Pro, Mac mini, iMac, Mac Studio and Mac Pro models where applicable | Not validated; do not install |
| Intel Macs | Outside this Apple Silicon project's scope |

## Feature status on the development Mac

| Area | Evidence / status |
| --- | --- |
| Native boot / dual boot | Kali 2026.4, AArch64, kernel 7.4.0-aurora26, 16 KiB kernel page size demonstrated. |
| Graphics / rendering | Apple M5 Mesa OpenGL 4.6, glmark2 completed; GPU acceleration reported validated. |
| Compute | Rusticl/OpenCL and Hashcat benchmark ran after manual configuration; libclc warning remains. |
| Audio / webcam | Maintainer reported working in the 0.7.0 source-branch README; not independently validated for every 0.7.2 package. |
| Wi-Fi | Connection/throughput test reported; performance and country-code issues remain. |
| APT / dependency checks | Manual repository workaround and dependency checks passed. |
| Bluetooth, suspend/resume, external display, battery runtime, microphone, reliable upgrades and uninstall | Full regression status not yet established. |
| RAM stability | Test proposed, no complete result recorded. |
| 0.7.2 Minimal / XFCE / GNOME | Three packages published; full independent per-edition hardware validation pending. |

## Testing a new Mac

Join the project rather than bypass the model guard. Start with non-destructive inventory and upstream compatibility documentation; a maintainer must review the hardware-specific plan before any disk changes. Record exact model identifier, firmware/OS and kernel version, edition, test outcome, and recovery outcome. Back up all data before a native install.

[Benchmarks](https://keiibin.github.io/DualB-Kali-Linux/benchmarks.html) · [Known issues](https://keiibin.github.io/DualB-Kali-Linux/known-issues.html) · [Submit a hardware report](https://github.com/keiibin/DualB-Kali-Linux/issues/new/choose)

---

## Français

## Cible prise en charge

DualB 0.7.2 cible explicitement le MacBook Air M5 de 13 pouces. Le mainteneur a testé Kali nativement sur un Mac de développement (modèle J813, plateforme Apple T8142 ; identifiant Mac17,3). Cela ne signifie pas que tous les Mac Apple Silicon ni toutes les éditions sont certifiés. La version reste expérimentale.

| Mac / génération | État DualB |
| --- | --- |
| MacBook Air 13 pouces M5 (J813) | Seule cible actuelle ; démarrage natif démontré par le mainteneur |
| Autres configurations MacBook Air M5 ; MacBook Pro et autres Mac M5 | Non validés ; ne pas installer |
| MacBook Air, MacBook Pro, Mac mini, iMac, Mac Studio et Mac Pro M1 / M2 / M3 / M4 selon les modèles existants | Non validés ; ne pas installer |
| Mac Intel | Hors du périmètre Apple Silicon de DualB |

## État des fonctionnalités sur le Mac de développement

| Fonction | Preuve / état |
| --- | --- |
| Démarrage natif / dual boot | Kali 2026.4, AArch64, noyau 7.4.0-aurora26, pages noyau de 16 Kio démontrés. |
| Graphismes | OpenGL 4.6 Mesa Apple M5, glmark2 complet ; accélération GPU signalée comme validée. |
| Calcul GPU | Benchmark Hashcat Rusticl/OpenCL réussi après configuration manuelle ; avertissement libclc restant. |
| Son / webcam | Signalés fonctionnels dans le README source 0.7.0 du mainteneur ; pas de validation indépendante de chaque paquet 0.7.2. |
| Wi-Fi | Connexion et débit testés ; problèmes de performance et de domaine réglementaire ouverts. |
| APT / dépendances | Correction manuelle des dépôts et contrôles de dépendances réussis. |
| Bluetooth, veille/reprise, écran externe, autonomie, microphone, mises à jour fiables et désinstallation | Régression complète non établie. |
| Stabilité RAM | Test proposé, aucun résultat complet recensé. |
| 0.7.2 Minimal / XFCE / GNOME | Trois paquets publiés ; validation matérielle indépendante complète par édition restante. |

## Tester un nouveau Mac

Rejoindre le projet plutôt que contourner la restriction de modèle. Commencer par un inventaire non destructif et la documentation matérielle amont ; le mainteneur doit examiner le plan avant toute modification du disque. Noter identifiant exact, firmware/OS, noyau, édition, résultat et récupération. Sauvegarder intégralement avant toute installation native.

[Benchmarks](https://keiibin.github.io/DualB-Kali-Linux/benchmarks-fr.html) · [Bugs connus](https://keiibin.github.io/DualB-Kali-Linux/known-issues-fr.html) · [Remonter un test matériel](https://github.com/keiibin/DualB-Kali-Linux/issues/new/choose)
