# Vesper

Vesper is a native Linux application that provides its own desktop-style workspace. It runs **inside a normal application window** on your existing Linux desktop.

Vesper is not an ISO, a separate bootable operating system, a virtual machine, or a replacement desktop session. You launch it like any other app, use its own built-in interface and apps, then close it to return to your normal desktop.

## Current status

**Early application prototype — Vesper 0.7.0 is an early, actively developed application preview.**

The Qt 6 / Qt Quick application currently includes:
- A resizable application window (it does not take over your desktop session)
- A dark blue-grey workspace, top panel, clock and dock
- A searchable launcher for built-in Vesper apps
- A System app that reports the actual Linux distribution, kernel, CPU architecture and host name
- Draggable and resizable in-app windows with minimize, maximize and restore controls
- Dock task buttons for restoring and switching between open apps
- Vesper Arcade with Rune Grove (resource gathering), Vesper Siege (round-based objective strategy) and Vesper Wilds (fantasy gathering, crafting and trading)
- A built-in file manager for browsing Vesper's private folders, creating folders, renaming items and deleting files or empty folders
- A Vesper data directory with its own Documents, Downloads and Pictures folders
- A Notes app with automatic, atomic saves to Vesper's private application data directory
- Appearance settings whose accent colour is saved and restored between launches
- An About screen

Built-in Vesper apps run inside Vesper's window. They are not separate host desktop applications. Vesper's data is stored under the platform's standard per-user application-data location.

## First launch

Open the **Vesper** app from your applications menu, or run `./build/vesper` from the project directory. Open the launcher from the Vesper button in the top panel or the **Open Vesper** button on the welcome screen. The welcome action disappears as soon as the launcher opens. Choose an app from the launcher or dock. Close Vesper like any other desktop application to return to your normal desktop.

Vesper is still an early preview. The built-in games are small single-player prototypes, not full replacements for RuneScape, Rainbow Six Siege or Albion Online. Game progress currently resets when the app closes. The Files app only manages Vesper's private data folder; it does not browse your home directory.

## Build on CachyOS / Arch Linux

Install dependencies:

```sh
sudo pacman -S --needed git cmake ninja base-devel qt6-base qt6-declarative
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

To install it locally:

```sh
sudo cmake --install build
```

The desktop entry is installed to the standard applications menu location.

## Project direction

Vesper is an **OS-like application environment**: a dedicated workspace, internal app windows, built-in apps, app-specific data and eventually a controlled app runtime. It should feel coherent and self-contained without pretending to be a second kernel or a virtual machine.

The host desktop remains responsible for hardware, drivers, networking and the actual Linux session. Vesper must never disable or replace the user's existing desktop to run.

See [ROADMAP.md](ROADMAP.md) for the staged plan and [CONTRIBUTING.md](CONTRIBUTING.md) for development rules.
