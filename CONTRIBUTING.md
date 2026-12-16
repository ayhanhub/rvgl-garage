# Contributing to RVGL Garage

Thanks for your interest in improving RVGL Garage. Bug reports, translation fixes and code changes are welcome.

## Reporting bugs

Open an issue and tell us:

- What you expected to happen and what happened instead.
- The game mode (Time Trial or Practice), the car and the track.
- Your RVGL version and mod loader version.
- Any new `[ERROR]` lines in `modloader.log`.
- A screenshot if the problem is visible on screen.

## Changing code

1. Fork this repository.
2. Create a branch for your change: `git checkout -b my-change`.
3. Make your change in `mods/rvgl_garage.lua` or the other files under `mods/`.
4. Commit with a short message that says what and why.
5. Push your branch and open a pull request against `main`.

Please keep a pull request small and about one thing. Describe what you tested in the game.

## Code rules

- Keep the mod working in Time Trial and Practice. Do not show the panel in single race or multiplayer: extra information there can be used as a cheat.
- The panel must not draw over the pause menu, the loading screen or the countdown.
- Do not change the frontend car while a menu or the loading screen is open.
- New panel text must be added to all languages in `LOCALES` in `mods/rvgl_garage.lua`. Missing translations fall back to English.
- Keep the panel layout cache: the layout is rebuilt only when the car, color, language, speed unit or a panel setting changes.
- Do not add new files if a change to an existing file is enough.

## Translations

You do not need to write code to help with translations. Edit the texts in `LOCALES` in `mods/rvgl_garage.lua` for your language and open a pull request. Native speakers are especially welcome.

## License

By contributing, you agree that your changes are released under the MIT License in `LICENSE`.
