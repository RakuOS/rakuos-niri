#!/bin/bash

set -ouex pipefail

FEDORA_VERSION=$(rpm -E %fedora)

# On the staging branch (RAKUOS_STAGING=1, set via --build-arg from CI)
# install the staging os-release identity instead of the stable one, so
# staging images identify themselves as "RakuOS NIRI Staging".
RAKUOS_RELEASE_PKG="rakuos-release-niri"
if [ "${RAKUOS_STAGING:-0}" = "1" ]; then
    RAKUOS_RELEASE_PKG="rakuos-release-niri-staging"
fi

# Same for RakuOS System: staging images install its -staging build (from
# rakuos-system's staging branch), which provides the stable name.
RAKUOS_SYSTEM_PKG="rakuos-system-gtk"
if [ "${RAKUOS_STAGING:-0}" = "1" ]; then
    RAKUOS_SYSTEM_PKG="rakuos-system-staging-gtk"
fi

# And for the Software Center and the Welcome app.
RAKUOS_SOFTWARE_PKG="rakuos-software-gtk"
RAKUOS_WELCOME_PKG="rakuos-welcome-gtk"
if [ "${RAKUOS_STAGING:-0}" = "1" ]; then
    RAKUOS_SOFTWARE_PKG="rakuos-software-staging-gtk"
    RAKUOS_WELCOME_PKG="rakuos-welcome-staging-gtk"
fi

# Terra ships disabled by default (third-party repos are opt-in), so enable
# it here in case any packages below come from Terra; post-build.sh disables
# it again before the image is finalized.
rum config-manager --default --set-enabled terra
# RPM Fusion is disabled in the base image too; turn its default repos back
# on (the list base post-build.sh recorded). post-build.sh disables them again.
rum config-manager --default --set-enabled $(cat /usr/share/rakuos/rpmfusion-default-repos)

## Install packages
# ghostty-kio satisfies ghostty's rich Requires (`ghostty-kio = ... if
# kf6-kio-core`); without it baked in now, any later kf6-kio-core install
# (e.g. kde-partitionmanager) fails once Terra is disabled below.
rum install -y --skip-broken --skip-unavailable \
  niri \
  dms \
  dux-calendar-git \
  dux-search \
  dux-gop \
  dux-greeter \
  nm-connection-editor \
  pavucontrol \
  ddcutil \
  adw-gtk3-theme \
  file-roller \
  fprintd-pam \
  gnome-calculator \
  gnome-disk-utility \
  gvfs-nfs \
  ibus-mozc \
  ibus-unikey \
  nautilus \
  cups-pk-helper \
  tuned \
  tuned-ppd \
  gvfs \
  gvfs-mtp \
  cava \
  wl-clipboard \
  matugen \
  quickshell \
  wtype \
  qt6ct-kde \
  wl-mirror \
  libnotify \
  xwayland-satellite \
  NetworkManager-adsl \
  NetworkManager-bluetooth \
  NetworkManager-ppp \
  NetworkManager-wwan \
  pipewire \
  pipewire-pulseaudio \
  ghostty \
  ghostty-nautilus \
  ghostty-kio \
  ${RAKUOS_RELEASE_PKG} \
  ${RAKUOS_SOFTWARE_PKG} \
  ${RAKUOS_SYSTEM_PKG} \
  ${RAKUOS_WELCOME_PKG} \
  rakuos-shell-picker \
  systemd-oomd-defaults \
  wireplumber \
  qt6-qtimageformats \
  xdg-desktop-portal \
  xdg-desktop-portal-gnome \
  xdg-desktop-portal-gtk \
  xdg-user-dirs-gtk

rum remove -y waybar swaylock alacritty fuzzel

## The whole Colloid icon pack (every colorscheme and folder color, the Light
## versions). rakuos-branding only brings Colloid and Colloid-Dark; the full
## pack is opt-in on Origami, so it is installed here, per desktop image.
rum install -y rakuos-icon-theme-full

## Remove fedora wallpapers
#rm -r /usr/share/backgrounds/fedora-workstation/

## Fix default applications
sed -i \
  -e '/text\/plain=org\.gnome\.gedit\.desktop/d' \
  -e '/org\.gnome\.eog\.desktop/d' \
  -e '/org\.gnome\.Totem\.desktop/d' \
  -e '/org\.gnome\.Rhythmbox3\.desktop/d' \
  -e 's|application/pdf=org\.gnome\.Evince\.desktop|application/pdf=org.mozilla.firefox.desktop|g' \
  /usr/share/applications/mimeapps.list

## Enable Services
systemctl enable greetd
systemctl enable --global dotfiles-setup
systemctl enable --global dsearch dms
