# RemoteDesk — macOS download mirror

Public download mirror + one-line installer for the **RemoteDesk** host agent
(source: `josephkerolos/remotedesk`, built by its CI). This repo only hosts the
prebuilt macOS `RemoteDesk.app` (release assets) and the installer script.

## Install (one line)

Get a pairing code from your RemoteDesk dashboard, then:

```bash
curl -fsSL https://raw.githubusercontent.com/R-X0/remotedesk-mac/main/install.sh | RD_CODE=<PAIRING_CODE> bash
```

That installs ffmpeg (if needed), drops `RemoteDesk.app` into `~/Applications`,
enrolls, prompts for **Screen Recording** + **Accessibility**, and installs the
background LaunchAgent — all in one shot.

The universal (Apple Silicon + Intel) binary is the `RemoteDesk-app.zip` asset on
the [latest release](https://github.com/R-X0/remotedesk-mac/releases/latest).
