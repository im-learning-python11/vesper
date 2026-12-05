# Vesper roadmap

Vesper is a native Linux application that hosts its own desktop-style environment. It is launched and closed like a normal app; it does not boot another kernel, create a VM, or replace the host desktop session.

## Stage 0 — Self-contained application shell
- [x] Hide the welcome action while the launcher is open
- [x] Read-only Linux host identity in the System app
- [x] Native Qt 6 application foundation
- [x] Windowed app launch (not forced fullscreen)
- [x] Desktop surface, top panel, clock, dock and app launcher
- [x] Built-in app windows rendered inside Vesper
- [x] Draggable and resizable in-app windows
- [x] Private Vesper application-data directory
- [x] Notes app with persistent storage
- [x] Basic Files, Settings and About apps
- [ ] Build and run on a clean CachyOS installation
- [ ] Keyboard navigation, focus states, accessibility and scaling pass
- [ ] Automated QML and application tests

## Stage 1 — Usable Vesper workspace
- [x] Browse folders and files inside the Vesper data directory
- [x] Create folders, rename items and delete files / empty folders
- [ ] Move and copy files
- [x] Notes autosave with atomic writes
- [ ] Multiple notes and search
- [x] Window minimize, maximize, restore and task switching
- [ ] Launcher search, favourites, pinned and recent apps
- [x] Persist appearance accent preference between launches
- [ ] Persist window layout and broader user preferences
- [ ] Notifications and an in-app status centre
- [ ] Import/export controls for user data

## Stage 2 — Vesper app platform
- [ ] Defined internal app API and app manifest format
- [ ] App registry and install/uninstall flow
- [ ] Per-app data directories and permissions
- [ ] Controlled file, clipboard and notification access
- [ ] Built-in browser and terminal integrations
- [ ] App crash isolation and recovery
- [ ] Versioned app settings and migration

## Stage 3 — OS-like experience
- [ ] Native host integration polish for Arch-based desktops
- [x] Qt Quick 3D runtime and separate 3D game windows
- [ ] Expand game worlds, controls, objectives and persistent progress
- [ ] First-run setup and Vesper user profile
- [ ] Lock screen and session-like app lifecycle
- [ ] Theme engine with importable visual themes
- [ ] Update checker and safe in-app updater
- [ ] Backup, restore and export of Vesper data
- [ ] Accessibility, input methods and multi-monitor testing

## Stage 4 — Release engineering
- [ ] Reproducible release builds with GitHub Actions
- [ ] Signed release artifacts and published checksums
- [ ] Automatic update checks with user approval
- [ ] Rollback-capable application updates
- [ ] Versioned configuration and data migrations
- [ ] Release notes and a documented support policy

## Safety and compatibility rules

- Vesper always runs as an ordinary user application.
- Vesper must not replace, disable or modify the host desktop session.
- Vesper data stays in its own application-data directory unless the user explicitly imports or exports files.
- Host integration must be opt-in and clearly explained.
- A failed Vesper launch or update must never prevent the user from accessing their normal desktop.
