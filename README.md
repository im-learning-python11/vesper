# Vesper

Vesper is a native Linux desktop-shell project, built for CachyOS first.

The current milestone is a polished desktop application that runs inside an existing Linux session. It is **not yet a replacement Wayland compositor or a daily-driver desktop environment**. KDE must remain installed as the working desktop and recovery option while Vesper is developed.

## Current status

**Early prototype — build and runtime testing still required.**

The first Qt 6 / Qt Quick implementation includes:
- A dark blue-grey desktop surface
- A top panel with a live clock and status indicator
- A searchable application launcher
- A bottom dock
- Launch buttons for common installed Linux applications

For now, launched applications run as normal host applications in the existing desktop session. Vesper does not yet manage their windows.

## Build on CachyOS / Arch Linux

Install dependencies:

```sh
sudo pacman -S --needed git cmake ninja base-devel qt6-base qt6-declarative qt6-wayland
```

Clone and build:

```sh
git clone https://github.com/im-learning-python11/vesper.git
cd vesper
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

Run:

```sh
./build/vesper
```

The launcher currently has shortcuts for Dolphin, Konsole, the default browser, System Settings, and VSCodium. Missing applications are reported in the launcher rather than crashing Vesper.

## Important

Do not remove KDE, replace your login session, or rely on Vesper for essential work yet. Keep using it as an application until the compositor, window management, hardware controls, session handling, and recovery path are implemented and tested.

## Roadmap

See [ROADMAP.md](ROADMAP.md) for the staged plan and [CONTRIBUTING.md](CONTRIBUTING.md) for development rules.
