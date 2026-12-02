# OpenConn

Native Qt Quick frontend for the OpenConnect SSL VPN client, packaged as an
[Omarchy](https://omarchy.org/) plugin. It adds a live VPN status widget to the
Omarchy bar and a full-featured GUI for managing connections.

## Omarchy plugin (bar widget)

The plugin ships as `bar-widget` (`zzhang.openconn`) and places a shield
indicator in the right section of the bar:

- `🛡 VPN: <ip>` in emerald green when a tunnel is up, showing the IPv4 address
  assigned to `tun0`.
- `🛡 VPN: Off` in dim slate when there is no tunnel.
- Clicking the widget launches (or focuses) the OpenConn application.

Status is read by polling `ip -j -4 addr show tun0` every 2.5 seconds. The
widget makes no network requests of its own and writes no Omarchy or Hyprland
configuration.

### Requirements

| Dependency | Source |
|---|---|
| Omarchy with Quickshell support | Omarchy |
| Qt >= 6.12 | Omarchy |
| `openconnect` (`openconnect` package) | Arch extra repo |
| Qt 6 build tools: `qt6-base`, `qt6-declarative` | Arch extra repo |

Install the Arch packages listed above through your normal package manager if
they are missing. The table is the complete set; the plugin itself installs
nothing.

### Install

```bash
omarchy plugin add https://github.com/zzhang1979/openconn.git --enable
```

The plugin adds the bar widget only. To use the click target and the full GUI,
build and install the application into your user profile:

```bash
./bin/build
./bin/install
```

`bin/install` copies `openconn` into `~/.local/bin` and registers a desktop
entry and icon under `~/.local/share`. It runs entirely as your user and needs
no elevated permissions.

### Remove

```bash
omarchy plugin remove zzhang.openconn
```

To also remove the desktop application installed by `bin/install`:

```bash
rm -f ~/.local/bin/openconn \
      ~/.local/share/applications/openconn.desktop \
      ~/.local/share/icons/hicolor/scalable/apps/openconn.svg
```

## macOS Support

OpenConn also runs natively on macOS as a standalone desktop application (`OpenConn.app`). *(The Omarchy bar widget is Linux-only.)*

### Requirements (macOS)

Install `openconnect` and Qt 6 via Homebrew:

```bash
brew install openconnect qt
```

### Build & Install (macOS)

```bash
./bin/test    # run the test suite
./bin/build   # outputs build/openconn.app
./bin/install # installs to ~/Applications/OpenConn.app
```

Launch with `open build/openconn.app` or `open ~/Applications/OpenConn.app`.

### Elevation & Passwordless Setup (macOS)

When establishing a `utun` tunnel, OpenConn elevates via `sudo -A` using a native macOS administrator password dialog. To allow 1-click connection without a password prompt, add a `/etc/sudoers.d/openconnect` rule (also shown in the app's **Policy Info** dialog):

```bash
sudo visudo -f /etc/sudoers.d/openconnect
```

```sudoers
%admin ALL=(ALL) NOPASSWD: /opt/homebrew/bin/openconnect
```

*(Use `/usr/local/bin/openconnect` on Intel Macs.)*

## Application highlights

- Multi-profile management with local credential persistence
- Two-phase connection flow (unprivileged auth, then elevated tunnel setup)
- Interactive console input for 2FA/OTP prompts
- Automatic SSL server fingerprint retrieval
- Wayland, X11, and macOS (`utun`) support

## Credentials and privileges

- Profiles store server addresses, protocols (Cisco AnyConnect, GlobalProtect,
  Pulse, Fortinet, and others), usernames, passwords, and 2FA settings locally
  in `~/.config/openconn/profiles.json` with strict `0600` permissions.
- **Session Cookie Isolation**: VPN session cookies are passed to elevated processes
  via `--cookie-on-stdin` rather than command-line arguments, preventing credentials
  from appearing in `ps` process trees or system authorization logs (`LOG_AUTHPRIV`).
- **Safe Certificate Pinning**: Self-signed or untrusted server certificate hashes
  are held in temporary memory and only pinned to the profile if explicitly accepted
  by the user. Aborted connections discard candidate pins without trusting them on retry.
- **Hardened Polkit Rule**: The optional passwordless helper rule strictly authorizes
  the standard system `/etc/vpnc/vpnc-script` and blocks arbitrary caller-selected scripts
  (`--script`, `--csd-wrapper`, `--trojan`) to prevent unprivileged root code execution.

## Build

```bash
./bin/build   # qmake6 + make, output in build/openconn
./bin/install # user-space install
./bin/test    # run the test suite
```

## License

[MIT](LICENSE)
