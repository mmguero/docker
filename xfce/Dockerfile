# syntax=docker/dockerfile:1

# x11docker/xfce
#
# Run XFCE desktop in docker.
# Use x11docker to run image.
# Get x11docker from github:
#   https://github.com/mviereck/x11docker
#
# Examples:
#   - Run desktop:
#       x11docker --desktop x11docker/xfce
#   - Run single application:
#       x11docker x11docker/xfce thunar
#
# Options:
# Persistent home folder stored on host with   --home
# Shared host folder with                      --share DIR
# Hardware acceleration with option            --gpu
# Clipboard sharing with option                --clipboard
# ALSA sound support with option               --alsa
# Pulseaudio sound support with option         --pulseaudio
# Language setting with                        --lang [=$LANG]
# Printing over CUPS with                      --printer
# Webcam support with                          --webcam
#
# Look at x11docker --help for further options.
#
# Build (the plus stage wants a GitHub token to avoid API rate limits):
#   docker build --secret id=GITHUB_TOKEN,env=GITHUB_TOKEN -t oci.guero.org/xfce:latest .
#   docker build --target base -t oci.guero.org/xfce:base .

FROM debian:trixie AS base

ARG DEBIAN_FRONTEND=noninteractive
ENV TERM=xterm

LABEL maintainer="mero.mero.guero@gmail.com"
LABEL org.opencontainers.image.authors='mero.mero.guero@gmail.com'
LABEL org.opencontainers.image.url='https://github.com/mmguero/docker/tree/master/xfce'
LABEL org.opencontainers.image.source='https://github.com/mmguero/docker'
LABEL org.opencontainers.image.title='oci.guero.org/xfce:base'
LABEL org.opencontainers.image.description='Dockerized XFCE with my own special blend of herbs and spices'

RUN apt-get -q update && \
    apt-mark hold iptables && \
    apt-get install -q -y --no-install-recommends \
      dbus-x11 \
      psmisc \
      xdg-utils \
      x11-xserver-utils \
      x11-utils \
      xfce4 \
      libgtk-3-bin \
      libpulse0 \
      mousepad \
      xfce4-notifyd \
      xfce4-taskmanager \
      xfce4-terminal \
      xfce4-battery-plugin \
      xfce4-clipman-plugin \
      xfce4-cpufreq-plugin \
      xfce4-cpugraph-plugin \
      xfce4-diskperf-plugin \
      xfce4-datetime-plugin \
      xfce4-fsguard-plugin \
      xfce4-genmon-plugin \
      xfce4-indicator-plugin \
      xfce4-netload-plugin \
      xfce4-places-plugin \
      xfce4-sensors-plugin \
      xfce4-smartbookmark-plugin \
      xfce4-systemload-plugin \
      xfce4-timer-plugin \
      xfce4-verve-plugin \
      xfce4-weather-plugin \
      xfce4-whiskermenu-plugin \
      libxv1 \
      mesa-utils \
      mesa-utils-extra && \
    sed -i 's%<property name="ThemeName" type="string" value="Xfce"/>%<property name="ThemeName" type="string" value="Raleigh"/>%' /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml && \
    apt-get clean && \
      rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Turn off xfwm4 compositing when the X server lacks COMPOSITE (x11docker --nxagent
# without --composite, for example). xfwm4 picks the xfconf change up live, so this
# works even when ~/.config/xfce4 already carries an xfwm4.xml that turns it on.
COPY --chmod=755 <<'EOF' /usr/local/bin/start
#!/bin/bash
if ! xdpyinfo | grep -qi COMPOSITE; then
  echo 'x11docker/xfce: X extension COMPOSITE is missing.' >&2
  echo 'Window manager compositing will be turned off.' >&2
  echo 'If you run x11docker with option --nxagent, you might want to add option --composite.' >&2
  (
    for _ in $(seq 1 30); do
      pgrep -x xfwm4 >/dev/null 2>&1 && break
      sleep 1
    done
    xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s false
  ) &
fi
exec startxfce4
EOF

CMD ["start"]

FROM base AS plus

LABEL maintainer="mero.mero.guero@gmail.com"
LABEL org.opencontainers.image.authors='mero.mero.guero@gmail.com'
LABEL org.opencontainers.image.url='https://github.com/mmguero/docker/tree/master/xfce'
LABEL org.opencontainers.image.source='https://github.com/mmguero/docker'
LABEL org.opencontainers.image.title='oci.guero.org/xfce:latest'
LABEL org.opencontainers.image.description='Dockerized XFCE with my own special blend of herbs and spices'

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive

# liberally steal package lists, hooks and skel files from my live USB image setup
#   https://github.com/mmguero/deblive/
ARG DEBLIVE_BRANCH=master
ARG DEBLIVE_RAW="https://raw.githubusercontent.com/mmguero/deblive/refs/heads/${DEBLIVE_BRANCH}"
ARG DEBLIVE_CONFIG="${DEBLIVE_RAW}/trixie/config"
# packages from deblive's apps, multimedia and net lists to leave out (grep -P, case-insensitive)
ARG DEBLIVE_PACKAGE_EXCLUDE="abiword|audac(ious|ity)|brasero|bridge-utils|cdparanoia|cheese|epiphany|gimp|gnumeric|handbrake|libdvd-pkg|motion|open(jdk|vpn)|pdftk|pidgin|purple|resolvconf|sshuttle|(t|wire)shark|ufw|wireguard"
# tools from the dotfiles' install-user-local-binaries.sh that make no sense here
ARG USER_LOCAL_BINARIES_EXCLUDE="act bluetuith diffoci docker-credential-pass docker-credential-secretservice flightsim httpx k9s kubeconform minikube rclone rclone-tui starship step stern termshark"
# set to true to fail the build when any tool fails to download
ARG USER_LOCAL_BINARIES_STRICT=false
ARG EXTREPOS="mozilla sublime_stable"

ADD https://raw.githubusercontent.com/mmguero/docker/master/shared/debian-trixie-sources.list /etc/apt/sources.list
ADD --chmod=755 https://raw.githubusercontent.com/mmguero/docker/master/shared/container-tools-install.sh /tmp/build/container-tools-install.sh
ADD ${DEBLIVE_CONFIG}/archives/mozilla.pref.chroot /etc/apt/preferences.d/mozilla.pref

ADD ${DEBLIVE_CONFIG}/package-lists/apps.list.chroot \
    ${DEBLIVE_CONFIG}/package-lists/multimedia.list.chroot \
    ${DEBLIVE_CONFIG}/package-lists/net.list.chroot \
    ${DEBLIVE_CONFIG}/hooks/normal/0150-clone-dotfiles.hook.chroot \
    ${DEBLIVE_CONFIG}/hooks/normal/0169-pip-installs.hook.chroot \
    ${DEBLIVE_CONFIG}/hooks/normal/0992-localepurge.hook.chroot \
    ${DEBLIVE_CONFIG}/hooks/normal/0998-skel-setup.hook.chroot \
    ${DEBLIVE_CONFIG}/hooks/normal/9100-remove-build-leftovers.hook.chroot \
    /tmp/deblive/

ADD ${DEBLIVE_CONFIG}/includes.chroot/etc/skel/.config/desktop-interface.dconf /etc/skel/.config/desktop-interface.dconf
ADD ${DEBLIVE_CONFIG}/includes.chroot/etc/skel/.config/autostart/dconf-defaults-setup.desktop /etc/skel/.config/autostart/dconf-defaults-setup.desktop
ADD ${DEBLIVE_CONFIG}/includes.chroot/etc/skel/.local/share/xfce4/helpers/custom-TerminalEmulator.desktop /etc/skel/.local/share/xfce4/helpers/custom-TerminalEmulator.desktop
ADD --chmod=755 ${DEBLIVE_RAW}/shared/bin/dconf-defaults-setup.sh /usr/local/bin/dconf-defaults-setup.sh

COPY --chmod=755 xfce-desktop-extras.sh /tmp/build/

RUN --mount=type=secret,id=GITHUB_TOKEN \
    rm -f /etc/apt/sources.list.d/debian.sources && \
    apt-get -q update && \
    apt-get install -q -y --no-install-recommends extrepo && \
      sed -i 's/# - non-free/- non-free/' /etc/extrepo/config.yaml && \
      sed -i 's/# - contrib/- contrib/' /etc/extrepo/config.yaml && \
      for REPO in ${EXTREPOS}; do extrepo enable "$REPO"; done && \
      apt-get -q update && \
    apt-get -y -q --no-install-recommends upgrade && \
    apt-get install -q -y --no-install-recommends \
      bash \
      bc \
      build-essential \
      bzip2 \
      ca-certificates \
      cpio \
      curl \
      dconf-cli \
      diffutils \
      dirmngr \
      file \
      findutils \
      git \
      gnome-themes-extra \
      gnupg \
      jo \
      jq \
      keepassxc \
      less \
      libsecret-1-0 \
      libsecret-tools \
      locales \
      moreutils \
      openssh-client \
      openssh-sftp-server \
      patchutils \
      pigz \
      procps \
      psmisc \
      pv \
      python3-dev \
      python3-pip \
      python3-setuptools \
      python3-wheel \
      rename \
      rsync \
      testdisk \
      tilix \
      unrar \
      unzip \
      vim-tiny \
      wget \
      xxdiff \
      xz-utils && \
    { [[ "$(dpkg --print-architecture)" != "amd64" ]] || \
        apt-get install -q -y --no-install-recommends rar; } && \
    cat /tmp/deblive/{apps,multimedia,net}.list.chroot | \
      grep -Pv '^\s*(#|$)' | \
      grep -Piv "${DEBLIVE_PACKAGE_EXCLUDE}" | \
      sort -u > /tmp/deblive/packages.txt && \
    ( xargs -a /tmp/deblive/packages.txt apt-get install -q -y --no-install-recommends || \
      while read -r PACKAGE; do \
        apt-get install -q -y --no-install-recommends "$PACKAGE" || echo "Skipped $PACKAGE" >&2; \
      done < /tmp/deblive/packages.txt ) && \
    bash /tmp/deblive/0150-clone-dotfiles.hook.chroot && \
    bash /tmp/deblive/0169-pip-installs.hook.chroot && \
    DOTFILES_DIR=/etc/skel/.config/mmguero.config/bash INSTALL_ASDF=true \
      /tmp/build/container-tools-install.sh && \
    /tmp/build/xfce-desktop-extras.sh && \
    bash /tmp/deblive/0998-skel-setup.hook.chroot && \
      rm -rf /etc/skel/.bashrc.d/07_keyring.bashrc \
             /etc/skel/.config/mmguero.docker \
             /etc/skel/.local/bin/capa-docker.sh && \
    bash /tmp/deblive/0992-localepurge.hook.chroot && \
    apt-get -q -y --purge remove python3-dev build-essential && \
    apt-get -q -y autoremove && \
    bash /tmp/deblive/9100-remove-build-leftovers.hook.chroot && \
    apt-get clean && \
      rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /root/.cache/*
