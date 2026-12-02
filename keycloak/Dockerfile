# Helper scripts shared with Malcolm. Malcolm vendors these in shared/; this
# project pulls them from the Malcolm repo instead. Override MALCOLM_SHARED_URL
# with a tag or commit ref to pin them.
FROM scratch AS malcolm-shared
ARG MALCOLM_SHARED_URL=https://raw.githubusercontent.com/mmguero-dev/Malcolm/refs/heads/main/shared
ADD --chmod=755 ${MALCOLM_SHARED_URL}/bin/docker-uid-gid-setup.sh /shared/bin/docker-uid-gid-setup.sh

FROM registry.access.redhat.com/ubi9 AS ubi-micro-build

RUN mkdir -p /mnt/rootfs && \
    dnf install --nodocs -y --releasever 9 --setopt install_weak_deps=false --installroot /mnt/rootfs \
      curl-minimal \
      jq \
      gawk \
      postgresql \
      procps-ng \
      psmisc \
      rsync \
      util-linux \
      which && \
    dnf --installroot /mnt/rootfs clean all && \
    rpm --root /mnt/rootfs -e --nodeps setup

FROM quay.io/keycloak/keycloak:26.8 AS builder

ENV KC_HEALTH_ENABLED=true
ENV KC_METRICS_ENABLED=false
ENV KC_HTTP_RELATIVE_PATH=/
ENV KC_DB=postgres

WORKDIR /opt/keycloak

RUN /opt/keycloak/bin/kc.sh build

FROM quay.io/keycloak/keycloak:26.8

LABEL maintainer="mero.mero.guero@gmail.com"
LABEL org.opencontainers.image.authors='mero.mero.guero@gmail.com'
LABEL org.opencontainers.image.url='https://github.com/mmguero/docker/tree/master/keycloak'
LABEL org.opencontainers.image.source='https://github.com/mmguero/docker'
LABEL org.opencontainers.image.title='oci.guero.org/keycloak'
LABEL org.opencontainers.image.description='Dockerized Keycloak'


ARG DEFAULT_UID=1000
ARG DEFAULT_GID=1000
ENV DEFAULT_UID=$DEFAULT_UID
ENV DEFAULT_GID=$DEFAULT_GID
ENV PUID=$DEFAULT_UID
ENV PUSER=keycloak
ENV PGROUP=keycloak
ENV PUSER_PRIV_DROP=true
ENV PUSER_CA_TRUST=/var/local/ca-trust
# This is to handle an issue when running with rootless podman and
#   "userns_mode: keep-id". It seems that anything defined as a VOLUME
#   in the Dockerfile is getting set with an ownership of 999:999.
#   This is to override that, although I'm not yet sure if there are
#   other implications. See containers/podman#23347.
ENV PUSER_CHOWN=/var/local/ca-trust
USER root

ENV TERM=xterm

ENV TINI_VERSION=v0.19.0
ENV TINI_URL=https://github.com/krallin/tini/releases/download/${TINI_VERSION}/tini

COPY --from=ubi-micro-build /mnt/rootfs /
COPY --from=builder /opt/keycloak/ /opt/keycloak/

RUN export BINARCH=$(uname -m | sed 's/x86_64/amd64/' | sed 's/aarch64/arm64/') && \
    mkdir -p /var/local/ca-trust && \
    chown -R $PUSER:$PGROUP /var/local/ca-trust && \
    curl -sSLf -o /usr/local/bin/tini "${TINI_URL}-${BINARCH}" && \
    chmod +x /usr/local/bin/tini

COPY --from=malcolm-shared /shared/bin/docker-uid-gid-setup.sh /usr/local/bin/
ADD --chmod=755 scripts/*.sh /usr/local/bin/

# see PUSER_CHOWN comment above
VOLUME ["/var/local/ca-trust"]

ENTRYPOINT ["/usr/local/bin/tini", \
            "--", \
            "/usr/local/bin/docker-uid-gid-setup.sh", \
            "/usr/local/bin/docker-entrypoint.sh"]

CMD ["/opt/keycloak/bin/kc.sh", \
     "start"]
