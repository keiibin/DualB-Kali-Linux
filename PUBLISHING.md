# Source and release process

## Repository structure (observed 31 December 2026)

| Ref | Purpose |
|---|---|
| `dualb-import` | Default branch at inspection; release landing README, edition pages, website in `docs/` |
| `main` | Existing installer and build source, including Minimal, XFCE and GNOME |
| `v0.7.2` | Experimental release with three separate .pkg artifacts and shared source bundle |

Do not overwrite, force-push or delete these refs. The edition profiles share code; three permanent divergent source branches are not necessary. Develop on focused feature branches from the appropriate base and merge only after review. Keep stable releases immutable.

## Existing 0.7.2 release source

[Download bundle](https://github.com/keiibin/DualB-Kali-Linux/releases/download/v0.7.2/DualB-0.7.2-source.gitbundle) · [SHA256SUMS](https://github.com/keiibin/DualB-Kali-Linux/releases/download/v0.7.2/SHA256SUMS)

Expected SHA-256 of the source bundle (release metadata at inspection):
```
42b472dcf1048e5d8ab8670e9cdabe2366948c296acaa6df252e23b33dd62621
```

Download and verify before importing. On macOS:

```sh
shasum -a 256 DualB-0.7.2-source.gitbundle
git init dualb-source-inspection
cd dualb-source-inspection
git bundle verify ../DualB-0.7.2-source.gitbundle
git bundle list-heads ../DualB-0.7.2-source.gitbundle
```

Inspect the advertised refs, fetch the exact reviewed source ref into a local inspection branch and compare against `main`. Do not assume the 0.7.0 source and 0.7.2 bundle are identical. Before publishing a browsable 0.7.2 source branch, verify its contents, licensing/provenance and absence of credentials/keys. Use a reviewed, explicit ref name rather than overwriting `main`. If "three versions" means Beta 1/2/3 rather than editions, obtain the actual historical source snapshots first and do not reconstruct missing archives.

## Proposed workflow for 2027.1

- Development source: reviewed feature/fix branches from `main`; site/documentation changes from `dualb-import`.
- Record actual source commit, upstream revision, dependency inventory, kernel, profile, artifact digests, signature/notarization state and test results.
- Create a prerelease for the exact verified commit; publish each edition package, matching source/ref, checksum manifest and component notices. Do not silently replace a release asset.
- Make the source visible as Git files, rather than only an opaque bundle, after verifying it and preserving upstream history; retain the bundle for archival reproducibility.
- Keep catalog private keys and signing identities out of Git and release assets. Publish only appropriate public keys, signatures and verification instructions.
- Confirm GitHub Pages deployment source in repository settings before merging a website change (the current web source is under `dualb-import/docs` in the inspected code).

The current public release notes say the packages are not Apple-signed; do not claim notarization or an audited release process until independently verified.
