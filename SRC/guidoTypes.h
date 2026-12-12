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
/****************************************/
#import "NWTypes.h"
/****************************************/
typedef struct
{
	int meterNum;
	int meterDenom;
	int meterEncodeNum;
	int meterEncodeDenom;
	int measureNum;
	int barlineType;
	float beatPosStart;
	BOOL isSet;
	BOOL isIncomplete;
} MeasureStruct;
/****************************************/
typedef struct
{
	int numPages;
	int numSystems;
	int numStavesPerSystem;
	int keySig[40];
	int clefList[40];	
} SetupStruct;

/****************************************/
typedef struct
{
	int startMeasure;
	int numMeasures;
	BOOL isLastSystem;
} SystemStructure;
/****************************************/
typedef struct
{
	int startMeasure;
	int numMeasures;
	BOOL isLastPage;
	GuidoPageData pageData;	
} PageStructure;
