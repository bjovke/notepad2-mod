/******************************************************************************
*
* Notepad2-mod
*
* Version.h
*
* See License.txt for details about distribution and modification.
*
*                                       (c) XhmikosR 2010-2026
*                                       https://github.com/XhmikosR/notepad2-mod
*
*
******************************************************************************/


#ifndef NOTEPAD2_VERSION_H
#define NOTEPAD2_VERSION_H

#include "VersionRev.h"

#ifndef _T
#if !defined(ISPP_INVOKED) && (defined(UNICODE) || defined(_UNICODE))
#define _T(text) L##text
#else
#define _T(text) text
#endif
#endif

#define DO_STRINGIFY(x) _T(#x)
#define STRINGIFY(x)    DO_STRINGIFY(x)

#define VERSION_MAJOR   4
#define VERSION_MINOR   3
#define VERSION_PATCH   1
#define MY_APPNAME                   L"Notepad2-mod"
#define VERSION_FILEVERSION_NUM      VERSION_MAJOR,VERSION_MINOR,VERSION_PATCH,VERSION_REV
#define VERSION_FILEVERSION          STRINGIFY(VERSION_MAJOR) "." STRINGIFY(VERSION_MINOR) "." \
                                     STRINGIFY(VERSION_PATCH) "." STRINGIFY(VERSION_REV)
#define VERSION_LEGALCOPYRIGHT_SHORT L"Copyright \u00A9 2004-2026"
#define VERSION_LEGALCOPYRIGHT_LONG  L"\u00A9 Florian Balmer 2004-2026"
#define VERSION_AUTHORNAME           L"Florian Balmer"
#define VERSION_WEBPAGEDISPLAY       L"flo's freeware - http://www.flos-freeware.ch"
#define VERSION_EMAILDISPLAY         L"florian.balmer@gmail.com"
#define VERSION_COMPANYNAME          L"Florian Balmer et al."
#define VERSION_MODPAGEDISPLAY       L"https://xhmikosr.github.io/notepad2-mod/"

#if defined(_WIN64)
   #define VERSION_FILEVERSION_LONG  L"Notepad2-mod (64-bit) " STRINGIFY(VERSION_MAJOR) L"." \
                                     STRINGIFY(VERSION_MINOR) L"." STRINGIFY(VERSION_PATCH)  \
                                     L" r" STRINGIFY(VERSION_REV) L" (" VERSION_HASH L")"
#else
   #define VERSION_FILEVERSION_LONG  L"Notepad2-mod " STRINGIFY(VERSION_MAJOR) L"."         \
                                     STRINGIFY(VERSION_MINOR) L"." STRINGIFY(VERSION_PATCH) \
                                     L" r" STRINGIFY(VERSION_REV) L" (" VERSION_HASH L")"
#endif

// Compiler specific
#if defined(_MSC_VER) && defined(_MSC_FULL_VER)
    #if _MSC_VER >= 1950
        #define VERSION_COMPILER    L"Visual Studio 2026 (MSVC " \
                                    STRINGIFY(_MSC_VER) L", build " \
                                    STRINGIFY(_MSC_FULL_VER) L")"
    #elif _MSC_VER >= 1930
        #define VERSION_COMPILER    L"Visual Studio 2026 - v143 (MSVC " \
                                    STRINGIFY(_MSC_VER) L", build " \
                                    STRINGIFY(_MSC_FULL_VER) L")"
    #elif _MSC_VER >= 1920
        #define VERSION_COMPILER    L"Visual Studio 2019 (MSVC " \
                                    STRINGIFY(_MSC_VER) L", build " \
                                    STRINGIFY(_MSC_FULL_VER) L")"
    #elif _MSC_VER >= 1910
        #define VERSION_COMPILER    L"Visual Studio 2017 (MSVC " \
                                    STRINGIFY(_MSC_VER) L", build " \
                                    STRINGIFY(_MSC_FULL_VER) L")"
    #elif _MSC_VER >= 1900
        #define VERSION_COMPILER    L"Visual Studio 2015 (MSVC " \
                                    STRINGIFY(_MSC_VER) L", build " \
                                    STRINGIFY(_MSC_FULL_VER) L")"
    #else
        #define VERSION_COMPILER    L"MSVC " STRINGIFY(_MSC_VER) \
                                    L", build " STRINGIFY(_MSC_FULL_VER)
    #endif
#else
    #define VERSION_COMPILER        L"(Unknown compiler)"
#endif

#endif // NOTEPAD2_VERSION_H
