# Shared local-CI runner image, for any repository that runs workflows with act.
#
# Published to ghcr.io/oberiworks-open/act-runner by .github/workflows/publish.yml.
# Consuming repos point act at it from their .actrc:
#
#   -P ubuntu-latest=ghcr.io/oberiworks-open/act-runner:1
#   --pull=false
#
# Why a custom image rather than catthehacker/ubuntu:act-latest directly:
#
#   - The base is pinned by **digest**, so the moving `act-latest` tag cannot
#     change what a local run tests underneath you.
#   - The packages CI installs are baked in, so a workflow's `apt-get install`
#     step becomes a no-op rather than a download on every run. They come from
#     the same apt source GitHub's runner uses, so the versions match rather
#     than diverging (shellcheck is 0.9.0 either way).
#
# Do NOT repoint the base at act's "Large" image (catthehacker/ubuntu:full-*):
# it is ~18GB compressed against ~0.53GB for this one, and nothing here needs
# it. The "Micro" image is not an option either — it is node:*-slim, with no
# sudo, and the workflows run `sudo apt-get install`.
#
# Building locally (rarely needed — normally you just pull the published image):
#
#   podman build --format docker -t localhost/act-runner:1 \
#     -f Containerfile .
#
# `--format docker` matters locally: podman defaults to OCI, which has no SHELL
# directive, so the base's SHELL is dropped with only a warning and the derived
# image stops matching its base. Buildx in the workflow keeps it.

FROM catthehacker/ubuntu:act-latest@sha256:c58e2b364da03b0c804c7d660f2ecbedf2f221a382b9baa0b344b0144780ff43

# Links the package to this repository on GHCR, which is also what lets the
# package page show a README and inherit the repo's provenance.
LABEL org.opencontainers.image.source="https://github.com/oberiworks-open/act-runner"
LABEL org.opencontainers.image.description="Shared act runner: catthehacker/ubuntu:act-latest pinned by digest, with CI's packages baked in"
LABEL org.opencontainers.image.licenses="Apache-2.0"

# Deliberately not version-pinned: apt would fail the build the moment Ubuntu
# rebuilds the package, and the point is parity with whatever CI resolves, not
# a fixed number.
RUN apt-get update -qq \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
      shellcheck \
 && rm -rf /var/lib/apt/lists/* \
 && shellcheck --version
