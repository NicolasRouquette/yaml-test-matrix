# syntax=docker/dockerfile:1
#
# Driver image for the YAML Test Matrix.
#
# yaml-test-matrix is a Perl application with heavy CPAN dependencies
# (YAML::PP, YAML::XS, IO::All, HTML::Template::Compiled) that are painful to
# install on an arbitrary CI runner. This image carries them, plus a docker CLI
# so the matrix can spawn the per-language yaml-runtimes containers as SIBLINGS
# of the host daemon (via a mounted /var/run/docker.sock).
#
# Run it with the host socket and the workspace bind-mounted at the SAME
# absolute path, so the sibling `docker run -v <hostpath>:...` mounts issued by
# bin/run-framework-tests resolve against the host filesystem:
#
#   docker run --rm \
#     -v /var/run/docker.sock:/var/run/docker.sock \
#     -v "$PWD":"$PWD" -w "$PWD" \
#     --user "$(id -u):$(id -g)" \
#     --group-add "$(getent group docker | cut -d: -f3)" \
#     yaml-test-matrix \
#     sh -c './bin/expected && ./bin/run-framework-tests --all && \
#            ./bin/compare-framework-tests --all && ./bin/create-matrix && ./bin/highlight'
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
      perl cpanminus make build-essential libyaml-dev \
      git wget ca-certificates jq rsync \
  && rm -rf /var/lib/apt/lists/*

# docker CLI only (no daemon): the matrix talks to the host daemon through the
# mounted socket. The static client negotiates API version down to the host's.
ARG DOCKER_CLI_VERSION=27.3.1
RUN wget -qO /tmp/docker.tgz \
      "https://download.docker.com/linux/static/stable/x86_64/docker-${DOCKER_CLI_VERSION}.tgz" \
 && tar -xzf /tmp/docker.tgz -C /usr/local/bin --strip-components=1 docker/docker \
 && rm /tmp/docker.tgz \
 && docker --version

# CPAN deps not vendored in lib/perl5. YAML::XS builds its XS against libyaml-dev.
RUN cpanm --notest --no-man-pages \
      YAML::PP YAML::XS IO::All HTML::Template::Compiled

WORKDIR /matrix
