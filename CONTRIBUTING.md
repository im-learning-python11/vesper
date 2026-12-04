# Contributing to Vesper

Thanks for helping build Vesper.

## Development rules

- Target CachyOS / Arch Linux first, but keep the code portable across mainstream Linux distributions where practical.
- Keep the current implementation as a normal application until a separately tested compositor and session exist.
- Never ask users to remove their current desktop or replace their login session during development.
- Prefer Qt 6 / Qt Quick for the shell interface.
- Keep application launching explicit and avoid passing untrusted strings to a shell.
- Do not add telemetry, analytics, or background network calls without a clear opt-in and documentation.
- Keep builds reproducible and document dependencies.
- Test on real hardware before describing a feature as stable.

## Before submitting

Run:

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

Describe what changed, how it was tested, and any known limitations.
