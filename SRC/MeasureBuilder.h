/*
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
 */


/************ 
CONTENTS OF FILE:
	interface for BreakPoint (subclass of Object)
*************/
/*********************************************************************/
/*********************************************************************/
#import "guidoTypes.h"
#import "ClefPoint.h"

#define NO_KEY 1000
#define NO_CLEF 1000
#define NUM_KEYSIGS 40

@interface MeasureBuilder:NSObject
{
	float beatPosStart;
	int meterNum;
	int meterDenom;
	int meterEncodeNum;
	int meterEncodeDenom;
	int measureNum; 
	int barlineType;
	BOOL isSet;
	BOOL isIncomplete;
	BOOL repeatBegin;
	int partialNum;
	int partialDenom;
	int keySigArray[NUM_KEYSIGS];
	NSMutableArray *clefDataList;

} 
/*********************************************************************/

- (id)initWithMSData:(MeasureStruct *)ms;
- (void)copyDataTo:(MeasureBuilder *)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)setBeatPosStart:(float)bsp;
- (void)setMeasureNumber:(int)mn;
- (void)setBarlineType:(int)bl;
- (void)incrementMeasureNumber;
- (void)setIsSet:(BOOL)yOrN;
- (BOOL)isSet;
- (void)setMeter:(int)n :(int)d;
- (float)beatPosStart;
- (float)measureDuration;
- (float)beatPosEnd;
- (int)meterNum;
- (int)meterDenom;
- (int)meterEncodeNum;
- (int)meterEncodeDenom;
- (int)measureNum;
- (void)setKeySigTo:(int)keySig onStaff:(int)staffNum;
- (int)keySigAt:(int)index;
- (void)setClefTo:(int)clef at:(float)bPos onStaff:(int)staffNum;
- (int)clefAt:(int)index;
- (int)barlineType;
- (int)keySigOnStaff:(int)sNum;
- (void)insertClefData:(int)cType on:(int)gNum;
- (void)addClefPoint:(int)cType on:(int)gNum at:(float)bPos;
- (void)createDefaultClefData:(int)numStaves;
- (void)buildClefDataUsing:(NSMutableArray *)cTypeList;
- (int)countClefsOn:(int)staffNum;
- (ClefPoint *)clefAtIndex:(int)index on:(int)staffNum;
- (void)buildDefaultClefDataUsing:(NSMutableArray *)clefList;
- (void)setIsIncomplete:(BOOL)yesOrNo;
- (BOOL)isIncomplete;
- (void)reduceMeterBy:(float)bReduction;
- (void)reduceStartPosBy:(float)bReduction;
- (int)partialNum;
- (int)partialDenom;
- (void)setPartialNum:(int)n denom:(int)d;
- (void)setRepeatBegin:(BOOL)yesOrNo;
- (BOOL)repeatBegin;
- (void)setEncode:(int)n :(int)d ;
/*********************************************************************/

@end
