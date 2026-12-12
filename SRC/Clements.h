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

/************ 
CONTENTS OF FILE:	all Clements number defines for transposition
*************/
/*********************************************************************/

#define Chr 5
#define Dia	7
#define dd1 -Chr - Chr				/*-10 */
#define _d1 -Chr						/* -5 */
#define _p1 0						/*  0 */
#define a1 Chr						/*  5 */
#define aa1 Chr + Chr				/* 10 */
#define _d2 Dia - Chr				/*  2 */
#define _m2 Dia						/*  7 */
#define M2 Chr + Dia				/* 12 */
#define a2 M2 + Chr					/* 17 */
#define aa2 a2 + Chr				/* 22 */
#define d3 M2 + Dia - Chr			/* 14 */
#define m3 M2 + Dia					/* 19 */
#define M3 M2 + Chr + Dia			/* 24 */
#define a3 M3 + Chr					/* 29 */
#define aa3 a3 + Chr				/* 34 */
#define dd4 M3 + Dia - Chr - Chr	/* 21 */
#define d4 M3 + Dia - Chr			/* 26 */
#define _p4 M3 + Dia					/* 31 */
#define a4 M3 + Chr + Dia			/* 36 */
#define aa4 a4 + Chr				/* 41 */
#define dd5 _p4 + Dia - Chr			/* 33 */
#define d5 _p4 + Dia 				/* 38 */
#define _p5 _p4 + Dia + Chr			/* 43 */
#define a5 _p4 + Dia + Chr + Chr		/* 48 */
#define aa5 a5 + Chr				/* 53 */
#define d6 _p5 + Dia - Chr			/* 45 */
#define m6 _p5 + Dia					/* 50 */
#define M6 _p5 + Dia + Chr			/* 55 */
#define a6 _p5 + Dia + Chr + Chr		/* 60 */
#define aa6 a6 + Chr				/* 65 */
#define d7 M6 + Dia - Chr			/* 57 */
#define m7 M6 + Dia					/* 62 */
#define M7 M6 + Dia + Chr			/* 67 */
#define a7 M6 + Dia + Chr + Chr		/* 72 */
#define aa7 a7 + Chr				/* 77 */
#define dd8 M7 + Dia - Chr - Chr	/* 64 */
#define d8 M7 + Dia - Chr			/* 69 */	
#define p8 M7 + Dia					/* 74 */
#define a8 M7 + Dia + Chr			/* 79 */
#define aa8 a8 + Chr				/* 84 */
	

/* INDEXES INTO THE CLEMENTS TABLE */
#define _INDEX_P1	2
#define _INDEX_M2	7
#define _INDEX_M3	12
#define _INDEX_P4	17
#define _INDEX_P5	22
#define _INDEX_M6	27
#define _INDEX_M7	32

#define ENHARMONIC 2
#define CLEM_TABLESIZE 40
#define CLEM_OCTAVE 74
#define STEPS_PER_OCTAVE 7
#define NO_CLEM_VALUE -100
#define TRANS_TEXT_SIZE 25
#define NUM_KEYS 15
