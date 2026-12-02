FROM valkey/valkey:9-alpine

ARG DEFAULT_UID=999
ARG DEFAULT_GID=1000
ENV DEFAULT_UID $DEFAULT_UID
ENV DEFAULT_GID $DEFAULT_GID
ENV PUSER "valkey"
ENV PGROUP "valkey"
ENV PUSER_PRIV_DROP true

ENV TERM xterm

ADD https://raw.githubusercontent.com/mmguero-dev/Malcolm/refs/heads/main/shared/bin/docker-uid-gid-setup.sh /usr/local/bin/docker-uid-gid-setup.sh

RUN apk update --no-cache && \
    apk upgrade --no-cache && \
    apk --no-cache add bash psmisc shadow tini && \
    chmod 755 /usr/local/bin/docker-uid-gid-setup.sh && \
    addgroup ${PUSER} tty

WORKDIR /home/${PUSER}

ENTRYPOINT [ "/sbin/tini", "--", "/usr/local/bin/docker-uid-gid-setup.sh" ]
