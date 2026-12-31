# Technical architecture / Architecture technique

[English](#english) · [Français](#français)

## English

DualB combines Kali's ARM64 userspace with the Apple Silicon hardware enablement provided by Aurora Silicon and Asahi Linux. It is not a new Linux kernel written by DualB, nor a virtual machine. The project adapts an installer, distribution payload and bootable images to a supported Mac.

## Boot and storage pipeline

- macOS installer (Swift) checks eligibility, presents a disk plan and prepares native installation using upstream Aurora and Asahi mechanisms.
- Apple Startup Options selects the prepared boot environment. Aurora's Aura/m1n1-derived infrastructure, firmware and EFI/GRUB chain load the platform kernel and initramfs.
- The initramfs locates the Linux root by UUID with the Btrfs root subvolume; the layout includes a Btrfs root/home, ext4 boot and FAT EFI partition. Per-install identifiers and first-boot setup prevent sharing machine identity.
- Kali ARM64 userspace starts natively. Minimal runs without a desktop; XFCE and GNOME add graphical environments.

## Source layout and rebuilding

| Source on main | Responsibility |
| --- | --- |
| [Installateur/](https://github.com/keiibin/DualB-Kali-Linux/tree/main/Installateur) | Swift macOS application, privileged helper, recovery assistant, packaging and tests. |
| [Beta3-Finalisee/outils/](https://github.com/keiibin/DualB-Kali-Linux/tree/main/Beta3-Finalisee/outils) | Read-only image extraction/finalization, metadata preservation, Btrfs checks and Minimal payload assembly. |
| [Bureaux/outils/](https://github.com/keiibin/DualB-Kali-Linux/tree/main/Bureaux/outils) | Export/import the final Minimal base, add XFCE or GNOME packages in an isolated ARM64 container, build image files and assemble payloads. |
| [aurora-scripts/](https://github.com/keiibin/DualB-Kali-Linux/tree/main/aurora-scripts) | Upstream-derived build/packaging and catalog signing. |
| [construire-0.7.0.sh](https://github.com/keiibin/DualB-Kali-Linux/blob/main/construire-0.7.0.sh) | Recover assistant, sign/verify catalogs, run focused Swift tests and produce package/checksums using the local build inputs. |
| [Reference revisions](https://github.com/keiibin/DualB-Kali-Linux/blob/main/Beta3-Finalisee/reference-revisions.json) | Pins the reference Asahi installer, installer data and Aurora downstream revisions used in Beta 3. |

## Rebuilding the root filesystem and platform

The Minimal finalization code reconstructs a Btrfs tree retaining owner, permissions, hard links, symbolic links and timestamps. It writes Aurora image/first-boot markers and network configuration, removes shared SSH host keys and resets machine identity. Desktop builds start from this base, hold the platform kernel and boot packages while installing selected Kali applications, and verify the held versions before and after dependency resolution. The GNOME script pins incompatible GStreamer packages to the Kali origin because the Aurora version expected a library absent from Kali at that point. Repository normalization is tracked under BUG-001.

The build creates Btrfs root/home images, an ext4 boot image and an EFI payload. It validates UUID references, GRUB configuration, read-only filesystem checks, initramfs content and installed package inventories. A fresh root is checked for locked root credentials, no pre-created normal users or shared SSH keys, and the first-boot helper. Build manifests and SHA-256 hashes bind image files to their catalog.

## Kernel and graphics

- The demonstrated development host runs AArch64 Kali 2026.4, kernel `7.4.0-aurora26`, page size 16384 bytes. Do not confuse this kernel memory page size with the filesystem sector size.
- Public main branch desktop and GRUB scripts target `7.4.0-aurora27`; this is a separate build target, not verified equivalent to the tested host. Retest the actual kernel shipped in each edition.
- Aurora's hardware-specific kernel, firmware, boot tooling and Mesa stack are preserved. The desktop scripts include Mesa EGL/GBM/DRI/Vulkan components; initramfs inventory checks include Apple NVMe, graphics and related drivers. GPU OpenCL was enabled on the development machine with Rusticl; see [benchmarks](https://keiibin.github.io/DualB-Kali-Linux/benchmarks.html) and BUG-006/007.
- Package dependencies and repository origins matter: plain Kali APT updates must not silently replace the platform components without testing. The goal is validated updates, not permanently disabling trust or security maintenance.

## Reproduce and validate safely

The release's [shared source bundle](https://github.com/keiibin/DualB-Kali-Linux/releases/download/v0.7.2/DualB-0.7.2-source.gitbundle) covers source history; the three editions are profiles of the same project. Download [SHA256SUMS](https://github.com/keiibin/DualB-Kali-Linux/releases/download/v0.7.2/SHA256SUMS) from the release and compare the bundle hash before importing. Inspect the bundle with Git; do not assume every input needed to rebuild the private release is included.

```sh
shasum -a 256 DualB-0.7.2-source.gitbundle
git init dualb-source
cd dualb-source
git bundle verify ../DualB-0.7.2-source.gitbundle
git bundle list-heads ../DualB-0.7.2-source.gitbundle
```

Use the exact refs listed by the bundle. Build and test in an isolated ARM64 environment and use the macOS Swift toolchain for installer builds. The main README explicitly notes that the base Kali image, reference EFI files and a catalog signing key are separate inputs; never request or publish the maintainer's private key. Use a local test key for development, record provenance and hashes, and do not install the resulting unreviewed artifacts.

Suggested validation sequence: package dependency audit, source/image checksums, read-only filesystem and boot manifest checks, Swift tests, signed catalog checks, then controlled hardware tests on the supported model. A reproducible full release build is a target, not a claim made by this documentation.

## Attribution and license boundaries

[Credits](https://github.com/keiibin/DualB-Kali-Linux/blob/dualb-import/CREDITS.md) preserve notices for Asahi, Aurora, Aura/m1n1, Omarchy and other components. The installer MIT notices are not a blanket license for images, Linux, firmware, logos or all other packages. See the component notices and [Kali trademark policy](https://www.kali.org/docs/policy/trademark/). DualB is independent and unofficial.

---

## Français

DualB associe l'espace utilisateur ARM64 de Kali aux adaptations matérielles Apple Silicon apportées par Aurora Silicon et Asahi Linux. DualB n'a pas écrit un nouveau noyau Linux ni créé une machine virtuelle : il adapte l'installateur, la livraison de la distribution et les images démarrables à un Mac pris en charge.

## Chaîne de démarrage et stockage

- L'installateur macOS (Swift) vérifie l'éligibilité, présente un plan de disque et prépare l'installation native via les mécanismes Aurora et Asahi amont.
- Les options de démarrage Apple sélectionnent l'environnement préparé. L'infrastructure Aura dérivée de m1n1, le firmware et la chaîne EFI/GRUB chargent le noyau plateforme et l'initramfs.
- L'initramfs localise la racine Linux par UUID et sous-volume Btrfs ; disposition Btrfs root/home, boot ext4 et partition EFI FAT. Les identifiants par installation et le premier démarrage évitent le partage d'identité machine.
- Kali ARM64 démarre nativement. Minimal est en console ; XFCE et GNOME ajoutent un environnement graphique.

## Arborescence des sources et reconstruction

| Source sur main | Rôle |
| --- | --- |
| [Installateur/](https://github.com/keiibin/DualB-Kali-Linux/tree/main/Installateur) | Application Swift macOS, helper privilégié, assistant de récupération, packaging et tests. |
| [Beta3-Finalisee/outils/](https://github.com/keiibin/DualB-Kali-Linux/tree/main/Beta3-Finalisee/outils) | Extraction en lecture seule, finalisation, préservation des métadonnées, vérifications Btrfs et assemblage Minimal. |
| [Bureaux/outils/](https://github.com/keiibin/DualB-Kali-Linux/tree/main/Bureaux/outils) | Export/import de Minimal finalisé, ajout des paquets XFCE/GNOME en conteneur ARM64 isolé, fabrication des systèmes de fichiers et assemblage. |
| [aurora-scripts/](https://github.com/keiibin/DualB-Kali-Linux/tree/main/aurora-scripts) | Scripts issus de l'amont pour packaging et signature des catalogues. |
| [construire-0.7.0.sh](https://github.com/keiibin/DualB-Kali-Linux/blob/main/construire-0.7.0.sh) | Assistant Recovery, signature/vérification des catalogues, tests Swift ciblés et génération du paquet/empreintes avec les entrées locales. |
| [Révisions de référence](https://github.com/keiibin/DualB-Kali-Linux/blob/main/Beta3-Finalisee/reference-revisions.json) | Révisions Asahi Installer, données et dérivé Aurora utilisées pour Beta 3. |

## Reconstruction du rootfs et de la plateforme

La finalisation de Minimal reconstruit un arbre Btrfs en préservant propriétaires, droits, liens physiques, liens symboliques et dates. Elle écrit les marqueurs Aurora et de premier démarrage, configure le réseau, retire les clés hôtes SSH partagées et réinitialise l'identité machine. Les constructions graphiques partent de cette base et bloquent temporairement les versions du noyau et des paquets de démarrage pendant l'installation des paquets Kali ; les versions sont comparées avant/après. Le script GNOME épingle certains paquets GStreamer à l'origine Kali car la version Aurora exigeait une bibliothèque absente de Kali. La normalisation des dépôts est suivie par BUG-001.

La construction crée Btrfs root/home, une image boot ext4 et un contenu EFI. Vérifications : références UUID, configuration GRUB, intégrité des systèmes de fichiers en lecture seule, contenu initramfs et inventaires de paquets. Une image neuve doit avoir root verrouillé, aucun utilisateur ordinaire ou clé SSH hôte précréés et un assistant de premier démarrage. Manifestes et empreintes SHA-256 lient les images au catalogue.

## Noyau et graphismes

- Hôte de développement démontré : Kali 2026.4 AArch64, noyau `7.4.0-aurora26`, taille de page mémoire 16384 octets. Ne pas confondre pages mémoire du noyau et secteurs du système de fichiers.
- Les scripts publics de la branche main ciblent `7.4.0-aurora27` pour les bureaux et GRUB ; cible de construction distincte, non démontrée équivalente à l'hôte testé. Retester le noyau réellement livré dans chaque édition.
- DualB préserve le noyau adapté au matériel, le firmware, le démarrage et Mesa d'Aurora. Les scripts bureau incluent Mesa EGL/GBM/DRI/Vulkan ; les vérifications initramfs portent notamment sur les pilotes NVMe et graphiques Apple. OpenCL GPU a été activé via Rusticl sur le Mac de développement ; voir [benchmarks](https://keiibin.github.io/DualB-Kali-Linux/benchmarks-fr.html) et BUG-006/007.
- Les dépendances et origines des dépôts sont importantes : une mise à niveau Kali ne doit pas remplacer silencieusement les composants plateforme sans tests. L'objectif est de valider les mises à jour, pas de désactiver la confiance ou la maintenance de sécurité.

## Reproduire et valider sans risque

L'[archive source commune](https://github.com/keiibin/DualB-Kali-Linux/releases/download/v0.7.2/DualB-0.7.2-source.gitbundle) contient l'historique source ; les trois éditions sont des profils du même projet. Télécharger [SHA256SUMS](https://github.com/keiibin/DualB-Kali-Linux/releases/download/v0.7.2/SHA256SUMS) et comparer l'empreinte avant import. Examiner le bundle avec Git ; ne pas supposer que toutes les entrées de construction privées sont fournies.

```sh
shasum -a 256 DualB-0.7.2-source.gitbundle
git init dualb-source
cd dualb-source
git bundle verify ../DualB-0.7.2-source.gitbundle
git bundle list-heads ../DualB-0.7.2-source.gitbundle
```

Utiliser les références exactes listées par le bundle. Construire et tester dans un environnement ARM64 isolé ; utiliser la chaîne Swift macOS pour l'installateur. Le README de main précise que l'image Kali de base, les fichiers EFI de référence et la clé de signature catalogue sont des entrées séparées ; ne jamais demander ou publier la clé privée du mainteneur. Utiliser une clé locale de test pour le développement, noter provenance et empreintes, ne pas installer des artefacts non examinés.

Séquence de validation proposée : audit dépendances, hashes sources/images, vérifications en lecture seule des systèmes et manifestes de boot, tests Swift, vérification des catalogues signés, puis essais matériels contrôlés sur le modèle cible. Une construction complète reproductible reste un objectif.

## Attributions et périmètre des licences

Les [crédits](https://github.com/keiibin/DualB-Kali-Linux/blob/dualb-import/CREDITS.md) conservent les mentions Asahi, Aurora, Aura/m1n1, Omarchy et autres composants. Les mentions MIT de l'installateur ne couvrent pas automatiquement images, noyau, firmware, logos ni tous les paquets. Consulter leurs notices et la [politique de marque Kali](https://www.kali.org/docs/policy/trademark/). DualB est indépendant et non officiel.
