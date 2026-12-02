FROM python:3.14-slim-trixie

LABEL maintainer="mero.mero.guero@gmail.com"
LABEL org.opencontainers.image.authors='mero.mero.guero@gmail.com'
LABEL org.opencontainers.image.url='https://github.com/mmguero/docker/tree/master/capa'
LABEL org.opencontainers.image.source='https://github.com/mmguero/docker'
LABEL org.opencontainers.image.title='oci.guero.org/capa'
LABEL org.opencontainers.image.description='Dockerized capa'

ARG DEFAULT_UID=1000
ARG DEFAULT_GID=1000
ENV DEFAULT_UID=$DEFAULT_UID
ENV DEFAULT_GID=$DEFAULT_GID
ENV PUSER="capa"
ENV PGROUP="capa"
ENV PUSER_PRIV_DROP=true

ENV DEBIAN_FRONTEND=noninteractive
ENV TERM=xterm

ARG CAPA_VERSION=10.0.0
ENV CAPA_VERSION=$CAPA_VERSION

RUN apt-get update && \
    apt-get install --no-install-recommends -y -q \
      binutils unzip curl && \
    mkdir -p /tmp/build-capa && \
    python3 -m venv /tmp/build-capa && \
    cd /tmp/build-capa && \
    . ./bin/activate && \
    curl -fsSLo ./capa.zip https://github.com/mandiant/capa/archive/refs/tags/v$CAPA_VERSION.zip && \
    curl -fsSLo ./rules.zip https://github.com/mandiant/capa-rules/archive/refs/tags/v$CAPA_VERSION.zip && \
    unzip -q ./capa.zip && \
    unzip -q ./rules.zip && \
    cd capa-$CAPA_VERSION && \
    python3 -m pip install -e .[build] && \
    mv ../capa-rules-$CAPA_VERSION/* ./rules/ && \
    python3 ./scripts/cache-ruleset.py rules/ cache && \
    pyinstaller ./.github/pyinstaller/pyinstaller.spec && \
    chmod 755 ./dist/capa && \
    mv ./dist/capa /tmp/capa && \
    deactivate && \
    mv /tmp/capa /usr/bin/ && \
    chown root:root /usr/bin/capa && \
    rm -rf /tmp/build-capa && \
  apt-get -q -y --purge remove unzip curl && \
    apt-get -q -y autoremove && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

ADD https://raw.githubusercontent.com/mmguero-dev/Malcolm/refs/heads/main/shared/bin/docker-uid-gid-setup.sh /usr/local/bin/docker-uid-gid-setup.sh

RUN chmod 755 /usr/local/bin/docker-uid-gid-setup.sh && \
    groupadd --gid ${DEFAULT_GID} ${PUSER} && \
    useradd -m --uid ${DEFAULT_UID} --gid ${DEFAULT_GID} ${PUSER}

ENTRYPOINT ["/usr/local/bin/docker-uid-gid-setup.sh", "/usr/bin/capa" ]
