#!/bin/bash
# Lit l'export du conteneur sur l'entrée standard et produit image/, la livraison et ses contrôles.
set -euo pipefail
bureau=$1 RACINE=$2 BOOT=$3 EFI=$4 V=7.4.0-aurora27
P=/projet; T=$P/Bureaux/$bureau; W=/travail
[[ -f /.dockerenv && $EUID == 0 ]]
export LC_ALL=C.UTF-8 PATH=/usr/sbin:/usr/bin:/sbin:/bin
mkdir -p "$W/tree/root" "$W/tree/home" "$W/boot"
tar --numeric-owner --xattrs --xattrs-include='*' -xpf - -C "$W/tree/root"
R=$W/tree/root
# Fichiers que Docker remplace dans tout conteneur
rm -f "$R/.dockerenv" "$R/etc/hostname" "$R/etc/resolv.conf"
[[ ! -d $R/outils ]] || rmdir "$R/outils"
ln -s ../run/systemd/resolve/stub-resolv.conf "$R/etc/resolv.conf"
printf '127.0.0.1\tlocalhost\n::1\t\tlocalhost ip6-localhost ip6-loopback\nff02::1\t\tip6-allnodes\nff02::2\t\tip6-allrouters\n' > "$R/etc/hosts"
[[ $bureau != gnome ]] || echo aurora > "$R/etc/hostname"
for d in dev proc sys run; do find "$R/$d" -mindepth 1 -delete; chmod 755 "$R/$d"; done
mkdir -p "$T/image"
mv "$R/boot/.inventaire" "$T/image/initramfs-inventory.txt"; mv "$R/boot/.paquets" "$T/image/packages.txt"
mv "$R"/boot/* "$W/boot/"; [[ -z $(ls -A "$R/boot") ]]
mkdir -p "$W/boot/efi" "$W/boot/grub"
rm -f "$W/boot/grub/"aurora-boot-*; : > "$W/boot/grub/aurora-boot-$BOOT"
nom=$([[ $bureau == xfce ]] && echo XFCE || echo GNOME)
cat > "$W/boot/grub/grub.cfg" <<G
set default=0
set timeout=5

if [ -n "\$aurora_boot" ]; then
    set root="\$aurora_boot"

    menuentry 'Kali Linux $nom - DualB Beta 3' {
        linux /vmlinuz-$V root=UUID=$RACINE ro rootflags=subvol=root plymouth.ignore-serial-consoles arm64.nomte security=apparmor user4k=on quiet loglevel=3 console=tty0
        initrd /initrd.img-$V
    }
else
    echo "Aurora boot partition not identified."
fi
G
grub-script-check "$W/boot/grub/grub.cfg"

echo "== Systèmes de fichiers"
occupe=$(du -s --block-size=1G "$R" | cut -f1); taille=$(( occupe + occupe / 4 + 3 ))
truncate -s "${taille}G" "$W/root.img"
mkfs.btrfs --force --label AURORA_ROOT --uuid "$RACINE" --sectorsize 4096 --nodesize 16384 --rootdir "$W/tree" --subvol rw:root --subvol rw:home --compress zstd:1 "$W/root.img" >/dev/null
btrfs check --readonly --force --check-data-csum "$W/root.img" > "$T/btrfs-check.txt" 2>&1; grep -q 'no error found' "$T/btrfs-check.txt"
truncate -s 1G "$W/boot.img"
mke2fs -t ext4 -q -F -b 4096 -O metadata_csum_seed -U "$BOOT" -L AURORA_BOOT -d "$W/boot" "$W/boot.img"
e2fsck -fn "$W/boot.img"; tune2fs -l "$W/boot.img" > "$W/tune.txt"
rm -rf "$W/essai.img"; cp --sparse=always "$W/root.img" "$W/essai.img"
btrfstune -M 11111111-2222-4333-8444-555555555555 "$W/essai.img"; btrfs check --readonly --force "$W/essai.img" > "$W/essai.txt" 2>&1; grep -q 'no error found' "$W/essai.txt"; rm "$W/essai.img"

echo "== Contenu EFI (mêmes chargeurs que Minimal)"
rm -rf "$W/image"; mkdir "$W/image"; cp -a "$T/image/." "$W/image/"
cp -a "$P/Beta3-Finalisee/image/esp" "$P/Beta3-Finalisee/image/stage2.json" "$W/image/"
sed -i "s/bf0e5a1f-d80f-4ed2-a132-6e42bebbd251/$BOOT/g" "$W/image/esp/EFI/BOOT/grub.cfg"
if grep -rq bf0e5a1f-d80f-4ed2-a132-6e42bebbd251 "$W/image/esp/EFI" "$W/boot/grub/grub.cfg"; then echo "ancien UUID restant"; exit 1; fi
grub-script-check "$W/image/esp/EFI/BOOT/grub.cfg"
cp "$R/etc/fstab" "$W/image/fstab"; cp "$R/etc/aurora/image-layout" "$W/image/image-layout"
mv "$W/root.img" "$W/boot.img" "$W/image/"

echo "== Paquet natif"
python3 -B "$P/Bureaux/outils/3-assembler.py" "$W/image" "$P/Recovery-DualB/Aurora Installer.app" "$W/livraison" /aurora-macos/scripts "$W/tune.txt" "$bureau" "$RACINE" "$BOOT" "$EFI"
rm -rf "$T/livraison"; cp -r "$W/livraison" "$T/livraison"
(cd "$T/livraison" && sha256sum -c SHA256SUMS)
cp "$W/image/image.json" "$T/image/"
echo "OK paquet $bureau"
