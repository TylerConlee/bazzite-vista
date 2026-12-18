# bazzite-vista: Bazzite DX (NVIDIA) + VistaThemePlasma
#
# Stage layout:
#   ctx      - build scripts and system files (never copied into the final image)
#   builder  - compiles AeroShell / VistaThemePlasma from source against the
#              exact Plasma/KWin/Qt versions in the base image, installs to /out
#   final    - base image + /out + runtime deps + PlymouthVista

ARG BASE_IMAGE=ghcr.io/ublue-os/bazzite-dx-nvidia:stable

FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

# ---------------------------------------------------------------- builder ---
FROM ${BASE_IMAGE} AS builder

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build-aeroshell.sh

# ------------------------------------------------------------------ final ---
FROM ${BASE_IMAGE}

# Compiled AeroShell / VistaThemePlasma payload (overwrites stock libplasma)
COPY --from=builder /out/ /

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

RUN bootc container lint
