# License, attribution and signing checklist / Vérification licences et signatures

This is a documentation review of the visible repository, not a legal determination, package-level compliance audit or cryptographic verification of artifacts.

## Observed notices

- [LICENSE](https://github.com/keiibin/DualB-Kali-Linux/blob/dualb-import/LICENSE): MIT text with original Asahi contributors' copyright.
- [Installer-LICENSE](https://github.com/keiibin/DualB-Kali-Linux/blob/dualb-import/Installer-LICENSE): MIT text with David Heinemeier Hansson copyright, retained separately.
- [CREDITS.md](https://github.com/keiibin/DualB-Kali-Linux/blob/dualb-import/CREDITS.md): attribution and licensing of Aurora, Asahi, Aura/m1n1, Omarchy, the upstream installer and third-party components. It identifies MIT and GPL-2.0-only portions of Aura, plus other licenses.
- Kali Linux and Debian distribution components carry their individual licenses. See [Kali packages](https://gitlab.com/kalilinux/packages), [Debian sources](https://sources.debian.org/) and [Aurora Silicon](https://github.com/aurora-silicon).
- Kali is an OffSec trademark; the project is independent and unofficial. Consult the [Kali trademark policy](https://www.kali.org/docs/policy/trademark/) and the applicable logo/branding policies.

## Before publication

- Preserve all copyright and permission texts, per-file SPDX identifiers, notices and upstream revision references.
- Inventory every shipped package/firmware/bootloader/artwork component and its release-specific obligations; publish or provide corresponding source and notices where required. Do not represent a mixed-license distribution as entirely MIT.
- Verify that the exact source revision corresponds to the shipped packages; review the actual source-bundle contents independently.
- Distinguish SHA-256 checksums (integrity), catalog signatures (trust in payload manifest), app/package signing (publisher identity) and Apple notarization (separate process).
- The 0.7.2 release says packages are not signed by Apple. The maintainer's BUG-008 remains open; exact root cause and signature status need investigation.
- Review only with public keys, signature files and nonsecret verification artifacts. Never upload private keys, keychain material, passwords or recovery secrets.

No legal compliance or signing-success claim is made by creating this checklist.
