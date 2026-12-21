FROM docker.io/library/ubuntu:24.04@sha256:b70dd3c4c01054b2d52f59986b17a9b070612a0a8eee1bc8a8dde885bd120e18

LABEL org.opencontainers.image.vendor="Ministry of Justice" \
      org.opencontainers.image.authors="Analytical Platform (analytical-platform@digital.justice.gov.uk)" \
      org.opencontainers.image.title="MLflow" \
      org.opencontainers.image.description="MLflow image for Analytical Platform" \
      org.opencontainers.image.url="https://github.com/ministryofjustice/analytical-platform-mlflow"

ENV CONTAINER_USER="analyticalplatform" \
    CONTAINER_UID="1000" \
    CONTAINER_GROUP="analyticalplatform" \
    CONTAINER_GID="1000" \
    DEBIAN_FRONTEND="noninteractive" \
    MLFLOW_ROOT="/opt/mlflow"

SHELL ["/bin/bash", "-e", "-u", "-o", "pipefail", "-c"]

# trivy:ignore:AVD-DS-0017 Trivy does not understand the HEREDOC syntax used below
RUN <<EOF
userdel --remove --force ubuntu

groupadd \
  --gid ${CONTAINER_GID} \
  ${CONTAINER_GROUP}

useradd \
  --uid ${CONTAINER_UID} \
  --gid ${CONTAINER_GROUP} \
  --create-home \
  --shell /bin/bash \
  ${CONTAINER_USER}

apt-get update --yes

apt-get install --no-install-recommends --yes --only-upgrade \
  "apt=2.8.4ubuntu0.1" \
  "bsdutils=1:2.39.3-9ubuntu6.7" \
  "gcc-14-base=14.2.0-4ubuntu2~24.04.2" \
  "libgcc-s1=14.2.0-4ubuntu2~24.04.2" \
  "libstdc++6=14.2.0-4ubuntu2~24.04.2" \
  "libapt-pkg6.0t64=2.8.4ubuntu0.1" \
  "libattr1=1:2.5.2-1ubuntu0.1" \
  "libc-bin=2.39-0ubuntu8.13" \
  "libc6=2.39-0ubuntu8.13" \
  "libblkid1=2.39.3-9ubuntu6.7" \
  "libmount1=2.39.3-9ubuntu6.7" \
  "libsmartcols1=2.39.3-9ubuntu6.7" \
  "libuuid1=2.39.3-9ubuntu6.7" \
  "login=1:4.13+dfsg1-4ubuntu3.4" \
  "mount=2.39.3-9ubuntu6.7" \
  "passwd=1:4.13+dfsg1-4ubuntu3.4" \
  "util-linux=2.39.3-9ubuntu6.7" \
  "zlib1g=1:1.3.dfsg-3.1ubuntu2.3"

apt-get install --no-install-recommends --yes \
  "ca-certificates=20261130ubuntu0.24.04.1" \
  "curl=8.5.0-2ubuntu10.17" \
  "gpgv=2.4.4-2ubuntu17.7" \
  "gzip=1.12-1ubuntu3.2" \
  "libncursesw6=6.4+20240113-1ubuntu2.2" \
  "libpq-dev=16.16-0ubuntu0.24.04.1" \
  "libtinfo6=6.4+20240113-1ubuntu2.2" \
  "libpcre2-8-0=10.42-4ubuntu2.2" \
  "ncurses-base=6.4+20240113-1ubuntu2.2" \
  "ncurses-bin=6.4+20240113-1ubuntu2.2" \
  "perl-base=5.38.2-3.2ubuntu0.9" \
  "python3.12=3.12.3-1ubuntu0.19" \
  "python3-pip=24.0+dfsg-1ubuntu1.3"

apt-get clean --yes

rm --force --recursive /var/lib/apt/lists/*

install --directory --owner ${CONTAINER_USER} --group ${CONTAINER_GROUP} --mode 0755 ${MLFLOW_ROOT}
EOF

COPY --chown=${CONTAINER_USER}:${CONTAINER_GROUP} src${MLFLOW_ROOT}/requirements.txt ${MLFLOW_ROOT}/requirements.txt
RUN <<EOF
pip install --break-system-packages --no-cache-dir --requirement ${MLFLOW_ROOT}/requirements.txt
EOF

USER ${CONTAINER_USER}
WORKDIR ${MLFLOW_ROOT}
EXPOSE 5000
COPY --chown=${CONTAINER_USER}:${CONTAINER_GROUP} src${MLFLOW_ROOT}/auth.ini ${MLFLOW_ROOT}/auth.ini
COPY --chown=nobody:nobody --chmod=0755 src/usr/local/bin/entrypoint.sh /usr/local/bin/entrypoint.sh
COPY --chown=nobody:nobody --chmod=0755 src/usr/local/bin/healthcheck.sh /usr/local/bin/healthcheck.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
HEALTHCHECK --interval=15s --timeout=10s --start-period=10s --retries=3 CMD ["/usr/local/bin/healthcheck.sh"]
