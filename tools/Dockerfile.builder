## @file  Dockerfile.builder
## @brief VBCC build environment with Volamos for running tests.
##
## Extends the VBCC builder image with the Volamos executable.
##
## Build the image:
##   docker build -t vbcc-builder -f Dockerfile.builder .
##
## @author Bruno FREDERIC
## @date 2026

FROM ghcr.io/sidick/volamos:v0.28.0 AS volamos

FROM walkero/docker4amigavbcc:m68k-amigaos-2.0.0

COPY --from=volamos /usr/local/bin/volamos /usr/local/bin/volamos