FROM alpine:3.25

RUN apk add --no-cache helm gnupg expect curl ca-certificates aws-cli

ARG VALS_VERSION=0.54.0
ARG TARGETARCH

# checksums.txt from https://github.com/helmfile/vals/releases/tag/v${VALS_VERSION}
RUN set -eu; \
    case "${TARGETARCH}" in \
      amd64) VALS_SHA256="432922b1d72ede53d458e67ec6b60027f2845b5337606d8d2e27b7d8609c8c90" ;; \
      arm64) VALS_SHA256="f8417d86d5550e6d4eed1d255e482c8c06662089c621d3d6cce6b1ba9d05f618" ;; \
      *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -sSL -o /tmp/vals.tar.gz \
      "https://github.com/helmfile/vals/releases/download/v${VALS_VERSION}/vals_${VALS_VERSION}_linux_${TARGETARCH}.tar.gz"; \
    echo "${VALS_SHA256}  /tmp/vals.tar.gz" | sha256sum -c; \
    tar -xzf /tmp/vals.tar.gz -C /usr/local/bin vals; \
    rm /tmp/vals.tar.gz

# gpg-agent's passphrase prompt otherwise needs a tty; loopback pinentry
# lets --passphrase-file/--passphrase work in a CI job. Baked in here so
# no job needs gpgconf --reload, nothing's running yet to reload.
RUN mkdir -p -m 700 /root/.gnupg && \
    echo "allow-loopback-pinentry" > /root/.gnupg/gpg-agent.conf && \
    chmod 600 /root/.gnupg/gpg-agent.conf

ENTRYPOINT []
