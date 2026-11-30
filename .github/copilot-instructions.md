# Copilot instructions

- Build with Visual Studio 2026, v145, and C++17.
- Use incremental builds while fixing code:
  - `build_vs2026.bat Build x64 Release`
  - `build_vs2026.bat Build x86 Release`
- Do not use full `Rebuild` commands during iteration. Use exactly one final verification:
  - `build_vs2026.bat Rebuild All Release`
- Keep Scintilla 5.6.9 and Lexilla 5.5.5 as static libraries.
- Preserve the custom AutoHotkey lexer in `lexilla\lexers\LexAHK.cxx`.
- The repository default branch is `master`.
- Use `bump_version.bat major`, `bump_version.bat minor`, or `bump_version.bat patch`.
- Minor bumps reset patch/build to `0`; major bumps reset minor and patch/build to `0`.
