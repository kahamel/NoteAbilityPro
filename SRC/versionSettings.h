/********************************
* NoteAbilityPro Music Notation Software
* Copyright (C) 1992-2026 Keith A. Hamel
*
* This program is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation, either version 3 of the License, or
* (at your option) any later version.
*
* This program is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
* GNU General Public License for more details.
*
* You should have received a copy of the GNU General Public License
* along with this program.  If not, see <https://gnu.org>.
********************************/

#define NA_VERSION_3
#define MK_VERSION_5_4_0
#define MK_VERSION_5_5_1
#define SK_NO_MP3_ENCODER
#define OSX_10_3 740.0

#ifndef NSAppKitVersionNumber10_5 
    #define NSAppKitVersionNumber10_5 949.0
#endif
#ifndef NSAppKitVersionNumber10_6
    #define NSAppKitVersionNumber10_6 1038.0
#endif
#ifndef NSAppKitVersionNumber10_7
    #define NSAppKitVersionNumber10_7 1110.0
#endif
#ifndef NSAppKitVersionNumber10_8
    #define NSAppKitVersionNumber10_8 1187.0
#endif

#define _OSX_

#define SMART_SLUR
#define SMART_CRESC
#define SMART_LINES
#define NETWORK_INPUT_ON

//#define _OSXSERVER_

// COMMENT OUT BEFORE FINAL COMPILE.. vvvvv
//#define DEBUG_NA
// COMMENT OUT BEFORE FINAL COMPILE.. ^^^^^

// INCLUDE FOR NETWORK MESSAGING. vvvvv

#define IIMPE_VERSION_1_0	

// INCLUDE FOR NETWORK MESSAGING. ^^^^^
