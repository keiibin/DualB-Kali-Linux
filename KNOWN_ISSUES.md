# Known issues / Bugs connus

[English](#english) · [Français](#français)

## English

Status of the issues reported by the maintainer on 30 December 2026. A workaround validated on the development Mac is not yet a shipped fix. Target: DualB 2027.1. Do not install on an unsupported machine.

| ID | Issue / symptom | Current status | Workaround / next action |
| --- | --- | --- | --- |
| BUG-001 | Incomplete Kali APT repository configuration | Manual fix validated | Restore the official Kali rolling components with its keyring; retain the Aurora repository. Integrate and test in every rootfs. |
| BUG-002 | Unresolved dependencies | Manual fix validated | After BUG-001, `apt-get check` and `dpkg --audit` passed; add clean-image regression checks. |
| BUG-003 | Wi-Fi throughput around 45 Mbit/s in one test | Open | Investigate driver, channel, band, firmware and test conditions; repeat local iperf3 tests. No fix confirmed. |
| BUG-004 | Wi-Fi regulatory domain reported DE instead of CH | Open | Set the legal country for the actual location; in Switzerland, `sudo iw reg set CH` was proposed but not validated. Do not bypass regulatory limits. Impact on BUG-003 is unknown. |
| BUG-005 | pcscd initially failed with Unknown user / 217/USER | Recovered during test | User/group later appeared and socket/service became active. Check package installation and systemd ordering on a clean image. Root cause remains unconfirmed. |
| BUG-006 | GPU OpenCL unavailable initially | Manual fix validated | Aurora's Mesa OpenCL ICD and Rusticl with `RUSTICL_ENABLE=asahi` enabled Hashcat GPU benchmarking on the test machine. Package and test the solution. |
| BUG-007 | Rusticl warned “Patched Mesa libclc not detected” | Open | Benchmarks ran, but full compatibility is not established. Audit Mesa/libclc versions and validate compute correctness, not speed alone. |
| BUG-008 | Installer/package signing issue | Open | Identify whether failure concerns package/app signing, notarization or catalog trust. Validate the complete release signature chain before marking resolved. |

## APT repair (development test only)

This was the validated Kali repository entry; retain the existing, correct Aurora entry and both trusted keyrings. Do not replace every source or disable signature verification. Make a backup and inspect sources before changing them.

```
deb [signed-by=/usr/share/keyrings/kali-archive-keyring.gpg] https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
```

After correcting repository configuration, check with `sudo apt update`, `sudo apt-get check` and `sudo dpkg --audit`. Do not perform an unreviewed distribution upgrade while the platform's kernel, boot and graphics packages are being validated.

## Reporting an issue

State the DualB edition/version, Mac model identifier, macOS version, Linux kernel, expected and observed behaviour, reproducible steps, and redacted diagnostic output. Never share serial numbers, credentials, recovery keys, private keys or full unredacted logs. See [contributing](https://keiibin.github.io/DualB-Kali-Linux/contributing.html) and the [issue tracker](https://github.com/keiibin/DualB-Kali-Linux/issues).

---

## Français

État des anomalies signalées par le mainteneur le 30 décembre 2026. Un contournement validé sur le Mac de développement ne constitue pas encore un correctif livré. Cible : DualB 2027.1. Ne pas installer sur une machine non prise en charge.

| ID | Bug / symptôme | État actuel | Solution / action suivante |
| --- | --- | --- | --- |
| BUG-001 | Configuration incomplète du dépôt APT Kali | Correctif manuel validé | Restaurer les composants officiels Kali rolling avec son trousseau, conserver le dépôt Aurora. Intégrer et tester dans chaque rootfs. |
| BUG-002 | Dépendances non résolues | Correctif manuel validé | Après BUG-001, `apt-get check` et `dpkg --audit` passent. Ajouter des tests sur image neuve. |
| BUG-003 | Débit Wi-Fi d'environ 45 Mbit/s lors d'un essai | Ouvert | Examiner pilote, canal, bande, firmware et conditions de mesure ; répéter avec iperf3 en réseau local. Aucun correctif confirmé. |
| BUG-004 | Domaine réglementaire Wi-Fi DE au lieu de CH | Ouvert | Utiliser le pays légal du lieu réel ; en Suisse, `sudo iw reg set CH` a été proposé mais non validé. Ne pas contourner les limites réglementaires. Effet sur BUG-003 inconnu. |
| BUG-005 | Échec initial pcscd : Unknown user / 217/USER | Rétabli lors du test | L'utilisateur/groupe est apparu ensuite ; socket et service actifs. Vérifier installation et ordre systemd sur image neuve. Cause non confirmée. |
| BUG-006 | OpenCL GPU initialement indisponible | Correctif manuel validé | Le Mesa OpenCL ICD d'Aurora et Rusticl avec `RUSTICL_ENABLE=asahi` ont permis les benchmarks GPU Hashcat sur le Mac testé. Intégrer et tester ce correctif. |
| BUG-007 | Rusticl : « Patched Mesa libclc not detected » | Ouvert | Les benchmarks ont fonctionné mais la compatibilité complète reste inconnue. Auditer Mesa/libclc et vérifier l'exactitude du calcul, pas seulement le débit. |
| BUG-008 | Problème de signature du programme d'installation / paquet | Ouvert | Identifier si l'échec concerne signature du paquet/app, notarisation ou confiance du catalogue. Valider toute la chaîne avant de clôturer. |

## Correction APT (test de développement)

Voici l'entrée Kali validée ; conserver l'entrée Aurora correcte et les deux trousseaux de confiance. Ne pas remplacer tous les dépôts et ne pas désactiver la vérification des signatures. Sauvegarder puis vérifier les sources avant modification.

```
deb [signed-by=/usr/share/keyrings/kali-archive-keyring.gpg] https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
```

Après correction, contrôler avec `sudo apt update`, `sudo apt-get check` et `sudo dpkg --audit`. Éviter une mise à niveau non contrôlée pendant la validation des paquets noyau, démarrage et graphiques.

## Signaler un bug

Préciser édition/version DualB, identifiant du Mac, version macOS, noyau Linux, étapes reproductibles, résultat attendu/observé et journaux anonymisés. Ne jamais transmettre numéro de série, mot de passe, clé de récupération, clé privée ou journal complet non expurgé. Voir [contribuer](https://keiibin.github.io/DualB-Kali-Linux/contributing-fr.html) et les [issues GitHub](https://github.com/keiibin/DualB-Kali-Linux/issues).
