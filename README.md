# Vesper

Vesper is a native Linux desktop shell project, built for CachyOS first.

The first milestone is a usable, polished desktop application that can run on an existing Linux session. It is **not yet a replacement Wayland compositor** and will not replace KDE until the compositor, session management, recovery path, and daily-use applications are mature.

## Current status

**Early foundation — not daily-driver ready yet.**

The initial implementation targets Qt 6 / Qt Quick and focuses on:
- A consistent dark, blue-grey desktop surface
- A responsive top panel and application launcher
- A workspace for opening and managing Vesper app windows
- Safe launching of installed host applications as an initial compatibility layer
- A build and test path suitable for CachyOS / Arch Linux

## Build (CachyOS / Arch)

Install the build dependencies:

```sh
sudo pacman -S --needed git cmake ninja base-devel qt6-base qt6-declarative qt6-wayland
```

Build:

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

Run:

```sh
./build/vesper
```

## Safety while developing

Keep your existing desktop environment installed. Do not configure Vesper as your login session or remove KDE. Until Vesper has a tested session manager, compositor, and recovery path, run it as an application inside your current session.

## Project direction

See [ROADMAP.md](ROADMAP.md) for the staged plan and [CONTRIBUTING.md](CONTRIBUTING.md) for development rules.
