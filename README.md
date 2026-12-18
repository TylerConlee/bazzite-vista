# bazzite-vista

A personal [bootc](https://github.com/bootc-dev/bootc) image: **Bazzite DX (NVIDIA)** with a Windows Vista desktop baked in.

| Component | Source |
|---|---|
| Base | `ghcr.io/ublue-os/bazzite-dx-nvidia:stable` |
| Vista shell, taskbar, start orb, sidebar, SMOD decorations, Aero glass effects, UAC prompt, icons, sounds | [VistaThemePlasma](https://gitgud.io/catpswin56/vistathemeplasma) (`Plasma/6.8`) and its [AeroShell](https://gitgud.io/aeroshell) dependencies, compiled from source against the base image's Plasma |
| Sidebar gadgets (clock, weather, CPU, notes, RSS, slideshow) | [win-gadgets](https://gitgud.io/catpswin56/win-gadgets) |
| Vista boot screen | [PlymouthVista](https://github.com/furkrn/PlymouthVista) (Vista mode) |

VistaThemePlasma replaces the stock `libplasma` and installs into `/usr`, which is read-only on Bazzite. Building it into the image means it is rebuilt automatically every time Bazzite updates, instead of breaking after an upgrade.

The image is rebuilt daily by GitHub Actions and signed with the key in `cosign.pub`. The list of upstream commits in each build is at `/usr/share/bazzite-vista/components.txt` inside the image.

## Switching to this image

First switch (the host doesn't trust this key yet, so it's unverified once):

```bash
rpm-ostree rebase ostree-unverified-registry:ghcr.io/tylerconlee/bazzite-vista:latest
systemctl reboot
```

Then move to the signed ref, so future updates are signature-checked:

```bash
rpm-ostree rebase ostree-image-signed:docker://ghcr.io/tylerconlee/bazzite-vista:latest
systemctl reboot
```

After logging in, choose the **VistaThemePlasma** session at the login screen (or apply the VistaThemePlasma global theme in System Settings).

## Going back

```bash
rpm-ostree rebase ostree-image-signed:docker://ghcr.io/ublue-os/bazzite-dx-nvidia:stable
systemctl reboot
```

Or pick the previous deployment from the boot menu; `rpm-ostree rollback` works too.

## Not included

- **Segoe UI / Lucida Console fonts**: Microsoft fonts can't be redistributed. Copy `segoeui*.ttf` and `lucon.ttf` from a Windows Vista/7 install into `~/.local/share/fonts` and run `fc-cache -f`.
- **GTK theming**: upstream recommends [Windows 7 Better](https://gitgud.io/Gamer95875/Windows-7-Better).
