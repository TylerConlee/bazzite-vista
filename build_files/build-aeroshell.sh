#!/usr/bin/env bash
# Builder stage: compile VistaThemePlasma and its AeroShell dependencies.
# Mirrors upstream install.sh (gitgud.io/catpswin56/vistathemeplasma, Plasma/6.8)
# but installs both into the builder's own /usr (so later components link
# against the patched libplasma) and into DESTDIR=/out for the final image.
set -euxo pipefail

VTP_BRANCH="${VTP_BRANCH:-Plasma/6.8}"
OUT=/out
SRC=/tmp/src
mkdir -p "$OUT" "$SRC"

# Build dependencies (from VTP INSTALL.md "Fedora KDE", plus ninja/git and
# the extra deps needed by win-gadgets). --skip-unavailable because some of
# upstream's contributor-maintained names don't exist on every Fedora release.
dnf5 install -y --setopt=install_weak_deps=False --skip-unavailable \
    git ninja-build gcc gcc-c++ cmake make extra-cmake-modules \
    plasma-workspace-devel libksysguard-devel unzip kvantum \
    qt6-qtmultimedia-devel qt6-qt5compat-devel libplasma-devel qt6-qtbase-devel \
    qt6-qtwayland-devel plasma-activities-devel kf6-kpackage-devel \
    kf6-kglobalaccel-devel qt6-qtsvg-devel wayland-devel plasma-wayland-protocols \
    kf6-ksvg-devel kf6-kcrash-devel kf6-kguiaddons-devel kf6-kcmutils-devel \
    kf6-kio-devel kdecoration-devel kf6-ki18n-devel kf6-knotifications-devel \
    kf6-kirigami-devel kf6-kiconthemes-devel libepoxy-devel kwin-devel \
    kf6-karchive-devel plasma-wayland-protocols-devel qt6-qtbase-private-devel \
    kf6-knewstuff-devel kf6-knotifyconfig-devel kf6-attica-devel kf6-krunner-devel \
    kf6-kdbusaddons-devel kf6-sonnet-devel plasma5support-devel \
    plasma-activities-stats-devel polkit-qt6-1-devel libdrm-devel \
    kf6-kitemmodels-devel kf6-kstatusnotifieritem-devel \
    kf6-frameworkintegration-devel layer-shell-qt-devel wayland-protocols-devel \
    kf6-kunitconversion-devel kf6-kholidays-devel kf6-qqc2-desktop-style \
    qt6-qtdeclarative-devel qt6-qttools-devel kf6-kwindowsystem-devel \
    kf6-kxmlgui-devel kf6-kauth-devel kf6-kconfig-devel kf6-kcoreaddons-devel \
    kf6-kservice-devel kf6-kwidgetsaddons-devel kf6-kcodecs-devel \
    libxcb-devel xcb-util-devel libX11-devel vulkan-headers

export CMAKE_GENERATOR=Ninja

# Upstream lives on gitgud.io; aeroshell-desktop on GitHub mirrors the core
# repos at the same commits. Try gitgud first, then the mirror.
VENDOR_REPO=https://github.com/TylerConlee/bazzite-vista.git
declare -A MIRROR=(
  [https://gitgud.io/aeroshell/libplasma.git]=https://github.com/aeroshell-desktop/libplasma.git
  [https://gitgud.io/aeroshell/uac-polkit-agent.git]=https://github.com/aeroshell-desktop/uac-polkit-agent.git
  [https://gitgud.io/aeroshell/smod.git]=https://github.com/aeroshell-desktop/smod.git
  [https://gitgud.io/aeroshell/aeroshell-workspace.git]=https://github.com/aeroshell-desktop/aeroshell-workspace.git
  [https://gitgud.io/aeroshell/aeroshell-kwin-components.git]=https://github.com/aeroshell-desktop/aeroshell-kwin-components.git
  [https://gitgud.io/catpswin56/vistathemeplasma.git]=https://github.com/aeroshell-desktop/vistathemeplasma.git
)

try_clone() { # try_clone <url> <dir> <branch-or-empty>
    local url=$1 dir=$2 branch=$3
    rm -rf "$dir"
    if [[ -n "$branch" ]] && timeout 60 git ls-remote --exit-code --heads "$url" "$branch" >/dev/null 2>&1; then
        timeout 600 git clone --depth 1 -b "$branch" "$url" "$dir"
    else
        timeout 600 git clone --depth 1 "$url" "$dir"
    fi
}

clone() { # clone <url> <dir> [branch]
    local url=$1 dir=$2 branch=${3:-}
    local urls=("$url"); [[ -n "${MIRROR[$url]:-}" ]] && urls+=("${MIRROR[$url]}")
    for attempt in 1 2 3; do
        for u in "${urls[@]}"; do
            try_clone "$u" "$dir" "$branch" && { echo "cloned $dir from $u"; return 0; }
            echo "clone of $u failed (attempt $attempt)"
        done
        sleep $((attempt * 15))
    done
    # Last resort: snapshot kept in this repo's vendor/<dir> branch
    # (refreshed weekly by .github/workflows/refresh-vendor.yml).
    if try_clone "$VENDOR_REPO" "$dir" "vendor/$dir" && \
       git -C "$dir" rev-parse --abbrev-ref HEAD | grep -qx "vendor/$dir"; then
        echo "WARNING: upstream unavailable, using vendored snapshot for $dir: $(git -C "$dir" log -1 --format=%s)"
        return 0
    fi
    return 1
}

build() { # build <dir> [extra cmake args...]
    local dir=$1; shift
    cmake -S "$dir" -B "$dir/build" -DCMAKE_INSTALL_PREFIX=/usr \
        -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF "$@"
    cmake --build "$dir/build" --parallel "$(nproc)"
    cmake --install "$dir/build"                       # into builder /usr
    DESTDIR="$OUT" cmake --install "$dir/build"        # into final payload
    mkdir -p "$OUT/usr/share/bazzite-vista"
    cat "$dir/build/install_manifest.txt" >> "$OUT/usr/share/bazzite-vista/files.txt"
    echo "== $(basename "$dir") installed $(wc -l < "$dir/build/install_manifest.txt") files"
}

cd "$SRC"

# Order matches upstream install.sh: patched libplasma first.
clone https://gitgud.io/aeroshell/libplasma.git             libplasma        "$VTP_BRANCH"
build libplasma

clone https://gitgud.io/aeroshell/uac-polkit-agent.git      uac-polkit-agent "$VTP_BRANCH"
build uac-polkit-agent -DCMAKE_INSTALL_LIBEXECDIR=libexec/kf6

clone https://gitgud.io/aeroshell/smod.git                  smod             "$VTP_BRANCH"
python3 /ctx/patches/smod-fractional-title.py smod
build smod

clone https://gitgud.io/aeroshell/aeroshell-workspace.git   aeroshell-workspace "$VTP_BRANCH"
build aeroshell-workspace

clone https://gitgud.io/aeroshell/aeroshell-kwin-components.git aeroshell-kwin-components "$VTP_BRANCH"
build aeroshell-kwin-components -DKWIN_BUILD_WAYLAND=ON

# Optional: SDDM theme settings page. Bazzite uses Plasma Login Manager, not
# SDDM, so a gitgud outage here shouldn't fail the whole image.
if clone https://gitgud.io/aeroshell/aeroshell-sddm-kcm.git aeroshell-sddm-kcm "$VTP_BRANCH"; then
    build aeroshell-sddm-kcm
else
    echo "WARNING: skipping aeroshell-sddm-kcm (upstream unavailable)"
fi

clone https://gitgud.io/aeroshell/vtp/vistathemeplasma-icons.git  vistathemeplasma-icons
build vistathemeplasma-icons

clone https://gitgud.io/aeroshell/vtp/vistathemeplasma-sounds.git vistathemeplasma-sounds
build vistathemeplasma-sounds

clone https://gitgud.io/catpswin56/wmp-toolbar-plasmoid.git wmp-toolbar-plasmoid
build wmp-toolbar-plasmoid

clone https://gitgud.io/catpswin56/vistathemeplasma.git     vistathemeplasma "$VTP_BRANCH"
build vistathemeplasma -DCMAKE_INSTALL_LIBEXECDIR=libexec

# Vista Sidebar gadgets
clone https://gitgud.io/catpswin56/win-gadgets.git          win-gadgets
build win-gadgets

# KWin plugins must run against the exact kwin build they were compiled
# with; dnf may have pulled a newer kwin release in here alongside kwin-devel.
rpm -q --qf '%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n' kwin kwin-common kwin-libs \
    > "$OUT/usr/share/bazzite-vista/kwin-build.txt"

# Anything that landed in /usr/local would vanish on an ostree system
# (/usr/local -> /var/usrlocal). Fold it into /usr.
if [[ -d "$OUT/usr/local" ]]; then
    cp -a "$OUT/usr/local/." "$OUT/usr/"
    rm -rf "$OUT/usr/local"
fi
# /var content is not updated by bootc deployments; drop it from the payload.
rm -rf "$OUT/var"

# Record exactly what was built for reference inside the image.
mkdir -p "$OUT/usr/share/bazzite-vista"
for d in "$SRC"/*/; do
    printf '%s %s\n' "$(basename "$d")" "$(git -C "$d" rev-parse --short HEAD)"
done > "$OUT/usr/share/bazzite-vista/components.txt"
cat "$OUT/usr/share/bazzite-vista/components.txt"
