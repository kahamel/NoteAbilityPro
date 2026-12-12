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

#import "NWAll.h"
#import <stdio.h>
#import <math.h>

/********************************/
#define LYRIC_BUTTON_HHEIGHT 4.5
#define BL_OFFSET 2.0
#define BL_VOFFSET 1.0
#define MID_LINE 4
#define BUTTON_HEIGHT (10.0 + 12.0 + BL_VOFFSET)
#define RECT_OFFSET ([theImage pointSize] / 4)
#define keySigTypeAt(_x) [keySigTypeList objectAtIndex:[[[[score findSystemFromMeasure:measureNum] staffList] objectAtIndex:_x] gStaffNum]]

extern NSColor *keithColor, *nathanColor;
/********************************/
@implementation MeasureInfo
/********************************/
/*
N.B. An important change - the KeySigTypeList contains a keySignature
	for every staff in the global staff Structure - the gNumber of the
	staff can be used as an index into the list to get the keySig
	Whenever a new staff is added ALL keySigs must be updated to reflect the
	new staff's key Signature
 
 extension were made in version 1.51 - there are two new instance variables added
 int encodeNum  num + (40 * num2) + (1600 * num3) AND
 int encodeDenom denom + (40 * denom2) + (1600 * denom3)
 - the value should be set to num and denom in version less than 151
 - the num and type are still used to determine the total number of beats, and encodeNum and encodeDenom are used to actually draw the time signature
 */
/********************************/
- (id)init
{
    register int i;
    self = [super init];
    if (self) {
        keySigTypeList = [[NSMutableArray alloc] initWithCapacity:2];
        clefDataList = [[NSMutableArray alloc] initWithCapacity:2];
        measureNumber = nil;
        timeSig = nil;
        keySigObj = nil;
        displayTimeSig = NO;
        displayKeySig = NO;
        excluded = NO;
        startCountAt = NO_START_COUNT;
        for (i = 0; i < BEAT_ARRAY_SIZE; i++) beatArray[i] = 0;
    }
    return self;
}
/********************************/
- (void)createClefData:(NSMutableArray *)existingList :(int)numS :(GArray *)gNumArray;
{
    register int i;
    ClefData *cData;
    for (i = 0; i < numS; i++) {
        cData = [[existingList objectAtIndex:(*gNumArray)[i]] copy];
        [clefDataList insertObject:cData atIndex:i];
    }
}
/********************************/
- (void)buildClefData:(NSMutableArray *)cTypeList
{
    register int i;
    ClefData *cData;
    for (i = 0; i < [cTypeList count]; i++) {
        cData = [[ClefData alloc] init];
        [cData insertClefPoint: [[cTypeList objectAtIndex:i] cType] :0.0];
        [clefDataList addObject:cData];
    }
}
/********************************/
- (void)insertClefData:(int)cType on:(int)gNum	/* should always be at the end */
{
    ClefData *cData = [[ClefData alloc] init];
    [cData insertClefPoint:cType :0.0];
    [clefDataList insertObject:cData atIndex:gNum];
}
/********************************/
- (void)createClefData:(NSMutableArray *)prevDataList
{
    ClefData *cData;
    NSEnumerator *enum1 = [prevDataList objectEnumerator];
    id pData;
    int lastType = 0;
    while ((pData = [enum1 nextObject])) {
        lastType = [pData lastClef];
        cData = [[ClefData alloc] init];
        [cData insertClefPoint:lastType :0.0];
        [clefDataList addObject:cData];
    }
}
/********************************/
/**** USES GLOBAL STAVES ****/
- (void)addClefPoint:(int)cType on:(int)gNum at:(float)bPos
{
    [[clefDataList objectAtIndex:gNum] insertClefPoint:cType :bPos];
}
/********************************/
- (ClefData *)getClefDataOn:(int)gNum
{
	if (gNum < [clefDataList count]) return [clefDataList objectAtIndex:gNum];
	return nil;
}
/********************************/
- (BOOL)hasOtherClef:(int)oldClef :(int)gNum after:(float)startBeat
{
    return ([[clefDataList objectAtIndex:gNum]
                hasOtherClef:oldClef after:startBeat]);
}
/********************************/
- (float)findOtherClef:(int)oldClef :(int)gNum after:(float)startBeat
{
    return ([[clefDataList objectAtIndex:gNum]
                findOtherClef:oldClef after:startBeat]);
}
/********************************/
- (void)forceClef:(int)newClef on:(int)gNum
{
    [[clefDataList objectAtIndex:gNum] forceClef:newClef];
    if (keySigObj && displayKeySig) [keySigObj recalcKSClefs];
}
/********************************/
- (void)forceClef:(int)newClef on:(int)gNum before:(float)bPos
{
    [[clefDataList objectAtIndex:gNum] forceClef:newClef before:bPos];
    if (keySigObj && displayKeySig) [keySigObj recalcKSClefs];
}
/********************************/
- (void)removeClefPointOn:(int)gNum at:(float)bPos
{
    NSInteger i;
    ClefData *cData;
    if (bPos != 0.0) {
        cData = [clefDataList objectAtIndex:gNum];
        for (i = [[cData clefPointList] count] - 1; i >= 1; i--) {
            if ([[[cData clefPointList] objectAtIndex:i] beatPos] == bPos) {
                [[cData clefPointList] removeObjectAtIndex:i];
                break;
            }
        }
    }
}
/********************************/
- (void)adjustClefPointOn:(int)gNum at:(float)bPos to:(float)newPos
{
    ClefData *cData = [clefDataList objectAtIndex:gNum];
    NSEnumerator *enum1 = [[cData clefPointList] objectEnumerator];
    id cPoint = [enum1 nextObject];
    while ((cPoint = [enum1 nextObject])) {
        if ([cPoint beatPos] == bPos) {
            [cPoint setBeatPos:newPos];
        }
    }
}
/********************************/
- (NSMutableArray *)clefDataList
{
    return clefDataList;
}
/********************************/
/* THIS MUST BE ALTERED TO FIT THE NEW ROUTINES.... ***/

- (void)buildMeasureNumber:(System *)system
{
    int mType = [score measureNumberType];
    int every = [score measureNumberEvery];
    int position = [score measureNumberPosition];
    int style = [score measureNumberStyle];
    int offset = [score measureNumberDistance];
    BOOL above = [score measureNumberAbove];
    BOOL below = [score measureNumberBelow];
    BOOL drawsFirst = [score showFirstMeasure];
    int above1 = [score measureAbove1];
    int above2 = [score measureAbove2];
    int code = [score measureNumberCode];
    int hOffset = [score measureHOffset];
	int newMeasureNumberType = [score measureNumberFormat];
    if (!excluded) {
        if (above || below) {
            if (mType) {
                if (mType == SYSTEM_START) {
                    if (drawsFirst || countMeasureNum != 0) {
                        if ([system firstMeasure] == measureNum)
                            [self setMeasureNumber :style :position :offset :code :above1 :above2 :hOffset :newMeasureNumberType];
                    }
                }
                else {
                    if ((countMeasureNum + [score startMeasureNumber])
                        % every == 0) {
                        [self setMeasureNumber :style :position :offset :code :above1 :above2 : hOffset :newMeasureNumberType];
                    }
                }
            }
        }
    }
}
/********************************/
/*** THIS WAS ALTERED AS WELL ****/
- (void)setMeasureNumber:(int)style :(int)position :(int)distance
                        :(int)code :(int)above1 :(int)above2 :(int)hOffset :(int)newType
{
    measureNumber = [[MeasureNumber alloc] init];
    [measureNumber setImageFrameStyle:style];
    [measureNumber setPosition:position];
    [measureNumber setDistance:distance];
    [measureNumber setHOffset:hOffset];
//    [measureNumber setWhere:above :below];
    [measureNumber setWhere:code :above1 :above2];
    [measureNumber setMInfo:self];
    [measureNumber setNAScore:score];
    [measureNumber setNumber:countMeasureNum + [score startMeasureNumber]];
	[measureNumber setMNumberTypeTo:newType];

}
/********************************/
- (void)drawMeasureNumber
{
    if (measureNumber) {
        [measureNumber drawImage];
    }
}
/********************************/
- (void)insertClef:(id)clef onStaff:(int)gNum
{
    ClefData *cData = [[ClefData alloc] init];
    [cData insertClefPoint: [clef routineCode] :0.0];
    [clefDataList insertObject:cData atIndex:gNum];
}
/********************************/  /* SHOULD NEVER BE CALLED */
- (void)removeClefOnStaff:(int)gNum
{
    [clefDataList removeObjectAtIndex:gNum];
}

/********************************/
- (SystemKeySig *)buildNewKeySig :(int)keySig
{
    System *system = [score findSystemFromMeasure:measureNum];
    MSpine *spine = [score spineFromMeasure:measureNum];
    keySigObj = [[SystemKeySig alloc] init];
    [keySigObj setStaffList:[system staffList]];
    [keySigObj setClefList:clefDataList];
    [keySigObj setSpine:spine];
    [keySigObj setNAScore:score];
    [keySigObj createImages:measureNum :keySig];
    [self changeKeySigType:keySig];
    displayKeySig = YES;
    return keySigObj;
}
/********************************/
- (SystemKeySig *)createKeySig
{
    register int i;
    System *system = [score findSystemFromMeasure:measureNum];
    MSpine *spine = [score spineFromMeasure:measureNum];
    keySigObj = [[SystemKeySig alloc] init];
    [keySigObj setStaffList:[system staffList]];
    [keySigObj setClefList:clefDataList];
    [keySigObj setSpine:spine];
    [keySigObj setNAScore:score];
    for (i = 0 ; i < [[system staffList] count]; i++) {
         int gNum = [[[system staffList] objectAtIndex:i] gStaffNum];
        if (gNum < [keySigTypeList count]) {
            int kType = [[keySigTypeList objectAtIndex:gNum] kType];
            [keySigObj insertKeySigAt:i :measureNum :kType];
        }
    }
    displayKeySig = YES;
    return keySigObj;
}
/********************************/
/*
Called when a keySig has moved to a new position - get the
	new system and spine
 */
/********************************/
- (void)recalcKeySig
{
    System *system = [score findSystemFromMeasure:measureNum];
    MSpine *spine = [score spineFromMeasure:measureNum];
    [keySigObj recalcAllKS:system :spine inMeasure:measureNum];
}

/********************************/
- (SystemKeySig *)rebuildKeySig:(NSMutableArray *)kSigTypeList
{
    register int i;
    System *system = [score findSystemFromMeasure:measureNum];
    MSpine *spine = [score spineFromMeasure:measureNum];
    for (i = 0; i < [kSigTypeList count]; i++) {
        [[keySigTypeList objectAtIndex:i] setKeySigType:[[kSigTypeList objectAtIndex:i]
            kType]];
    }
    keySigObj = [[SystemKeySig alloc] init];
    [keySigObj setStaffList:[system staffList]];
    [keySigObj setClefList:clefDataList];
    [keySigObj setSpine:spine];
    [keySigObj setNAScore:score];
    for (i = 0 ; i < [[system staffList] count]; i++) {
        int gNum = [[[system staffList] objectAtIndex:i] gStaffNum];
        if (gNum < [keySigTypeList count]) {
            int kType = [[keySigTypeList objectAtIndex:gNum] kType];
            [keySigObj insertKeySigAt:i :measureNum :kType];
        }
    }
    displayKeySig = YES;
    return keySigObj;
}
/********************************/
// this has been changed to use the kSType from the first staff...
// kSType is now ignored...
- (void)appendKSType:(int)kSType
{
    int kType = [[keySigTypeList objectAtIndex:0] kType];
    KeySigType *newType = [[KeySigType alloc] init];
    [newType setKeySigType:kType];
    [keySigTypeList addObject:newType];
}
/********************************/
- (void)insertKeySigOnStaff:(int)sNum :(NSMutableArray *)staffList
{
#ifdef NA_VERSION_2
    int kSig = [keySigTypeAt(sNum) kType];
#else
    int kSig = [[keySigTypeList objectAtIndex:[[staffList objectAtIndex:sNum] gStaffNum]] kType];
#endif
    if (displayKeySig) {
        [keySigObj setStaffList:staffList];
        [keySigObj insertKeySigAt:sNum :measureNum :kSig];
        [keySigObj recalcKSClefs];
    }
}
/********************************/
- (void)removeKeySigOnStaff:(int)sNum :(NSMutableArray *)staffList
{
    if (displayKeySig) {
        [keySigObj setStaffList:staffList];
        [[keySigObj keySigList] removeObjectAtIndex:sNum];
        [keySigObj recalcKSClefs];
    }
}
/*******************************/
/*	The assumption is that this routine is called when a key signature must
be changed - if the key Signature is already displayed, then it should
be simply be changed - if the key Signature is not displayed (and not C)
then build a new One and set all keys to previous measure Key Signature
except the specified staff
*/
/*******************************/
- (void)alterKeySig:(int)keySig :(int)gSNum
{
    NSMutableArray *kSigList;
    System *system = [score findSystemFromMeasure:measureNum];
    int sNum = [system findStaffWithGNum:gSNum];
    [[keySigTypeList objectAtIndex:gSNum] setKeySigType:keySig];
    if (sNum != NO_STAFF) {
        if (displayKeySig) {
            [(NWKeySig *)[[keySigObj keySigList] objectAtIndex:sNum] setKeySig:keySig];
            [[[keySigObj keySigList] objectAtIndex:sNum] setVisible:YES];
        }
        else {
            kSigList = [score previousKeySig:measureNum];
            keySigObj = [self rebuildKeySig:kSigList];
            [(NWKeySig *)[[keySigObj keySigList] objectAtIndex:sNum] setKeySig:keySig];
            [self changeSingleKeySigType :keySig :gSNum];
            [self hideAllKSExcept:sNum];
            [[score spineFromMeasure:measureNum] shiftSpineStartBy:
                [keySigObj width]];
        }
    }
}
/*******************************/
- (void)hideAllKSExcept:(int)sNum
{
    register int i;
    for (i = 0; i < [[keySigObj keySigList] count]; i++) {
        if (i != sNum) {
            [[[keySigObj keySigList] objectAtIndex:i] setVisible:NO];
        }
    }
}
/*******************************/
- (void)showAllKS
{
    NSEnumerator *enum1 = [[keySigObj keySigList] objectEnumerator];
    id kS;
    while ((kS = [enum1 nextObject])) [kS setVisible:YES];
}
/********************************/
- (void)hideAllKS
{
    NSEnumerator *enum1 = [[keySigObj keySigList] objectEnumerator];
    id kS;
    while ((kS = [enum1 nextObject])) [kS setVisible:NO];
}
/********************************/
- (void)adjustKeySig
{
    if (displayKeySig) {
        [keySigObj adjustPositions];
    }
}
/********************************/
- (void)changeKeySigType:(int)newType
{
    NSEnumerator *enum1 = [keySigTypeList objectEnumerator];
    id ks;
    while ((ks = [enum1 nextObject])) [ks setKeySigType:newType];
}
/********************************/
- (void)changeSingleKeySigType:(int)keySig :(int)gSNum
{
    [[keySigTypeList objectAtIndex:gSNum] setKeySigType:keySig];
}
/********************************/
- (void)copyKeySigType:(NSMutableArray *)kSList
{
    int i;
    KeySigType *kS;
    for (i = 0; i < [kSList count]; i++) {
        kS = [[KeySigType alloc] init];
        [kS setKeySigType:[[kSList objectAtIndex:i] kType]];
        [keySigTypeList insertObject:kS atIndex:i];
    }
}
/********************************/
- (void)createKeySigType:(NSMutableArray *)kSList :(int)numS :(GArray *)gNumArray
{
    register int i;
    KeySigType *kS;
    for (i = 0; i< numS; i++) {
        kS = [[KeySigType alloc] init];
        [kS setKeySigType:[[kSList objectAtIndex:(*gNumArray)[i]] kType]];
        [keySigTypeList insertObject:kS atIndex:i];
    }
}
/********************************/
- (int)topKeySig
{
	if ([keySigTypeList count] > 0) return [[keySigTypeList objectAtIndex:0] kType];
	else return 0;
}
/********************************/
- (int)keySigOn:(int)gNum
{
    if (gNum >= [keySigTypeList count]) return 0;
    else return [[keySigTypeList objectAtIndex:gNum] kType];
}
/********************************/
- (int)clefOn:(int)gNum at:(float)beatPos
{
    if (gNum >= [clefDataList count]) return 0;
    else {
         return [[clefDataList objectAtIndex:gNum] getClefAt:beatPos];
    }
}
/********************************/
- (void)setComplexTimeSig:(int)num :(int)denom
{
    tSBeats = num;
    if (num == NEW_COMMON_CODE && denom == NEW_COMMON_CODE) {
        numBeats = COMMON_VALUE;
        typeBeats = COMMON_VALUE;
		realDenom = COMMON_VALUE;
    }
    else if (num == NEW_CUT_CODE && denom == NEW_CUT_CODE) {
        numBeats = CUT_VALUE;
        typeBeats = CUT_VALUE;
		realDenom = CUT_VALUE;
    }
    else {
        numBeats = num;
        typeBeats = denom;
		realDenom = denom;
    }
    encodeNum = num;
    encodeDenom = typeBeats;	// set encoding since it should be reset later

    [self calcBeatArray2];
}
/********************************/
- (BOOL)isIrrationalTimeSig:(int)denom
{
	if (denom == 1 || denom == 2 || denom == 4 || denom == 8 || denom == 16 || denom == 32 || 
		denom == NEW_COMMON_CODE || denom == NEW_CUT_CODE) return NO;
	return YES;
}
/********************************/
- (int)irrationalTime:(int)denom
{
	if (denom == 1 || denom == 2 || denom == 4 || denom == 8 || denom == 16 || denom == 32) return denom;
	else if (denom == 3) return 2;
	else if (denom < 8) return 4;
	else if (denom < 16) return 8;
	else if (denom < 32) return 16;
	return 4;
}
/********************************/
- (void)setTimeSig:(int)num :(int)denom
{
	realDenom = denom;
	denom = [self irrationalTime:denom];	
    tSBeats = num;
    if (num == NEW_COMMON_CODE) {
        numBeats = COMMON_VALUE;
        typeBeats = COMMON_VALUE;
		realDenom = COMMON_VALUE;
    }
    else if (num == NEW_CUT_CODE) {
        numBeats = CUT_VALUE;
        typeBeats = CUT_VALUE;
		realDenom = CUT_VALUE;
    }
    else {
        numBeats = num;
        typeBeats = denom;
    }	
    encodeNum = num;
    encodeDenom = typeBeats;	// set encoding since it should be reset later
    [self calcBeatArray];
}
/********************************/
- (float)fullBeats
{
    return (float)(numBeats * [self beatMultiplier]);
}
/********************************/
- (float)halfBeats
{
    return ((float)numBeats / 2.0 * [self beatMultiplier]);
}
/********************************/
- (BOOL)isAncientMiddle:(float)bPos
{
    if (numBeats == 4 && bPos == 2.0) return YES;
    if (numBeats == 2 && bPos == 1.0) return YES;
    if (numBeats == 8 && bPos == 4.0) return YES;
    if (numBeats == 4 && bPos == 3.0) return YES;
    if (numBeats == 8 && bPos == 6.0) return YES;
    else return NO;
}
/********************************/
- (float)largeBeatSize
{
    if (numBeats % 4 == 0) return [self getBeatSize] * 2.0;
    else return [self getBeatSize];
}
/********************************/
- (BOOL)allowsHalfMeasure
{
    if (numBeats == 4) return YES;
    if (numBeats == 8 && typeBeats >= 8) return YES;
    if (numBeats == 12 && typeBeats >= 8) return YES;
    return NO;
}
/********************************/
- (float)getBeatSize
{
    switch (typeBeats) {
        case 1: return WHOLE_DUR;
        case 2: if ((numBeats >= 6) && (numBeats % 3 == 0)) return T_HALF_DUR;
            else return HALF_DUR;
        case 4: if ((numBeats >= 6) && (numBeats % 3 == 0)) return T_QUARTER_DUR;
            else return QUARTER_DUR;
        case 8: if (numBeats % 3 == 0) return T_EIGHTH_DUR;
            else return EIGHTH_DUR;
        case 16: if (numBeats % 3 == 0) return T_SIXTEEN_DUR;
            else return SIXTEEN_DUR;
        case 32: if (numBeats % 3 == 0) return T_THIRTY_DUR;
            else return THIRTY_DUR;
    }
    return QUARTER_DUR;
}
/********************************/ 
/*******************************/
- (BOOL)isComplexDur:(float)dur
{
	if (dur == 0.625) return YES;
	if (dur == 1.125) return YES;
	if (dur == 1.375) return YES;
	if (dur == 1.625) return YES;
	if (dur == 1.875) return YES;
	if (dur == 1.25) return YES;
	if (dur == 2.25) return YES;
	if (dur == 2.50) return YES;
	if (dur == 2.75) return YES;
	if (dur == 3.25) return YES;
	if (dur == 3.50) return YES;
	if (dur == 3.75) return YES;
	if (dur == 4.25) return YES;
	if (dur == 4.50) return YES;
	if (dur == 4.75) return YES;
	if (dur == 5.00) return YES;
	if (dur == 5.25) return YES;
	if (dur == 5.50) return YES;
	if (dur == 5.75) return YES;
	if (dur == 6.25) return YES;
	if (dur == 6.50) return YES;
	if (dur == 6.75) return YES;
	if (dur == 7.00) return YES;
	if (dur == 7.25) return YES;
	if (dur == 7.50) return YES;
	if (dur == 7.75) return YES;
	return NO;
}
/*******************************/
- (float)getRemainderOfBeat:(float)startDur :(float)endDur
{
	int i, cBeat;
	float duration = endDur - startDur;
	float measureDur = [self fullMeasureDur];
	float halfDur = measureDur * 0.5;
	float c32 = durRound(startDur * 8.0);
	if (![self isComplexDur:duration]) {
		if (startDur == 0.0 && duration >= measureDur) return measureDur;
		if ([self allowsHalfMeasure]) {
			if (duration >= halfDur) {
				if (startDur == 0.0 || startDur == halfDur) return halfDur;
			}			
		}
	}
	for (i = 0; i < BEAT_ARRAY_SIZE; i++) {
		cBeat = beatArray[i];
		if ((float)cBeat > c32) {
			return durRound(((float)cBeat) / 8.0) - startDur;
		}
	}
	return endDur - startDur;
}
/*******************************/
- (float)getDurToBeat:(float)startDur :(float)endDur
{
	int i;
	float durPos;
    int prevBeat = 0;
    int cBeat = 0;
	float duration = endDur - startDur;
	float measureDur = [self fullMeasureDur];
	float halfDur = measureDur * 0.5;
	float e32 = durRound(endDur * 8.0);
	if (![self isComplexDur:duration]) {
		if (startDur == 0.0 && duration >= measureDur) return measureDur;
		if ([self allowsHalfMeasure]) {
			if (duration >= halfDur) {
				if (startDur == 0.0 || startDur == halfDur) return halfDur;
			}			
		}
	}
	for (i = 0; i < BEAT_ARRAY_SIZE; i++) {  // KH this is not right...
		cBeat = beatArray[i];
        if ((float)cBeat >= e32 || cBeat == 0) {
			durPos = durRound(((float)prevBeat) / 8.0);
			if (durPos > startDur) return durPos - startDur;
			else return endDur - startDur;
        }
        prevBeat = cBeat;
	}
	return endDur - startDur;
}				
/********************************/
- (BOOL)shouldBeamNow:(float)durPos :(float *)startDur
{
    register int i;
    int prevBeat = 0;
    int cBeat = 0;
    float c32 = durRound(durPos * 8.0);
    for (i = 0; i < BEAT_ARRAY_SIZE; i++) {
        cBeat = beatArray[i];
        if ((float)cBeat > c32 || cBeat == 0) {
            return NO;
        }
        if ((float)cBeat == c32) {
            *startDur = durRound(((float)prevBeat) / 8.0);
            return YES;
        }
        prevBeat = cBeat;
    }
    return NO;
}
/********************************/
/********************************/
/********************************/
/********************************/
- (BOOL)checkSameBeat:(float)startBeat :(float)endBeat
{
    float start32 = durRound(startBeat * 8.0);
    float end32 = durRound(endBeat * 8.0);
	int index1 = [self beatIndex:start32];
	int index2 = [self beatIndex:end32];
	if (index1 == index2) return YES;
	return NO;
}
/*******************************/
- (int)beatGroupOf:(float)durPos
{
    int cBeat = 0;
	int index = 0;
	int i;
    float dur32 = durRound(durPos * 8.0);
    for (i = 0; i < BEAT_ARRAY_SIZE; i++) {
        cBeat = beatArray[i];
        if ((float)cBeat > dur32 || cBeat == 0) {
            return index;
		}
		index++;
	}
	return index;
}
/*******************************/
- (int)beatIndex:(float)durPos  // this has already been multiplied by 8
{	
	int i;
    int cBeat = 0;
	int index = 0;
    for (i = 0; i < BEAT_ARRAY_SIZE; i++) {
        cBeat = beatArray[i];
        if ((float)cBeat > durPos || cBeat == 0) {
            return index;
        }
		index++;
	}
	return index;
}
/*******************************/
- (BOOL)checkFullBeat:(float)startPos :(float)endPos
{
	int i;
    float start32 = durRound(startPos * 8.0);
    float end32 = durRound(endPos * 8.0);
	int cBeat, cBeat2;
	for (i = 0; i < BEAT_ARRAY_SIZE - 1; ++i) {
		cBeat = beatArray[i];
		if ((float)cBeat > start32 || cBeat == 0) return NO;
		if ((float)cBeat == start32) {
			cBeat2 = beatArray[i+1];
			if ((float)cBeat2 == end32) return YES;
		}
	}
	return NO;
}
/********************************/
- (BOOL)isAlignedToBeat:(float)durPos
{
	int i;
	int cBeat;
    float start32 = durRound(durPos * 8.0);
	if (start32 == 0.0) return YES;
 	for (i = 0; i < BEAT_ARRAY_SIZE; ++i) {
		cBeat = beatArray[i];
		if ((float)cBeat > start32 || cBeat == 0) return NO;
		if ((float)cBeat == start32) return YES;
	}
	return NO;
}
/********************************/
/********************************/
/********************************/
/********************************/
- (float)getStartDurBefore:(float)thisDur
{
    register int i;
    int prevBeat = 0;
    int cBeat = 0;
    float c32 = durRound(thisDur * 8.0);
    for (i = 0; i < BEAT_ARRAY_SIZE; i++) {
        cBeat = beatArray[i];
        if ((float)cBeat >= c32 || cBeat == 0) {
            return durRound(((float)prevBeat) / 8.0);
        }
        prevBeat = cBeat;
    }
    return 0.0;
}
/********************************/
#define BUTTON_OFFSET 10.0
#define DURATION_DISPLAY_LEFT 16.0
- (void)drawScoreDuration
{
    char theNum[12];	
	MSpine *wSpine = [score spineFromMeasure:measureNum];
    float x1 = [wSpine endMeasure] - DURATION_DISPLAY_LEFT;
	float y1 = [[[wSpine buttons] lastObject] yPos] + BUTTON_OFFSET;	
	int minutes = measureEndDur / 60;
	float seconds = measureEndDur - (minutes * 60);
	
	
    if ([NSGraphicsContext currentContextDrawingToScreen] && measureEndDur > 0.0) {
		if (minutes < 1) {
			if (seconds < 10.0) sprintf((char *)theNum,"0%1.2f\"", seconds);
			else sprintf((char *)theNum,"%2.2f\"", seconds);
		}
        else {
			if (seconds < 10.0) sprintf((char *)theNum,"%d\' 0%1.2f\"", minutes, seconds);
			else sprintf((char *)theNum,"%d\' %2.2f\"", minutes, seconds);
		}
        [DRAWER placeColouredCharAt:(char *)theNum :x1 :y1 :[NSFont fontWithName:@"Helvetica" size:10.0] :nathanColor];
	}
}
/********************************/
- (float)realFullMeasureDur
{
    return (float)(numBeats * 4.0 / realDenom);
}

/********************************/
- (float)fullMeasureDur
{
    return (float)(numBeats * [self beatMultiplier]);
}
- (float)rigidBeatFormatter
{
    switch (typeBeats) {
		case 1: return 4.0;
		case 2: return 2.0;
		case 4: return 1.0;
		case 8: return 0.5;
		case 16: return 0.25;
		case 32: return 0.125;
	}	
	return 1.0;
}
/********************************/

- (float)beatFormatter
/*
{
    switch (typeBeats) {
		case 1: return 6.12;
        case 2: return 3.50;
        case 4: return 2.0;
        case 8: return 1.14;
        case 16: return 0.65;
        case 32: return 0.37;
    }
	return 2.0;
}
*/
{
    switch (typeBeats) {
		case 1: return 3.06;
        case 2: return 1.75;
        case 4: return 1.0;
        case 8: return 0.57;
        case 16: return 0.327;
        case 32: return 0.187;
    }
    return 1.0;
}

/********************************/
- (int)num32nds
{
	return (int)(([self beatMultiplier] * 8.0) * numBeats);
}
/********************************/
- (float)beatMultiplier
{
    switch (typeBeats) {
        case 1: return 4.0;
        case 2: return 2.0;
        case 4: return 1.0;
        case 8: return 0.5;
        case 16: return 0.25;
        case 32: return 0.125;
    }
    return 1.0;
}
/********************************/
- (float)beatSpace
{
    return [self beatFormatter] * numBeats;
}
/********************************/
- (float)realBeat:(float)spineBeat
{
    switch (typeBeats) {
        case 1: return 4.0 * spineBeat;
        case 2: return 2.0 * spineBeat;
        case 4: return 1.0 * spineBeat;
        case 8: return 0.5 * spineBeat;
        case 16: return 0.25 * spineBeat;
        case 32: return 0.125 * spineBeat;
    }
    return spineBeat;
}
/********************************/
- (float)beatsFromDuration:(float)dur;
{
    switch (typeBeats) {
        case 1: return 0.25 * dur;
        case 2: return 0.5 * dur;
        case 4: return 1.0 * dur;
        case 8: return 2.0 * dur;
        case 16: return 4.0 * dur;
        case 32: return 8.0 * dur;
    }
    return 0.0;
}
/********************************/
- (void)recalcMeasureRect
{
    NSMutableArray *aVoice;
    id image;
    Measure *measure;
    NSEnumerator *enum1, *enum2;
    [self setMeasureRect];
    enum1 = [[score voices] objectEnumerator];
    while ((aVoice = [enum1 nextObject])) {
        measure = [aVoice objectAtIndex:measureNum];
        if (![measure hidden]) {
            enum2 = [[measure noteList] objectEnumerator];
            while ((image = [enum2 nextObject])) {
                [self adjustMeasureRect:image];
            }
        }
    }
}
/********************************/
- (void)adjustMeasureRect:(id)theImage
{
    NSRect imageRect = [theImage getEraseRect];
    if (NSContainsRect(measureRect , imageRect)) return;
    else measureRect  = NSUnionRect(imageRect , measureRect);
}
/********************************/
- (void)quickMeasureRedraw:(NSRect)eraseRect
{
//    [[score pageView] lockFocus]; //ADDED
    [self eraseMeasureRect];
    [self redrawStaves];
    [self redrawKeySig];
    [self redrawBarline];
    [self redrawSpine];
    [score drawVoicesInMeasure:measureNum];
//    [[score pageView] unlockFocus]; //ADDED
    [score doCache:eraseRect];
//    [[score window] flushWindow];
}
/********************************/
- (void)measureRedrawNoCheck
{
    [score drawVoicesInMeasure:measureNum];
    [self redrawKeySig];
    [self redrawBarline];
    [self redrawSpine];
}
/********************************/
- (void)measureRedraw
{
    System *theSystem = [[score page] systemFromMeasure:measureNum];
//    [[score pageView] lockFocus]; //ADDED
    [self eraseMeasureRect];
    if ([[score page] firstInSystem:measureNum]) {
        [[theSystem brace] drawImage];
        [theSystem drawSystemClefs];
        [theSystem drawSystemKeySig];
        [theSystem redrawSystemButtons];
    }
    [self redrawStaves];
    [self redrawKeySig];
    [self redrawBarline];
    [self redrawSpine];
    [score drawVoicesInMeasure:measureNum];
    [self checkOtherMeasures];
    [self checkAboveAndBelow];
    [theSystem drawGraphicsExcept:measureNum];
//    [[score pageView] unlockFocus]; //ADDED
    [score doCache:measureRect];
//    [[score window] flushWindow];
}
/********************************/
- (void)measureRedraw2
{
    System *theSystem = [[score page]systemFromMeasure:measureNum];
    //	[[[score cache] contentView] lockFocus];
//    [[score pageView] lockFocus]; //ADDED
    [self eraseMeasureRect];
    if ([[score page] firstInSystem:measureNum]) {
        [[theSystem brace] drawImage];
        [theSystem drawSystemClefs];
        [theSystem drawSystemKeySig];
        [theSystem redrawSystemButtons];
    }
    [self redrawStaves];
    [self redrawKeySig];
    [self redrawBarline];
    [self redrawSpine];
    [score drawVoicesInMeasure:measureNum];
    [theSystem drawGraphicsExcept:measureNum];
    /*	[self checkOtherMeasures]; */
    [self checkAboveAndBelow];
    //	[[[score cache] contentView] unlockFocus];
//    [[score pageView] unlockFocus]; //ADDED
    [score doCache:measureRect];
}
/********************************/
- (void)checkOtherMeasures
{
    [self checkPreviousMeasure];
    [self checkNextMeasure];
}
/********************************/
- (void)checkNextMeasure
{
    if ([[score page] lastInSystem:measureNum] == NO) {
        measureRect = NSInsetRect(measureRect , 2.0 , 0.0);
        if (!NSIsEmptyRect(NSIntersectionRect(measureRect , [[[score mInfoList] objectAtIndex:measureNum+1] measureRect]))){
            [[[score mInfoList] objectAtIndex:measureNum+1] measureRedrawNoCheck];
        }
        measureRect = NSInsetRect(measureRect , -2.0 , 0.0);
    }
}
/********************************/
- (void)checkPreviousMeasure
{
    if ([[score page] firstInSystem:measureNum] == NO) {
        measureRect = NSInsetRect(measureRect , 2.0 , 0.0);
        if (!NSIsEmptyRect(NSIntersectionRect(measureRect , [[[score mInfoList] objectAtIndex:measureNum-1] measureRect]))) {
            [[[score mInfoList] objectAtIndex:measureNum-1] measureRedrawNoCheck];
        }
        measureRect = NSInsetRect(measureRect , -2.0 , 0.0);
    }
}
/********************************/
- (void)checkAbove
{
    System *pSystem = [[score page] prevSystem:[[score page] systemFromMeasure:measureNum]];
    if (pSystem != nil) {
        [pSystem calcSystemRect];
        if ([pSystem bottom] < NSMaxY(measureRect)) {
            [pSystem redrawSystem];
        }
    }
}
/********************************/
- (void)checkBelow
{
    System *nSystem = [[score page] nextSystem:[[score page] systemFromMeasure:measureNum]];
    if (nSystem != nil) {
        [nSystem calcSystemRect];
        if ([nSystem top] > NSMinY(measureRect)) {
            [nSystem redrawSystem];
        }
    }
}
/********************************/
- (void)removeTimeSig:(id)tsObj
{
    if (timeSig) [timeSig removeTimeSig:tsObj];
}
/********************************/
- (void)checkAboveAndBelow
{
    [self checkAbove];
    [self checkBelow];
}
/********************************/
- (void)setMeasureRect
{
    MSpine *wSpine = [score spineFromMeasure:measureNum];
    if (displayKeySig) {
        measureRect.origin.x = [keySigObj x1] + BL_OFFSET;
        measureRect.size.width = ([[wSpine barline] x1] - [keySigObj x1]);
    }
    else 	{
        measureRect.origin.x = BL_OFFSET + [wSpine xStart] +
        [[wSpine systemStaff] x1];
        measureRect.size.width = [wSpine mWidth] + BL_OFFSET;
    }
    if ([[score controller] lyricButtonsOn]) {
        measureRect.origin.y = [[[[score findSystemFromMeasure:measureNum]
            lyricButtons] lastObject] yPos] - LYRIC_BUTTON_HHEIGHT;
    }
    else {
        measureRect.origin.y = [[[[score findSystemFromMeasure:measureNum]
            staffButtons] lastObject] yPos] - LYRIC_BUTTON_HHEIGHT;
    }
    measureRect.size.height = ([[wSpine systemStaff] y1] +
                               [[wSpine systemStaff] pointSize] + BUTTON_HEIGHT + BUTTON_OFFSET) - measureRect.origin.y;
}
/********************************/
- (int)getBarlineAt:(int)gNum
{
    id sysBarline = [[score spineFromMeasure:measureNum] barline];
    if (sysBarline) return [sysBarline barlineTypeAt:gNum];
    else return BARLINE;
}
/********************************/
- (void)setMeasureNum:(int)num
{
    measureNum = num;
    countMeasureNum = num;
}
/********************************/
- (void)setMeasureNumOnly:(int)num
{
    measureNum = num;
}
/********************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/********************************/
- (int)numBeats
{
    return numBeats;
}
/********************************/
- (int)typeBeats
{
    return typeBeats;
}
/********************************/
- (void)redrawBarline
{
    MSpine *wSpine = [[score page] getMSpine:measureNum];
    [wSpine drawBarline];
}
/********************************/
- (void)redrawKeySig
{
    if (displayKeySig) [keySigObj drawImage];
}
/********************************/
- (void)redrawSpine
{
    id button;
    MSpine *wSpine = [[score page] getMSpine:measureNum];
    NSEnumerator *enum1 = [[wSpine spineButtons] objectEnumerator];
    while ((button = [enum1 nextObject])) [button display];
}
/********************************/
- (void)eraseMeasureRect
{
    [[score documentView] setNeedsDisplayInRect:measureRect];
}
/********************************/
- (void)redrawStaves
{
    System *system = [[score page] systemFromMeasure:measureNum];
    [system drawSystemStaves];
}
/********************************/
- (void)updateMeasureRect
{
    MSpine *wSpine = [score spineFromMeasure:measureNum];
    if ([[[wSpine spineButtons] lastObject] xPos] > NSMaxX(measureRect)){
        measureRect.size.width = ([[[wSpine spineButtons] lastObject] xPos] -
                                  measureRect.origin.x) + BL_OFFSET;
    }
}
/********************************/
- (NSRect)measureRect
{
    return measureRect;
}
/********************************/
- (float)top
{
    return NSMaxY(measureRect);
}
/********************************/
- (float)bottom
{
    return NSMinY(measureRect);
}
/********************************/
/********************************/
- (int)measureNum
{
    return measureNum;
}
/********************************/
- (BOOL) displayTimeSig;
{
    return displayTimeSig;
}
/********************************/
- (SystemTimeSig *)timeSig
{
    return timeSig;
}
/********************************/
- (void)setDisplayTimeSig:(BOOL)yesOrNo
{
    displayTimeSig = yesOrNo;
}
/********************************/
- (void)setTimeSig:(SystemTimeSig *)timeSigImage
{
    timeSig = timeSigImage;
}
/********************************/
- (ScoreView *)score
{
    return score;
}
/********************************/
- (void)clearMeasureNumber
{
     measureNumber = nil;
}
/********************************/
- (MeasureNumber *)measureNumber
{
    return measureNumber;
}
/********************************/
- (void)setDisplayKeySig:(BOOL)yesOrNo
{
    displayKeySig = yesOrNo;
}
/********************************/
- (BOOL)displayKeySig;
{
    return displayKeySig;
}
/********************************/
- (BOOL)displayBeginRepeat
{
	MSpine *spine = [score spineFromMeasure:measureNum];
	if ([[spine barline] hasBeginRepeat]) return YES;
	return NO;
}
/********************************/
- (float)beginRepeatWidth
{
	return [[[score spineFromMeasure:measureNum] barline] pointSize] * REPEAT_BARLINE_SHIFT;
}
/********************************/
- (SystemKeySig *)keySigObj
{
    return keySigObj;
}
/********************************/
- (void)setKeySigObj:(SystemKeySig *)keySigImage
{
    keySigObj = keySigImage;
}
/********************************/
- (NSMutableArray *)keySigTypeList
{
    return keySigTypeList;
}
/********************************/
- (BOOL)excluded
{
    return excluded;
}
/********************************/
- (void)setExcluded:(BOOL)yesOrNo;
{
    excluded = yesOrNo;
}
/********************************/
- (int)countMeasureNum
{
    return countMeasureNum;
}
/********************************/
- (void)setCountMeasureNum:(int)newCount
{
    countMeasureNum = newCount;
}
/********************************/
- (int)startCountAt
{
    return startCountAt;
}
/********************************/
- (void)setStartCountAt:(int)newCount
{
    startCountAt = newCount;
}
/********************************/
- (void)setTSBeats:(int)newTSBeats
{
    tSBeats = newTSBeats;
}
/********************************/
- (int)tSBeats
{
    return tSBeats;
}
/********************************/
- (void)writeNWMeasureNumber:(NSMutableData *)outStream
{
    if (measureNumber) {
        [measureNumber writeNWImage:outStream];
    }
}
/********************************/
// use encodeNum and encodeDenom to set the beat pattern starting at index
// the values are the number of 32nds 
// the new index is returned
- (void)calcBeatArray2
{
    int n1, n2, n3, n4, n5, n6, de1, de2, de3, de4, de5, de6, i;
    int index = 0;
    int n32 = 0;
    int en = encodeNum;
    int ed = encodeDenom;
    if (en == NEW_COMMON_CODE && ed == NEW_COMMON_CODE) {
        en = 4; 
        ed = 4;
    }
    else if (en == NEW_CUT_CODE && ed == NEW_CUT_CODE) {
        en = 2;
        ed = 2;
    }
	for (i = 0; i < BEAT_ARRAY_SIZE; i++) beatArray[i] = 0;
	n1 = n2 = n3 = n4 = n5 = n6 = de1 = de2 = de3 = de4 = de5 = de6 = 0;
	n6 = en / TSSIX_MULT;
	en = en % TSSIX_MULT;
	n5 = en / TSFIVE_MULT;
	en = en % TSFIVE_MULT;
	n4 = en / TSFOUR_MULT;
	en = en % TSFOUR_MULT;
	n3 = en / TSTHREE_MULT;
	en = en % TSTHREE_MULT;
	n2 = en / TSTWO_MULT;
	en = en % TSTWO_MULT;
	n1 = en;
	de6 = ed / TSSIX_MULT;
	ed = ed % TSSIX_MULT;
	de5 = ed / TSFIVE_MULT;
	ed = ed % TSFIVE_MULT;
	de4 = ed / TSFOUR_MULT;
	ed = ed % TSFOUR_MULT;
	de3 = ed / TSTHREE_MULT;
	ed = ed % TSTHREE_MULT;
	de2 = ed / TSTWO_MULT;
	ed = ed % TSTWO_MULT;
	de1 = ed;
	index = [self calcBeatArrayUsingNum:n1 denom:de1 at:index starting:&n32];
	if (n2) index = [self calcBeatArrayUsingNum:n2 denom:de2 at:index starting:&n32];
	if (n3) index = [self calcBeatArrayUsingNum:n3 denom:de3 at:index starting:&n32];
	if (n4) index = [self calcBeatArrayUsingNum:n4 denom:de4 at:index starting:&n32];
	if (n5) index = [self calcBeatArrayUsingNum:n5 denom:de5 at:index starting:&n32];
	if (n6) index = [self calcBeatArrayUsingNum:n6 denom:de6 at:index starting:&n32];
}
/********************************/
- (void)calcBeatArray
{
    int n1, n2, n3, n4, n5, n6, de1, de2, de3, de4, de5, de6, i;
    int index = 0;
    int n32 = 0;
    int en = encodeNum;
    int ed = encodeDenom;
    if (en == NEW_COMMON_CODE) {
        en = 4; 
        ed = 4;
    }
    else if (en == NEW_CUT_CODE) {
        en = 2;
        ed = 2;
    }
	for (i = 0; i < BEAT_ARRAY_SIZE; i++) beatArray[i] = 0;
	n1 = n2 = n3 = n4 = n5 = n6 = de1 = de2 = de3 = de4 = de5 = de6 = 0;
	n6 = en / TSSIX_MULT;
	en = en % TSSIX_MULT;
	n5 = en / TSFIVE_MULT;
	en = en % TSFIVE_MULT;
	n4 = en / TSFOUR_MULT;
	en = en % TSFOUR_MULT;
	n3 = en / TSTHREE_MULT;
	en = en % TSTHREE_MULT;
	n2 = en / TSTWO_MULT;
	en = en % TSTWO_MULT;
	n1 = en;
	de6 = ed / TSSIX_MULT;
	ed = ed % TSSIX_MULT;
	de5 = ed / TSFIVE_MULT;
	ed = ed % TSFIVE_MULT;
	de4 = ed / TSFOUR_MULT;
	ed = ed % TSFOUR_MULT;
	de3 = ed / TSTHREE_MULT;
	ed = ed % TSTHREE_MULT;
	de2 = ed / TSTWO_MULT;
	ed = ed % TSTWO_MULT;
	de1 = ed;
	index = [self calcBeatArrayUsingNum:n1 denom:de1 at:index starting:&n32];
	if (n2) index = [self calcBeatArrayUsingNum:n2 denom:de2 at:index starting:&n32];
	if (n3) index = [self calcBeatArrayUsingNum:n3 denom:de3 at:index starting:&n32];
	if (n4) index = [self calcBeatArrayUsingNum:n4 denom:de4 at:index starting:&n32];
	if (n5) index = [self calcBeatArrayUsingNum:n5 denom:de5 at:index starting:&n32];
	if (n6) index = [self calcBeatArrayUsingNum:n6 denom:de6 at:index starting:&n32];
}
/********************************/
- (int)calcBeatArrayUsingNum:(int)n denom:(int)d at:(int)index starting:(int *)n32
{
    int total;
    int inc = 8;
    switch (d) {
        case 1: inc = 32; break;
        case 2: inc = 16; break;
        case 4: inc = 8; break;
        case 8: inc = 4; break;
        case 16: inc = 2; break;
        case 32: inc = 1; break;
   }
   if (index < BEAT_ARRAY_SIZE) {
	   total = (inc * n) + *n32;
	   if (n == 2 && d > 4) {
			beatArray[index++] = 2 * inc;
			*n32 = 2 * inc;
		}
		else if (n == 4 && d > 4) {
			beatArray[index++] = 2 * inc;
			beatArray[index++] = 4 * inc;
		   *n32 = 4 * inc;
		}
		else if (n == 5 && d > 4) {
			beatArray[index++] = 3 * inc;
			beatArray[index++] = 5 * inc;
			*n32 = 5 * inc;
		}
		else if (n == 7 && d > 4) {
			beatArray[index++] = 2 * inc;
			beatArray[index++] = 4 * inc;
			beatArray[index++] = 7 * inc;
			*n32 = 7 * inc;
		}
		else if (n == 8 && d <= 4) {
			beatArray[index++] = 4 * inc;
			beatArray[index++] = 8 * inc;
		   *n32 = 8 * inc;
		}
		else if (n == 10 && d > 4) {
			beatArray[index++] = 4 * inc;
			beatArray[index++] = 7 * inc;
			beatArray[index++] = 10 * inc;
			*n32 = 10 * inc;
		}
		else if (n == 11 && d > 4) {
			beatArray[index++] = 4 * inc;
			beatArray[index++] = 8 * inc;
			beatArray[index++] = 11 * inc;
			*n32 = 11 * inc;
		}
		else if (n == 13 && d > 4) {
			beatArray[index++] = 4 * inc;
			beatArray[index++] = 8 * inc;
			beatArray[index++] = 13 * inc;
			*n32 = 13 * inc;
		}
		else if (n == 14 && d > 4) {
			beatArray[index++] = 4 * inc;
			beatArray[index++] = 8 * inc;
			beatArray[index++] = 11 * inc;
			beatArray[index++] = 14 * inc;
			*n32 = 14 * inc;
		}
		else if (n == 16 && d > 4) {
			beatArray[index++] = 4 * inc;
			beatArray[index++] = 8 * inc;
			beatArray[index++] = 12 * inc;
			beatArray[index++] = 16 * inc;
			*n32 = 16 * inc;
		}
		else {
			if ((n > 3 && n % 3 == 0) || ( n == 3 && inc <= 4)) inc *= 3;
			while (*n32 < total) {
				*n32 += inc;
				beatArray[index++] = *n32;
			}
		}
	}
    return index;
}
/********************************/
- (void)setBeatArrayWith:(BeatArray *)bArray
{
    register int i;
	NSLog(@"setting beatArraywith %d %d %d %d...", (*bArray)[0],(*bArray)[1], (*bArray)[2], (*bArray)[3]);  
    for (i = 0; i < NUM_BEATS; i++) beatArray[i] = (*bArray)[i];
}
/********************************/
- (void)copyBeatArrayFrom:(MeasureInfo *)oldM
{
    register int i;
    for (i = 0; i < BEAT_ARRAY_SIZE; i++) beatArray[i] = [oldM getBeatArrayAt:i];  
}
/********************************/
- (int)getBeatArrayAt:(int)index
{
    return beatArray[index];
}
/********************************/
- (void)linkObjects:(ScoreView *)theScore
{
    System *system;
    MSpine *spine;
    score = theScore;
//    NSLog(@"measure number %d", measureNum);
	system = [theScore existingSystemFromMeasure:measureNum];
	spine = [theScore spineFromMeasure:measureNum];  
	[measureNumber setNAScore:theScore];
	[measureNumber setMInfo:self];
	[timeSig setNAScore:score];
	[timeSig setStaffList:[system staffList]];
	[timeSig setSpine:spine];
	[timeSig linkObjects:theScore];
	[keySigObj setNAScore:theScore];
	[keySigObj setClefList:clefDataList];
	[keySigObj setStaffList:[system staffList]];
	//ADDED TO FIX A POSSIBLE BUG
	[keySigObj resetMeasureNumbers:measureNum];
	//ADDED TO FIX A POSSIBLE BUG

	[keySigObj linkObjects:theScore];
}
/********************************/
#define OLD_START_COUNT -1  // replace the old with the new in older files...
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	
	if ([CONTROLLER importFromIPad] == YES) {
		measureRect.origin.x = [aDecoder decodeFloatForKey:@"measureRect.x"];  // WAS IOS_MULT
		measureRect.origin.y = [aDecoder decodeFloatForKey:@"measureRect.y"]; // WAS IOS_MULT
		measureRect.size.width = [aDecoder decodeFloatForKey:@"measureRect.w"]; // WAS IOS_MULT
		measureRect.size.height = [aDecoder decodeFloatForKey:@"measureRect.h"]; // WAS IOS_MULT

		numBeats = [aDecoder decodeIntForKey:@"numBeats"];
		typeBeats = [aDecoder decodeIntForKey:@"typeBeats"];
		tSBeats = [aDecoder decodeIntForKey:@"tSBeats"];
		measureNum = [aDecoder decodeIntForKey:@"measureNum"];
		countMeasureNum = [aDecoder decodeIntForKey:@"countMeasureNum"];
		displayTimeSig = [aDecoder decodeBoolForKey:@"displayTimeSig"];
		displayKeySig = [aDecoder decodeBoolForKey:@"displayKeySig"];
		excluded = [aDecoder decodeBoolForKey:@"excluded"];
		if (activity == OPENING_FILE && rVersion <= 57) startCountAt = NO_START_COUNT;
		else startCountAt = [aDecoder decodeIntForKey:@"startCountAt"];
		if (activity == OPENING_FILE && rVersion < 273 && startCountAt == OLD_START_COUNT) startCountAt = NO_START_COUNT;
		measureNumber = [aDecoder decodeObjectForKey:@"measureNumber"];
		keySigTypeList = [aDecoder decodeObjectForKey:@"keySigTypeList"];
		timeSig = [aDecoder decodeObjectForKey:@"timeSig"];
		keySigObj = [aDecoder decodeObjectForKey:@"keySigObj"];
		clefDataList = [aDecoder decodeObjectForKey:@"clefDataList"];
		if (activity == OPENING_FILE && rVersion < 151) {
			encodeNum = numBeats;
			encodeDenom = typeBeats;
			[self calcBeatArray];
		}
		else {
			encodeNum = [aDecoder decodeIntForKey:@"encodeNum"];
			encodeDenom = [aDecoder decodeIntForKey:@"encodeDenom"];
			NSMutableArray *tempArray1 = [aDecoder decodeObjectForKey:@"beatArray"];
			NSEnumerator *enum1 = [tempArray1 objectEnumerator];
			NSNumber *number;
			int counter = 0;
			while ((number = [enum1 nextObject]) && counter < BEAT_ARRAY_SIZE ) {
				beatArray[counter++] = [number shortValue];
			}
		}
		if (activity == OPENING_FILE && rVersion < 293) {
			if (encodeNum == CUT_CODE || encodeNum == 3300) {
				encodeNum = NEW_CUT_CODE;			
			}
			else if(encodeNum == COMMON_CODE || encodeNum == 3400) {
				encodeNum = NEW_COMMON_CODE;
			}
		}
		if (activity == OPENING_FILE && rVersion < 295) realDenom = typeBeats;
		else realDenom = [aDecoder decodeIntForKey:@"realDenom"];
	}
	else {

		measureRect = [aDecoder decodeRect];
		[aDecoder decodeValuesOfObjCTypes:"iiiii", &numBeats, &typeBeats, &tSBeats,&measureNum,
			&countMeasureNum];
		[aDecoder decodeValuesOfObjCTypes:"ccc", &displayTimeSig, &displayKeySig, &excluded];
		if (activity == OPENING_FILE && rVersion <= 57)
			startCountAt = NO_START_COUNT;
		else [aDecoder decodeValueOfObjCType:"i" at:&startCountAt];
		if (activity == OPENING_FILE && rVersion < 273 && startCountAt == OLD_START_COUNT) startCountAt = NO_START_COUNT;
		measureNumber = [aDecoder decodeObject] ;
		keySigTypeList = [aDecoder decodeObject] ;
		timeSig = [aDecoder decodeObject];
		keySigObj = [aDecoder decodeObject];
		clefDataList = [aDecoder decodeObject];
		if (activity == OPENING_FILE && rVersion < 151) {
			encodeNum = numBeats;
			encodeDenom = typeBeats;
			[self calcBeatArray];
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"ii", &encodeNum, &encodeDenom];
			[aDecoder decodeArrayOfObjCType:"s" count:BEAT_ARRAY_SIZE at:&beatArray];
		}

		if (activity == OPENING_FILE && rVersion < 293) {
			if (encodeNum == CUT_CODE || encodeNum == 3300) {
				encodeNum = NEW_CUT_CODE;			
			}
			else if(encodeNum == COMMON_CODE || encodeNum == 3400) {
				encodeNum = NEW_COMMON_CODE;
			}
		}
		if (activity == OPENING_FILE && rVersion < 295) realDenom = typeBeats;
		else [aDecoder decodeValueOfObjCType:"i" at:&realDenom];
 	}
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {   
		int i; 
		[aCoder encodeFloat:measureRect.origin.x forKey:@"measureRect.x"];
		[aCoder encodeFloat:measureRect.origin.y forKey:@"measureRect.y"];
		[aCoder encodeFloat:measureRect.size.width forKey:@"measureRect.w"];
		[aCoder encodeFloat:measureRect.size.height forKey:@"measureRect.h"];
		[aCoder encodeInt:numBeats forKey:@"numBeats"];
		[aCoder encodeInt:typeBeats forKey:@"typeBeats"];
		[aCoder encodeInt:tSBeats forKey:@"tSBeats"];
		[aCoder encodeInt:measureNum forKey:@"measureNum"];
		[aCoder encodeInt:countMeasureNum forKey:@"countMeasureNum"];
		[aCoder encodeBool:displayTimeSig forKey:@"displayTimeSig"];
		[aCoder encodeBool:displayKeySig forKey:@"displayKeySig"];
		[aCoder encodeBool:excluded forKey:@"excluded"];
		[aCoder encodeInt:startCountAt forKey:@"startCountAt"];
		[aCoder encodeObject:measureNumber forKey:@"measureNumber"];  
		[aCoder encodeObject:keySigTypeList forKey:@"keySigTypeList"];  
		[aCoder encodeObject:timeSig forKey:@"timeSig"];  
		[aCoder encodeObject:keySigObj forKey:@"keySigObj"];  
		[aCoder encodeObject:clefDataList forKey:@"clefDataList"];  
		[aCoder encodeInt:encodeNum forKey:@"encodeNum"];
		[aCoder encodeInt:encodeDenom forKey:@"encodeDenom"];
		NSMutableArray *tempArray = [[NSMutableArray alloc] initWithCapacity:BEAT_ARRAY_SIZE];        
		for (i = 0; i < BEAT_ARRAY_SIZE; ++i) [tempArray addObject:[NSNumber numberWithShort:beatArray[i]]];
		[aCoder encodeObject:tempArray forKey:@"beatArray"];
		[tempArray removeAllObjects];
		[aCoder encodeInt:realDenom forKey:@"realDenom"];
	}
	else {

		[aCoder encodeRect:measureRect];
		[aCoder encodeValuesOfObjCTypes:"iiiii", &numBeats, &typeBeats, &tSBeats, &measureNum,
			&countMeasureNum];
		[aCoder encodeValuesOfObjCTypes:"ccc", &displayTimeSig, &displayKeySig, &excluded];
		[aCoder encodeValuesOfObjCTypes:"i", &startCountAt];
		[aCoder encodeObject:measureNumber];
		[aCoder encodeObject:keySigTypeList];
		[aCoder encodeObject:timeSig];
		[aCoder encodeObject:keySigObj];
		[aCoder encodeObject:clefDataList];
		[aCoder encodeValuesOfObjCTypes:"ii", &encodeNum, &encodeDenom];
		[aCoder encodeArrayOfObjCType:"s" count:BEAT_ARRAY_SIZE at:&beatArray];
		[aCoder encodeValuesOfObjCTypes:"i", &realDenom];
	}
}
/******************************/
- (void)setMeasureRect:(NSRect)newRect { measureRect = newRect; }
- (void)setMeasureNumber:(MeasureNumber *)newM { measureNumber = newM; }
- (void)setKeySigTypeList:(NSMutableArray *)kSList { keySigTypeList = kSList; }
- (void)setClefDataList:(NSMutableArray *)cDList { clefDataList = cDList; }
- (void)setEncodeNum:(int)val { encodeNum = val; }
- (void)setEncodeDenom:(int)val { encodeDenom = val; }
- (int)encodeNum{ return encodeNum; }
- (int)encodeDenom{ return encodeDenom; }
/*******************************/
- (void)setEncode:(int)eNum :(int)eDenom
{
    encodeNum = eNum;
    encodeDenom = eDenom;
    [self calcBeatArray];
}
/*******************************/
- (void)resetMeasureNumberBy:(int)del
{
	measureNum -= del;
	countMeasureNum -= del;
	[measureNumber setNumber:countMeasureNum + [score startMeasureNumber]];
	[keySigObj resetMeasureNumbers:measureNum];
	[timeSig resetMeasureNumbers:measureNum];
}
/*******************************/
- (void)setScoreDurations:(float)sTime :(float)eTime
{
	measureStartDur = sTime;
	measureEndDur = eTime;
}
- (float)measureStartDur { return measureStartDur; }
- (float)measureEndDur { return measureEndDur; }

- (int)realDenom { return realDenom; }
- (void)setRealDenom:(int)rd { realDenom = rd; };
/*******************************/
- (float)tempoMultiplier
{
	return (float)realDenom / (float)typeBeats;
}
/*******************************/
- (float)getTimeSignatureSizeOnStaff:(int)gNum 
{
	return [timeSig getTSSizeAt:gNum];
}
/*******************************/
// this is a fixed area above and below the staves for scrolling purposes only.
- (NSRect)scrollRect
{
    NSRect scrollRect;
    MSpine *wSpine = [score spineFromMeasure:measureNum];
    System *system = [score findSystemFromMeasure:measureNum];
    scrollRect.origin.x = BL_OFFSET + [wSpine xStart] + [[wSpine systemStaff] x1];
    scrollRect.size.width = [wSpine mWidth] + BL_OFFSET;
    scrollRect.origin.y = [[system bottomStaff] y1];
    scrollRect.size.height = ([[system topStaff] y1] + [[system topStaff] pointSize]) - scrollRect.origin.y;
    scrollRect.origin.y -= 72.0;
    scrollRect.size.height += 144.0;
    
    return scrollRect;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [newObj setMeasureRect:measureRect];
    [newObj setTimeSig:numBeats :typeBeats];
    [newObj setTSBeats:tSBeats];
    [newObj setMeasureNum:measureNum];
    [newObj setCountMeasureNum:countMeasureNum];
    [newObj setDisplayTimeSig:displayTimeSig];
    [newObj setDisplayKeySig:displayKeySig];
    [newObj setExcluded:excluded];
    [newObj setStartCountAt:startCountAt];
    [newObj setEncodeNum:encodeNum];
    [newObj setEncodeDenom:encodeDenom];
    [newObj setMeasureNumber:measureNumber];
    [newObj setKeySigTypeList:keySigTypeList];
    [newObj setKeySigObj:keySigObj];
    [newObj setTimeSig:timeSig];
    [newObj setClefDataList:clefDataList];
    [newObj calcBeatArray];
	[newObj setScoreDurations:measureStartDur :measureEndDur];
	[newObj setRealDenom:realDenom];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    MeasureInfo *newObj = [[MeasureInfo allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC MeasureInfo\n");
#endif	
    [keySigTypeList removeAllObjects];
    [clefDataList removeAllObjects];
}
/*******************************/
- (short *)beatArray { return &(beatArray[0]); }
/*******************************/
/********************************/
- (int)omDurOfMeasure
{
    return (iRound([self fullMeasureDur] * 1024));
}
/********************************/


@end
