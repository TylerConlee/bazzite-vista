#!/usr/bin/env bash
# Final stage: runtime deps, PlymouthVista boot screen, signing policy.
set -ouex pipefail

# Repo-provided system files (signing key, policy fragment, docs)
cp -avf /ctx/system_files/. /

# ---------------------------------------------------------- runtime deps ---
dnf5 install -y --setopt=install_weak_deps=False --skip-unavailable \
    kvantum qt6-qtmultimedia qt6-qt5compat qt6-qtvirtualkeyboard qt6-qtsvg \
    plasma5support libksysguard kf6-kunitconversion kf6-kholidays \
    kf6-qqc2-desktop-style layer-shell-qt polkit-qt6-1 \
    plymouth-plugin-script plymouth-scripts ImageMagick

# Match kwin to the build the AeroShell KWin plugins were compiled against.
dnf5 install -y $(cat /usr/share/bazzite-vista/kwin-build.txt)
rpm -q kwin

# Fail the build if any compiled AeroShell binary/plugin has unresolved libs.
missing=$(sed 's|^/usr/local/|/usr/|' /usr/share/bazzite-vista/files.txt | sort -u | while read -r f; do
    [[ -f "$f" ]] || continue
    file -b "$f" | grep -q '^ELF' || continue
    ldd "$f" 2>/dev/null | grep 'not found' | sed "s|^|$f: |"
done)
if [[ -n "$missing" ]]; then
    echo "Unresolved libraries:"; echo "$missing"; exit 1
fi

# Desktop icon labels render through a Qt5Compat DropShadow layer that draws
# nothing on this NVIDIA/Wayland setup, hiding the labels entirely. Disable
# the layer; the delegate's own two-tone outline text still gives contrast.
DELEGATE=/usr/share/plasma/plasmoids/io.gitgud.catpswin56.desktopcontainment/contents/ui/FolderItemDelegate.qml
if grep -q 'layer.enabled: true' "$DELEGATE"; then
    sed -i '0,/layer.enabled: true/s//layer.enabled: false \/\/ bazzite-vista: DropShadow layer hides labels/' "$DELEGATE"
else
    echo "WARNING: desktop label layer patch no longer applies; check upstream FolderItemDelegate.qml"
fi

# VTP's first-run wizard tries to write the default (login screen) cursor to
# /usr/share/icons/default/index.theme, which is read-only at runtime. Bake it.
printf '[Icon Theme]\nInherits=vista-aero-drop\n' > /usr/share/icons/default/index.theme

# ---------------------------------------------------------- PlymouthVista ---
PV_SRC=/tmp/PlymouthVista
git clone --depth 1 https://github.com/furkrn/PlymouthVista.git "$PV_SRC"
cd "$PV_SRC"
bash ./compile.sh
chmod +x ./pv_conf.sh ./gen_blur.sh
# Vista mode, no runtime state services (they rewrite files under /usr,
# which is read-only on Bazzite), no hibernation hooks, no boot slowdown.
./pv_conf.sh -s UseLegacyBootScreen -v 1     -i PlymouthVista.script
./pv_conf.sh -s UseShadow           -v 0     -i PlymouthVista.script
./pv_conf.sh -s AuthuiStyle         -v vista -i PlymouthVista.script
./pv_conf.sh -s Pref                -v 0     -i PlymouthVista.script
./pv_conf.sh -s UseHibernation      -v 0     -i PlymouthVista.script || true
./pv_conf.sh -s BootSlowdown        -v 0     -i PlymouthVista.script || true
./pv_conf.sh -s DisableWall         -v 0     -i PlymouthVista.script || true
./pv_conf.sh -s OldPlymouthTheme    -v bgrt  -i PlymouthVista.script || true
./gen_blur.sh || true
install -Dm644 lucon_disable_anti_aliasing.conf /etc/fonts/conf.d/10-lucon_disable_anti_aliasing.conf
mkdir -p /usr/share/plymouth/themes/PlymouthVista
cp -a PlymouthVista.plymouth PlymouthVista.script images /usr/share/plymouth/themes/PlymouthVista/
cd /
rm -rf "$PV_SRC"

plymouth-set-default-theme PlymouthVista

# Rebuild the initramfs so the new Plymouth theme is in early boot.
KVER=$(find /usr/lib/modules -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort -V | tail -1)
export DRACUT_NO_XATTR=1
dracut --no-hostonly --kver "$KVER" --reproducible -v --add ostree -f "/usr/lib/modules/$KVER/initramfs.img"
chmod 0600 "/usr/lib/modules/$KVER/initramfs.img"

# ------------------------------------------------------- image signature ---
# Trust this image's own cosign key so `bootc upgrade` keeps verifying it.
POLICY=/etc/containers/policy.json
jq '.transports.docker["ghcr.io/tylerconlee/bazzite-vista"] = [{
      "type": "sigstoreSigned",
      "keyPath": "/etc/pki/containers/bazzite-vista.pub",
      "signedIdentity": {"type": "matchRepository"}
    }]' "$POLICY" > /tmp/policy.json
mv /tmp/policy.json "$POLICY"
cat > /etc/containers/registries.d/bazzite-vista.yaml <<'EOF'
docker:
  ghcr.io/tylerconlee/bazzite-vista:
    use-sigstore-attachments: true
EOF

