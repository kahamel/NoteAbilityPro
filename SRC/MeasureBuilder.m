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
implementation of BeatPoint (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "MeasureBuilder.h"
#import "ClefData.h"
#import "RoutineCodes.h"
/*********************************************************************/

@implementation MeasureBuilder

/*********************************************************************/
/*********************************************************************/
- (id)initWithMSData:(MeasureStruct *)ms
{
    self = [super init];
    if (self) {
        int i;
        beatPosStart = ms->beatPosStart;
        meterNum = ms->meterNum;
        meterDenom = ms->meterDenom;
        measureNum = ms->measureNum;
        meterEncodeNum = ms->meterEncodeNum;
        meterEncodeDenom = ms->meterEncodeDenom;
        barlineType = ms->barlineType;
        isSet = ms->isSet;
        isIncomplete = ms->isIncomplete;
        repeatBegin = NO;
        for (i = 0; i < NUM_KEYSIGS; i++) {
            keySigArray[i] = NO_KEY;
        }
        clefDataList = [[NSMutableArray alloc] initWithCapacity:2];

    }
	return self;
}
/*******************************/
- (void)copyDataTo:(MeasureBuilder *)newObj
{
	int i;
    [newObj setBeatPosStart:beatPosStart];
    [newObj setMeter:meterNum :meterDenom];
	[newObj setEncode:meterEncodeNum :meterEncodeDenom];
    [newObj setMeasureNumber:measureNum];
	[newObj setBarlineType:barlineType];
	[newObj setIsSet:NO];  // DO NOT SET THIS IS A COPY...
	[newObj setIsIncomplete:NO]; // ASSUME IT IS COMPLETE...
	[newObj setRepeatBegin:NO];
	[newObj buildDefaultClefDataUsing:clefDataList];
	[newObj setPartialNum:0 denom:0];
	for (i = 0; i < NUM_KEYSIGS; ++i) {
		[newObj setKeySigTo:keySigArray[i] onStaff:i];
	}
}
/*******************************/
- (void)setPartialNum:(int)n denom:(int)d
{
	partialNum = n;
	partialDenom = d;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    MeasureBuilder *newObj = [[MeasureBuilder allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)buildDefaultClefDataUsing:(NSMutableArray *)clefList
{
	if ([clefDataList count] < [clefList count]) {
		[self createDefaultClefData:(int)([clefList count] - [clefDataList count])];
	}
}
/*******************************/
- (void)setKeySigTo:(int)keySig onStaff:(int)staffNum
{
	keySigArray[staffNum] = keySig;
}
/*******************************/
- (int)keySigAt:(int)index 
{
	return keySigArray[index]; 
}
/*******************************/
- (void)setBeatPosStart:(float)bsp { beatPosStart = bsp; }
- (void)setMeasureNumber:(int)mn { measureNum = mn; }
- (void)setBarlineType:(int)bl { barlineType = bl; }
- (void)incrementMeasureNumber { measureNum++; }
- (void)setIsSet:(BOOL)yOrN { isSet = yOrN; }
- (BOOL)isSet { return isSet; }
- (float)beatPosStart { return beatPosStart; }
- (int)meterNum { return meterNum; }
- (int)meterDenom { return meterDenom; }
- (int)meterEncodeNum { return meterEncodeNum; }
- (int)meterEncodeDenom { return meterEncodeDenom; }
- (int)measureNum { return measureNum; }
- (float)measureDuration { return ((meterNum * 4.0) / (float)meterDenom); }
- (int)barlineType { return barlineType; }
- (void)setRepeatBegin:(BOOL)yesOrNo { repeatBegin = yesOrNo; }
- (BOOL)repeatBegin { return repeatBegin; }

/*******************************/
- (float)beatPosEnd 
{ 
	if (isIncomplete) return beatPosStart + ((partialNum * 4.0) / (float)partialDenom);
	else return beatPosStart + [self measureDuration]; 
}
/*******************************/
- (void)setMeter:(int)n :(int)d 
{ 
	meterNum = n; 
	meterDenom = d;
}
/*******************************/
- (void)setEncode:(int)n :(int)d 
{ 
 	meterEncodeNum = n; 
	meterEncodeDenom = d;
}

/*******************************/
- (int)partialNum { return partialNum; }
- (int)partialDenom { return partialDenom; }

- (void)reduceMeterBy:(float)bReduction
{
	if (meterNum == NEW_COMMON_CODE && meterDenom == NEW_COMMON_CODE) { 
		meterNum = COMMON_VALUE;
		meterDenom = COMMON_VALUE;
	}
	if (meterNum == NEW_CUT_CODE && meterDenom == NEW_CUT_CODE) { 
		meterNum = CUT_VALUE;
		meterDenom = CUT_VALUE;
	}
	partialNum = meterNum;
	partialDenom = meterDenom;
	if (fmod(bReduction, 1.0) == 0.0) partialNum -= (int)bReduction;
	else if (fmod(bReduction, 0.5) == 0.0) {
		partialNum = (partialNum * 2) - (int)(bReduction * 2.0);
		partialDenom *= 2;
	}
	else if (fmod(bReduction, 0.25) == 0.0) {
		partialNum = (partialNum * 4) - (int)(bReduction * 4.0);
		partialDenom *= 4;
	}
}
/*******************************/
- (void)reduceStartPosBy:(float)bReduction
{
	if (beatPosStart > 0.0) beatPosStart -= bReduction;
}
/*******************************/
- (int)keySigOnStaff:(int)sNum
{
//	if (keySigArray[sNum] == NO_KEY) return 0;  // KAH THIS IS WRONG...
//	else return keySigArray[sNum];
    return keySigArray[sNum];
}
/*******************************/
- (void)createDefaultClefData:(int)numStaves
{
	int i;
	ClefData *cData;
	for (i = 0; i < numStaves; i++) {
        cData = [[ClefData alloc] init];
        [cData insertClefPoint:NO_CLEF :0.0];
        [clefDataList addObject:cData];
	}
}
/*******************************/
- (void)buildClefDataUsing:(NSMutableArray *)cTypeList
{
    register int i;
    ClefData *cData;
    for (i = 0; i < [cTypeList count]; i++) {
        cData = [[ClefData alloc] init];
        [cData insertClefPoint:[[cTypeList objectAtIndex:i] cType] :0.0];
        [clefDataList addObject:cData];
    }
}
/*******************************/
- (void)setClefTo:(int)clef at:(float)bPos onStaff:(int)staffNum
{
	float beatInMeasure = bPos - beatPosStart;
	[self addClefPoint:clef on:staffNum at:beatInMeasure];
}
/*******************************/
- (int)clefAt:(int)staffNum 
{
	if (staffNum >= [clefDataList count]) return NO_CLEF;
	else {
		return [[clefDataList objectAtIndex:staffNum] getClefAt:0.0]; // should really pass beatPos
	}
}
/*******************************/
- (ClefPoint *)clefAtIndex:(int)index on:(int)staffNum
{
	if (staffNum >= [clefDataList count]) return nil;
	else {
		return [[clefDataList objectAtIndex:staffNum] clefPointAt:index];
	}
}
/*******************************/
- (int)countClefsOn:(int)staffNum
{
	if (staffNum >= [clefDataList count]) return 0;
	else return [[clefDataList objectAtIndex:staffNum] clefCount];
}	
	
/********************************/
- (void)insertClefData:(int)cType on:(int)gNum
{
    ClefData *cData = [[ClefData alloc] init];
    [cData insertClefPoint:cType :0.0];
    [clefDataList insertObject:cData atIndex:gNum];
}
/********************************/
- (void)addClefPoint:(int)cType on:(int)gNum at:(float)bPos
{
	if ([clefDataList count]) {
    	[[clefDataList objectAtIndex:gNum] insertClefPoint:cType :bPos];
	}
	else NSLog(@"clef data not created yet");
}
/*******************************/
- (void)setIsIncomplete:(BOOL)yesOrNo { isIncomplete = yesOrNo; }
- (BOOL)isIncomplete { return isIncomplete; }
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC MeasureBuilder\n");
#endif	
}
/*******************************/
@end
