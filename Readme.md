# Notepad2-mod

> *A modified version (fork) of Notepad2 based on Kai Liu's and other people's patches.*

[![Build status](https://img.shields.io/appveyor/ci/XhmikosR/notepad2-mod/master.svg)](https://ci.appveyor.com/project/XhmikosR/notepad2-mod/branch/master)
[![Coverity Scan Build Status](https://img.shields.io/coverity/scan/1113.svg)](https://scan.coverity.com/projects/1113)

## Changes compared to the official Notepad2:

* Code folding
* Support for bookmarks
* Option to mark all occurrences of a word
* Word auto-completion
* Syntax highlighting support for AutoHotkey, AutoIt3, AviSynth, Bash, CMake, CoffeeScript,
  Inno Setup, LaTeX, Lua, Markdown, NSIS, Ruby, Tcl, YAML and VHDL scripts
* Additional Lexilla syntax schemes: Maxima, Stata, SAS, Nim, CIL Assembly, X12 EDI,
  DataFlex, Hollywood, Raku, F#, Julia, AsciiDoc, GDScript, TOML, Troff/Manpage,
  Dart, Zig, Nix, SINEX and ANSI Escape Sequences
* Improved support for NFO ANSI art
* Support for replacing Windows Notepad using a clean, unintrusive registry-based method
* Other various minor changes and tweaks
* UTF-8 without a BOM is the default encoding

## Supported Operating Systems:

* Windows 7 SP1, 8, 8.1, 10 and 11, both 32-bit and 64-bit

## [Screenshots](https://xhmikosr.github.io/notepad2-mod/screenshots)

## Notes:

* If you find any bugs or have any suggestions for the implemented lexers (and **not** only)
  feel free to **provide patches/pull requests**. Without patches or pull requests chances are
  that nothing will be fixed/implemented.
* I'm not interested in any **localization** of Notepad2.

## Contributors:

* [Kai Liu](http://code.kliu.org/misc/notepad2/)
* [RL Vision](http://www.rlvision.com/notepad2/about.asp)
* Aleksandar Lekov
* Bruno Barbieri
* Everyone else on [GitHub](https://github.com/XhmikosR/notepad2-mod/graphs/contributors)

## More information:

* [Official Notepad2 website](http://www.flos-freeware.ch/notepad2.html)
* [Code folding usage guide](https://github.com/XhmikosR/notepad2-mod/wiki/Code-Folding-Usage)

## Changed keyboard shortcuts compared to Notepad2:

* <kbd>Ctrl+Alt+F2</kbd>       Expand selection to next match.
* <kbd>Ctrl+Alt+Shift+F2</kbd> Expand selection to previous match.
* <kbd>Ctrl+Shift+Enter</kbd>  New line with toggled auto indent option.

Notepad2-mod is built with Visual Studio 2026 using the v143 platform toolset (MSVC 19.44.35207).
It uses the Windows 11 SDK 10.0.26100.0 and targets Windows 7 SP1 or later.
The editing component is Scintilla 5.6.9 with Lexilla 5.5.5 lexers.
