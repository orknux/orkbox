# orknux/orkbox-toolchain-docker: the toolchain image with a Docker engine
# inside, for sessions that run containers of their own - tests using
# Testcontainers, docker build, docker compose.
#
# The engine needs a host whose session containers may run one, which without
# --privileged means the Sysbox runtime on the host:
#
#   ORKBOX_DOCKER_RUNTIME=sysbox-runc
#   ORKBOX_DOCKER_DEFAULT_IMAGE=orknux/orkbox-toolchain-docker:latest
#
# Elsewhere the session still starts and works; only docker inside it does
# not, and /var/log/dockerd.log says why. A separate image rather than part of
# orkbox-toolchain, so that sessions with no use for it neither start a daemon
# nor pull the engine.
#
#   docker build -t orknux/orkbox-toolchain-docker:latest images/toolchain-docker
#
# Behind a TLS-inspecting proxy, hand the build a directory of PEM *.crt files
# and they are trusted by the system, by Java and by the engine's pulls:
#
#   docker build --build-context certs=./my-certs -t my/toolchain-docker images/toolchain-docker

ARG BASE_IMAGE=orknux/orkbox-toolchain:latest

# Empty unless --build-context certs=<dir> replaces it.
FROM scratch AS certs

FROM ${BASE_IMAGE}

ARG DEBIAN_FRONTEND=noninteractive

# First, so that what follows can already download through the proxy.
COPY --from=certs / /usr/local/share/ca-certificates/extra/
RUN set -e; update-ca-certificates; \
    for crt in /usr/local/share/ca-certificates/extra/*.crt; do \
        [ -f "$crt" ] || continue; \
        keytool -importcert -noprompt -cacerts -storepass changeit \
            -alias "extra-$(basename "$crt" .crt)" -file "$crt"; \
    done

RUN install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc \
    && echo "deb [signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
        > /etc/apt/sources.list.d/docker.list \
    && apt-get update && apt-get install -y --no-install-recommends \
        docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin \
        iptables \
    && rm -rf /var/lib/apt/lists/*

COPY daemon.json /etc/docker/daemon.json
COPY --chmod=0755 entrypoint.sh /usr/local/bin/orkbox-docker-entrypoint
COPY --chmod=0755 wait-for-docker /usr/local/bin/wait-for-docker

# The engine's store cannot sit on the container's own overlay filesystem.
# Sysbox mounts one there by itself; the volume makes it so everywhere else,
# and orkbox removes a session's volumes with it.
VOLUME /var/lib/docker

ENTRYPOINT ["/usr/local/bin/orkbox-docker-entrypoint"]
CMD ["sleep", "infinity"]
