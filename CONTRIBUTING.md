# Contribute to DualB / Contribuer à DualB

[English](#english) · [Français](#français)

## English

DualB welcomes developers and volunteer hardware testers. The maintainer has one M5 development Mac; community evidence is essential for future Apple Silicon models. Please do not install on an unvalidated model or disable compatibility checks.

## Where to start

- [Source code and build scripts (main)](https://github.com/keiibin/DualB-Kali-Linux/tree/main)
- [Website and release documentation (dualb-import)](https://github.com/keiibin/DualB-Kali-Linux/tree/dualb-import)
- [Current testing release and source bundle](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2)
- [Open an issue](https://github.com/keiibin/DualB-Kali-Linux/issues/new/choose)
- [Technical architecture](https://keiibin.github.io/DualB-Kali-Linux/architecture.html) and [2027.1 roadmap](https://keiibin.github.io/DualB-Kali-Linux/roadmap.html)

## How to contribute

1. Open an issue describing what you want to work on, with model/edition where relevant. Confirm scope with the maintainer.
2. Fork the repository, create a focused feature or fix branch from the appropriate source or documentation branch and make small, reviewable commits.
3. Keep all upstream attribution and license notices. Do not include large images/packages, private signing material, credentials, serial numbers, recovery keys, or unredacted logs.
4. Test safely in an isolated development environment first. For a hardware test, obtain an approved plan, backup/power/recovery access and a validated model.
5. Submit a pull request with a clear problem, change, test result, limitations and any new dependencies. Follow review feedback.

## Areas needing help

- Apple Silicon model and firmware compatibility research, safe hardware test plans and regression matrices.
- APT/dependency normalization, first-boot and systemd services, Wi-Fi, Mesa/Rusticl/libclc.
- Swift installer, recovery workflow, platform regression testing, package signatures and reproducible builds.
- Documentation, accessibility, translations and issue triage.

## Hardware report checklist

Include exact model identifier and chip, macOS version, DualB edition/build, kernel/page size, verified package SHA-256, test method, hardware features with pass/fail/not tested, and recovery outcome. For troubleshooting, remove serial numbers, hostnames, network identifiers, credentials and keys. Never publish the maintainer's private signing key. Report suspected vulnerabilities privately to the maintainer first rather than exposing sensitive details in an issue.

DualB is an independent experimental project. Please be respectful and credit upstream contributors.

---

## Français

DualB accueille les développeurs et testeurs matériels bénévoles. Le mainteneur dispose d'un Mac M5 de développement ; les preuves de la communauté seront essentielles pour les autres modèles. Ne pas installer sur un modèle non validé et ne pas désactiver les contrôles de compatibilité.

## Où commencer

- [Code source et scripts de construction (main)](https://github.com/keiibin/DualB-Kali-Linux/tree/main)
- [Site et documentation de release (dualb-import)](https://github.com/keiibin/DualB-Kali-Linux/tree/dualb-import)
- [Préversion actuelle et archive source](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2)
- [Ouvrir une issue](https://github.com/keiibin/DualB-Kali-Linux/issues/new/choose)
- [Architecture technique](https://keiibin.github.io/DualB-Kali-Linux/architecture-fr.html) et [roadmap 2027.1](https://keiibin.github.io/DualB-Kali-Linux/roadmap-fr.html)

## Comment contribuer

1. Ouvrir une issue avec la tâche souhaitée, le modèle et l'édition si utile. Confirmer le périmètre avec le mainteneur.
2. Faire un fork, créer une branche de correctif ou fonctionnalité depuis la branche source ou documentation appropriée et faire des commits faciles à relire.
3. Conserver les attributions et licences amont. Exclure images et paquets lourds, clés privées, identifiants, numéros de série, clés de récupération et journaux non expurgés.
4. Tester d'abord dans un environnement de développement isolé. Pour un test matériel, obtenir un plan approuvé, une sauvegarde, alimentation et récupération, sur modèle validé.
5. Envoyer une pull request décrivant problème, changement, tests, limites et nouvelles dépendances. Suivre la revue.

## Domaines où nous avons besoin d'aide

- Compatibilité modèle/firmware Apple Silicon, plans d'essais sûrs et matrices de régression.
- Dépôts APT/dépendances, premier démarrage, services systemd, Wi-Fi, Mesa/Rusticl/libclc.
- Installateur Swift, récupération, régressions plateforme, signatures et constructions reproductibles.
- Documentation, accessibilité, traductions et triage des issues.

## Rapport matériel

Inclure identifiant modèle et puce, version macOS, édition/build DualB, noyau/taille de page, SHA-256 vérifié, méthode, fonctionnalités avec réussi/échoué/non testé et résultat de récupération. Retirer numéros de série, noms d'hôte, identifiants réseau, données privées et clés. Ne jamais publier la clé privée de signature du mainteneur. Signaler les vulnérabilités présumées au mainteneur en privé avant de publier des détails sensibles.

DualB est un projet expérimental indépendant. Respecter les membres de la communauté et créditer l'amont.
