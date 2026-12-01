# Agent instructions

## Build environment

- Build Notepad2 with Visual Studio 2026 Community using the v143 platform toolset (MSVC 14.44.35207) and C++17.
- Use the Windows 11 SDK `10.0.26100.0` for the app and static libraries.
- Target Windows 7 SP1 as the minimum: `_WIN32_WINNT=0x0601`, `WINVER=0x0601`, `NTDDI_VERSION=0x06010000`, linker minimum `6.01`, and installer `MinVersion=6.1sp1`.
- Use `build\build_vs2026.bat` from the repository. It detects Visual Studio 2026 with `vswhere`.
- During implementation and debugging, use incremental builds:
  - `build_vs2026.bat Build x64 Release`
  - `build_vs2026.bat Build x86 Release`
- Do not use `Rebuild` repeatedly while iterating. The single final verification build is:
  - `build_vs2026.bat Rebuild All Release`
- The final Release outputs are `bin\VS2026\Release_x86\Notepad2.exe` and `bin\VS2026\Release_x64\Notepad2.exe`.

## Version bumps

- Use `bump_version.bat patch` when instructed to bump the version without specifying major, minor, or patch.
- Use `bump_version.bat major`, `bump_version.bat minor`, or `bump_version.bat patch` explicitly only when that level is requested.
- A minor bump increments the minor value and resets the patch value to `0`.
- A major bump increments the major value and resets both minor and patch to `0`.
- Patch bumps increment only the patch value.

## Scintilla and Lexilla

- Scintilla is vendored at `scintilla\` and must remain Scintilla 5.6.9.
- Lexilla is vendored at `lexilla\` and must remain Lexilla 5.5.5.
- Both libraries are static v143/C++17 projects linked into the Notepad2 solution.
- Preserve the custom AutoHotkey lexer at `lexilla\lexers\LexAHK.cxx`.
- When changing lexer integration, use `CreateLexer`/`SCI_SETILEXER` for Lexilla and verify the full configured lexer set.

## Git

- The repository default branch is `master`; there is no `main` branch.
- Use an imperative commit subject of 72 characters or fewer and include the Copilot co-author trailer.
