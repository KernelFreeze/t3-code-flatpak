# T3 Code Flatpak

Community Flatpak for [T3 Code](https://t3.codes), the desktop app for coding agents, packaged as `com.t3tools.t3code`.

The manifest takes the official `.deb` from the [upstream releases](https://github.com/pingdotgg/t3code/releases) for x86_64 or aarch64 and runs it on `org.electronjs.Electron2.BaseApp//26.08`, with zypak in place of Chromium's SUID sandbox. The runtime has no git, so the manifest builds it from source.

## Build and install

```bash
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub org.flatpak.Builder
./build.sh
```

`build.sh` builds into `builddir/`, exports to `repo/` and installs the result for the current user. Extra arguments go to `flatpak-builder`. To create a bundle afterwards:

```bash
flatpak build-bundle --runtime-repo=https://flathub.org/repo/flathub.flatpakrepo \
  repo t3code.flatpak com.t3tools.t3code
```

## Usage

```bash
flatpak run com.t3tools.t3code
```

The desktop entry handles `t3code://` links.

### Agents

T3 Code does not include any agent. Install and sign in to at least one, as described in the [provider setup guide](https://github.com/pingdotgg/t3code/blob/main/docs/user/install.md#providers).

The app has access to your home directory, and agents run inside the sandbox. An agent works without extra setup when its executable is under your home directory and does not depend on host programs missing from the runtime. The Claude Code native installer (`~/.local/bin/claude`) and the standalone Codex binary meet both conditions. CLIs installed with npm need `node` on the `PATH`; a Node.js installed by a version manager under your home directory works, a system-wide one does not.

T3 Code reads `PATH` from a login shell. If your login shell is not installed in the runtime (zsh and fish are not), the wrapper uses the runtime's bash, which reads `~/.bash_profile` and `~/.bashrc`. Add the directories of your agents there, or set the executable path of each provider in **Settings**.

To run an agent installed on the host, point its executable path at a script that calls it through `flatpak-spawn`:

```bash
#!/bin/sh
exec flatpak-spawn --host codex "$@"
```

The manifest grants `--talk-name=org.freedesktop.Flatpak` for this. It lets the app run any command outside the sandbox. To remove it:

```bash
flatpak override --user --no-talk-name=org.freedesktop.Flatpak com.t3tools.t3code
```

### Data

The server keeps its data in `~/.t3`, the same directory a native install uses, so both see the same threads and settings. Set `T3CODE_HOME` to keep them separate:

```bash
flatpak override --user --env=T3CODE_HOME=/path/to/t3-home com.t3tools.t3code
```

Projects outside your home directory need an explicit permission:

```bash
flatpak override --user --filesystem=/path/to/projects com.t3tools.t3code
```

### Launch options

Add Electron or Chromium flags to `~/.var/app/com.t3tools.t3code/config/t3code-flags.conf`, one per line. Empty lines and lines that start with `#` are ignored.

```conf
# Disable GPU acceleration
--disable-gpu
```

### Telemetry

The manifest sets `T3CODE_TELEMETRY_ENABLED=false`, `T3CODE_OTEL_SDK_DISABLED=true` and `DO_NOT_TRACK=1`, which turn off T3 Code's product analytics and OpenTelemetry export. To send telemetry again, unset them:

```bash
flatpak override --user --unset-env=T3CODE_TELEMETRY_ENABLED --unset-env=T3CODE_OTEL_SDK_DISABLED --unset-env=DO_NOT_TRACK com.t3tools.t3code
```

### Differences from the native app

- Updates come from Flatpak. The built-in updater is disabled.
- The background service in **Settings** needs systemd user services on the host and does not work from the sandbox.
- On first launch the app may add a `t3` link to `~/.local/bin`. The launcher behind it starts `/app/t3code/t3code`, a path that only exists inside the sandbox, so the command fails in a host terminal. Remove it with **Remove** next to **t3 command** in **Settings → About** and use the [command line installer](https://github.com/pingdotgg/t3code#command-line) on the host.

## Updates

A [scheduled workflow](.github/workflows/update.yml) runs [flatpak-external-data-checker](https://github.com/flathub/flatpak-external-data-checker) twice a day. When T3 Code or git publish a release, it updates the manifest, adds an AppStream release entry for new T3 Code versions, and commits and pushes the change to the default branch.

## Licenses

Packaging files are MIT and the AppStream metadata is CC0-1.0. T3 Code is [MIT](https://github.com/pingdotgg/t3code/blob/main/LICENSE) and git is GPL-2.0-only.
