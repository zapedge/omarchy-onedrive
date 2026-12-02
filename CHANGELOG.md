# Changelog

## 0.2.0 (2026-12-02)

- Renamed: plugin name `omarchy-onedrive`, id `zapedge.omarchy-onedrive` (was `zapedge.onedrive`). Re-run `omarchy-onedrive setup` after moving so the unit points at the new folder.

## 0.1.1 (2026-12-02)

- `status` no longer claims "your own OAuth client": it says rclone's built-in Microsoft client is used.

## 0.1.0 (2026-12-02)

- First release: OneDrive version of Drive for Google 0.4.0 (gusthx). Same widget and CLI, OneDrive icon, `onedrive` rclone remote, `rclone-onedrive` user unit mounting `~/OneDrive`. No own-OAuth-client step: rclone's Microsoft client is used.
