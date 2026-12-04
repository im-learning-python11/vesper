# Vesper roadmap

Vesper is being built in stages. The existing CachyOS desktop remains the recovery environment until the later stages are genuinely stable.

## Stage 0 — Application shell (current)
- [x] Native Qt 6 application foundation
- [x] Desktop surface, top panel, dock, launcher
- [x] Launch a small allowlist of installed Linux applications
- [ ] Build and run on a clean CachyOS installation
- [ ] Keyboard navigation, focus states, accessibility and scaling pass
- [ ] Settings persistence and graceful error reporting

## Stage 1 — Daily-use shell
- [ ] Real installed-app discovery from XDG desktop entries
- [ ] Search, favourites, pinned apps and recent apps
- [ ] Configurable panel, dock and workspace
- [ ] Notifications and system status integration
- [ ] File picker and file manager integration
- [ ] Audio, network, Bluetooth, display, power and session controls
- [ ] Reliable settings storage and migration
- [ ] Automated tests and crash reporting that respects user privacy

## Stage 2 — Window and workspace management
- [ ] Proper application-window inventory and activation
- [ ] Multiple workspaces
- [ ] Move, resize, minimize, maximize and restore windows
- [ ] Consistent shortcuts and task switching
- [ ] Wayland-first integration, with X11 compatibility where practical

## Stage 3 — Vesper session
- [ ] A separately selectable Wayland compositor/session
- [ ] Login manager integration only after recovery testing
- [ ] Lock screen, logout, restart and shutdown flows
- [ ] Accessibility and input-method support
- [ ] Hardware testing on the target laptop
- [ ] Documented fallback to the existing desktop

## Stage 4 — Release engineering
- [ ] Reproducible release builds with GitHub Actions
- [ ] Signed release artifacts and published checksums
- [ ] Update checker and staged, rollback-capable updater
- [ ] Versioned configuration migrations
- [ ] Release notes and a documented support policy

## Daily-driver gate

Vesper should not replace the existing desktop session until core hardware controls, app launching, window management, notifications, lock/unlock, suspend/resume, multi-monitor behaviour, accessibility, and recovery have all been tested repeatedly on real hardware.
