# Copilot instructions

- Build with Visual Studio 2026, v143/MSVC 14.44.35207, and C++17.
- Use Windows 11 SDK `10.0.26100.0` and keep the minimum supported OS at Windows 7 SP1.
- Use incremental builds while fixing code:
  - `build_vs2026.bat Build x64 Release`
  - `build_vs2026.bat Build x86 Release`
- Do not use full `Rebuild` commands during iteration. Use exactly one final verification:
  - `build_vs2026.bat Rebuild All Release`
- Keep Scintilla 5.6.9 and Lexilla 5.5.5 as static libraries.
- Preserve the custom AutoHotkey lexer in `lexilla\lexers\LexAHK.cxx`.
- The repository default branch is `master`.
- If instructed to bump the version without specifying a level, use `bump_version.bat patch`.
- Use `bump_version.bat major`, `bump_version.bat minor`, or `bump_version.bat patch` only when that level is explicitly requested.
- Minor bumps reset patch to `0`; major bumps reset minor and patch to `0`.
