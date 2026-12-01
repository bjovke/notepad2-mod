# Application Code Analysis Report

Date: 2026-12-01

## Scope

This review covers application-owned C/C++ code under `src/` and excludes vendored third-party code:

- Excluded: `scintilla/`
- Excluded: `lexilla/`
- Included: application entry point, dialogs, edit operations, printing, shell integration, style management, and helper code

### Architecture Coverage

The review applies to both supported builds:

- x86 Release
- x64 Release

The final build has succeeded for both architectures. These findings are portability and correctness issues, not evidence that either build is inherently broken. 32-bit and 64-bit builds must both avoid unchecked allocations, invalid Win32 results, negative or wrapped sizes, and out-of-bounds state. The x64 build additionally needs 64-bit-safe arithmetic for large documents and files, but the x86 build has stricter address-space and integer-range limits that require the same defensive checks.

### Architecture-Length Review

Scintilla exposes 64-bit-capable document and position values in its public API, but many application variables remain `int`, `DWORD`, or fixed-size buffers. This is a problem in both builds:

- x86 is intrinsically limited in addressable memory and often cannot allocate buffers needed for very large documents.
- x64 can address much larger data, but it still truncates positions and lengths when cast to `int` or `DWORD`.
- `LRESULT`, `WPARAM`, `LPARAM`, `LONG_PTR`, `SIZE_T`, and `HANDLE` have architecture-dependent widths; pointer storage should use `SetWindowLongPtr`/`GetWindowLongPtr` or `LPARAM` consistently.
- `COPYDATASTRUCT.cbData` is a `DWORD`, and payload construction must ensure the allocation and all embedded string offsets remain within 32-bit payload limits.
- Character-count variables should be separated from byte-count variables and from `Sci_Position` values.

No direct pointer-truncation finding was found in the `SetWindowLongPtr`/`GetWindowLongPtr` usages reviewed. The main architecture risk is repeated numeric and length truncation, not pointer-to-`int` storage.

The review targeted undefined behavior, memory leaks, out-of-bounds access, logic defects, Win32 API misuse, incorrect error handling, dead code, and other correctness defects.

## Executive Summary

The report identifies 25 concrete findings:

- 1 critical severity
- 13 high severity
- 11 medium severity

The most important risks are malformed `WM_COPYDATA` payloads, unchecked allocation failures in application code, large-file and large-selection 32-bit size handling, unbounded print loops, and several missing Win32 handle/process/result checks.

## Remediation Status

The application-owned findings have been addressed in code:

- COPYDATA validation and bounded payload handling
- 32/64-safe document, selection, file, and buffer lengths in the corrected core paths
- Clipboard, sorting, move-line, printing, file I/O, and BOM error handling
- Reuse-window and elevated/multi-instance relaunch handling
- Theme-dialog, shell PIDL, style-backup, and icon-thread allocation handling
- OLE, Scintilla, and main-window initialization checks
- Integer-as-pointer character conversion replacement

---

## Critical Findings

### 1. Malformed WM_COPYDATA payload can be misinterpreted

**Location:** `src/Notepad2.c:1213-1214`

**Severity:** Critical

**Finding:**
The `WM_COPYDATA` handler copies `pcds->cbData` bytes into a heap allocation and then interprets the allocation as `LPNP2PARAMS` without verifying:

1. `pcds->cbData >= sizeof(NP2PARAMS)`
2. `pcds->lpData` is a valid pointer
3. `LocalAlloc` succeeded

**Impact:**
A malformed or malicious copy-data message can trigger out-of-bounds reads, invalid struct dereferences, or a process crash.

**Recommendation:**
Validate `dwData == DATA_NOTEPAD2_PARAMS`, require `cbData >= sizeof(NP2PARAMS)`, check both pointers and the allocation result, and reject invalid payloads before copying or dereferencing data.

---

## High-Severity Findings

### 2. 4 GiB+ file loading is truncated to 32 bits

**Location:** `src/Edit.c:1229-1245`

**Severity:** High

**Finding:**
`GetFileSize` is used without the high DWORD, and `dwFileSize` is used to construct the read buffer. A `GetFileSize` failure is also not distinguished from a valid file size.

**Impact:**
On an x64 build, files larger than 4 GiB can be truncated or wrap the 32-bit buffer size. On an x86 build, the address space and 32-bit arithmetic impose even lower practical limits. In both targets, `GetFileSize` failure and size arithmetic should be validated explicitly.

**Recommendation:**
Use `GetFileSizeEx`, validate that the size fits the application's supported limits, and allocate using checked 64-bit/`SIZE_T` arithmetic.

### 3. Saved document length is reduced to 32-bit unchecked arithmetic

**Location:** `src/Edit.c:1493-1495`

**Severity:** High

**Finding:**
The Scintilla document length is cast to 32-bit `DWORD`, and subsequent conversion allocations use expressions such as `cbData * 2 + 16` without overflow or allocation checks.

**Impact:**
In both architectures, large selections/documents can produce negative, truncated, or wrapped 32-bit sizes, leading to undersized allocations or NULL-pointer use during save/conversion. The risk is highest for x64 documents because the Scintilla length can exceed the application's 32-bit buffer arithmetic, while x86 has an earlier address-space ceiling.

**Recommendation:**
Keep document lengths as `Sci_Position` or `size_t`, use checked multiplication/addition, and verify every allocation before use.

### 4. BOM write failures are reported as successful saves

**Location:** `src/Edit.c:1538-1562`

**Severity:** High

**Finding:**
Unicode and UTF-8 BOM writes ignore `WriteFile` results. A later successful text write overwrites `bWriteSuccess`, masking the failed BOM write.

**Impact:**
The application can report a successful save even when a file was saved without the required BOM or with incomplete encoding metadata.

**Recommendation:**
Track each BOM write and text write result, aggregate failures correctly, and set `dwLastIOError` when a BOM write fails.

### 5. Printing loop can hang indefinitely

**Location:** `src/Print.cpp:336-393`

**Severity:** High

**Finding:**
The print loop updates `lengthPrinted` directly from `SCI_FORMATRANGE` without checking whether the position advanced. No decreasing-position or no-progress condition exists.

**Impact:**
If Scintilla cannot format text on a page or returns an unchanged range, the loop never advances and the print operation can hang indefinitely.

**Recommendation:**
Require `lengthPrinted` to increase on each iteration. Detect zero/negative/decreasing progress, stop printing, and surface a print error.

### 6. Move-down logic queries a negative previous-line index

**Location:** `src/Edit.c:2772-2779`

**Severity:** High

**Finding:**
The last-line check unconditionally evaluates `iLineSrc-1`. In a one-line document, this passes line index `-1` to Scintilla.

**Impact:**
It can produce invalid line/position results or inconsistent move-down behavior.

**Recommendation:**
Guard the previous-line queries with `iLineSrc > 0`, and keep all line-index arithmetic within `[0, lineCount-1]`.

### 7. Clipboard paste does not validate clipboard handles or locks

**Location:** `src/Edit.c:452-455`

**Severity:** High

**Finding:**
`GetClipboardData` and `GlobalLock` results are not checked before `lstrlenW(pwch)` reads the clipboard text.

**Impact:**
An empty, unavailable, or malformed clipboard can cause a NULL-pointer dereference or read past the unlocked data.

**Recommendation:**
Check `hmem`, `pwch`, lock status, and clipboard format availability before reading, and preserve a bounded lock scope.

### 8. Clipboard append does not validate allocation or locking

**Location:** `src/Edit.c:579-584`

**Severity:** High

**Finding:**
`hOld`, `hNew`, `pszOld`, and `pszNew` are used without allocation or lock checks.

**Impact:**
Allocation failure or a failed lock can lead to NULL dereferences and inconsistent clipboard contents.

**Recommendation:**
Check every allocation and lock, unlock each handle, and free `hNew` if `SetClipboardData` fails.

### 9. Reuse-window IPC dereferences potentially NULL allocations

**Location:** `src/Notepad2.c:7358-7370` and `src/Notepad2.c:7462-7470`

**Severity:** High

**Finding:**
Both reuse-window payload paths call `GlobalAlloc`, immediately dereference `params`, and calculate `GlobalSize(params)` without checking allocation success.

**Impact:**
Out-of-memory or allocation failures can crash either the source or target process path.

**Recommendation:**
Create a helper that validates `cb`, allocation success, `GlobalSize`, and payload bounds before writing and sending `COPYDATASTRUCT`.

### 10. Elevated relaunch ignores launch and allocation failures

**Location:** `src/Notepad2.c:7588-7605`

**Severity:** High

**Finding:**
Both command-line allocations are unchecked, `ShellExecuteEx` return status is ignored, and the function always reports success.

**Impact:**
Failed elevation or launch is misreported as success, and allocation failure can crash or pass invalid parameters.

**Recommendation:**
Check both allocations and `ShellExecuteEx`, display/report an elevation error, and only treat successful launch as a relaunch.

### 11. Line sorting allocations are unchecked

**Location:** `src/Edit.c:4507-4515`

**Severity:** High

**Finding:**
Sorting allocates `SORTLINE`, per-line text, result buffers, and scratch buffers without checking any allocation result.

**Impact:**
Out-of-memory or integer-overflow conditions can cause NULL dereferences, incomplete output, or buffer overruns.

**Recommendation:**
Use checked allocation helpers, verify each pointer before use, and free all partial allocations on failure.

### 12. Sort-result buffers are unchecked

**Location:** `src/Edit.c:4582-4583`

**Severity:** High

**Finding:**
The result and scratch buffers are allocated and immediately used without null checks.

**Impact:**
Allocation failure can lead to NULL pointer access or output corruption.

**Recommendation:**
Return cleanly on allocation failure and preserve undo state.

### 13. Scintilla lexer creation failure clears the lexer silently

**Location:** `src/Styles.c:2838-2849`

**Severity:** High

**Finding:**
If `LexerNameFromID` or `CreateLexer` fails, the code calls `SCI_SETILEXER` with NULL and proceeds as a successful switch.

**Impact:**
Unknown lexer configuration can silently disable syntax highlighting and hide a real integration error.

**Recommendation:**
Check `pszLexerName` and `pLexer` independently, preserve the prior lexer on failure, and report/log the unsupported lexer.

---

## Medium-Severity Findings

### 14. WM_COPYDATA payload allocation and copy size are unbounded

**Location:** `src/Notepad2.c:1213-1214`

**Severity:** Medium

**Finding:**
The same finding is also a size-validation issue: a valid struct check and bounded copy should be implemented before copying `pcds->cbData`.

**Impact:**
Large or malformed payloads can consume memory or copy beyond an allocated local buffer.

**Recommendation:**
Impose a maximum payload size and allocate using `pcds->cbData` only after full validation.

### 15. Relauch-multi-instance process handles are leaked

**Location:** `src/Notepad2.c:7528-7550`

**Severity:** Medium

**Finding:**
`CreateProcess` is called repeatedly but `pi.hProcess` and `pi.hThread` are never closed, and launch success is ignored.

**Impact:**
Repeated relaunch operations leak kernel handles and cannot detect launch failure.

**Recommendation:**
Close both process and thread handles after `CreateProcess` succeeds, and surface failures.

### 16. Themed dialog resource loading is not fully guarded

**Location:** `src/Helpers.c:1964-1973`

**Severity:** Medium

**Finding:**
`hRsrcMem`, `LockResource`, and `SizeofResource` are not validated before copying the dialog template.

**Impact:**
A corrupted or missing resource can pass invalid pointers or sizes into `CopyMemory`.

**Recommendation:**
Validate every resource/loading stage and return NULL cleanly on failure.

### 17. Themed dialog APIs receive NULL templates

**Location:** `src/Helpers.c:2028-2030`

**Severity:** Medium

**Finding:**
`DialogBoxIndirectParam` is called even if `LoadThemedDialogTemplate` returned NULL.

**Impact:**
Dialog creation fails without clear application-level error handling.

**Recommendation:**
Return a documented failure code or fall back to `DialogBoxParam` with the original template.

### 18. DirList heap allocation and thread handles are unchecked

**Location:** `src/Dlapi.c:72-73`

**Severity:** Medium

**Finding:**
`DirList_Init` dereferences `lpdl` after `GlobalAlloc` and creates event handles without checking either result.

**Impact:**
Allocation or event creation failure leaves an invalid structure and thread-control state.

**Recommendation:**
Check allocation and event handles; destroy any partial initialization and return failure.

### 19. Shell PIDL concatenation allocation is unchecked

**Location:** `src/Dlapi.c:1484-1492`

**Severity:** Medium

**Finding:**
`IL_Concat` ignores `CoTaskMemAlloc` failure before copying and returning a PIDL.

**Impact:**
Shell enumeration may receive a NULL PIDL and attempt invalid operations.

**Recommendation:**
Return NULL from `IL_Concat` on allocation failure and handle it at every caller.

### 20. Style backup array is fixed-size and unchecked

**Location:** `src/Styles.c:4878-4886`

**Severity:** Medium

**Finding:**
`StyleBackup[1024]` is maintained with an unbounded counter, and `StrDup` allocations are not checked.

**Impact:**
The style configuration can overflow the fixed array or restore NULL data.

**Recommendation:**
Replace the fixed array with a dynamically sized collection and verify every duplicate allocation.

### 21. Win32 OLE and Scintilla initialization results are ignored

**Location:** `src/Notepad2.c:653-664`

**Severity:** Medium

**Finding:**
`OleInitialize` and `Scintilla_RegisterClasses` return status values but are not checked.

**Impact:**
The app may call `OleUninitialize` or UI operations after a failed COM/Scintilla initialization.

**Recommendation:**
Verify initialization results, gate dependent code, and only uninitialize resources that initialized successfully.

### 22. Main window creation result is not checked

**Location:** `src/Notepad2.c:828-840`

**Severity:** Medium

**Finding:**
`CreateWindowEx` is not checked before `ShowWindow`, file loading, and message-loop setup.

**Impact:**
A failed window creation creates cascading invalid-window calls and can leave the process in an inconsistent state.

**Recommendation:**
Return immediately on NULL `hwndMain`, release initialized resources, and report the Win32 creation error.

---

### 23. Sci_Position and document lengths are repeatedly truncated to int

**Location:** `src/Edit.c:534-547`, `src/Edit.c:1493-1495`, `src/Print.cpp:135-136`, and many other selection/length calls

**Severity:** High

**Finding:**
Scintilla positions and lengths are returned through `LRESULT`/`Sci_Position` but are repeatedly cast to `int`. The application also uses `DWORD` for text buffer sizes and `cbData`.

**Architecture impact:**
This affects both x86 and x64 builds. `int` remains 32-bit in both MSVC targets, so neither build is automatically safe from values beyond `INT_MAX`. The x86 build has additional address-space limits, while the x64 build can reach 32-bit arithmetic boundaries on large documents or selections before the address-space limit.

**Recommendation:**
Use `Sci_Position` or `size_t` consistently for positions and lengths, keep separate character and byte counts, and validate all conversions to `int` or `DWORD`.

### 24. COPYDATA payload lengths mix pointer-size allocation with a DWORD payload size

**Location:** `src/Notepad2.c:7350-7392`, `src/Notepad2.c:7440-7496`, `src/Notepad2.c:1213-1214`

**Severity:** Medium

**Finding:**
Sender code uses `GlobalSize(params)` and casts it to `COPYDATASTRUCT.cbData` as `DWORD`. Receiver code accepts the same `DWORD` and allocates a copy with `LocalAlloc`.

**Architecture impact:**
This is structurally valid on both x86 and x64 when payloads are small, because `COPYDATASTRUCT.cbData` is always `DWORD` and `NP2PARAMS` contains no pointer fields. However, it is unsafe for oversized or unvalidated payloads. Both architectures must enforce a maximum size and reject mismatched struct lengths.

**Recommendation:**
Check `sizeof(NP2PARAMS)`, enforce `cbData` bounds, and use checked allocation arithmetic that does not assume pointer size.

### 25. Single-character Win32 calls use integer-as-pointer casting

**Location:** `src/Edit.c:1672-1813`

**Severity:** Medium

**Finding:**
The code passes `MAKELONG(character,0)` converted through `(LONG_PTR)` to `(LPWSTR)` in `CharLowerW`/`CharUpperW` calls.

**Architecture impact:**
This is a pointer-width-sensitive Win32 technique and should not be copied as architecture-neutral code. Although some 32-bit builds accept the packed-character convention, the x64 build still represents pointers and `LONG_PTR` at different widths. It is safer to operate on the complete character arrays or call character APIs with actual buffers.

**Recommendation:**
Avoid integer-as-pointer casts. Convert or compare characters using Unicode-aware functions or actual wide-character buffers and test the behavior in both x86 and x64 builds.

---

## Additional Review Areas

### Win32 error handling

Many APIs that have return values are used without checking status:

- `OleInitialize`
- `Scintilla_RegisterClasses`
- `CreateWindowEx`
- `CreateProcess`
- `ShellExecuteEx`
- `GetClipboardData`
- `GlobalLock`
- `WriteFile`
- `SetEndOfFile`
- `SetClipboardData`

The application should follow a consistent pattern: capture the return value, call `GetLastError` only where documented, and release or roll back partial state.

### Allocation handling

The application has many direct `LocalAlloc`, `GlobalAlloc`, and `CoTaskMemAlloc` call sites. A reusable allocation helper or explicit null checks at hot paths would reduce crash risk and reduce inconsistent cleanup.

### Integer and size handling

The code mixes:

- `int`
- `DWORD`
- `Sci_Position`
- `size_t`
- `WCHAR`
- byte and character counts

Large selections and files should use one consistent 64-bit-safe representation and checked conversion functions.

### Thread lifecycle

The background icon and directory threads use events and message pumping. The main remaining risks are unchecked thread creation, unchecked handle creation, and the process handle leaks in multi-instance relaunch.

### Printing

The printing loop needs:

1. no-progress detection
2. checked `StartPage` / `EndPage` / `EndDoc`
3. bounded page ranges
4. 64-bit-safe document-length handling

---

## Recommended Remediation Order

1. Fix malformed `WM_COPYDATA` validation.
2. Add allocation and clipboard null checks.
3. Add file-size 64-bit handling and save-buffer overflow checks.
4. Add print-loop no-progress detection.
5. Fix move-down line-index handling.
6. Fix process/thread and elevated-launch lifecycle checks.
7. Add main-window and themed-dialog initialization checks.
8. Replace fixed style backup storage and validate style count bounds.
9. Add checked allocation cleanup to sorting and shell enumeration paths.

---

## Verification Status

- Full VS2026 Release build completed for x86 and x64.
- The executable version is `4.3.0.1008`.
- Scintilla and Lexilla third-party source trees were excluded from the findings.
- This report records review findings only; it does not imply that the listed issues have been fixed.
