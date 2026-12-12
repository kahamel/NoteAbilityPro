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

extern void ClearGlobalData(int NumPages);
extern void ClearPageData(void);
extern void ClearImage(void);
extern void SetGlobalStaves(short sArray[]);
extern void SetGlobalBraceData(short bData[]);
extern void SetGlobalClefs(short cData[]);
extern void SetGlobalBraceType(short btData[]);
extern void SetPageStaves(short sData[]);
extern void SetPageBraceData(short bData[]);
extern void SetPageSize(int pHeight, int pWidth);
extern void SetPageMargins(int lMargin, int rMargin);
extern void SetTotalStaves(int numStaves);
extern void SetNWKeySig(int kSig);
