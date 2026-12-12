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

#import "RoutineCodes.h"
#import "quickDefs.h"
/**************************************/
typedef int vTemplate[VECTORSIZE];
typedef int pixelOffset[2];

int quickScrawlImages[ALLVECTORS] = {
	NULLIMAGE, 
	WHOLENOTE, HALFNOTE, QUARTERNOTE, EIGHTHNOTE, SIXTEENNOTE,
	THIRTYNOTE, WHOLEREST, HALFREST, QUARTERREST, QUARTERREST,
	EIGHTHREST, SIXTEENREST, THIRTYREST, PLAYSCORE, ADDSHARP, 
	ADDNATURAL, ADDFLAT};
	
vTemplate pencilTemplate[NUMVECTORS] = {	
	{ BitW+BitNW+BitSW,BitS+BitSE,BitE+BitNE+BitSE,0,0,0,0,0 },
	{ BitW+BitNW+BitSW,BitS+BitSE+BitNE,0,0,0,0,0,0 },
	{ BitSE+BitS+BitSW,0,0,0,0,0,0,0 },
	{ BitSE+BitS+BitSW,BitNE+BitN+BitE,0,0,0,0,0,0 },
	{ BitSE+BitS+BitSW,BitNE+BitN+BitE,BitX,BitNE+BitE+BitN,0,0,0,0 },

	{ BitSE+BitS+BitSW,BitNE+BitN+BitE,BitX,BitNE+BitE+BitN,BitX,BitNE+BitE+BitN,0,0 },
	{ BitE+BitSE+BitNE,0,0,0,0,0,0,0 },
	{ BitE+BitSE+BitNE,BitW+BitNW,0,0,0,0,0,0 },
	{ BitSE+BitE,BitX-BitN,BitE+BitSE,0,0,0,0,0 },
	{ BitSE+BitE,BitW+BitS+BitSW,BitX,BitSW+BitW+BitS,0,0,0,0 },
	
	{ BitE+BitNE+BitSE,BitSW+BitS,0,0,0,0,0,0 },
	{ BitE+BitNE+BitSE,BitSW+BitS,BitX,BitNE+BitE+BitN+BitSE,0,0,0,0 },
	{ BitE+BitNE+BitSE,BitSW+BitS,BitX,BitNE+BitE+BitN+BitSE,BitX,BitNE+BitE+BitN+BitSE,0,0 },
	{ BitS+BitSW+BitSE,BitW+BitNW+BitSW,BitN+BitNE+BitNW,BitE+BitSE+BitNE,0,0,0,0 },
	{ BitE+BitNE+BitSE,BitN+BitNE+BitNW,0,0,0,0,0,0 },

	{ BitE+BitNE+BitSE,BitN+BitNE+BitNW,BitS+BitSE+BitSW,BitN+BitNE+BitNW,0,0,0,0 },
	{ BitE+BitNE+BitSE,BitN+BitNE+BitNW,BitS+BitSE+BitSW,0,0,0,0,0 }
};

pixelOffset pencilOffsets[NUMVECTORS] = {
	{0,0}, {0,0},  {0,0},  {0,0},  {0,0},  {0,0},  {0,0},  {0,0},  {0,0},  {0,0},  
	{0,0},  {0,0},  {0,0},  {0,0}, {0,0}, {0,0}, {0,0} };
	

