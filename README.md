# Cinder OS Update Overlay (`v0.8.0-rc1`)

Clean, tag-released overlay repository for **Cinder OS** (`https://github.com/tmarks-ux/cinder-update-repo`).

## Layout

- `overlay/etc/sddm.conf.d/10-cinder.conf` — Native Wayland SDDM config (`DisplayServer=wayland`, `kwin_wayland` compositor, `Current=cinder`).
- `overlay/usr/share/sddm/themes/cinder/` — `Main.qml`, `background.jpg`, `metadata.desktop`, `theme.conf`.
- `overlay/usr/local/bin/cinder-post-install` — Enables `NetworkManager.service` & `sddm.service` and pins `default.target -> graphical.target` (with `ln -sf` fallback).
- `overlay/usr/local/bin/cinder-update` — Release updater with `SHA256SUMS` + `manifest.json` verification, `/var/lib/cinder-update/prev` rollback backup, `bash -n` validation, and `case`-based Plymouth/theme post-apply checks.
- `.github/workflows/release.yml` — Tag-triggered (`v*`) workflow publishing `update.tar.zst`, `manifest.json`, and `SHA256SUMS`.

## Usage on Cinder OS

```bash
cinder-update --version
cinder-update --check
sudo cinder-update
sudo cinder-update --rollback
```
