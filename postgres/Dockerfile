# Helper script(s) shared with Malcolm. Malcolm vendors these in shared/; this
# project pulls them from the Malcolm repo instead. Override MALCOLM_SHARED_URL
# with a tag or commit ref to pin them.
FROM scratch AS malcolm-shared
ARG MALCOLM_SHARED_URL=https://raw.githubusercontent.com/mmguero-dev/Malcolm/refs/heads/main/shared
ADD --chmod=755 ${MALCOLM_SHARED_URL}/bin/docker-uid-gid-setup.sh /shared/bin/docker-uid-gid-setup.sh
ADD --chmod=755 ${MALCOLM_SHARED_URL}/bin/service_check_passthrough.sh /shared/bin/service_check_passthrough.sh

FROM postgres:18-alpine

ARG DEFAULT_UID=1000
ARG DEFAULT_GID=1000
ENV DEFAULT_UID=$DEFAULT_UID
ENV DEFAULT_GID=$DEFAULT_GID
ENV PUSER="postgres"
ENV PGROUP="postgres"
ENV PUSER_PRIV_DROP=true
ENV PUSER_CHOWN="/run/postgresql;/var/lib/postgresql"
USER root

ENV TERM=xterm

COPY --from=ghcr.io/mmguero-dev/gostatic:latest@sha256:cba944f026b430ba5db45f563b32b0ad849703ae5996d3a30ce5deffd1ef9112 --chmod=755 /goStatic /usr/bin/goStatic
COPY --from=malcolm-shared /shared/bin/docker-uid-gid-setup.sh /shared/bin/service_check_passthrough.sh /usr/local/bin/
ADD --chmod=755 scripts/docker-entrypoint-initdb.d/*.sh /docker-entrypoint-initdb.d/
ADD --chmod=755 scripts/docker-entrypoint-startdb.d/*.sh /docker-entrypoint-startdb.d/
ADD --chmod=755 scripts/*.sh /usr/local/bin/

ENV PGDATA=/var/lib/postgresql/data

RUN apk update --no-cache && \
    apk add --no-cache bash musl-locales jq procps psmisc rsync shadow tini && \
    # NOTE: as this moves image forward, add old supported versions
    # here for version-to-version upgrades (e.g., postgresql18 postgresql18-contrib)
    apk add --no-cache \
        postgresql16 postgresql16-contrib \
        postgresql17 postgresql17-contrib && \
    rsync -a /usr/local/bin/ /usr/bin/ && \
    rsync -a /usr/local/share/ /usr/share/ && \
    rsync -a /usr/local/lib/ /usr/lib/ && \
    rm -rf /usr/local/bin /usr/local/share /usr/local/lib && \
    ln -s /usr/bin /usr/local/bin && \
    ln -s /usr/share /usr/local/share && \
    ln -s /usr/lib /usr/local/lib && \
    mkdir -p "${PGDATA}" && \
    chmod 00775 /var/lib/postgresql /var/lib/postgresql/data /run/postgresql

USER root

ENTRYPOINT ["/sbin/tini", \
            "--", \
            "/usr/local/bin/docker-uid-gid-setup.sh", \
            "/usr/local/bin/service_check_passthrough.sh", \
            "-s", "postgres", \
            "/usr/bin/docker-entrypoint-startdb.sh"]

CMD ["/usr/bin/docker-entrypoint.sh", "postgres"]
