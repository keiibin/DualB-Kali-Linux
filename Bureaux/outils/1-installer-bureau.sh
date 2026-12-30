#!/bin/bash
# Dans un conteneur jetable issu de Kali Minimal finalisé : ajoute un bureau et finalise la racine.
set -euo pipefail
bureau=$1 RACINE=$2 BOOT=$3 EFI=$4 V=7.4.0-aurora27
export DEBIAN_FRONTEND=noninteractive LC_ALL=C.UTF-8 PATH=/usr/sbin:/usr/bin:/sbin:/bin
[[ -f /.dockerenv && $(uname -m) == aarch64 && $EUID == 0 ]]
grep -qx 'ID=kali' /etc/os-release
case $bureau in
  xfce) gestionnaire=lightdm; paquets="kali-desktop-xfce kali-desktop-core kali-themes kali-menu xfce4 xfce4-terminal xfce4-notifyd mate-polkit lightdm lightdm-gtk-greeter xserver-xorg dbus-x11 network-manager-applet nm-connection-editor" ;;
  gnome) gestionnaire=gdm; paquets="kali-desktop-gnome kali-desktop-core kali-themes kali-menu gnome-core gdm3 gnome-initial-setup" ;;
  *) exit 2 ;;
esac
paquets+=" libgbm1 libegl-mesa0 libgl1-mesa-dri mesa-libgallium mesa-vulkan-drivers"
fige="linux-image-aurora linux-image-$V aurora-userpages aura uboot-aurora update-aura aurora-boot aurora-firstboot speakerguardd-v2 aurora-speaker-upgrade"
versions() { dpkg-query -W -f '${Package} ${Version}\n' $fige; }

echo "== Installation des paquets"
echo AURA_UPDATE_DISABLED=1 > /etc/default/update-aura
printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod 755 /usr/sbin/policy-rc.d
: > /etc/machine-id
if [[ $bureau == gnome ]]; then
  # La version Aurora de gst-plugins-bad exige libonnxruntime1.32, absente de Kali.
  cat > /etc/apt/preferences.d/00-dualb-gst.pref <<'P'
Explanation: DualB - la version Aurora demande libonnxruntime1.32, que Kali ne fournit pas encore.
Package: gstreamer1.0-plugins-bad gstreamer1.0-plugins-bad-apps libgstreamer-plugins-bad1.0-0 gir1.2-gst-plugins-bad-1.0 gstreamer1.0-opencv libgstreamer-opencv1.0-0 gstreamer1.0-wpe
Pin: release o=Kali
Pin-Priority: 1001
P
fi
versions > /tmp/avant; apt-mark hold $fige >/dev/null
apt-get -o Acquire::Retries=5 update
apt-get -y -o Acquire::Retries=5 -o Dpkg::Options::=--force-confold --no-install-recommends install $paquets
versions > /tmp/apres; cmp /tmp/avant /tmp/apres
apt-mark unhold $fige >/dev/null
[[ -z $(dpkg --audit) ]]; apt-get check
noyaux=(/usr/lib/modules/*); [[ ${#noyaux[@]} == 1 && ${noyaux[0]##*/} == "$V" ]]

echo "== Configuration"
rm -f /usr/sbin/policy-rc.d /etc/default/update-aura
if [[ $bureau == xfce ]]; then
  mkdir -p /etc/systemd/system-preset; echo 'enable lightdm.service' > /etc/systemd/system-preset/79-kali-lightdm.preset
fi
getent group wheel >/dev/null
[[ -f /usr/lib/systemd/system/$gestionnaire.service ]]
systemctl preset-all --preset-mode=full >/tmp/presets 2>&1 || true
ln -sfn "/usr/lib/systemd/system/$gestionnaire.service" /etc/systemd/system/display-manager.service
ln -sfn /usr/lib/systemd/system/graphical.target /etc/systemd/system/default.target
ln -sfn /dev/null /etc/systemd/system/systemd-firstboot.service
ecarts=$(systemctl list-unit-files --no-legend --no-pager | awk '($2=="enabled"&&$3=="disabled")||($2=="disabled"&&$3=="enabled")')
[[ -z $ecarts ]] || { echo "Services non conformes :"; echo "$ecarts"; exit 1; }
[[ $(systemctl is-enabled aurora-firstboot.service) == enabled && $(systemctl is-enabled NetworkManager.service) == enabled ]]
[[ $(systemctl is-enabled ssh.service) == disabled ]]
printf 'aurora-btrfs-v1\n' > /usr/lib/aurora/image-format
install -d -m 0700 /var/lib/aurora/firstboot; : > /var/lib/aurora/firstboot/pending
printf 'format=1\nroot_uuid=%s\nboot_uuid=%s\nroot_subvolume=root\n' "$RACINE" "$BOOT" > /etc/aurora/image-layout
printf 'UUID=%s / btrfs subvol=root,compress=zstd:1 0 0\nUUID=%s /home btrfs subvol=home,compress=zstd:1 0 0\nUUID=%s /boot ext4 defaults 0 2\nUUID=%s /boot/efi vfat umask=0077 0 2\n' "$RACINE" "$RACINE" "$BOOT" "$EFI" > /etc/fstab

echo "== Image de démarrage"
rm -f /boot/initrd.img-*
dracut --force --no-hostonly --no-hostonly-cmdline --add 'aurora-root systemd-ask-password' --add-drivers 'nvme-apple btrfs dm-crypt' "/boot/initrd.img-$V" "$V"
lsinitrd "/boot/initrd.img-$V" > /boot/.inventaire
lsinitrd -f etc/aurora/image-layout "/boot/initrd.img-$V" | cmp - /etc/aurora/image-layout
for m in nvme-apple btrfs appledrm mux-apple-display-crossbar i2c-pasemi-platform tps6598x sn201202x phy-apple-atc phy-apple-t6040-usb2 atc-t6050-dp phy-apple-dptx; do
  grep -Eq "/$m[.]ko([.](gz|xz|zst))?$" /boot/.inventaire || { echo "Module absent de l'initramfs : $m"; exit 1; }
done
dpkg-query -W -f '${db:Status-Abbrev} ${Package} ${Version} ${Architecture}\n' | awk '$1 ~ /^.i$/ {print $2,$3,$4}' | sort > /boot/.paquets

echo "== Nettoyage"
apt-get clean; rm -rf /var/lib/apt/lists/* /var/cache/apt/*.bin /tmp/* /var/tmp/* /var/lib/systemd/random-seed /root/.bash_history
rm -f /etc/ssh/ssh_host_* /etc/brlapi.key /etc/ssl/private/ssl-cert-snakeoil.key /etc/ssl/certs/ssl-cert-snakeoil.pem
find /etc/ssl/certs -maxdepth 1 -lname ssl-cert-snakeoil.pem -delete
printf 'uninitialized\n' > /etc/machine-id; chmod 444 /etc/machine-id; mkdir -p /var/lib/dbus; ln -sfn /etc/machine-id /var/lib/dbus/machine-id
[[ -z $(find /home -mindepth 1 -print -quit) && -z $(find /boot/efi -mindepth 1 -print -quit) ]]
[[ -z $(getent passwd | awk -F: '$3>=1000&&$3<60000') ]]
echo "OK bureau $bureau : $(wc -l < /boot/.paquets) paquets"
