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
#define DIRECTIONLENGTH 7
#define DOUBLETIME	0x2F0
#define NUMVECTORS 17
#define ALLVECTORS NUMVECTORS + 1
#define VECTORSIZE 8
#define VECTORLENGTH 4
#define PREVVECTORVALUE 100
#define XOFF 0
#define YOFF 1
enum{VectorN = 1,VectorNE,VectorE,VectorSE,VectorS,VectorSW,VectorW,VectorNW};

#define BitN 1
#define BitNE 2
#define BitE 4
#define BitSE 8
#define BitS 16
#define BitSW 32
#define BitW 64
#define BitNW 128
#define BitX 255
