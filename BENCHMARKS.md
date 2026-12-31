# Hardware tests & benchmarks / Tests matériels et benchmarks

[English](#english) · [Français](#français)

## English

## Test environment

Maintainer-reported results from 30 December 2026 on the 13-inch MacBook Air M5 development system. These are individual observations, not independent certification or a comparison with a virtual machine. Software and settings may differ from release packages.

| Field | Recorded value |
| --- | --- |
| Hardware | MacBook Air M5 (J813), Apple M5 (G17G C0) GPU |
| OS / architecture | Kali Linux Rolling 2026.4, AArch64 |
| Kernel / memory pages | 7.4.0-aurora26 / 16384 bytes |
| Graphics | OpenGL 4.6 Compatibility Profile, Mesa 27.0.0~devel.202612232225.6e98bc6c876-1 |
| glmark2 | 2023.01, X11, windowed 1920×1080, 33/33 scenes |
| glmark2 score | 2828 |

## GPU compute (Hashcat benchmark)

| Algorithm | Observed throughput |
| --- | --- |
| MD5 | 5,497.6 MH/s |
| SHA-256 | 1,057.2 MH/s |
| SHA-512 | 227.1 MH/s |

The maintainer reported the GPU benchmark succeeded after enabling Aurora's Mesa OpenCL ICD and Rusticl (`RUSTICL_ENABLE=asahi`). The “Patched Mesa libclc not detected” warning remains: this demonstrates device availability and a benchmark run, not all workloads' correctness. No claim is made about GPU acceleration in a specific hypervisor or comparative speed.

## Reproduce and record

Record exact OS, kernel, Mesa, desktop/session, power state, resolution, command and complete output; repeat under the same conditions. Run compute benchmarks only on your own hardware and use the tools' built-in benchmark modes. Check correctness as well as speed.

```sh
uname -a
getconf PAGESIZE
glmark2 --size 1920x1080
```

RAM stress/stability result not recorded yet. Wi-Fi throughput of roughly 45 Mbit/s from a single test is tracked as BUG-003, not a maximum capability. Audio/webcam working reported on earlier 0.7.0; complete per-edition tests still needed.

[Watch the native boot demonstration](https://youtu.be/thQWATNwq6M) · [Hardware matrix](https://keiibin.github.io/DualB-Kali-Linux/hardware.html) · [Known issues](https://keiibin.github.io/DualB-Kali-Linux/known-issues.html)

---

## Français

## Environnement de test

Résultats signalés par le mainteneur le 30 décembre 2026 sur son MacBook Air M5 de développement 13 pouces. Observations individuelles, sans certification indépendante ni comparaison avec une machine virtuelle. Logiciels et réglages peuvent différer des paquets distribués.

| Élément | Valeur enregistrée |
| --- | --- |
| Matériel | MacBook Air M5 (J813), GPU Apple M5 (G17G C0) |
| OS / architecture | Kali Linux Rolling 2026.4, AArch64 |
| Noyau / pages mémoire | 7.4.0-aurora26 / 16384 octets |
| Graphismes | OpenGL 4.6 Compatibility Profile, Mesa 27.0.0~devel.202612232225.6e98bc6c876-1 |
| glmark2 | 2023.01, X11, fenêtré 1920×1080, 33/33 scènes |
| Score glmark2 | 2828 |

## Calcul GPU (benchmark Hashcat)

| Algorithme | Débit observé |
| --- | --- |
| MD5 | 5 497,6 MH/s |
| SHA-256 | 1 057,2 MH/s |
| SHA-512 | 227,1 MH/s |

Le mainteneur signale que le benchmark GPU a réussi après activation de Mesa OpenCL ICD d'Aurora et Rusticl (`RUSTICL_ENABLE=asahi`). L'avertissement « Patched Mesa libclc not detected » reste ouvert : ceci démontre la disponibilité du GPU et un benchmark, pas la justesse de toutes les charges. Aucune affirmation sur l'accélération GPU d'un hyperviseur précis ni sur une vitesse comparative.

## Reproduire et consigner

Noter OS, noyau, Mesa, session/bureau, alimentation, résolution, commande et sortie complète ; répéter dans les mêmes conditions. Utiliser uniquement votre propre matériel et les modes benchmark intégrés aux outils. Vérifier la justesse du calcul autant que le débit.

```sh
uname -a
getconf PAGESIZE
glmark2 --size 1920x1080
```

Résultat complet de stabilité RAM non recensé. Le débit Wi-Fi d'environ 45 Mbit/s lors d'un test est suivi par BUG-003, pas présenté comme un maximum. Son et webcam signalés fonctionnels avec la 0.7.0 ; tests complets par édition encore nécessaires.

[Voir la démonstration native](https://youtu.be/thQWATNwq6M) · [Matrice matérielle](https://keiibin.github.io/DualB-Kali-Linux/hardware-fr.html) · [Bugs connus](https://keiibin.github.io/DualB-Kali-Linux/known-issues-fr.html)
