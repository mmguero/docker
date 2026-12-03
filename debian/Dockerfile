# syntax=docker/dockerfile:1
FROM debian:trixie-slim

ARG DEFAULT_UID=1000
ARG DEFAULT_GID=1000
ENV DEFAULT_UID=$DEFAULT_UID \
    DEFAULT_GID=$DEFAULT_GID \
    PUSER=user \
    PGROUP=user \
    PUSER_PRIV_DROP=true

ARG DEBIAN_FRONTEND=noninteractive

# branch of mmguero/dotfiles to pull install-user-local-binaries.sh and _DownloadViaFetch from
ARG DOTFILES_BRANCH=master
# tools from install-user-local-binaries.sh that make no sense in this container
ARG USER_LOCAL_BINARIES_EXCLUDE="act bluetuith diffoci docker-credential-pass docker-credential-secretservice flightsim httpx k9s kubeconform minikube rclone rclone-tui starship step stern termshark"
# set to true to fail the build when any tool fails to download
ARG USER_LOCAL_BINARIES_STRICT=false

ADD --chmod=755 https://raw.githubusercontent.com/mmguero-dev/Malcolm/refs/heads/main/shared/bin/docker-uid-gid-setup.sh /usr/local/bin/docker-uid-gid-setup.sh
ADD https://raw.githubusercontent.com/mmguero/docker/master/shared/debian-trixie-sources.list /etc/apt/sources.list
ADD --chmod=755 https://raw.githubusercontent.com/mmguero/dotfiles/refs/heads/${DOTFILES_BRANCH}/bash/install-user-local-binaries.sh /tmp/dotfiles/install-user-local-binaries.sh
ADD https://raw.githubusercontent.com/mmguero/dotfiles/refs/heads/${DOTFILES_BRANCH}/bash/development_setup.sh /tmp/dotfiles/development_setup.sh
ADD --chmod=755 https://raw.githubusercontent.com/mmguero/docker/master/shared/container-tools-install.sh /tmp/dotfiles/container-tools-install.sh

# GITHUB_TOKEN comes in as a build secret, e.g.:
#   docker build --secret id=GITHUB_TOKEN,env=GITHUB_TOKEN -t ... .
RUN --mount=type=secret,id=GITHUB_TOKEN \
    rm -f /etc/apt/sources.list.d/debian.sources && \
    apt-get -q update && \
    apt-get install -q -y --no-install-recommends \
        fasttrack-archive-keyring && \
    echo "deb https://fasttrack.debian.net/debian/ trixie-fasttrack main contrib non-free" >> /etc/apt/sources.list && \
    apt-get -q update && \
    apt-get -y -q --no-install-recommends upgrade && \
    apt-get install -q -y --no-install-recommends \
        autossh \
        bash \
        bash-completion \
        bc \
        bind9-dnsutils \
        bzip2 \
        ca-certificates \
        cloc \
        cpio \
        curl \
        detox \
        direnv \
        dos2unix \
        dtrx \
        expect \
        f3 \
        file \
        fzf \
        git \
        git-lfs \
        gnupg \
        htop \
        inotify-tools \
        iproute2 \
        iputils-ping \
        jc \
        jdupes \
        jo \
        jq \
        just \
        less \
        lsof \
        lz4 \
        moreutils \
        ncat \
        ncdu \
        net-tools \
        netcat-openbsd \
        ngrep \
        nmap \
        openssh-client \
        openssl \
        p7zip-full \
        p7zip-rar \
        patch \
        patchutils \
        pigz \
        procps \
        psmisc \
        pv \
        rename \
        rsync \
        socat \
        sqlite3 \
        squashfs-tools \
        strace \
        stunnel4 \
        sudo \
        tcpdump \
        telnet \
        time \
        tini \
        tmux \
        traceroute \
        tree \
        tzdata \
        unzip \
        vim-tiny \
        w3m \
        wget \
        whois \
        wireguard-tools \
        xz-utils \
        zip \
        zlib1g && \
    sed -i "s/set[[:space:]]*compatible/set nocompatible/g" /etc/vim/vimrc.tiny && \
    groupadd --gid ${DEFAULT_GID} ${PGROUP} && \
      useradd -m --uid ${DEFAULT_UID} --gid ${DEFAULT_GID} --home /home/${PUSER} ${PUSER} && \
      usermod -a -G tty ${PUSER} && \
      chsh -s /bin/bash ${PUSER} && \
      usermod -a -G sudo ${PUSER} && \
      echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers && \
    mkdir -p /home/${PUSER}/.ssh \
             /home/${PUSER}/.local/bin \
             /home/${PUSER}/.local/share/bash-completion/completions \
             /home/${PUSER}/tmp && \
      chmod 700 /home/${PUSER}/.ssh && \
      touch /home/${PUSER}/.hushlogin && \
      chown -R ${PUSER}:${PGROUP} /home/${PUSER} && \
    /tmp/dotfiles/container-tools-install.sh && \
    apt-get clean && \
      rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/docker-uid-gid-setup.sh"]

CMD ["/bin/bash"]
