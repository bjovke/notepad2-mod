This version of Notepad2 has been modified from Florian Balmer's original
version using patches by Kai Liu and others.

This build is compiled solely with Visual Studio 2026
(v143 platform toolset, MSVC 19.44.35207).
It uses the Windows 11 SDK 10.0.26100.0 and targets Windows 7 SP1 or later.
It uses Scintilla 5.6.9 and Lexilla 5.5.5, with the custom AutoHotkey lexer retained.

Notable changes:
* Code folding
* Support for bookmarks
* Option to mark all occurrences of a word
* Word auto-completion
* Syntax highlighting support for AutoHotkey, AutoIt3, AviSynth, Bash,
  CMake, CoffeeScript, Inno Setup, LaTeX, Lua, Markdown, NSIS, Ruby, Tcl, YAML and VHDL scripts
* Improved support for NFO ANSI art
* Support for replacing Windows Notepad using a clean, unintrusive registry-based method
* Other various minor changes and tweaks
* UTF-8 without a BOM is the default encoding
* Added Lexilla syntax schemes for Maxima, Stata, SAS, Nim, CIL Assembly, X12 EDI,
  DataFlex, Hollywood, Raku, F#, Julia, AsciiDoc, GDScript, TOML, Troff/Manpage,
  Dart, Zig, Nix, SINEX and ANSI Escape Sequences

Supported Operating Systems:
* Windows 7 SP1, 8, 8.1, 10 and 11, both 32-bit and 64-bit

Contributors:
* Kai Liu
* RL Vision
* Aleksandar Lekov
* Bruno Barbieri
* Everyone else on GitHub: https://github.com/XhmikosR/notepad2-mod/graphs/contributors

More information:
* Source code and binaries:   https://github.com/XhmikosR/notepad2-mod
* Official Notepad2 website:  http://www.flos-freeware.ch/notepad2.html
* Code folding usage guide:   https://github.com/XhmikosR/notepad2-mod/wiki/Code-Folding-Usage
* Kai Liu's website:          http://code.kliu.org/misc/notepad2/
* Bookmark Edition website:   http://www.rlvision.com/notepad2/about.asp

Changed keyboard shortcuts compared to Notepad2:
Ctrl+Alt+F2         Expand selection to next match.
Ctrl+Alt+Shift+F2   Expand selection to previous match.
Ctrl+Shift+Enter    New line with toggled auto indent option.
