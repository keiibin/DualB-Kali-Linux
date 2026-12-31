# Changelog / Journal des versions

This is a retrospective summary of documented milestones, not a promise of an available 2027.1 build.

## 2027.1 — planned / prévu

See [ROADMAP.md](ROADMAP.md) and [KNOWN_ISSUES.md](KNOWN_ISSUES.md). Planned: APT/dependency fixes, Wi-Fi, service and GPU compute regression work, signature chain, installer recovery, per-edition validation and additional model research.

## 0.7.2 — testing / expérimental

- Separate Minimal, XFCE and GNOME installation packages.
- Shared 0.7.2 source gitbundle and SHA256SUMS published in the [prerelease](https://github.com/keiibin/DualB-Kali-Linux/releases/tag/v0.7.2).
- Current package target remains MacBook Air 13-inch M5 only; no broad Apple Silicon support implied.
- Packages are not Apple-signed according to the release notes. Full independent per-edition hardware validation remains pending.

## 0.7.0

- Earlier all-in-one installer for the three profiles; English interface, artwork and redesigned recovery assistant.
- Maintainer reported audio and webcam working on the development M5. Consult the [source branch README](https://github.com/keiibin/DualB-Kali-Linux/tree/main) for the distinction between tested features and full-install system validation.

## 0.6.0 / Beta 3

- Native installation demonstrated on one M5 development Mac; earlier README reports audio working.
- Finalization and native image build work for Minimal; desktop profiles later built from the finalized base.

## Beta 2

- Experimental Kali profile integration with Aurora's macOS installer and test fixtures.
- Source provenance and licensing notices documented in [CREDITS.md](CREDITS.md).

## Beta 1

- Initial ARM64 rootfs and profile construction experiments.

For the documented earlier community attempts, see [HISTORY.md](HISTORY.md).
