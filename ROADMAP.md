# Development & roadmap / Développement et feuille de route

[English](#english) · [Français](#français)

## English

## Current release: 0.7.2 testing

Three installer packages (Minimal, XFCE, GNOME) and a shared source bundle are available. The next milestone is **DualB 2027.1**, a proposed release name, not a promised date or a currently available build.

| Priority | Work item | Acceptance criterion |
| --- | --- | --- |
| P0 | BUG-008: signing and release trust | Document app/package signing, catalog verification, checksum publication and notarization state. No private keys in Git. Validate artifacts on a clean supported Mac. |
| P0 | BUG-001/002: repository and dependencies | Official Kali entry and Aurora platform packages; clean install and APT audit on all editions. |
| P0 | Reliable installation and recovery | Reproduce on the supported model; preflight, backup, boot selection, first boot and recovery scenarios documented. |
| P1 | BUG-003/004: Wi-Fi | Country-specific legal regulatory domain; controlled LAN throughput and repeatable measurements. |
| P1 | BUG-005: pcscd | Correct account creation and systemd ordering on clean images; stable service after reboots. |
| P1 | BUG-006/007: GPU compute | Reproducible Rusticl/OpenCL configuration, resolve or document libclc warning; correctness tests and benchmark logs. |
| P1 | Kernel/platform regression | Validate the actual shipped kernel, initramfs, bootloader, firmware and Mesa on the supported model; retain provenance. |
| P1 | Desktop profiles | Complete independent Minimal, XFCE and GNOME install, login, updates and recovery checks. |
| P2 | Model expansion | Invite external testers; add models only after documented installation and hardware validation. |
| P2 | Reproducibility | Record package inventories, reference revisions, SHA-256, build environment, tested artifacts and public source tree. |

## Release gates

- All P0 issues resolved or explicitly documented with safe limits.
- Verified artifacts and versioned source; no credentials, personal logs or signing secrets in the repository.
- Test matrix includes the exact kernel, profile, macOS, hardware and pass/fail result.
- Release notes distinguish verified fixes from planned work.

[Known issues](https://keiibin.github.io/DualB-Kali-Linux/known-issues.html) · [Contribute](https://keiibin.github.io/DualB-Kali-Linux/contributing.html) · [Release 0.7.2](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2)

---

## Français

## Version actuelle : 0.7.2 testing

Trois paquets (Minimal, XFCE, GNOME) et une archive source commune sont disponibles. Le prochain jalon est **DualB 2027.1**, nom de version proposé, sans date de livraison promise ni build actuellement disponible.

| Priorité | Travail | Critère de validation |
| --- | --- | --- |
| P0 | BUG-008 : signature et confiance | Documenter signatures app/paquet, catalogue, empreintes et état de notarisation. Aucune clé privée sur Git. Valider sur un Mac pris en charge et propre. |
| P0 | BUG-001/002 : dépôts et dépendances | Entrée Kali officielle, paquets plateforme Aurora ; installation propre et audit APT pour chaque édition. |
| P0 | Installation et récupération fiables | Reproduire sur modèle pris en charge ; précontrôles, sauvegarde, sélection du système, premier démarrage et récupération documentés. |
| P1 | BUG-003/004 : Wi-Fi | Domaine réglementaire légal local ; mesure LAN contrôlée et reproductible. |
| P1 | BUG-005 : pcscd | Création des comptes et ordre systemd corrects sur images neuves ; service stable après redémarrages. |
| P1 | BUG-006/007 : calcul GPU | Configuration Rusticl/OpenCL reproductible, avertissement libclc résolu ou documenté ; tests de justesse et logs. |
| P1 | Régression noyau/plateforme | Valider noyau réellement livré, initramfs, chargeur, firmware et Mesa sur le modèle cible ; conserver la provenance. |
| P1 | Profils de bureau | Installation indépendante Minimal, XFCE, GNOME, connexion, mises à jour et récupération. |
| P2 | Extension matérielle | Inviter des testeurs ; ajouter des modèles uniquement après validation documentée. |
| P2 | Reproductibilité | Inventaires des paquets, révisions, SHA-256, environnement de construction, artefacts testés et arbre source public. |

## Conditions de publication

- Tous les P0 résolus ou explicitement documentés avec des limites sûres.
- Artefacts vérifiés et sources versionnées ; aucune donnée personnelle ni clé de signature publiée.
- Matrice de tests comprenant noyau exact, profil, macOS, matériel et résultat.
- Notes séparant les corrections validées des travaux en cours.

[Bugs connus](https://keiibin.github.io/DualB-Kali-Linux/known-issues-fr.html) · [Contribuer](https://keiibin.github.io/DualB-Kali-Linux/contributing-fr.html) · [Release 0.7.2](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2)
