# omarchy-onedrive

Your Microsoft OneDrive on [Omarchy](https://omarchy.org): an `rclone` mount at `~/OneDrive`
that survives reboots, a `doctor` that tells you what is wrong, and a bar widget to watch it.

This is a fork of [**Drive for Google**](https://github.com/gusthanks/omarchy-gdrive) by
Gustavo Costa (gusthx). The widget and the CLI are the same; the Google specific provider
module was replaced by a OneDrive one, and the bar shows the OneDrive icon.

Not affiliated with Microsoft. OneDrive is a trademark of Microsoft Corporation.

<p align="center">
  <img src="docs/panel.png" alt="The popup: mounted, local cache, three files waiting to upload, OneDrive storage, actions" width="48%" />
  <img src="docs/panel-error.png" alt="The popup with a problem: the login expired, last error shown" width="48%" />
</p>
<p align="center">
  <img src="docs/bar.png" alt="Bar pill: OneDrive icon with three uploads pending" width="40%" />
</p>
<p align="center"><sub>Screenshots use mock data from the dev harness (<code>dev/run.sh docs</code>), not a real account.</sub></p>

## What you get

- **`omarchy-onedrive setup`**: one guided, idempotent command. Installs `rclone`, `fuse3` and
  `jq` if missing (asks first), creates or reuses the rclone remote `onedrive`, signs you in to
  Microsoft in the browser, writes a systemd *user* unit with VFS-cache defaults, mounts
  `~/OneDrive` and adds it to the file manager sidebar.
- **No OAuth client to create.** Unlike Google Drive, rclone's built-in Microsoft client works
  fine for OneDrive, so there is no Cloud Console step.
- **`omarchy-onedrive doctor`**: tools, config permissions, remote, network, token, unit, mount,
  cache, pending uploads, bookmark, with the command to fix each problem (`--fix` applies the
  safe ones).
- **`status`, `start`, `stop`, `restart`, `reconnect`, `logs`, `quota`, `open`, `remove`**, and
  `status --json` for machines.
- **Bar widget**: state icon (mounted / paused / problem), pending-upload badge, popup with
  cache usage, OneDrive quota, pause/resume switch, logs and doctor buttons. Follows the
  Omarchy theme live. Click opens `~/OneDrive`.

## Install

```bash
omarchy plugin add https://github.com/zapedge/omarchy-onedrive.git --enable
~/.config/omarchy/plugins/zapedge.omarchy-onedrive/bin/omarchy-onedrive setup
```

`setup` links the CLI into `~/.local/bin`, so from then on it is just `omarchy-onedrive …`.

Coming from `onedriver`? Stop it first (`systemctl --user disable --now onedriver@…`) so
`~/OneDrive` is free for the rclone mount.

## The mount

The unit (`~/.config/systemd/user/rclone-onedrive.service`) runs `rclone mount` with
`--vfs-cache-mode full`, a cache capped at 10 % of the free space on the cache disk
(2–50 GiB; edit `--vfs-cache-max-size` to change it), `--vfs-cache-max-age 72h`,
`--dir-cache-time 72h` and `--poll-interval 1m`. It restarts on failure with a growing wait
(10 s up to 1 h). When Microsoft refuses the login, the mount turns itself off until
`omarchy-onedrive reconnect`.

## Privacy and security

No server of its own and no telemetry: your files go between your machine and Microsoft,
through rclone. The login token lives only in `~/.config/rclone/rclone.conf` (mode 600) and
is never put on a command line, logged, shown in `status --json` or in the widget.

## Development

See [AGENTS.md](AGENTS.md). In short: `dev/run.sh test`, `dev/run.sh check`,
`dev/run.sh docs` and `omarchy plugin validate .`, all without touching the running shell.

## Uninstall

```bash
omarchy-onedrive remove        # stops the mount, removes unit, bookmark, CLI link (asks about remote and cache)
omarchy plugin remove zapedge.omarchy-onedrive
```

Files on OneDrive are never touched.

## Credits

Based on [omarchy-gdrive](https://github.com/gusthanks/omarchy-gdrive) by Gustavo Costa
(gusthx), MIT licensed.

## License

MIT, see [LICENSE](LICENSE).
