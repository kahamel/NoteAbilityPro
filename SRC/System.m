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
#import "ScoreBuilder.h"
#import "MuteButton.h"
#import "SoloButton.h"
#import "CustomKeySig.h"

#define BUNITS 4800
#define CLEF_X 12
#define BL_OFFSET 2.0
#define BRACE_BOTTOM 12.0
#define CLEF_OFFSET ([[self topStaff] pointSize] *.75)
#define LYRIC_BELOW 20.0
#define PAST_BL ([[self topStaff] pointSize] / 12)
#define SPINE_MEASURES 3

#ifdef NA_VERSION_3

#define LOCK_Y_OFF 5.0
#define LOCK_X_OFF 32.0
//#define LOCK_HALFHEIGHT 10.0
//#define LOCK_HALFWIDTH 10.0
//#define LOCK_WIDTH 20.0
//#define LOCK_HEIGHT 20.0



#define LOCK_HALFHEIGHT 15.0
#define LOCK_HALFWIDTH 15.0
#define LOCK_WIDTH 30.0
#define LOCK_HEIGHT 30.0


#define FORMATBELOW 19.0
#define FORMATX1 2.0
#define FORMATWIDTH 26.0
#define FORMATHEIGHT 11.0
#define FORMATHALFHEIGHT 5.0
#define FORMATHALFWIDTH 13.0
#define FORMATXMID 15.0

#endif

#define SHIFTBELOW1 -2.0
#define SHIFTBELOW2 6.0
#define SHIFTX1 4.0
#define SHIFTX2 6.0
#define SHIFTWIDTH 18.0
#define SHIFTHEIGHT 7.0
#define SHIFTHALFHEIGHT 3.0
#define SHIFTHALFWIDTH 9.0
#define SHIFTXMID1 13.0
#define SHIFTXMID2 15.0
#define SPATIAL_ADD_INDENT ([[self topStaff] pointSize] *.5)

#define MUTE_BUTTON_WIDTH 13.0
#define MUTE_BUTTON_HEIGHT 9.0
#define SHIFTXMID1_SOLO 10.0
#define MUTE_YOFFSET 5.0


/*********************************/

@implementation System

/*********************************/
- (id)init
{
    self = [super init];
    if (self) {
        staffList = [[NSMutableArray alloc] initWithCapacity:2];
        hiddenStaffList = [[NSMutableArray alloc] initWithCapacity:2];
        clefList = [[NSMutableArray alloc] initWithCapacity:2];
        staffButtons = [[NSMutableArray alloc] initWithCapacity:2];
        lyricButtons = [[NSMutableArray alloc] initWithCapacity:2];
        muteButtons = [[NSMutableArray alloc] initWithCapacity:2];
        soloButtons = [[NSMutableArray alloc] initWithCapacity:2];
        systemSpine = [[NSMutableArray alloc] initWithCapacity:SPINE_MEASURES];
        hiddenSetup = [[NSMutableArray alloc] initWithCapacity:2];
        staffLabelOffset = .25 * INCH;
        staffLabelJust = RIGHT_JUST;
        systemLabelButton = nil;
        isLocked = NO;
    #ifdef NA_VERSION_3
        lockButton = nil;
    #endif
        displayCautionaryTimeSig = NO;
        displayCautionaryKeySig = NO;
        tsWidth = 0.0;
        ksWidth = 0.0;
        hideCautionaryKeySig = NO;
        hideCautionaryTimeSig = NO;
    }
    return self;
}
/*********************************/
- (void)initSystemSpine:(int)measures inScore:(id)theScore
{
    int i;
    MSpine *newSpine;
    score = theScore;
    for (i = 0; i < measures; i++) {
        newSpine = [[MSpine alloc] init];
        [systemSpine addObject:newSpine];
    }
    staffLabelJust = [score labelJust];
    staffLabelOffset = [score labelOffset];
}
/*********************************/
- (void)checkSystemClefs
{
    int cType, dType;
    id staff, clef;
    NSEnumerator *enumerator, *cEnumerator;
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:firstMeasure];
    enumerator = [staffList objectEnumerator];
    cEnumerator = [clefList objectEnumerator];
    // don't emumerate since we are changing during enumeration...
    int count = 0;
    while ((staff = [enumerator nextObject])) {
        clef = [clefList objectAtIndex:count++];
        cType = [mInfo clefOn:[staff gStaffNum] at:0.0];
        dType = [clef routineCode];
        if (cType != dType) [self replaceClefOn:[staff gStaffNum] with:cType];
    }
}
/*********************************/
- (void)replaceClefOn:(int)gNum with:(int)newClef
{
    id theClef;
    float yPos, xPos,pSize;
    int sNum = [self findStaffWithGNum:gNum];
    if (sNum != NO_STAFF) {
        pSize = [(NWClef *)[clefList objectAtIndex:sNum] pointSize];
        yPos = [[clefList objectAtIndex:sNum] y1];
        xPos = [[clefList objectAtIndex:sNum] x1];
        theClef = [[[score controller] chooser] setupImage:newClef :xPos :yPos :pSize];
        [theClef setStaffAssoc:[staffList objectAtIndex:sNum]];
        [clefList replaceObjectAtIndex:sNum withObject:theClef];
    }
}
/*********************************/
- (id)score
{
    return score;
}
/*********************************/
/*		this builds the spine from the previous mInfo data
we are past the end, use default values
*/
/*********************************/
- (void)addSpineFromMInfo:(NSMutableArray *)mInfoCopy :(int)mCounter :(id )theView
{
    int i;
    MeasureInfo *mInfo;
    int bNum, bType, realNum, realType, preBarline;
	float xWidth;
    float xPos = CLEF_OFFSET + ([[[score mInfoList] objectAtIndex:firstMeasure]
        displayKeySig] ? [[[[score mInfoList] objectAtIndex:firstMeasure]
            keySigObj] width] : 0.0);
	if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;
	xWidth = (([[self topStaff] x2]-[[self topStaff] x1]) - xPos) / mInSystem;
    for (i = 0; i < mInSystem; i++) {
        mInfo = (mCounter + i < [mInfoCopy count]) ?
        [mInfoCopy objectAtIndex:i + mCounter] : [mInfoCopy lastObject];
        bNum = [mInfo numBeats];
        bType = [mInfo typeBeats];
        if (bNum == NEW_COMMON_CODE) {
            realNum = COMMON_VALUE;
            realType = COMMON_VALUE;
        }
        else if (bNum == NEW_CUT_CODE) {
            realNum = CUT_VALUE;
            realType = CUT_VALUE;
        }
        else {
            realNum = bNum;
            realType = bType;
        }
        [[systemSpine objectAtIndex:i] setValues:[self topStaff]:xPos:xWidth
                                                                     :BUNITS:realNum:realType:theView:self:i+firstMeasure];
        preBarline = [[mInfoCopy objectAtIndex:mCounter + i] getBarlineAt:0];
       [[systemSpine objectAtIndex:i] buildBarline:[self topStaff]:[self bottomStaff]:preBarline];
        xPos += xWidth;
    }	
    [self createButtons:theView];
	[[[[systemSpine lastObject] spineButtons] lastObject] setXPos:[[[systemSpine lastObject] barline] x1]];
}
/*********************************/ 
- (void)rebuildSystemSpine
{
    int i;
    NSMutableArray *beatList;
    int realNum, realType;
    MSpine *spine;
    float notCounted, xPos, xWidth, totalSpace, totalWidth;
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:firstMeasure];
    id theView = [score viewFromSystem:self];
    totalSpace = notCounted = xWidth = 0.0;
    xPos = CLEF_OFFSET;
	if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;
    for (i = 0; i < mInSystem; i++) {
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) notCounted += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) notCounted += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) notCounted += [mInfo beginRepeatWidth];
        totalSpace += [mInfo beatSpace];
    }
    totalWidth = (([[self topStaff] x2]-[[self topStaff] x1]) -
                  (xPos + notCounted));
     for (i = 0; i < mInSystem; i++) {
        spine = [systemSpine objectAtIndex:i];
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) xPos += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) xPos += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) xPos += [mInfo beginRepeatWidth];
        xWidth = ([mInfo beatSpace] / totalSpace) * totalWidth;
        realNum = [mInfo numBeats];
        realType = [mInfo typeBeats];
        beatList = [[systemSpine objectAtIndex:i] beats];
        [spine removeButtons];
        [spine setValues:[self topStaff]:xPos:xWidth:BUNITS:realNum:realType:theView:self:i+firstMeasure];
        xPos += xWidth;
        [spine reinstateBeats:beatList];
        [spine resetAllBeats];
    }
    [self recalcBarlines];
}
/*********************************/
- (void)rebuildMeasureSpines
{
    int i;
    int realNum, realType;
    float xPos, xWidth;
    NSMutableArray *beatList;
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:firstMeasure];
    id theView = [score viewFromSystem:self];
    MSpine *spine;
    xPos = CLEF_OFFSET;
	if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;
	
    for (i = 0; i < mInSystem; i++) {
        spine = [systemSpine objectAtIndex:i];
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) xPos += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) xPos += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) xPos += [mInfo beginRepeatWidth];
        xWidth = [[spine barline] x1] - (xPos + [[self topStaff] x1]);
        realNum = [mInfo numBeats];
        realType = [mInfo typeBeats];
        beatList = [[systemSpine objectAtIndex:i] beats];
        [spine removeButtons];
        [spine setValues:[self topStaff]:xPos:xWidth :BUNITS:realNum:realType:theView:self:i+firstMeasure];
        xPos += xWidth;
        [spine reinstateBeats:beatList];
        [spine resetAllBeats];
    }
    [self recalcBarlines];
}
/*********************************/ 
- (void)rebuildSystemSpineExceptIndent
{
    int i;
    NSMutableArray *beatList;
    int realNum, realType;
    MSpine *spine;
    float notCounted, xPos, xWidth, totalSpace, totalWidth;
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:firstMeasure];
    totalSpace = notCounted = xWidth = 0.0;
    xPos = CLEF_OFFSET;
	if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;
    for (i = 0; i < mInSystem; i++) {
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) notCounted += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) notCounted += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) notCounted += [mInfo beginRepeatWidth];		
        totalSpace += [mInfo beatSpace];
    }
    totalWidth = (([[self topStaff] x2]-[[self topStaff] x1]) -
                  (xPos + notCounted));
	
	for (i = 0; i < mInSystem; i++) {
        spine = [systemSpine objectAtIndex:i];
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) xPos += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) xPos += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) xPos += [mInfo beginRepeatWidth];
		
        xWidth = ([mInfo beatSpace] / totalSpace) * totalWidth;
        realNum = [mInfo numBeats];
        realType = [mInfo typeBeats];
        beatList = [[systemSpine objectAtIndex:i] beats];
		
//        [spine removeButtons];  //don't remove the buttons....

        [spine recalcBeatPositions:xPos:xWidth:BUNITS:realNum:realType];
		
//        [spine setValues:[self topStaff]:xPos:xWidth:BUNITS:realNum:realType:theView:self:i+firstMeasure];
        xPos += xWidth;
        [spine reinstateBeats:beatList];
        [spine resetAllBeats];
    }
    [self recalcBarlines];
}
/*********************************/
/*********************************/
- (void)buildSystemSpine:(id)theView startingIn:(int)mNum with:(int)blFormat using:(ScoreBuilder *)sb
{
    int i;
	int beatsPerMeasure, bType;
	int barlineType;
    int realNum, realType;
    MSpine *spine;
	float xWidth;
	BOOL isRepeatBegin = NO;
	float xPos;
	if (mNum < [[score mInfoList] count]) {
	   xPos = CLEF_OFFSET + ([[[score mInfoList] objectAtIndex:firstMeasure]
			displayKeySig] ? [[[[score mInfoList] objectAtIndex:firstMeasure]
				keySigObj] width] : 0.0);
		if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;
		xWidth = (([[self topStaff] x2]-[[self topStaff] x1]) - xPos) / mInSystem;
		for (i = 0; i < mInSystem; i++) {
			beatsPerMeasure = [sb getMeterNumForMeasure:mNum + i];
			bType = [sb getMeterDenomForMeasure:mNum + i];		
			if (beatsPerMeasure == NEW_COMMON_CODE) {
				realNum = COMMON_VALUE;
				realType = COMMON_VALUE;
			}
			else if (beatsPerMeasure == NEW_CUT_CODE) {
				realNum = CUT_VALUE;
				realType = CUT_VALUE;
			}
			else {
				realNum = beatsPerMeasure;
				realType = bType;
			}
			spine = [systemSpine objectAtIndex:i];
			[spine setValues:[self topStaff]:xPos:xWidth:BUNITS:realNum:realType:theView:self:i+firstMeasure];
			barlineType = [sb getBarlineTypeInMeasure:i+firstMeasure];
			isRepeatBegin = [sb getRepeatBeginInMeasure:i+firstMeasure];
			if (isRepeatBegin) {
				if (i == 0) {
					[spine createBarline :[self topStaff]:[self bottomStaff] :blFormat withType:BARLINE];
					[[spine barline] toggleHasBeginRepeat];
				}
				else {
					if ([sb getBarlineTypeInMeasure:i+firstMeasure-1] == REPEATEND) 
						[[systemSpine objectAtIndex:i-1] createBarline :[self topStaff]:[self bottomStaff] :blFormat withType:REPEATBOTH];
					else [[systemSpine objectAtIndex:i-1] createBarline :[self topStaff]:[self bottomStaff] :blFormat withType:REPEATSTART];
					[spine createBarline :[self topStaff]:[self bottomStaff] :blFormat withType:barlineType];
					barlineType = BARLINE;
				}
			}
			else [spine createBarline :[self topStaff]:[self bottomStaff] :blFormat withType:barlineType];
			xPos += xWidth;
		}
		[self createButtons:theView];
		[[[[systemSpine lastObject] spineButtons] lastObject] setXPos:[[[systemSpine lastObject] barline] x1]];	
	}	
}
/*********************************/

- (void)buildSystemSpine:(int)beatsPerMeasure :(int)bType :(int)blType :(id )theView
{
    int i;
    int realNum, realType;
    MSpine *spine;
    float xWidth;
   float xPos;
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:firstMeasure];
    if ([mInfo displayKeySig]) xPos = CLEF_OFFSET + [[mInfo keySigObj] width];
    else xPos = CLEF_OFFSET;
		
	if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;	
	 xWidth = (([[self topStaff] x2]-[[self topStaff] x1]) - xPos) / mInSystem;
    if (beatsPerMeasure == NEW_COMMON_CODE) {
        realNum = COMMON_VALUE;
        realType = COMMON_VALUE;
    }
    else if (beatsPerMeasure == NEW_CUT_CODE) {
        realNum = CUT_VALUE;
        realType = CUT_VALUE;
    }
    else {
        realNum = beatsPerMeasure;
        realType = bType;
    }
    for (i = 0; i < mInSystem; i++) {
        spine = [systemSpine objectAtIndex:i];
        [spine setValues:[self topStaff]:xPos:xWidth:BUNITS:realNum:realType:theView:self:i+firstMeasure];
        [spine createBarline :[self topStaff]:[self bottomStaff]: blType];
        xPos += xWidth;
    }
    [self createButtons:theView];
	[[[[systemSpine lastObject] spineButtons] lastObject] setXPos:[[[systemSpine lastObject] barline] x1]];
}
/*********************************/
- (void)changeMSpine:(int)mNum :(int)num :(int)denom
{
    int realNum,realType;
    int whichM = mNum - firstMeasure;
    MSpine *newSpine;
    NWSystemBarline *oldBL = [[systemSpine objectAtIndex:whichM] barline];  // CHECK this retain....
    float oldXStart = [[systemSpine objectAtIndex:whichM] xStart];
    float oldWidth = [[systemSpine objectAtIndex:whichM] mWidth];
    MSpine *oldSpine = [systemSpine objectAtIndex:whichM];
    if (num == NEW_COMMON_CODE) {
        realNum = COMMON_VALUE;
        realType = COMMON_VALUE;
    }
    else if (num == NEW_CUT_CODE) {
        realNum = CUT_VALUE;
        realType = CUT_VALUE;
    }
    else {
        realNum = num;
        realType = denom;
    }
    [[systemSpine objectAtIndex:whichM] removeButtons];
    [systemSpine removeObjectAtIndex:whichM];
    newSpine = [[MSpine alloc] init];
    [newSpine setValues :[self topStaff]:oldXStart
                        :oldWidth :BUNITS :realNum :realType :[systemButtonH superview] :self :mNum];
    [newSpine setSystemBarline:oldBL];
    [newSpine setBeats:[oldSpine beats]];
    [systemSpine insertObject:newSpine atIndex:whichM];
//    [oldSpine freeButtons];
}
/*********************************/
- (void)recalcAfterInsertion
{
    register int i;
    MSpine *spine;
    MeasureInfo *mInfo;
    float xPos = CLEF_OFFSET;
	if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;
    [[score findPageOfSystem:self] resetPageMeasures];
    for (i = 0; i < mInSystem; i++) {
        spine = [systemSpine objectAtIndex:i];
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) {
           [[mInfo keySigObj] repositionKeySig:self :spine inMeasure:firstMeasure + i];
            xPos += [[mInfo keySigObj] width];
        }
        if ([mInfo displayTimeSig]) {
            [[mInfo timeSig] repositionTimeSig:self :spine  inMeasure:firstMeasure + i];
            xPos += [[mInfo timeSig] width];
        }
		if ([mInfo displayBeginRepeat]) xPos += [mInfo beginRepeatWidth];
        [spine setXStart:xPos];
        [spine calcMWidth];
        [spine setBarlineFromWidth]; /*** ADDED ****/
        xPos += [spine mWidth];
    }
    [self adjustBeats];
    [self recalcBarlines];
}
/*********************************/
/*  THIS IS CALLED AFTER COMPLEX FORMATTING TO MAKE SURE ALL TS and KS have been properly created...*/
/*********************************/
- (void)checkAllTimeSigs
{
    MeasureInfo *mInfo;
	int i;
	MSpine *spine;
	for (i = 0; i < mInSystem; i++) {
        spine = [systemSpine objectAtIndex:i];
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
		if ([mInfo displayTimeSig]) {
            [[mInfo timeSig] repositionTimeSig:self :spine  inMeasure:firstMeasure + i];
         }
	}
}
/*********************************/
- (id)getTSBarline:(int)mNum
{
    if (mNum == firstMeasure) return brace;
    else return [[systemSpine objectAtIndex:mNum - (firstMeasure + 1)] barline];
}
/*********************************/
/*********************************/
/*********************************/
/*********************************/
- (MSpine *)removeFirstMeasureOnly
{
    MSpine *firstSpine = [systemSpine objectAtIndex:0];	// we are going to move it, so retain it...
    if ([systemSpine count]) {
        if (firstMeasure == [[score findPageOfMeasure:firstMeasure] firstMeasure]) {
            [firstSpine removeButtonsFromView];
        }
        [systemSpine removeObjectAtIndex:0];
        firstMeasure++;
        mInSystem--;
        return firstSpine;
    }
    else return nil;
}
/*********************************/
- (MSpine *)removeLastMeasureOnly
{
    MSpine *lastSpine = [systemSpine lastObject];	// we are going to move it, so retain it...
    if ([self lastMeasure] == [[score findPageOfMeasure:[self lastMeasure]] lastMeasure]) {
        [lastSpine removeButtonsFromView];
    }
    [systemSpine removeLastObject];
    mInSystem--;
	return lastSpine;
}
/*********************************/
- (void)spineRecalc
{
    [self recalcAfterInsertion];
    [self stretchMeasures];
    [self recalcSpine];
}
/*********************************/
- (void)insertLastMeasureOnly:(MSpine *)lastSpine
{
    Page *page = [score findPageOfMeasure:[self lastMeasure]];
    if ([self lastMeasure] == [page lastMeasure]) {
        [lastSpine addButtonsToView:[score viewFromSystem:self]];
    }
    [systemSpine addObject:lastSpine];
    mInSystem++;
    [page resetPageMeasures];
}
/*********************************/
- (void)recalcLastInsert:(MSpine *)lastSpine
{
    System *oldSystem = [lastSpine system];
    [score moveNotesInMeasure:[self lastMeasure] toSystem:self];
    [lastSpine setSystemStaff:[self topStaff]];
    [lastSpine setSystem:self];
    [lastSpine recalcBarlineFrom:oldSystem like:[[systemSpine objectAtIndex:0] barline]];
    [self recalcAfterInsertion];
	[self stretchMeasures];
    [self recalcSpine];
    [self adjustImages];
}
/*********************************/
- (void)insertFirstMeasureOnly:(MSpine *)firstSpine
{
    Page *page = [score findPageOfMeasure:firstMeasure];
    if (firstMeasure == [page firstMeasure]) {
        [firstSpine addButtonsToView:[score viewFromSystem:self]];
    }
    [systemSpine insertObject:firstSpine atIndex:0];
    firstMeasure--;
    mInSystem++;
    [page resetPageMeasures];
}
/*********************************/
- (void)recalcFirstInsert:(MSpine *)firstSpine
{
    System *oldSystem = [firstSpine system];
    [score moveNotesInMeasure:firstMeasure toSystem:self];
    [firstSpine setSystemStaff:[self topStaff]];
    [firstSpine setSystem:self];
    [firstSpine recalcBarlineFrom:oldSystem like:[[systemSpine objectAtIndex:mInSystem-1] barline]];
    [self recalcAfterInsertion];
    [self stretchMeasures];
    [self recalcSpine];
}
/*********************************/
/*********************************/
/*********************************/
/*********************************/
/*********************************/
- (MSpine *)removeFirstMeasure
{
    MSpine *firstSpine = [systemSpine objectAtIndex:0];	// we are going to move it, so retain it...
    if ([systemSpine count]) {
        if (firstMeasure == [[score findPageOfMeasure:firstMeasure]
            firstMeasure]) {
            [firstSpine removeButtonsFromView];
        }
        [systemSpine removeObjectAtIndex:0];
        firstMeasure++;
        mInSystem--;
        [self recalcAfterInsertion];
        [self stretchMeasures];
        [self recalcSpine];
        return firstSpine;
    }
    else return nil;
}
/*********************************/
/*********************************/
/*********************************/
/*
	Called by the formatter when a mSpine from the next measure is to be
	added this measure.
 */
/*********************************/
- (void)insertLastMeasure:(MSpine *)lastSpine
{
    System *oldSystem = [lastSpine system];
    Page *page = [score findPageOfMeasure:[self lastMeasure]];
    if ([self lastMeasure] == [page lastMeasure]) {
        [lastSpine addButtonsToView:[score viewFromSystem:self]];
    }
    [systemSpine addObject:lastSpine];
    mInSystem++;
    [page resetPageMeasures];
    [score moveNotesInMeasure:[self lastMeasure] toSystem:self];
    [lastSpine setSystemStaff:[self topStaff]];
    [lastSpine setSystem:self];
    [lastSpine recalcBarlineFrom:oldSystem like:[[systemSpine objectAtIndex:0] barline]];
    /******/
    [self recalcAfterInsertion];
    /******/
    [self stretchMeasures];
    [self recalcSpine];
    [self adjustImages];
}
/*********************************/
- (void)insertSpineAfter:(int)mNum
{
    int where = mNum - firstMeasure + 1;
    MSpine *prevSpine = [systemSpine objectAtIndex:where - 1];
    MSpine *newSpine = [[MSpine alloc] init];
    [newSpine setValues:[self topStaff]:[prevSpine endMeasure] :[prevSpine mWidth] :BUNITS
                                     :[prevSpine numBeats] :[prevSpine beatType]
                                     :[prevSpine superview] :self :[prevSpine measureNum] + 1];

	[newSpine duplicateBarline:[prevSpine barline]];
	
	//    [newSpine createBarline:[self topStaff]:[self bottomStaff]:[[prevSpine barline] barlineType]];

    [systemSpine insertObject:newSpine atIndex:where];
    mInSystem++;
    /*******/
    [newSpine recalcBarlineFrom:self like:[prevSpine barline]];
    /*******/
    [self recalcAfterInsertion];
    [self stretchMeasures];
    [self recalcSpine];
    [self recalcMeasureRects];
}
/*********************************/
- (void)deleteSpineAt:(int)mNum
{
    int where = mNum - firstMeasure;
    [[systemSpine objectAtIndex:where] removeButtonsFromView]; // BUG FIXED...
    [systemSpine removeObjectAtIndex:where];
    mInSystem--;
    [self recalcAfterInsertion];
    [self stretchMeasures];
    [self recalcSpine];
    [self recalcMeasureRects];
}
/*********************************/
/*********************************/
- (MSpine *)removeLastMeasure
{
    MSpine *lastSpine = [systemSpine lastObject];
    if ([self lastMeasure] == [[score findPageOfMeasure:[self lastMeasure]] lastMeasure]) {
        [lastSpine removeButtonsFromView];
    }
    [systemSpine removeLastObject];
    mInSystem--;

    /******/
    [self recalcAfterInsertion];
    /******/

    [self stretchMeasures];
    [self recalcSpine];
    return lastSpine;
}
/*********************************/
/*********************************/
/*********************************/
- (void)createLastMeasures:(int)number
{
    register int i;
    MSpine *lastSpine;
    MSpine *newSpine;
    for (i = 0; i < number; i++) {
        lastSpine = [systemSpine lastObject];
        newSpine = [[MSpine alloc] init];
        [newSpine setValues:[self topStaff]:[lastSpine endMeasure] :[lastSpine mWidth] :BUNITS
                           :[lastSpine numBeats] :[lastSpine beatType]
                           :[[[lastSpine buttons] objectAtIndex:0]superview] :self :[lastSpine measureNum] + 1];

		[newSpine duplicateBarline:[lastSpine barline]];

		//        [newSpine createBarline:[self topStaff]:[self bottomStaff]:[[lastSpine barline] barlineType]];
        [systemSpine addObject:newSpine];
        mInSystem++;
    }
    [self recalcAfterInsertion];
    [self stretchMeasures];
    [self recalcSpine];
}
/*********************************/  /* also delete from mINFO && vM */
- (void)deleteLastMeasures:(int)number
{
    register int i;
    for (i = 0; i < number; i++) {
        [[systemSpine lastObject] removeButtonsFromView];
        [systemSpine removeLastObject];
        mInSystem--;
    }
    [self stretchMeasures];
    [self recalcSpine];
}
/*********************************/
- (void)insertFirstMeasure:(MSpine *)firstSpine
{
    System *oldSystem = [firstSpine system];
    Page *page = [score findPageOfMeasure:firstMeasure];
    if (firstMeasure == [page firstMeasure]) {
        [firstSpine addButtonsToView:[score viewFromSystem:self]];
    }
    [systemSpine insertObject:firstSpine atIndex:0];
    firstMeasure--;
    mInSystem++;
    [page resetPageMeasures];
    [score moveNotesInMeasure:firstMeasure toSystem:self];
    [firstSpine setSystemStaff:[self topStaff]];
    [firstSpine setSystem:self];
    [firstSpine recalcBarlineFrom:oldSystem like:[[systemSpine objectAtIndex:mInSystem-1] barline]];
    [self recalcAfterInsertion];
    [self stretchMeasures];
    [self recalcSpine];
}
/*********************************/
- (float)pastKeySig:(int)mNum
{
    float offset = (mNum == firstMeasure ? CLEF_OFFSET : 0.0);
    offset += ([[[score mInfoList] objectAtIndex:mNum]
        displayKeySig] ? [[[[score mInfoList] objectAtIndex:mNum]
            keySigObj] width] + PAST_BL : 0.0);
	if ([score spatialScore]) offset += SPATIAL_ADD_INDENT;

    return offset;
}
/*********************************/
- (void)createButtons:(id )theView
{
    NSRect bRect;
    int i;
    bRect = NSMakeRect([[self topStaff] x1] - (SYSBUTTONV_MIDX +
                                               SYSBUTTONV_HALFWIDTH), [[self topStaff] top] - SYSBUTTONV_HALFHEIGHT, SYSBUTTONV_WIDTH, SYSBUTTONV_HEIGHT);
    systemButtonV = [[SystemButtonV alloc] initWithFrame:bRect] ;
    [systemButtonV setTitle:@""];
    [systemButtonV setTag:0];
    [systemButtonV setEnabled:YES];
    [theView addSubview:systemButtonV];
    [systemButtonV setContinuous:NO];
    [systemButtonV setTransparent:YES];
    [systemButtonV setButtonRect];
    [systemButtonV setSystem:self];
    bRect = NSMakeRect([[self topStaff] x1] - SYSBUTTONH_HALFWIDTH, [[self topStaff] top] + (SYSBUTTONH_MIDY - SYSBUTTONH_HALFHEIGHT), SYSBUTTONH_WIDTH, SYSBUTTONH_HEIGHT);
    systemButtonH = [[SystemButtonH alloc] initWithFrame:bRect];
    [systemButtonH setTitle:@""];
    [systemButtonH setTag:0];
    [systemButtonH setEnabled:YES];
    [theView addSubview:systemButtonH];
    [systemButtonH setContinuous:NO];
    [systemButtonH setTransparent:YES];
    [systemButtonH setButtonRect];
    [systemButtonH setSystem:self];
    bRect = NSMakeRect([[self topStaff] x1] - (staffLabelOffset +
                                               SYSBUTTONH_HALFWIDTH), [[self topStaff] top] +
                       (SYSBUTTONH_MIDY - SYSBUTTONH_HALFHEIGHT), SYSBUTTONH_WIDTH, SYSBUTTONH_HEIGHT);
    systemLabelButton = [[SysLabelButton alloc] initWithFrame:bRect];
    [systemLabelButton setTitle:@""];
    [systemLabelButton setTag:0];
    [systemLabelButton setEnabled:YES];
    [theView addSubview:systemLabelButton];
    [systemLabelButton setContinuous:NO];
    [systemLabelButton setTransparent:YES];
    [systemLabelButton setButtonRect];
    [systemLabelButton setSystem:self];

    for (i = 0; i < [staffList count]; i++ ) {
        [self createStaffLyricButtonAt:i inView:theView];
		[self createSoloMuteButtonAt:i inView:theView];
   }
    [self initSystemShiftButtons:theView];
#ifdef NA_VERSION_3
	[self initFormatButton:theView];
	[self initLockButton:theView];
#endif
}
/******************************/
#ifdef NA_VERSION_3
- (void)initLockButton:(NSView *)theView
{
    NSRect bRect = NSMakeRect([[self topStaff] x1] - LOCK_X_OFF - LOCK_HALFWIDTH , [[self topStaff] top] - LOCK_Y_OFF - LOCK_HALFHEIGHT, LOCK_WIDTH, LOCK_HEIGHT);
    lockButton = [[LockButton alloc] initWithFrame:bRect];
    [lockButton setTitle:@""];
    [lockButton setTag:0];
    [lockButton setEnabled:YES];
    [theView addSubview:lockButton];
    [lockButton setContinuous:YES];
    [lockButton setTransparent:YES];
    [lockButton setBordered:NO];
    [lockButton setButtonRect];
//	[lockButton setImage:[NSImage imageNamed:@"sysLockOpen2.tiff"]];
//	[lockButton setAlternateImage:[NSImage imageNamed:@"sysLockClosed2.tiff"]];
	[lockButton setImage:[NSImage imageNamed:@"lock_open.tiff"]];
	[lockButton setAlternateImage:[NSImage imageNamed:@"lock_closed.tiff"]];
	[lockButton setButtonType: NSButtonTypeToggle];
    [lockButton setSystem:self];
	[lockButton setState:isLocked];	
}
#endif
/*********************************/
#ifdef NA_VERSION_3
- (void)initFormatButton:(NSView *)theView
{
    NSRect bRect = NSMakeRect([[self topStaff] x2] + FORMATX1, [[self topStaff] y1]-FORMATBELOW-FORMATHALFHEIGHT, FORMATWIDTH, FORMATHEIGHT);
    formatButton = [[FormatSystemButton alloc] initWithFrame:bRect];
    [formatButton setTitle:@""];
    [formatButton setTag:0];
    [formatButton setEnabled:YES];
    [theView addSubview:formatButton];
    [formatButton setContinuous:NO];
    [formatButton setTransparent:YES];
    [formatButton setBordered:NO];
    [formatButton setButtonRect];
    [formatButton setSystem:self];
    [formatButton setButtonType:NSButtonTypeMomentaryPushIn];
	[formatButton setImage:[NSImage imageNamed:@"formatSystemMini.tiff"]];
	[formatButton setAlternateImage:[NSImage imageNamed:@"formatSystemMiniH.tiff"]];
	[formatButton setTarget:formatButton];
	[formatButton setAction:@selector(doSystemFormat:)];	
}
#endif
/*********************************/
- (BOOL)isLocked
{
#ifdef NA_VERSION_2
	return isLocked;
#else
	return [lockButton state];
#endif
}
/*************************/
- (void)initSystemShiftButtons:(NSView *)theView
{
    NSRect bRect = NSMakeRect([[self topStaff] x2] + SHIFTX1, [[self topStaff] y1]-SHIFTBELOW1-SHIFTHALFHEIGHT, SHIFTWIDTH, SHIFTHEIGHT);
    systemAddButton = [[SystemShiftButton alloc] initWithFrame:bRect];
    [systemAddButton setTitle:@""];
    [systemAddButton setTag:0];
    [systemAddButton setEnabled:YES];
    [theView addSubview:systemAddButton];
    [systemAddButton setContinuous:NO];
    [systemAddButton setTransparent:YES];
    [systemAddButton setBordered:NO];
    [systemAddButton setButtonRect];
    [systemAddButton setSystem:self];
    [systemAddButton setButtonType:NSButtonTypeMomentaryPushIn];
	[systemAddButton setImage:[NSImage imageNamed:@"blueArrowRight2.tiff"]];
	[systemAddButton setTarget:systemAddButton];
	[systemAddButton setAction:@selector(shiftMeasureLeft:)];
    bRect = NSMakeRect([[self topStaff] x2] + SHIFTX2, [[self topStaff] y1]-SHIFTBELOW2-SHIFTHALFHEIGHT, SHIFTWIDTH, SHIFTHEIGHT);
    systemSubButton = [[SystemShiftButton alloc] initWithFrame:bRect];
    [systemSubButton setTitle:@""];
    [systemSubButton setTag:1];
    [systemSubButton setEnabled:YES];
    [theView addSubview:systemSubButton];
    [systemSubButton setContinuous:NO];
    [systemSubButton setTransparent:YES];
    [systemSubButton setBordered:NO];
    [systemSubButton setButtonRect];
    [systemSubButton setSystem:self];
    [systemSubButton setButtonType:NSButtonTypeMomentaryPushIn];
	[systemSubButton setImage:[NSImage imageNamed:@"blueArrowLeft2.tiff"]];
	[systemSubButton setTarget:systemSubButton];
	[systemSubButton setAction:@selector(shiftMeasureRight:)];
}
/*********************************/
- (void)toggleSolo:(id)sender
{
	[score setSoloTrack:(int)[(NSButton *)sender tag] to:[sender state]];
    if ([score multiPageDisplay]) {
        for (PageView *pv in [score pageViewList]) {
            [pv setNeedsDisplay:YES];
        }
    }
    else {
        [score updateCache];  // was display
    }
}
/*********************************/
- (void)toggleMute:(id)sender
{
	[score setMuteTrack:(int)[(NSButton *)sender tag] to:[(NSButton *)sender state]];
    if ([score multiPageDisplay]) {
        for (PageView *pv in [score pageViewList]) {
            [pv setNeedsDisplay:YES];
        }
    }
    else {
        [score updateCache];  // was display
    }
}
/*********************************/
- (void)setSoloTrackWith:(int)gNum to:(BOOL)state
{
	NSEnumerator *enum1 = [soloButtons objectEnumerator];
	id sButton;
	while ((sButton = [enum1 nextObject])) {
		if ([sButton tag] == gNum) {
			if ([sButton state] != state) [sButton setState:state];
			return;
		}
	}
}
/*********************************/
- (void)setMuteTrackWith:(int)gNum to:(BOOL)state
{
	NSEnumerator *enum1 = [muteButtons objectEnumerator];
	id sButton;
	while ((sButton = [enum1 nextObject])) {
		if ([sButton tag] == gNum) {
			if ([sButton state] != (NSControlStateValue)state) [sButton setState:(NSControlStateValue)state];
			return;
		}
	}
 }
/*********************************/
- (void)createStaffLyricButtonAt:(int)sNum inView:(id )theView
{
    NSRect bRect;
    StaffButton *sButton;
    LyricButton *lButton;
    bRect = NSMakeRect([[staffList objectAtIndex:sNum] x1] - STBUTTON_HALFWIDTH, [(NWStaff *)[staffList objectAtIndex:sNum] bottom] - STBUTTON_HALFHEIGHT, STBUTTON_WIDTH, STBUTTON_HEIGHT);
    sButton = [[StaffButton alloc] initFrame:bRect title:@"" tag:0 enabled:YES];
    [theView addSubview:sButton];
    [sButton setContinuous:NO];
    [sButton setTransparent:YES];
    [sButton setButtonRect];
    [sButton setSystem:self];
    [sButton setTheStaff:[staffList objectAtIndex:sNum]];
    [staffButtons insertObject:sButton atIndex:sNum];
    bRect = NSMakeRect([[staffList objectAtIndex:sNum] x1] - STBUTTON_HALFWIDTH, [(NWStaff *)[staffList objectAtIndex:sNum] bottom] - STBUTTON_HALFHEIGHT - LYRIC_BELOW, STBUTTON_WIDTH, STBUTTON_HEIGHT);
    lButton = [[LyricButton alloc] initFrame:bRect title:@"" tag:0 enabled:YES];
    [theView addSubview:lButton];
    [lButton setContinuous:NO];
    [lButton setTransparent:YES];
    [lButton setButtonRect];
    [lButton setSystem:self];
    [lButton setTheStaff:[staffList objectAtIndex:sNum]];
    [lyricButtons insertObject:lButton  atIndex:sNum];
}
/*********************************/
- (void)createSoloMuteButtonAt:(int)sNum inView:(id )theView
{
    NSRect bRect;
    SoloButton *sButton;
    MuteButton *mButton;
	float yPos = [(NWStaff *)[staffList objectAtIndex:sNum] top];
	float xPos = [[staffList objectAtIndex:sNum] x2];
	bRect = NSMakeRect(xPos + SHIFTX1, yPos-MUTE_YOFFSET, MUTE_BUTTON_WIDTH, MUTE_BUTTON_HEIGHT);
	mButton = [[MuteButton alloc] initWithFrame:bRect];
	[mButton setImage:[NSImage imageNamed:@"muteTiny.tiff"]];
	[mButton setAlternateImage:[NSImage imageNamed:@"muteTinyH.tiff"]];
	[mButton setBordered:NO];
	[mButton setButtonRect];
	[mButton setTitle:@""];
	[mButton setTag:[[staffList objectAtIndex:sNum] gStaffNum]];
	[mButton setEnabled:YES];
	[mButton setTransparent:YES];
    [mButton setButtonType: NSButtonTypeToggle];
	[mButton setContinuous:NO];
	[mButton setAction:@selector(toggleMute:)];
	[mButton setTarget:self];
	[mButton setState:NO];
	[mButton setSystem:self];
	[theView addSubview:mButton];
    [muteButtons insertObject:mButton  atIndex:sNum];
	bRect = NSMakeRect(xPos + SHIFTX1, yPos - (MUTE_YOFFSET + MUTE_BUTTON_HEIGHT), MUTE_BUTTON_WIDTH, MUTE_BUTTON_HEIGHT);
	sButton = [[SoloButton alloc] initWithFrame:bRect];
	[sButton setImage:[NSImage imageNamed:@"soloTiny.tiff"]];
	[sButton setAlternateImage:[NSImage imageNamed:@"soloTinyH.tiff"]];
	[sButton setBordered:NO];
	[sButton setButtonRect];
	[sButton setTitle:@""];
	[sButton setTag:[[staffList objectAtIndex:sNum] gStaffNum]];
	[sButton setEnabled:YES];
	[sButton setTransparent:YES];
    [sButton setButtonType: NSButtonTypeToggle];
	[sButton setContinuous:NO];
	[sButton setAction:@selector(toggleSolo:)];
	[sButton setTarget:self];
	[sButton setState:NO];
	[sButton setSystem:self];
	[theView addSubview:sButton];
    [soloButtons insertObject:sButton  atIndex:sNum];
}

/*********************************/
- (NSMutableArray *)systemSpine;
{
    return systemSpine;
}
/*********************************/
- (MSpine *)getNextMeasure:(MSpine *)theMeasure
{
    if (theMeasure == [systemSpine lastObject]) return nil;
    else return [systemSpine objectAtIndex:([systemSpine indexOfObject:theMeasure] + 1)];
}
/*********************************/
- (MSpine *)getPrevMeasure:(MSpine *)theMeasure
{
    if (theMeasure == [systemSpine objectAtIndex:0]) return nil;
    else return [systemSpine objectAtIndex:([systemSpine indexOfObject:theMeasure] - 1)];
}
/*********************************/
- (void)addClef:(NWClef *)theClef
{
    [clefList addObject:theClef];
}
/*********************************/
- (void)addThisStaff:(NWStaff *)theStaff
{
    [staffList addObject:theStaff];
}
/*********************************/
- (NWStaff *)topStaff
{
	if ([staffList count]) return [staffList objectAtIndex:0];
	else return [hiddenStaffList objectAtIndex:0];
}
/*********************************/
- (NWStaff *)bottomStaff
{
    return [staffList lastObject];
}
/*********************************/
- (void)setFirstMeasure:(int)mNum
{
    firstMeasure = mNum;
}
/*********************************/
- (void)setMInSystem:(int)mNum
{
    mInSystem = mNum;
}
/*********************************/
- (int)firstMeasure
{
    return firstMeasure;
}
/*********************************/
- (int)lastMeasure
{
    return firstMeasure + mInSystem - 1;
}
/*********************************/
- (int)mInSystem
{
    return mInSystem;
}
/*********************************/
- (int)moveableMeasuresInSystem
{
	int mCounter = 0;
	int decount = 0;
	int i;
	NSEnumerator *enum1 = [systemSpine objectEnumerator];
	id mSpine;
	while ((mSpine = [enum1 nextObject])) {
		if ([mSpine compressionFactor] == 0) mCounter++;
		else {
			mCounter++;
			decount = [mSpine compressionFactor];
			for (i = 0; i < decount - 1; ++i) mSpine = [enum1 nextObject];
		}
	}
	return mCounter;
}
/*********************************/
- (NWSystemBrace *)brace
{
    return brace;
}
/*********************************/
- (NSMutableArray *)staffList
{
    return staffList;
}
/*********************************/
- (NSMutableArray *)hiddenStaffList
{
    return hiddenStaffList;
}
/*********************************/
- (NSMutableArray *)clefList
{
    return clefList;
}
/*********************************/
- (void)createBrace:(int)brType
{
    NWBrace *subBrace = nil;
    register int i;
    int startStaff,endStaff;
    int totalStaves = (int)[staffList count];
    brace = [[NWSystemBrace alloc] init];
    [brace setRoutineCode:SYSTEMBRACE];
    [brace setSystem:self];
    [brace setPointSize:[[self topStaff] pointSize]];
    [brace setx1:[[self topStaff] x1]];
    [brace setx2:[[self topStaff] x1]];
    [brace setNAScore:score];
    [brace setImageID:[score nextID]];
    [brace setStaffAssoc:[self topStaff]];
    switch (brType) {
        case STRAIGHT_BRACE:
            subBrace = [[NWBrace alloc] init];
            [subBrace setRoutineCode:BRACE];
            [subBrace setStartStaff:0];
            [subBrace setEndStaff:(int)[staffList count] - 1];
            [subBrace setNAScore:score];
            [subBrace setImageID:[score nextID]];
            [brace addBrace:subBrace];
            break;
        case PIANO_BRACE:
            subBrace = [[NWBrace alloc] init] ;
            [subBrace setRoutineCode:CBRACE];
            [subBrace setStartStaff:0];
            [subBrace setEndStaff:(int)[staffList count] - 1];
            [subBrace setNAScore:score];
            [subBrace setImageID:[score nextID]];
            [brace addBrace:subBrace];
            break;
        case VOCALPIANO_BRACE:
            subBrace = [[NWBrace alloc] init] ;
            [subBrace setRoutineCode:CBRACE];
            [subBrace setStartStaff:(totalStaves > 1 ? totalStaves - 2 :
                                     totalStaves - 1)];
            [subBrace setEndStaff:totalStaves - 1];
            [subBrace setNAScore:score];
            [subBrace setImageID:[score nextID]];
            [brace addBrace:subBrace];
            break;
        case BL_BRACE:
            subBrace = [[NWBrace alloc] init] ;
            [subBrace setRoutineCode:BLBRACE];
            [subBrace setStartStaff:0];
            [subBrace setEndStaff:(int)[staffList count] - 1];
            [subBrace setNAScore:score];
            [subBrace setImageID:[score nextID]];
            [brace addBrace:subBrace];
            break;
        case CUSTOM_BRACE:
            for (i = 0; i < MAX_BRACEDATA; i+= 2) {
                startStaff = [score getBraceDataAt:i];
                endStaff = [score getBraceDataAt:i+1];
                if (startStaff > totalStaves) startStaff = 0;
                if (endStaff > totalStaves) endStaff = totalStaves;
                if (startStaff && endStaff) {
                    subBrace = [[NWBrace alloc] init] ;
                    switch ([score getBraceTypeAt:i / 2]) {
                        case 0:	[subBrace setRoutineCode:CBRACE]; break;
                        case 1: [subBrace setRoutineCode:BRACE]; break;
                        case 2: [subBrace setRoutineCode:THINBRACE]; break;
                    }
                    [subBrace setStartStaff:startStaff - 1];
                    [subBrace setEndStaff:endStaff - 1];
                    [subBrace setNAScore:score];
                    [subBrace setImageID:[score nextID]];
                    [brace addBrace:subBrace];
                }
            }
            break;
        case NO_BRACE:
            break;
        default:
            break;
    }
}
/*********************************/
- (void)eraseSystemRect
{
    [[score documentView] setNeedsDisplayInRect:systemRect]; // JULY 4/99
}
/*********************************/
- (void)drawSystemRect
{
    [score doCache:systemRect onSystem:self];
}
/*********************************/
- (void)eraseSystem
{
    [self calcSystemRect];
    [score doCache:systemRect onSystem:self];
}
/*********************************/
- (void)adjustStaff:(NWStaff *)theStaff :(StaffButton *)theButton
{
    float newPos = [theButton yPos];
    [self calcSystemRect];
    [score adjustToPointSize:&newPos:[theStaff pointSize]];
    [theStaff sety1:newPos];
    [theStaff sety2:newPos];
    [self recalcBrace];
    [self recalcClefs];
    [self recalcBarlines];
    [self recalcSpine];
    [systemButtonH setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemButtonV setYPos:[[self topStaff] top] + SYSBUTTONV_MIDY];
    [systemLabelButton setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemAddButton setYPos:[[self topStaff] y1]-SHIFTBELOW1];
    [systemSubButton setYPos:[[self topStaff] y1]-SHIFTBELOW2];
    [lockButton setYPos:[[self topStaff] top] - LOCK_Y_OFF];
    [formatButton setYPos:[[self topStaff] y1]-FORMATBELOW];
	[self resetSoloMuteYPos];
    [self recalcImages];
    [self adjustSystemRect];
    [score doCache:systemRect onSystem:self];
    [self recalcMeasureRects];
}
/*********************************/
/*********************************/
/*********************************/
/*********************************/
- (void)adjustLyricPosition:(int)gNum :(float)distance
{
	int whichStaff = [self findStaffWithGNum:gNum];
    NWStaff *theStaff = [staffList objectAtIndex:whichStaff];
    LyricButton *button = [lyricButtons objectAtIndex:whichStaff];
	if (theStaff && button) {
		[button setYPos:[theStaff y1] + distance];
		[self calcSystemRect];
    	[score adjustLyricsIn:theStaff to:[theStaff y1] + distance];
    	[score doCache:systemRect onSystem:self];
	}
}
/*********************************/
- (void)adjustLyrics:(NWStaff *)theStaff :(LyricButton *)theButton
{
    float newPos = [theButton yPos];
    NSEvent *theEvent = [NSApp currentEvent];
	float distance = newPos - [theStaff y1];
    if ([theEvent modifierFlags] & NSEventModifierFlagOption) {
		System *nextSystem = self;
		while ((nextSystem = [score nextSystem:nextSystem])) {
			[nextSystem  adjustLyricPosition:[theStaff gStaffNum] :distance];
		}
	}
    [self calcSystemRect];
    [score adjustLyricsIn:theStaff to:newPos];
    [score doCache:systemRect onSystem:self];
    [self recalcMeasureRects];
}
/*********************************/
/*********************************/
/*********************************/
/*********************************/
/*********************************/
- (void)adjustSystemV
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NSEnumerator *bEnumerator = [staffButtons objectEnumerator];
    NSEnumerator *lEnumerator = [lyricButtons objectEnumerator];
    id staff, sButton, lButton;
    float newPos = [systemButtonV yPos];
    float distance;
    [score adjustToPointSize:&newPos :[[self topStaff] pointSize]];
    distance = newPos - ([[self topStaff] top]);
    [self calcSystemRect];
    while ((staff = [enumerator nextObject])){
        sButton = [bEnumerator nextObject];
        lButton = [lEnumerator nextObject];
        [staff sety1:distance + [staff y1]]; // was bottom
        [sButton setYPos:distance + [sButton yPos]];
        [lButton setYPos:distance + [lButton yPos]];
    }
    [self recalcBrace];
    [self recalcClefs];
    [self recalcBarlines];
    [self recalcSpine];
    [systemButtonH setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemLabelButton setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemAddButton setYPos:[[self topStaff] y1]-SHIFTBELOW1];
    [systemSubButton setYPos:[[self topStaff] y1]-SHIFTBELOW2];
#ifdef NA_VERSION_3
    [lockButton setYPos:[[self topStaff] top] - LOCK_Y_OFF];
    [formatButton setYPos:[[self topStaff] y1]-FORMATBELOW];
	[self resetSoloMuteYPos];
#endif
    [self recalcImages];
    [self adjustSystemRect];
    [score doCache:systemRect onSystem:self];
    [self recalcMeasureRects];
}
/*********************************/ 
- (void)adjustSystemVTo:(float)newPos
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NSEnumerator *bEnumerator = [staffButtons objectEnumerator];
    NSEnumerator *lEnumerator = [lyricButtons objectEnumerator];
    id staff, sButton, lButton;
    float distance;
    [systemButtonV setYPos:newPos];
    distance = newPos - [[self topStaff] top];
    [self calcSystemRect];
    while ((staff = [enumerator nextObject])){
        sButton = [bEnumerator nextObject];
        lButton = [lEnumerator nextObject];
        [staff sety1:distance + [staff y1]]; // was bottom
        [sButton setYPos:distance + [sButton yPos]];
        [lButton setYPos:distance +  [lButton yPos]];
    }
    [self recalcBrace];
    [self recalcClefs];
    [self recalcBarlines];
    [self recalcSpine];
    [systemButtonH setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemLabelButton setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemAddButton setYPos:[[self topStaff] y1]-SHIFTBELOW1];
    [systemSubButton setYPos:[[self topStaff] y1]-SHIFTBELOW2];
#ifdef NA_VERSION_3
    [lockButton setYPos:[[self topStaff] top] - LOCK_Y_OFF];
    [formatButton setYPos:[[self topStaff] y1]-FORMATBELOW];
	[self resetSoloMuteYPos];
#endif
    [self recalcImages];
    [self calcSystemRect];
    [score doCache:systemRect onSystem:self];
    [self recalcMeasureRects];
}
/*********************************/
- (void)moveSystemVTo:(float)newPos
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NSEnumerator *bEnumerator = [staffButtons objectEnumerator];
    NSEnumerator *lEnumerator = [lyricButtons objectEnumerator];
    id staff, sButton, lButton;
    float distance;
    [systemButtonV setYPos:newPos];
    distance = newPos - [[self topStaff] top];
    while ((staff = [enumerator nextObject])){
        sButton = [bEnumerator nextObject];
        lButton = [lEnumerator nextObject];
        [staff sety1:distance + [staff y1]]; // was bottom
        [sButton setYPos:distance + [sButton yPos]];
        [lButton setYPos:distance +  [lButton yPos]];
    }
    [self recalcBrace];
    [self recalcClefs];
    [self recalcBarlines];
    [self recalcSpine];
    [systemButtonH setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemLabelButton setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemAddButton setYPos:[[self topStaff] y1]-SHIFTBELOW1];
    [systemSubButton setYPos:[[self topStaff] y1]-SHIFTBELOW2];
    [lockButton setYPos:[[self topStaff] top] - LOCK_Y_OFF];
    [formatButton setYPos:[[self topStaff] y1]-FORMATBELOW];
	[self resetSoloMuteYPos];
}

/*********************************/
- (void)setSysRightMargin:(float)newMargin
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    id staff, sButton;
    while ((staff = [enumerator nextObject])) {
        [staff setx2:newMargin];
    }
    [systemButtonH setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemAddButton setXPos:[[self topStaff] x2] + SHIFTXMID1];
    [systemSubButton setXPos:[[self topStaff] x2] + SHIFTXMID2];
    [lockButton setXPos:[[self topStaff] x1] - LOCK_X_OFF];
    [formatButton setXPos:[[self topStaff] x2] + FORMATXMID];
	enumerator = [soloButtons objectEnumerator];
	while ((sButton = [enumerator nextObject])) [sButton setXPos:[[self topStaff] x2] + SHIFTXMID1_SOLO];
	enumerator = [muteButtons objectEnumerator];
	while ((sButton = [enumerator nextObject])) [sButton setXPos:[[self topStaff] x2] + SHIFTXMID1_SOLO];
	[self resetSoloMuteXPos];
	
    [self stretchMeasuresTo:newMargin - (tsWidth + ksWidth)];	
	
    [self recalcSpine];
    [self recalcBarlines];
    [self checkStaffBreaks];
    [self adjustImages];
	[self checkBPFThroughSystem];
}
/*********************************/
- (void)setSysLeftMargin:(float)newMargin
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    id staff;
    [systemButtonH setXPos:newMargin];
    [self adjustMeasures];
    while ((staff = [enumerator nextObject])){
        [staff setx1:[systemButtonH xPos]];
    }
    [self recalcBrace];
    [self recalcClefs];
    [self adjustBeatsAndBarlines];
    [self recalcBarlines];
    [self recalcSpine];
    [self recalcStaffButtons];
    [self checkStaffBreaks];
    [systemButtonV setXPos:[[self topStaff] x1] - SYSBUTTONV_MIDX];
    [systemLabelButton setXPos:[[self topStaff] x1] - (staffLabelOffset + SYSBUTTONH_MIDX)];
    [lockButton setXPos:[[self topStaff] x1] - LOCK_X_OFF];
//    [formatButton setXPos:[[self topStaff] x2] + FORMATXMID];	
//	[self resetSoloMuteXPos];
    [self adjustImages];
}
/*********************************/
/* this is done during scorebuilding from guido or XML */
/*********************************/
- (void)shiftLeftMarginBy:(float)lMargin
{
	float newMargin = [[self topStaff] x1] + lMargin;
    NSEnumerator *enumerator = [staffList objectEnumerator];
    id staff;
    [systemButtonH setXPos:newMargin];
    [self adjustMeasures];
    while ((staff = [enumerator nextObject])){
        [staff setx1:[systemButtonH xPos]];
    }
    [self recalcBrace];
    [self recalcClefs];
    [self adjustBeatsAndBarlines];
    [self recalcBarlines];
    [self recalcSpine];
    [self recalcStaffButtons];
    [systemButtonV setXPos:[[self topStaff] x1] - SYSBUTTONV_MIDX];
    [systemLabelButton setXPos:[[self topStaff] x1] - (staffLabelOffset + SYSBUTTONH_MIDX)];
    [lockButton setXPos:[[self topStaff] x1] - LOCK_X_OFF];
//	[formatButton setXPos:[[self topStaff] x2] + FORMATXMID];
//	[self resetSoloMuteXPos];
    [self recalcMeasureRects];	
}
/*********************************/
- (void)adjustSystemH
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    id staff;
    [self calcSystemRect];
    [self adjustMeasures];
    while ((staff = [enumerator nextObject])){
        [staff setx1:[systemButtonH xPos]];
    }
    [self recalcBrace];
    [self recalcClefs];
    [self adjustBeatsAndBarlines];
    [self recalcBarlines];
    [self recalcSpine];
    [self recalcStaffButtons];
    [self checkStaffBreaks];
    [systemButtonV setXPos:[[self topStaff] x1] - SYSBUTTONV_MIDX];
    [systemLabelButton setXPos:[[self topStaff] x1] -
        (staffLabelOffset + SYSBUTTONH_MIDX)];
#ifdef NA_VERSION_3
    [lockButton setXPos:[[self topStaff] x1] - LOCK_X_OFF];
	[formatButton setXPos:[[self topStaff] x2] + FORMATXMID];
	[self resetSoloMuteXPos];
#endif
    [self adjustImages];
    NSLog(@"adjustSystemH doCache");
    [score doCache:systemRect onSystem:self];
    [self recalcMeasureRects];
}
/*********************************/
- (void)quickRedraw
{
    if (!updated) {
        [self calcSystemRect];
        [score doCache:systemRect onSystem:self];
        updated = YES;
    }
}
/*********************************/
- (void)updateSystem
{
    [self calcSystemRect];
    [score doCache:systemRect onSystem:self];
}
/*********************************/
- (void)updateSingleSystem
{
    [self calcSystemRect];
    [score doCache:systemRect onSystem:self];
}
/*********************************/
- (void)refreshSystem
{
    [self recalcMeasureRects];
    [self adjustImages];
    [score doCache:systemRect onSystem:self];
}
/*********************************/
- (void)refreshSingleSystem
{
    [self recalcMeasureRects];
    [self adjustImages];
    [score doCache:systemRect onSystem:self];
}
/*********************************/
- (void)recalcSystem
{
    [self adjustMeasures];
    [self adjustBeats];
    [self recalcBarlines];
    [self recalcSpine];
}
/*********************************/
/*
	Called to stretch or compress measures after they have been
	formatted by the formatter. Similar in structure to -adjustMeasures
	However, the stretch should not adjust the first beat position since
	it was not compressed (only the distances between beats are compressed).
 */
/*********************************/
- (void)stretchMeasures
{
    int i;
    float lastBarline,startDistance;
    float oldWidth,newWidth,ratio;
    float xPos = CLEF_OFFSET;
    float notCounted;
    MeasureInfo *mInfo;
    MSpine *spine;
	if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;
	notCounted = xPos;
    for (i = 0; i < mInSystem; i++) {
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) notCounted += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) notCounted += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) notCounted += [mInfo beginRepeatWidth];
		
    }
    lastBarline = [[[[systemSpine lastObject] spineButtons] lastObject] xPos] - (tsWidth + ksWidth);
	
    oldWidth = ((lastBarline-[[self topStaff] x1]) - notCounted);
    newWidth = (([[self topStaff] x2]-[[self topStaff] x1]) - notCounted);
    ratio = newWidth / oldWidth;
		
    for (i = 0; i < mInSystem; i++) {
        spine = [systemSpine objectAtIndex:i];
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) xPos += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) xPos += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) xPos += [mInfo beginRepeatWidth];
        startDistance = [spine firstBeatPos];
        [spine setXStart:xPos];
		[spine stretchByRatio:ratio];
        xPos += [spine mWidth];
       [spine stretchBeatsFrom:startDistance];
    }
    [self adjustBeats];
    [[systemSpine lastObject] setBarlineTo:[[self topStaff] x2]  - (tsWidth + ksWidth) ];
    [self recalcBarlines];
}
/*********************************/
- (float)lastBarlineOnSystem
{
	return [[[[systemSpine lastObject] spineButtons] lastObject] xPos];
}
/*********************************/
- (void)stretchMeasuresTo:(float)blPos
{
    int i;
    MeasureInfo *mInfo;
    float lastBarline,startDistance;
    float oldWidth,newWidth,ratio;
    float xPos = CLEF_OFFSET;
    float notCounted;
    MSpine *spine;
	if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;
	notCounted = xPos;
    for (i = 0; i < mInSystem; i++) {
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) notCounted += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) notCounted += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) notCounted += [mInfo beginRepeatWidth];
    }
    lastBarline = [[[[systemSpine lastObject] spineButtons] lastObject] xPos];
    oldWidth = ((lastBarline-[[self topStaff] x1]) - notCounted);
    newWidth = ((blPos - [[self topStaff] x1]) - notCounted);
    ratio = newWidth / oldWidth;
    for (i = 0; i < mInSystem; i++) {
        spine = [systemSpine objectAtIndex:i];
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) xPos += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) xPos += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) xPos += [mInfo beginRepeatWidth];
        startDistance = [spine firstBeatPos];
        [spine setXStart:xPos];
        /*** SET MEASURE WIDTH BY RATIO ***/
        [spine stretchByRatio:ratio];
        /*** SET MEASURE WIDTH BY RATIO ***/
        xPos += [spine mWidth];
        [spine stretchBeatsFrom:startDistance]; 
    }
    [self adjustBeats];
    [[systemSpine lastObject] setBarlineTo:blPos];
    [self recalcBarlines];
}
/*********************************/
- (void)calcSystemRect
{
    int i;
    systemRect = NSMakeRect(0.0, [[self bottomStaff] bottom] - FORMATBELOW, [[self topStaff] x2] + [[self topStaff] pointSize] * 2.0, ([[self topStaff] top] - [[self bottomStaff] bottom]) + SYSBUTTONH_MIDY + SYSBUTTONH_HALFHEIGHT + FORMATBELOW);
	if ([[lyricButtons lastObject] yPos] < NSMinY(systemRect)) {
		float diff = systemRect.origin.y - [[lyricButtons lastObject] yPos];
		systemRect.origin.y -= diff;
		systemRect.size.height += diff;
	}
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        systemRect  = NSUnionRect([[[score mInfoList] objectAtIndex:i] measureRect] , systemRect);
    }
    systemRect.origin.y -= 8.0;
    systemRect.size.height += 16.0;
}
/*********************************/
- (void)adjustSystemRect
{
    NSRect oldRect = systemRect;
    [self calcSystemRect];
    systemRect  = NSUnionRect(oldRect , systemRect);
}
/*********************************/
- (void)recalcMeasureRects
{
    int i;
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        [[[score mInfoList] objectAtIndex:i] recalcMeasureRect];
    }
    [self calcSystemRect];
}
/*********************************/
- (void)resetMeasureRects
{
    register int i;
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        [[[score mInfoList] objectAtIndex:i] setMeasureRect];
    }
}
/*********************************/
/*********************************/
- (void)adjustMeasures
{
    int i;
    float oldWidth,newWidth,ratio;
    float xPos = CLEF_OFFSET;
	float notCounted;
	if ([score spatialScore]) xPos += SPATIAL_ADD_INDENT;
    notCounted = xPos;
    MeasureInfo *mInfo;
    MSpine *spine;
    for (i = 0; i < mInSystem; i++) {
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) notCounted += [[mInfo keySigObj] width];
        if ([mInfo displayTimeSig]) notCounted += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) notCounted += [mInfo beginRepeatWidth];
    }
    oldWidth = (([[self topStaff] x2]-[[self topStaff] x1]) - notCounted);
    newWidth = (([[self topStaff] x2]-[systemButtonH xPos]) - notCounted);
    ratio = newWidth / oldWidth;
    for (i = 0; i < mInSystem; i++) {
        spine = [systemSpine objectAtIndex:i];
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayTimeSig]) xPos += [[mInfo timeSig] width];
        if ([mInfo displayKeySig]) xPos += [[mInfo keySigObj] width];
		if ([mInfo displayBeginRepeat]) xPos += [mInfo beginRepeatWidth];
        [spine setXStart:xPos];
        /******** ADDED ********/
        [spine stretchByRatio:ratio];
        /******** ADDED ********/
        xPos += [spine mWidth];
    }
}
/*********************************/
- (void)adjustBeats
{
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    while ((spine = [enumerator nextObject]))  {
        [spine setAllBeats];
    }
}
/*********************************/
- (void)adjustBeatsAndBarlines
{
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    while ((spine = [enumerator nextObject]))  {
        [spine setAllBeatsAndBarline];
    }
}
/*********************************/
- (void)recalcStaffButtons
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NSEnumerator *bEnumerator = [staffButtons objectEnumerator];
    NSEnumerator *lEnumerator = [lyricButtons objectEnumerator];
    id staff, sButton, lButton;
    float yOffset;
    while ((staff = [enumerator nextObject])){
        sButton = [bEnumerator nextObject];
        lButton = [lEnumerator nextObject];
        yOffset = [sButton yPos] - [lButton yPos];
        [sButton setXPos:[staff x1]];
        [sButton setYPos:[staff y1]];
        [lButton setXPos:[staff x1]];
        [lButton setYPos:[sButton yPos] - yOffset];
    }
    [systemAddButton setYPos:[[self topStaff] y1]-SHIFTBELOW1];
    [systemSubButton setYPos:[[self topStaff] y1]-SHIFTBELOW2];
#ifdef NA_VERSION_3
	[lockButton setYPos:[[self topStaff] top] - LOCK_Y_OFF];
    [lockButton setXPos:[[self topStaff] x1] - LOCK_X_OFF];
    [formatButton setYPos:[[self topStaff] y1] - FORMATBELOW];
	[formatButton setXPos:[[self topStaff] x2] + FORMATXMID];
	[self resetSoloMuteXYPos];
#endif
}
/*********************************/
- (void)adjustLabels
{
	NSEvent *theEvent = [NSApp currentEvent];
    staffLabelOffset = [systemButtonH xPos] - [systemLabelButton xPos];
    if ([theEvent modifierFlags] & NSEventModifierFlagOption) {
		[score adjustStaffLabelsBeginning:self withOffset:staffLabelOffset];
	}
	else {
    	[self calcSystemRect];
    	[score doCache:systemRect onSystem:self];
	}
}
/*********************************/
- (void)adjustThisSystemLabel:(float)offset
{
	staffLabelOffset = offset;
	[systemLabelButton setXPos:[systemButtonH xPos] - staffLabelOffset];
	[self calcSystemRect];
}
/*********************************/
- (void)recalcSystemButtons
{
    [systemButtonH setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
    [systemButtonV setYPos:[[self topStaff] top] + SYSBUTTONV_MIDY];
    [systemLabelButton setYPos:[[self topStaff] top] + SYSBUTTONH_MIDY];
}
/*********************************/
- (void)adjustImagesInMeasure:(int)mNum
{
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
         [[aVoice objectAtIndex:mNum] adjustImagesToSpine];
    }
	[score spineAdjustAllSplitGraphicsCrossingSystem:self];
}
/*********************************/
- (void)adjustImages
{
    int i;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
        for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
            [[aVoice objectAtIndex:i] adjustImagesToSpine];
        }
    }
	[score spineAdjustAllSplitGraphicsCrossingSystem:self];
}
/*********************************/
// THIS NOW ADJUSTS ALL CRESC , TRILL, OCTAVA AND LINES...
- (void)adjustSplitCrescInSystem
{
	NSLog(@"DEPRECATED adjustSplitCrescInSystem");
    int i;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
        for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
            [[aVoice objectAtIndex:i] adjustSplitCresc];
        }
    }
	[score spineAdjustAllSplitGraphicsCrossingSystem:self];
}
/*********************************/
- (void)adjustBPFBeginning:(System *)theSystem ending:(int)mNum
{
    int i;
	int startMeasure = [theSystem firstMeasure];
	int lastMeasure = [theSystem mInSystem] + startMeasure;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
        for (i = startMeasure; i < lastMeasure; i++) {
            [[aVoice objectAtIndex:i] adjustBPFEnding:mNum];
        }
    }
}

/*********************************/
- (void)eraseMeasures
{
    int i;
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        [[[score mInfoList] objectAtIndex:i] eraseMeasureRect];
    }
}
/*********************************/
- (void)recalcSpine
{
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
     while ((spine = [enumerator nextObject])) {
        [spine recalcButtons];
    }
}
/*********************************/
- (void)recalcBrace
{
    [brace setx1:[[self topStaff] x1]];
    [brace sety1:[[self topStaff] top]];
    [brace setx2:[[self topStaff] x1]];
    [brace sety2:[[self bottomStaff] bottom]];
}
/*********************************/
- (void)recalcClefs
{
    NSEnumerator *cEnumerator = [clefList objectEnumerator];
    NSEnumerator *sEnumerator = [staffList objectEnumerator];
    NWStaff *staff;
    NWClef *clef;
    while ((staff = [sEnumerator nextObject])) {
        clef = [cEnumerator nextObject];
        if (staff && clef) {
            [clef setx1:[staff x1] + [clef pointSize] / CLEF_X];
            [clef sety1:[staff y1]];
        }
    }
}
/*********************************/
- (void)recalcBarlines
{
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    while ((spine = [enumerator nextObject])) {
        [spine recalcBarline:[self topStaff]:[self bottomStaff]];
    }
}
/*********************************/
- (void)recalcImagesToStaves
{
    int i;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
        for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
            [[aVoice objectAtIndex:i] adjustImagesToStaffOnly];
        }
    }
	[score staffAdjustAllSplitGraphicsCrossingSystem:self];
	
//	[self checkNextAndPreviousCresc];  // WHAT WE SHOULD DO IS CHECK THIS PAGE AND THE PREVIOUS PAGE....
	
//	[self checkBPFThroughSystem];
}
/*********************************/
- (void)recalcImages
{
    int i;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
        for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
            [[aVoice objectAtIndex:i] adjustImagesToStaff];
        }
    }
	[score staffAdjustAllSplitGraphicsCrossingSystem:self];
//	[self checkNextAndPreviousCresc];
//	[self checkBPFThroughSystem];
}
/*********************************/
- (void)drawSystemStaves
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NWStaff *staff;
    while ((staff = [enumerator nextObject])) {
        [staff drawImage];
    }
}
/*********************************/
- (void)drawConductor
{
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    NWStaff *tStaff = [self topStaff];
    if ([[score controller] shouldDrawConductor]) {
		[[NSColor blackColor] set];
        [DRAWER PSConductor:[tStaff x1] :[tStaff y1] :[tStaff x2]];
        while ((spine = [enumerator nextObject])) {
            [[spine barline] drawConductorBarline];
        }
    }
}
/*********************************/
- (void)drawSystemClefs
{
    NSEnumerator *enumerator = [clefList objectEnumerator];
    id clef;
    while ((clef = [enumerator nextObject])) {
        [clef drawImage];
    }
}
/*********************************/ 
- (void)drawSystemKeySig
{
    int i;
    MeasureInfo *mInfo;
    for (i = 0; i < mInSystem; i++) {
        mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        if ([mInfo displayKeySig]) [[mInfo keySigObj] drawImage];
    }
}
/*********************************/
- (void)redrawButtons
{
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    while ((spine = [enumerator nextObject])) [spine drawButtons];
    [self redrawSystemButtons];
}
/*********************************/
- (void)redrawSystemButtons
{
    NSEnumerator *enumerator = [staffButtons objectEnumerator];
    NSEnumerator *lEnumerator = [lyricButtons objectEnumerator];
    id sButton, lButton;
    BOOL lyricsOn = [[score controller] lyricButtonsOn];
    [systemButtonH display];
    [systemButtonV display];
    [systemLabelButton display];
    [systemAddButton display];
    [systemSubButton display];
#ifdef NA_VERSION_3
    [lockButton display];
    [formatButton display];
#endif
    while ((sButton = [enumerator nextObject])) {
        [sButton display];
        if (lyricsOn) {
            lButton = [lEnumerator nextObject];
            [lButton display];
        }
    }
	enumerator = [muteButtons objectEnumerator];
	while ((sButton = [enumerator nextObject])) [sButton display];
	enumerator = [soloButtons objectEnumerator];
	while ((sButton = [enumerator nextObject])) [sButton display];

}
/*********************************/
- (void)redrawSystem
{
    register int i;
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    [self drawConductor];
    [self drawSystemStaves];
    [self drawSystemClefs];
    [self drawSystemKeySig];
    [brace drawImage];
    [self redrawButtons];
    while ((spine = [enumerator nextObject])) {
        [spine drawBarline];
    }
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        [score drawVoicesInMeasure:i];
    }
}
/*********************************/
- (void)drawGraphicsExcept:(int)measureNum
{
    register int i;
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        if (i != measureNum) [score drawGraphicsInMeasure:i];
    }
}
/*********************************/
- (void)adjustGraphicsExcept:(int)mNum
{
    register int i;
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        if (i != mNum) [score adjustGraphicsInMeasure:i];
    }
}
/*********************************/
- (void)adjustGraphicsExcept:(int)mNum1 and:(int)mNum2
{
    register int i;
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        if (i != mNum1 && i != mNum2) [score adjustGraphicsInMeasure:i];
    }
}
/*********************************/ // I don't think either of these are ever needed now....
- (void)checkNextSystem
{
    System *nSystem = [[score page] nextSystem:self];
    nSystemUpdate = NO;
    if (nSystem != nil) {
        if ([nSystem top] > [self bottom]) {
//            [[score documentView] setNeedsDisplayInRect:[nSystem systemRect]]; // JULY 4/99
            nSystemUpdate = YES;
        }
    }
}
/*********************************/
- (void)checkPreviousSystem
{
    System *pSystem = [[score page] prevSystem:self];
    pSystemUpdate = NO;
    if (pSystem != nil) {
        if ([pSystem bottom] < [self top]) {
//            [[score documentView] setNeedsDisplayInRect:[pSystem systemRect]]; // JULY 4/99
            pSystemUpdate = YES;
        }
    }
}
/*********************************/
- (NWStaff *)getStaff:(int)staffNum
{
    if (staffNum >= [staffList count]) return [self bottomStaff];
    else return [staffList objectAtIndex:staffNum];
}
/*********************************/
- (SystemButtonH *)systemButtonH
{
    return systemButtonH;
}
/*********************************/
- (SysLabelButton *)systemLabelButton
{
    return systemLabelButton;
}
/*********************************/
- (SystemButtonV *)systemButtonV
{
    return systemButtonV;
}
/*********************************/
- (NSMutableArray *)staffButtons
{
    return staffButtons;
}
/*********************************/
- (NSMutableArray *)lyricButtons
{
    return lyricButtons;
}
/*********************************/
- (float)top
{
    return NSMaxY(systemRect);
}
/*********************************/
- (float)bottom
{
    return NSMinY(systemRect);
}
/*********************************/
- (NSRect)systemRect
{
    return systemRect;
}
/*********************************/
- (float)topOfSecondStaffFromBottom
{
    return [[self secondStaffFromBottom] top];
}
/*********************************/
- (NWStaff *)secondStaffFromBottom
{
    return ([staffList count] > 1 ? [staffList objectAtIndex:[staffList count]- 2] :
            [staffList objectAtIndex:0]);
}
/*********************************/
- (LyricButton *)lyricButtonOn:(NWStaff *)theStaff
{
	NSRect bRect;
	int i;
	LyricButton *lButton;
	NSView *theView;
	if (lyricButtons == nil) {  // this was a bug in an earlier version...
	    lyricButtons = [[NSMutableArray alloc] initWithCapacity:2];
		theView = [[staffButtons objectAtIndex:0] superview];
		for (i = 0; i < [staffList count]; ++i) {
			bRect = NSMakeRect([[staffList objectAtIndex:i] x1] - STBUTTON_HALFWIDTH, [(NWStaff *)[staffList objectAtIndex:i] bottom] - STBUTTON_HALFHEIGHT - LYRIC_BELOW, STBUTTON_WIDTH, STBUTTON_HEIGHT);
			lButton = [[LyricButton alloc] initFrame:bRect title:@"" tag:0 enabled:YES];
			[theView addSubview:lButton];
			[lButton setContinuous:NO];
			[lButton setTransparent:YES];
			[lButton setButtonRect];
			[lButton setSystem:self];
			[lButton setTheStaff:[staffList objectAtIndex:i]];
			[lyricButtons insertObject:lButton  atIndex:i];
		}
	}
    NSInteger index = [staffList indexOfObject:theStaff];
    if (index == NSNotFound) return nil;
    else return [lyricButtons objectAtIndex:index];
}
/*********************************/
- (void)removeButtonsFromView
{
    NSEnumerator *enumerator = [staffButtons objectEnumerator];
    NSEnumerator *sEnumerator = [systemSpine objectEnumerator];
    NSEnumerator *lEnumerator = [lyricButtons objectEnumerator];
    id lButton, spine, mButton, sButton;
    while ((sButton = [enumerator nextObject])) {
        lButton = [lEnumerator nextObject];
        [sButton removeFromSuperview];
        [lButton removeFromSuperview];
    }
    while ((spine = [sEnumerator nextObject])) {
            [spine removeButtonsFromView];
    }
    [systemButtonH removeFromSuperview];
    [systemButtonV removeFromSuperview];
    [systemLabelButton removeFromSuperview];
    [systemAddButton removeFromSuperview];
    [systemSubButton removeFromSuperview];
    [systemLabelButton removeFromSuperview];
    [lockButton removeFromSuperview];
    [formatButton removeFromSuperview];
	enumerator = [muteButtons objectEnumerator];
	while ((mButton = [enumerator nextObject])) {
        [mButton removeFromSuperview];
	}
	enumerator = [soloButtons objectEnumerator];
	while ((sButton = [enumerator nextObject])) {
        [sButton removeFromSuperview];
	}
}
/*********************************/
- (void)addButtonsToView:(id)theView
{
    NSEnumerator *enumerator = [staffButtons objectEnumerator];
    NSEnumerator *sEnumerator = [systemSpine objectEnumerator];
    NSEnumerator *lEnumerator = [lyricButtons objectEnumerator];
    id sButton, lButton, spine, mButton;
    while ((sButton = [enumerator nextObject])) {
        lButton = [lEnumerator nextObject];
        [theView addSubview:sButton];
        [theView addSubview:lButton];
    }
    while ((spine = [sEnumerator nextObject])) {
        [spine addButtonsToView:theView];
		[spine recalcButtons];              // force a spine recalc....

    }
    [theView addSubview:systemButtonH];
    [theView addSubview:systemButtonV];
    [theView addSubview:systemLabelButton];
    [theView addSubview:systemAddButton];
    [theView addSubview:systemSubButton];

    [theView addSubview:lockButton];
    [theView addSubview:formatButton];
	enumerator = [muteButtons objectEnumerator];
	while ((mButton = [enumerator nextObject])) {
        [theView addSubview:mButton];
	}
	enumerator = [soloButtons objectEnumerator];
	while ((sButton = [enumerator nextObject])) {
        [theView addSubview:sButton];
	}
}
/*********************************/ 
- (void)setImagesToStaff:(NWStaff *)theStaff
{
    register int i,j;
    int sVoice = [theStaff gStaffNum] * [score voicesPerStaff];
    for (i = sVoice; i < sVoice + [score voicesPerStaff]; i++) {
        for (j = firstMeasure; j <= [self lastMeasure]; j++) {
            [[[[score voices] objectAtIndex:i] objectAtIndex:j] setToStaff:theStaff];
        }
    }
}
/*********************************/
- (void)changeImagesOnStaff:(NWStaff *)theStaff to:(float)pSize
{
    register int j;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
         for (j = firstMeasure; j <= [self lastMeasure]; j++) {
            [[aVoice objectAtIndex:j] changeImages:theStaff to:pSize];
        }
    }
}
/*********************************/
- (void)changeImagesOnStaff:(NWStaff *)theStaff by:(float)mult
{
    register int j;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
		for (j = firstMeasure; j <= [self lastMeasure]; j++) {
            [[aVoice objectAtIndex:j] changeImages:theStaff by:mult];
        }
    }
}
/*********************************/
- (NWStaff *)insertStaff:(int)whichStaff atSize:(float)pSize :(int)clef :(int)rCode :(int)brItem :(int)blItem :(NSString *)mainLabel :(NSString *)secLabel :(float)tSize :(int)gNum :(int)dashType
{
    register int i;
    id theStaff;
    id theClef;
#ifdef NA_VERSION_3
	id newTS;
#endif
    SystemTimeSig *timeSig;
    MeasureInfo *mInfo;
	
    float lMargin = [[self topStaff] x1];
    float rMargin = [[self topStaff] x2];
    float yPos = [[self topStaff] bottom];
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    if (whichStaff > [staffList count] + 1) whichStaff = (int)[staffList count]+1;
    if (whichStaff < 1 ) whichStaff = 1;
    [score adjustToPointSize:&yPos :pSize];
    theStaff = [[[score controller] chooser] setup2Image:STAFF:lMargin:yPos :rMargin:yPos :pSize];
    [theStaff setStaffNum:whichStaff-1];
    [theStaff setGStaffNum:gNum];
    [theStaff setRoutineCode:(dashType ? rCode + STAFF_DASH_ADD : rCode)];
    [theStaff setSystem:self];
    [theStaff setMainFont:[score setupFont]];
    [theStaff setSecondFont:[score setupFont]];
    [theStaff setCType:clefConvert[clef]];
    if ([mainLabel length] > 0) {
        [theStaff setMainLabelFromString:mainLabel];
        [theStaff setMainTextSize:tSize];
    }
    if ([secLabel length] > 0) {
        [theStaff setSecondLabelFromString:secLabel];
        [theStaff setSecondTextSize:tSize];
    }
    [staffList insertObject:theStaff atIndex:whichStaff-1];
    theClef = [[[score controller] chooser] setupImage:clefConvert[clef]:lMargin + CLEF_OFFSET:yPos :pSize];
    [theClef setStaffAssoc:theStaff];
    [clefList insertObject:theClef atIndex:whichStaff-1];  /* NEEDED ? */
    [self createStaffLyricButtonAt:whichStaff-1 inView:[score viewFromSystem:self]];
    [self createSoloMuteButtonAt:whichStaff-1 inView:[score viewFromSystem:self]];
    if ([score maxVoices] < [staffList count] * [score voicesPerStaff]) {
        [[score mM] addVoices:[score voicesPerStaff] inScore:score];
    }
    for (i = whichStaff-1; i < [staffList count]; i++) {
        [[staffList objectAtIndex:i] setStaffNum:i];
    }
    [self adjustBrace :theStaff :brItem];
    [self adjustBarline :theStaff :blItem];

    [score appendNewKeySigType:[[[[[score mInfoList] objectAtIndex:firstMeasure]
        keySigTypeList] objectAtIndex:0] kType]];
        
    [[score mM] insertGlobalClef:clefConvert[clef] onStaff:gNum];
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        mInfo = [[score mInfoList] objectAtIndex:i];
        [mInfo insertKeySigOnStaff:whichStaff-1 :staffList]; //use top staff key sig...
        if ([mInfo displayTimeSig]) {
            timeSig = [mInfo timeSig];
            [timeSig insertTimeSigAt:whichStaff-1 :i :staffList];
			newTS =  [[timeSig timeSigList] objectAtIndex:whichStaff-1];
			[newTS linkObjects:score];
            [[[[score voices] objectAtIndex:(gNum * [score voicesPerStaff])] objectAtIndex:i] addImage:newTS :0.0];
		}
    }
    if (whichStaff == 1) {
        while ((spine = [enumerator nextObject])) {
            [spine setSystemStaff:[self topStaff]];
        }
    }
    [self recalcMeasureRects];
    return theStaff;
}
/*********************************/
- (NWStaff *)appendStaff:(float)pSize :(int)clef :(int)rCode :(int)brItem :(int)blItem 
						:(NSString *)mainLabel :(NSString *)secLabel :(float)tSize :(int)gNum :(int)dashType
{
    register int i;
    id theStaff;
    id theClef, newTS;
    SystemTimeSig *timeSig;
    MeasureInfo *mInfo;
    int whichStaff = (int)[staffList count];
    float lMargin = [[self topStaff] x1];
    float rMargin = [[self topStaff] x2];
    float yPos = [[self topStaff] bottom];
//    NSEnumerator *enumerator = [systemSpine objectEnumerator];
//    MSpine *spine;
    [score adjustToPointSize:&yPos :pSize];
    theStaff = [[[score controller] chooser] setup2Image:STAFF:lMargin:yPos :rMargin:yPos :pSize];
    [theStaff setStaffNum:whichStaff];
    [theStaff setGStaffNum:gNum];
    [theStaff setRoutineCode:(dashType ? rCode + STAFF_DASH_ADD : rCode)];
    [theStaff setSystem:self];
    [theStaff setMainFont:[score setupFont]];
    [theStaff setSecondFont:[score setupFont]];
    [theStaff setCType:clefConvert[clef]];
    if ([mainLabel length] > 0) {
        [theStaff setMainLabelFromString:mainLabel];
        [theStaff setMainTextSize:tSize];
    }
    if ([secLabel length] > 0) {
        [theStaff setSecondLabelFromString:secLabel];
        [theStaff setSecondTextSize:tSize];
    }
    [staffList addObject:theStaff];
    theClef = [[[score controller] chooser] setupImage:clefConvert[clef]:lMargin + CLEF_OFFSET:yPos :pSize];
    [theClef setStaffAssoc:theStaff];
    [clefList addObject:theClef];  /* NEEDED ? */
    [self createStaffLyricButtonAt:whichStaff inView:[score viewFromSystem:self]];
	[self createSoloMuteButtonAt:whichStaff inView:[score viewFromSystem:self]];
    if ([score maxVoices] < [staffList count] * [score voicesPerStaff]) {
        [[score mM] addVoices:[score voicesPerStaff] inScore:score];
    }
        
    [self adjustBrace :theStaff :brItem];
    [self adjustBarline :theStaff :blItem];

    [score appendNewKeySigType:[[[[[score mInfoList] objectAtIndex:firstMeasure]
        keySigTypeList] objectAtIndex:0] kType]];
    [[score mM] insertGlobalClef:clefConvert[clef] onStaff:gNum];
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        mInfo = [[score mInfoList] objectAtIndex:i];
        [mInfo insertKeySigOnStaff:whichStaff :staffList]; //use top staff key sig...
        if ([mInfo displayTimeSig]) {
            timeSig = [mInfo timeSig];
            [timeSig insertTimeSigAt:whichStaff :i :staffList];
			
			newTS =  [[timeSig timeSigList] objectAtIndex:whichStaff];
			[newTS linkObjects:score];
            [[[[score voices] objectAtIndex:(gNum * [score voicesPerStaff])] objectAtIndex:i] addImage:newTS :0.0];
        }
    }
    [self recalcMeasureRects];
    return theStaff;
}
/*********************************/
- (void)showStaffBelowGNum:(int)gNum :(int)brItem :(int)blItem
{
    int whichStaff = (int)[staffList count];
    gNum = [self findGNumAfter:gNum];
    if (gNum != NO_STAFF) {
        [self showStaff:whichStaff :gNum :brItem :blItem];
    }
}
/*********************************/
- (void)showStaffWithGNum:(int)gNum :(int)brItem :(int)blItem
{
#ifdef NA_VERSION_2
    int whichStaff = [self findWhichStaffFromGNum:gNum];
#else
   int whichStaff = [self getStaffAfterGNum:gNum];
#endif
    if (whichStaff != NO_STAFF) {
        [self showStaff:whichStaff :gNum :brItem :blItem];
    }
}
/*********************************/
- (BOOL)thisStaffIsHidden:(int)gNum
{
	NSEnumerator *enum1 = [hiddenStaffList objectEnumerator];
	id staff;
	if ([hiddenStaffList count] == 0 ) return NO;
	while ((staff = [enum1 nextObject])) {
		if ([staff gStaffNum] == gNum) return YES;
	}
	return NO;
}
/*********************************/
- (NWStaff *)findTemplateOf:(int)gNum
{
    register int i;
    NWStaff *theStaff;
    for (i = 0; i < [hiddenStaffList count]; i++) {
        if ([[hiddenStaffList objectAtIndex:i] gStaffNum] == gNum) {
            theStaff = [hiddenStaffList objectAtIndex:i];
            [hiddenStaffList removeObjectAtIndex:i];
            return theStaff;
        }
    }
    return [[[score staffDataList] objectAtIndex:[score indexOfGNum:gNum]] sTemplate];
}
/*********************************/
- (void)showStaff:(int)whichStaff :(int)gNum :(int)brItem :(int)blItem
{
    int i, rCode;
    NSString *mainLabel, *secondLabel;
    id theStaff, mInfo;
    id theClef;
#ifdef NA_VERSION_3
	id newTS;
#endif
    SystemTimeSig *timeSig;
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    NWStaff *template = [self findTemplateOf:gNum];
    int clef = clefItemFromCode([template clefType]);
    float pSize = [template pointSize];
    float mtSize = [template mainTextSize];
    float stSize = [template secondTextSize];
    float lMargin = [[self topStaff] x1];
    float rMargin = [[self topStaff] x2];
    float yPos = [[self topStaff] bottom];
    mainLabel = [template mainString];
    secondLabel = [template secondString];
    rCode = [template routineCode];
    [score adjustToPointSize:&yPos :pSize];
    theStaff = [[[score controller] chooser] setup2Image:STAFF:lMargin:yPos :rMargin:yPos :pSize];
    [theStaff setStaffNum:whichStaff];
    [theStaff setGStaffNum:gNum];
    [theStaff setMainLabelFromString:mainLabel];
    [theStaff setCType:clefConvert[clef]];
    [theStaff setMainTextSize:mtSize];
    [theStaff setSecondLabelFromString:secondLabel];
    [theStaff setSecondTextSize:stSize];
    [theStaff setRoutineCode:rCode];
    [theStaff setSystem:self];
    
    
    [staffList insertObject:theStaff atIndex:whichStaff];
    theClef = [[[score controller] chooser] setupImage:clefConvert[clef] :lMargin + CLEF_OFFSET:yPos :pSize];
    [theClef setStaffAssoc:theStaff];
    [clefList insertObject:theClef atIndex:whichStaff];
    [self createStaffLyricButtonAt:whichStaff inView:[score viewFromSystem:self]];
	[self createSoloMuteButtonAt:whichStaff inView:[score viewFromSystem:self]];
	
    for (i = whichStaff; i < [staffList count]; i++) {
        [[staffList objectAtIndex:i] setStaffNum:i];
    }
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        [score showVoicesOnStaff:theStaff inMeasure:i];
        mInfo = [[score mInfoList] objectAtIndex:i];
        [mInfo insertKeySigOnStaff:whichStaff :staffList];
        if ([mInfo displayTimeSig]) {
            timeSig = [mInfo timeSig];

			[timeSig insertTimeSigAt:whichStaff :i :staffList];
			
			newTS =  [[timeSig timeSigList] objectAtIndex:whichStaff];
			[newTS linkObjects:score];
            [[[[score voices] objectAtIndex:(gNum * [score voicesPerStaff])] objectAtIndex:i] addImage:newTS :0.0];
            
		}
    }    
    [self adjustBrace :theStaff :brItem];
    [self adjustBarline :theStaff :blItem];

    [self setImagesToStaff:theStaff];
    if (whichStaff == 0) {
        while ((spine = [enumerator nextObject])) {
            [spine setSystemStaff:[self topStaff]];
        }
    }
	if ([score muteIsOnStaff:[theStaff gStaffNum]]) [[muteButtons objectAtIndex:whichStaff] setState:YES];
 	if ([score soloIsOnStaff:[theStaff gStaffNum]]) [[soloButtons objectAtIndex:whichStaff] setState:YES];
	[self recalcMeasureRects];
}
/*********************************/
- (void)newBrace:(int)type :(int)sNum :(int)eNum
{
    int rCode = braceConvert[type];
    NWBrace *subBrace;
    if (rCode != NOBRACE) {
        subBrace = [[NWBrace alloc] init] ;
        if (sNum > [staffList count] - 1) sNum = (int)[staffList count] - 1;
        if (eNum > [staffList count] - 1) eNum = (int)[staffList count] - 1;
        [subBrace setRoutineCode:rCode];
        [subBrace setStartStaff:sNum];
        [subBrace setEndStaff:eNum];
        [subBrace setNAScore:score];
        [subBrace setImageID:[score nextID]];
        [brace addBrace:subBrace];
    }
}
/*********************************/
/*
	Called when a new staff is inserted or added. Adjust the brace according
	to the selected item
 */
/*********************************/
- (void)adjustBrace :(NWStaff *)theStaff :(int)brItem
{
    NWBrace *subBrace;
    switch (brItem) {
        case STAFF_ABOVE_ITEM:
            [brace braceWithAbove:[theStaff staffNum]]; break;
        case STAFF_BELOW_ITEM:
            [brace braceWithBelow:[theStaff staffNum]]; break;
        case NEW_STRAIGHT_ITEM:
            [brace adjustBracesAfter:[theStaff staffNum]];
            subBrace = [[NWBrace alloc] init] ;
            [subBrace setRoutineCode:BRACE];
            [subBrace setStartStaff:[theStaff staffNum]];
            [subBrace setEndStaff:[theStaff staffNum]];
            [subBrace setNAScore:score];
            [subBrace setImageID:[score nextID]];
            [brace addBrace:subBrace];
            break;
        case NEW_PIANO_ITEM:
            [brace adjustBracesAfter:[theStaff staffNum]];
            subBrace = [[NWBrace alloc] init] ;
            [subBrace setRoutineCode:CBRACE];
            [subBrace setStartStaff:[theStaff staffNum]];
            [subBrace setEndStaff:[theStaff staffNum]];
            [subBrace setNAScore:score];
            [subBrace setImageID:[score nextID]];
            [brace addBrace:subBrace];
            break;
        case NO_BRACE_ITEM:
            [brace adjustBracesAfter:[theStaff staffNum]]; break;
    }
}
/*********************************/
/*
	Called when a new staff is inserted or added. Adjust the barline in all
	measures according to the selected item
 */
/*********************************/ // HERE 
- (void)adjustBarline :(NWStaff *)theStaff :(int)blItem
{
    NWBarline *subBarline;
    NWSystemBarline *barline;
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    while ((spine = [enumerator nextObject])) {
        barline = [spine barline];
        switch (blItem) {
            case BL_STAFF_ABOVE_ITEM:
                [barline barlineWithAbove:[theStaff staffNum]]; break;
            case BL_STAFF_BELOW_ITEM:
                [barline barlineWithBelow:[theStaff staffNum]]; break;
            case BL_NEW_ITEM:
                [barline adjustBarlinesAfter:[theStaff staffNum]];
                subBarline = [[NWBarline alloc] init];
                [subBarline setRoutineCode:BARLINE];
                [subBarline setStartStaff:[theStaff staffNum]];
                [subBarline setEndStaff:[theStaff staffNum]];
                [barline addBarline:subBarline];
                break;
            case BL_NO_ITEM:
                [barline adjustBarlinesAfter:[theStaff staffNum]]; break;
        }
    }
}
/*********************************/
- (void)deleteStaffWithGNum:(int)gNum
{
    register int i;
    SystemTimeSig *timeSig;
    NWStaff *theStaff;
    NWClef *theClef;
    MeasureInfo *mInfo;
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    int whichStaff = [self findStaffWithGNum:gNum];
    if (whichStaff != NO_STAFF) {
        theStaff = [staffList objectAtIndex:whichStaff];
        theClef = [clefList objectAtIndex:whichStaff];
        [staffList removeObject:theStaff];
        [clefList removeObject:theClef];
        [[staffButtons objectAtIndex:whichStaff] removeFromSuperview];
        [[lyricButtons objectAtIndex:whichStaff] removeFromSuperview];
        [staffButtons removeObjectAtIndex:whichStaff];
        [lyricButtons removeObjectAtIndex:whichStaff];
		[muteButtons removeObjectAtIndex:whichStaff];
		[soloButtons removeObjectAtIndex:whichStaff];
		for (i = whichStaff; i < [staffList count]; i++) {
            [[staffList objectAtIndex:i] setStaffNum:i];
        }
        for (i = 0; i < mInSystem; i++) {
            [score removeImagesOnStaff:theStaff inMeasure:i + firstMeasure];
            [[[systemSpine objectAtIndex:i] barline] deleteStaff:whichStaff];
            mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
            [mInfo removeKeySigOnStaff:whichStaff :staffList];
            if ([mInfo displayTimeSig]) {
                timeSig = [mInfo timeSig];
#ifdef NA_VERSION_2
				[[[[score voices] objectAtIndex:gNum * [score voicesPerStaff]] objectAtIndex:firstMeasure + i] 
					removeImageAndFree:[[timeSig timeSigList] objectAtIndex:whichStaff]];
#else
                [[[[score voices] objectAtIndex:gNum * [score voicesPerStaff]] objectAtIndex:firstMeasure + i] 
					removeTimeSigLike:[[timeSig timeSigList] objectAtIndex:whichStaff]];
#endif
				[[mInfo timeSig] removeTimeSigAt:whichStaff :staffList];
            }
        }
        if (whichStaff == 0) {
            while ((spine = [enumerator nextObject])) {
                [spine setSystemStaff:[self topStaff]];
            }
        }
        [brace deleteStaff:whichStaff];
    }
}
/*********************************/
- (void)hideStaffWithGNum:(int)gNum
{
    register int i;
    SystemTimeSig *timeSig;
    NWStaff *theStaff;
    NWClef *theClef;
    int whichStaff = [self findStaffWithGNum:gNum];
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    MeasureInfo *mInfo;
	if ([staffList count] > 1 && whichStaff != NO_STAFF) {
        theStaff = [staffList objectAtIndex:whichStaff];
        theClef = [clefList objectAtIndex:whichStaff];
        [hiddenStaffList addObject:theStaff];
        [staffList removeObject:theStaff];
        [clefList removeObject:theClef];
        [[staffButtons objectAtIndex:whichStaff] removeFromSuperview];
        [[lyricButtons objectAtIndex:whichStaff] removeFromSuperview];
        [staffButtons removeObjectAtIndex:whichStaff];
        [lyricButtons removeObjectAtIndex:whichStaff];
        [[muteButtons objectAtIndex:whichStaff] removeFromSuperview];
        [[soloButtons objectAtIndex:whichStaff] removeFromSuperview];
        [muteButtons removeObjectAtIndex:whichStaff];
        [soloButtons removeObjectAtIndex:whichStaff];
        for (i = whichStaff; i < [staffList count]; i++) {
            [[staffList objectAtIndex:i] setStaffNum:i];
        }
        for (i = 0; i < mInSystem; i++) {
            [score hideVoicesOnStaff:theStaff inMeasure:i + firstMeasure];
            [[[systemSpine objectAtIndex:i] barline] deleteStaff:whichStaff];
            mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
            [mInfo removeKeySigOnStaff:whichStaff :staffList];
            if ([mInfo displayTimeSig]) {
                timeSig = [mInfo timeSig];
#ifdef NA_VERSION_2
				[[[[score voices] objectAtIndex:gNum * [score voicesPerStaff]] objectAtIndex:firstMeasure + i]	
					removeImageAndFree:[[timeSig timeSigList] objectAtIndex:whichStaff]];
#else
                [[[[score voices] objectAtIndex:gNum * [score voicesPerStaff]] objectAtIndex:firstMeasure + i] 
					removeTimeSigLike:[[timeSig timeSigList] objectAtIndex:whichStaff]];
#endif
                [[mInfo timeSig] removeTimeSigAt:whichStaff :staffList];
            }
        }
        if (whichStaff == 0) {
            while ((spine = [enumerator nextObject])) {
                [spine setSystemStaff:[self topStaff]];
            }
        }
        [brace deleteStaff:whichStaff];
    }
}
/*********************************/
- (void)hideStaffOnSetup:(ScoreView *)theScore
{
    register int i, j;
    SystemTimeSig *timeSig;
    NWStaff *theStaff;
    NWClef *theClef;
	int gNum;
    int whichStaff;
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    MeasureInfo *mInfo;
	for (j = 0; j < [hiddenSetup count]; ++j) {
		gNum = [[hiddenSetup objectAtIndex:j] intValue];
		whichStaff = [self findStaffWithGNum:gNum];
		if ([staffList count] > 1 && whichStaff != NO_STAFF) {
			theStaff = [staffList objectAtIndex:whichStaff];
			theClef = [clefList objectAtIndex:whichStaff];
			[hiddenStaffList addObject:theStaff];
			[staffList removeObject:theStaff];
			[clefList removeObject:theClef];
			[[staffButtons objectAtIndex:whichStaff] removeFromSuperview];
			[[lyricButtons objectAtIndex:whichStaff] removeFromSuperview];
			[staffButtons removeObjectAtIndex:whichStaff];
			[lyricButtons removeObjectAtIndex:whichStaff];
			[[muteButtons objectAtIndex:whichStaff] removeFromSuperview];
			[[soloButtons objectAtIndex:whichStaff] removeFromSuperview];
			[muteButtons removeObjectAtIndex:whichStaff];
			[soloButtons removeObjectAtIndex:whichStaff];
			for (i = whichStaff; i < [staffList count]; i++) {
				[[staffList objectAtIndex:i] setStaffNum:i];
			}
			for (i = 0; i < mInSystem; i++) {
			   [theScore hideVoicesOnStaff:theStaff inMeasure:i + firstMeasure];
			   [[[systemSpine objectAtIndex:i] barline] deleteStaff:whichStaff];
				mInfo = [[theScore mInfoList] objectAtIndex:firstMeasure + i];
				[mInfo removeKeySigOnStaff:whichStaff :staffList];
				if ([mInfo displayTimeSig]) {
					timeSig = [mInfo timeSig];
				   [[[[theScore voices] objectAtIndex:gNum * [theScore voicesPerStaff]] objectAtIndex:firstMeasure + i] 
					 removeTimeSigLike:[[timeSig timeSigList] objectAtIndex:whichStaff]];
					[[mInfo timeSig] removeTimeSigAt:whichStaff :staffList];
				}
		   }
			if (whichStaff == 0) {
				while ((spine = [enumerator nextObject])) {
					[spine setSystemStaff:[self topStaff]];
				}
			}
			[brace deleteStaff:whichStaff];
		}
	}
	[hiddenSetup removeAllObjects];
}
/*********************************/
- (void)markHiddenStaffAt:(int)gNum
{
	[hiddenSetup addObject:[NSNumber numberWithInt:gNum]];
}
/*********************************/
- (int)gNumberOf:(int)whichStaff
{
    if (whichStaff >= [staffList count]) return LAST_STAFF;
    else return [[staffList objectAtIndex:whichStaff] gStaffNum];
}
/*********************************/
/*
	If the gNum exists in the System, then return NO_STAFF else
	return the staff following the gNum;
 */
/*********************************/
- (int)findWhichStaffFromGNum:(int)gNum
{
    register int i,j;
    int index = [score indexOfGNum:gNum];
    NSEnumerator *enumerator = [staffList objectEnumerator];
    id staff;
    NSMutableArray *sdList = [score staffDataList];
    while ((staff = [enumerator nextObject])) {
        if ([staff gStaffNum] == gNum) return NO_STAFF;
    }
    for (i = index + 1; i < [sdList count]; i++) {
        for (j = 0; j < [staffList count]; j++) {
             if ([[sdList objectAtIndex:i] globalNum] ==
                [[staffList objectAtIndex:j] gStaffNum]) return j;
        }
    }
    return NO_STAFF;
}
/*********************************/
- (int)findStaffWithGNum:(int)gNum
{
    NSEnumerator *enum1 = [staffList objectEnumerator];
    id staff;
    int count = 0;
    while ((staff = [enum1 nextObject])) {
        if ([staff gStaffNum] == gNum) return count;
        count++;
    }
    return NO_STAFF;
}
/*********************************/
- (NWStaff *)findStaffObjIfPresentWithGNum:(int)gNum
{
    int sNum = [self findStaffWithGNum:gNum];
    if (sNum != NO_STAFF) return [staffList objectAtIndex:sNum];
    else return nil;
}
/*********************************/
- (NWStaff *)findStaffObjIfPresentOrHiddenWithGNum:(int)gNum
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NWStaff *staff;
    while ((staff = [enumerator nextObject])) {
        if ([staff gStaffNum] == gNum) return staff;
    }
    enumerator = [hiddenStaffList objectEnumerator];
    while ((staff = [enumerator nextObject])) {
        if ([staff gStaffNum] == gNum) return staff;
    }
    return nil;
}
/*********************************/
- (NWStaff *)findStaffObjWithGNum:(int)gNum
{
    int sNum = [self findStaffWithGNum:gNum];
    if (sNum != NO_STAFF) return [staffList objectAtIndex:sNum];
    else return [staffList lastObject];
}
/*********************************/
- (id)getGlobalStaff:(int)gNum
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    id staff;
    while ((staff = [enumerator nextObject])) {
        if ([staff gStaffNum] == gNum) return staff;
    }
    return nil;
}
/*********************************/
- (int)staffBeforeNum:(int)gNum
{
//    int i,j,gNext;
//    NSMutableArray *sdList = [score staffDataList];
//    int index = [score indexOfGNum:gNum];
//    for (i = index + 1; i < [sdList count]; i++) {
//        gNext = [[sdList objectAtIndex:i] globalNum];
//        for (j = 0; j < [staffList count]; j++) {
//            if ([[staffList objectAtIndex:j] gStaffNum] == gNext)
//                return j + 1;
//        }
//    }
//    return [staffList count] + 1;
	return 0;
}
/*********************************/
- (int)staffAfterNum:(int)gNum
{
    int i,j,gNext;
    NSMutableArray *sdList = [score staffDataList];
    int index = [score indexOfGNum:gNum];
    for (i = index + 1; i < [sdList count]; i++) {
        gNext = [[sdList objectAtIndex:i] globalNum];
        for (j = 0; j < [staffList count]; j++) {
            if ([[staffList objectAtIndex:j] gStaffNum] == gNext)
                return j + 1;
        }
    }
    return (int)[staffList count] + 1;
}
/*********************************/
- (int)getStaffAfterGNum:(int)gNum
{
    int i, j, gNext, index;
    NSMutableArray *sdList = [score staffDataList];
    for (i = 0; i < [staffList count]; i++) {
        if ([[staffList objectAtIndex:i] gStaffNum] == gNum) return NO_STAFF;  // already there
    }
    index = [score indexOfGNum:gNum];
    if (index == NO_STAFF) return NO_STAFF;
    for (i = index + 1; i < [sdList count]; i++) {
        gNext = [[sdList objectAtIndex:i] globalNum];
        for (j = 0; j < [staffList count]; j++) {
            if ([[staffList objectAtIndex:j] gStaffNum] == gNext)
                return j;
        }
    }
    return (int)[staffList count];
}
/*********************************/
- (int)hiddenStaffBefore:(int)whichStaff
{
    NSMutableArray *sdList = [score staffDataList];
    NSEnumerator *enum1;
    NWStaff *staff;
    int gNum = [[staffList objectAtIndex:whichStaff] gStaffNum];
    int i,prev;
    for (i = (int)[sdList count] - 1; i > 0; i--) {
        if ([[sdList objectAtIndex:i] globalNum] == gNum) {
            prev = [[sdList objectAtIndex:i-1] globalNum];
            enum1 = [staffList objectEnumerator];
            while ((staff = [enum1 nextObject])) {
                if ([staff gStaffNum] == prev) return NO_STAFF;
            }
            return prev;
        }
    }
    return NO_STAFF;
}
/*********************************/
- (int)hiddenStaffBeforeGNum:(int)gNum
{
    NSMutableArray *sdList = [score staffDataList];
    NSEnumerator *enum1;
    NWStaff *staff;
    int i,prev;
    for (i = (int)[sdList count] - 1; i > 0; i--) {
        if ([[sdList objectAtIndex:i] globalNum] == gNum) {
            prev = [[sdList objectAtIndex:i-1] globalNum];
            enum1 = [staffList objectEnumerator];
            while ((staff = [enum1 nextObject])) {
                if ([staff gStaffNum] == prev) return NO_STAFF;
            }
            return prev;
        }
    }
    return NO_STAFF;
}
/*********************************/
- (NWStaff *)findGlobalStaff:(int)gNum
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NWStaff *staff;
    while ((staff = [enumerator nextObject])) {
        if ([staff gStaffNum] == gNum) return staff;
    }
    return [staffList lastObject];
}
/*********************************/
- (int)findGNumAfter:(int)gNum
{
    int index = [score indexOfGNum:gNum];
    if (index < [[score staffDataList] count] - 1)
        return [[[score staffDataList] objectAtIndex:index+1] globalNum];
    else return NO_STAFF;
}
/*********************************/
- (BOOL)hasMeasure:(int)mNum
{
    if (mNum >= firstMeasure && mNum < firstMeasure + mInSystem) return YES;
    else return NO;
}
/*********************************/
- (float)staffLabelOffset
{
    return staffLabelOffset;
}
/*********************************/
- (int)staffLabelJust
{
    return staffLabelJust;
}
/*********************************/
- (NWStaff *)closestGStaffBelow:(int)gNum
{
    NSEnumerator *enumerator;
    NWStaff *staff;
    while (gNum != NO_STAFF) {
        enumerator = [staffList objectEnumerator];
        while ((staff = [enumerator nextObject])) {
            if ([staff gStaffNum] == gNum) return staff;
        }
        gNum = [score nextGlobalStaff:gNum];
    }
    return nil;
}
/*********************************/
- (NWStaff *)closestGStaffAbove:(int)gNum
{
    NSEnumerator *enumerator;
    NWStaff *staff;
    while (gNum != NO_STAFF) {
        enumerator = [staffList reverseObjectEnumerator];
        while ((staff = [enumerator nextObject])) {
             if ([staff gStaffNum] == gNum) return staff;
        }
        gNum = [score previousGlobalStaff:gNum];
    }
    return nil;
}
/*********************************/
- (float)startOfMeasure:(int)mNum
{
    if (mNum == firstMeasure) {
        return [[self topStaff] x1];
    }
    else return [[[systemSpine objectAtIndex:mNum - (firstMeasure + 1)] barline] x1];
}
/*********************************/
- (float)firstBeatPos:(int)mNum
{
    return [[systemSpine objectAtIndex:mNum - firstMeasure] realFirstBeatPos];
}
/*********************************/
- (void)changeStaffFont:(NSFont *)staffFont
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NWStaff *staff;
    while ((staff = [enumerator nextObject])) {
        [staff setMainFont:staffFont];
        [staff setSecondFont:staffFont];
    }
    enumerator = [hiddenStaffList objectEnumerator];
    while ((staff = [enumerator nextObject])) {
        [staff setMainFont:staffFont];
        [staff setSecondFont:staffFont];
    }
}
/*********************************/
#define KS_WIDTH 48.0
- (void)addCautionaryKSFrom:(System *)nextSystem
{
    SpineButton *lButton, *lButton2;
	MSpine *pSpine;
    MSpine *lSpine = [systemSpine lastObject];
    MSpine *fSpine = [[nextSystem systemSpine] objectAtIndex:0];
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:[fSpine measureNum]];
	int pKey, nKey;
	float width;
 	MeasureInfo *thisMInfo = [[score mInfoList] objectAtIndex:[self lastMeasure]];
	if ([mInfo displayKeySig]  && ([mInfo keySigOn:0] != [thisMInfo keySigOn:0])) {

		pKey = [thisMInfo keySigOn:0];
		nKey = [mInfo keySigOn:0];
		width = [self getKeySigWidth:pKey :nKey :[(NWStaff *)[staffList objectAtIndex:0] pointSize]];
        lButton = [[lSpine spineButtons] lastObject];
        [self addKSWith:mInfo :thisMInfo at:[lButton xPos]];
        [lButton setXPos:[lButton xPos] - width];
		if (mInSystem > 1) {
			pSpine = [systemSpine objectAtIndex:mInSystem-2];
			lButton2 = [[pSpine spineButtons] lastObject];
			[lButton2 setXPos:[lButton2 xPos] - (width / 2.0)];
			[lSpine adjustOneMeasure];
			[pSpine adjustOneMeasure];
		}
		else [lSpine adjustOneMeasure];
    }
}
/*********************************/ 
- (void)addKSWith:(MeasureInfo *)mInfo :(MeasureInfo *)prevMInfo at:(float)xPos
{
	id theImage;
    int mNum;
	int pKey, nKey;
    float yPos;
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NWStaff *staff;
    xPos += TS_XOFFSET;
    while ((staff = [enumerator nextObject])) {
        yPos = [staff midLine];
        theImage = [[NWMoveableKeySig alloc] init]; 
        [theImage setRoutineCode:MOVEKEYSIG];
        [theImage setStaffAssoc:staff];
        [theImage setx1:xPos];
        [theImage sety1:yPos];
		pKey = [prevMInfo keySigOn:[staff gStaffNum]];
		nKey = [mInfo keySigOn:[staff gStaffNum]];
		[theImage setPreviousKey:pKey];
		[(NWMoveableKeySig *)theImage setKeySig:nKey];
		[theImage setKSClefType:[mInfo clefOn:[staff gStaffNum] at:0.0]];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        [theImage setPointSize:[staff pointSize]];
        mNum = [self lastMeasure];
        [[[[score voices] objectAtIndex:([staff gStaffNum] * [score voicesPerStaff])] objectAtIndex:mNum] addImage:theImage :[score getBeatPosFromX:xPos inMeasure:mNum]];

    }
}
/*********************************/
- (void)addCautionaryTSFrom:(System *)nextSystem
{
    SpineButton *lButton;
    MSpine *lSpine = [systemSpine lastObject];
    MSpine *fSpine = [[nextSystem systemSpine] objectAtIndex:0];
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:[fSpine measureNum]];
    if ([mInfo displayTimeSig]) {
        lButton = [[lSpine spineButtons] lastObject];
        [self addTSWith:mInfo at:[lButton xPos]];
        [lButton setXPos:[lButton xPos] - TS_WIDTH];
        [lSpine adjustOneMeasure];
    }
}
/*********************************/ 
- (void)addTSWith:(MeasureInfo *)mInfo at:(float)xPos
{
     id theImage;
    int mNum;
    float yPos;
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NWStaff *staff;
    xPos += TS_XOFFSET;
    while ((staff = [enumerator nextObject])) {
        yPos = [staff midLine];
        theImage = [[NWMoveableTimeSig alloc] init]; // CHECK THIS ALLOC
        [theImage setRoutineCode:MOVETIMESIG];
        [theImage setStaffAssoc:staff];
        [theImage setx1:xPos];
        [theImage sety1:yPos];
        [theImage setNum:[mInfo encodeNum]];
        [theImage setTSType:[mInfo encodeDenom]];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        [theImage setPointSize:[staff pointSize]];
        mNum = [self lastMeasure];
        [[[[score voices] objectAtIndex:([staff gStaffNum] * [score voicesPerStaff])] objectAtIndex:mNum] addImage:theImage :[score getBeatPosFromX:xPos inMeasure:mNum]];
    }
}
/*********************************/
- (void)writeAllNWImages:(NSMutableData *)outStream
{
    register int i;
    NSEnumerator *enumerator = [staffList objectEnumerator];
    id staff, clef, spine;
    while ((staff = [enumerator nextObject])) [staff writeNWImage:outStream];
    [brace writeNWImage:outStream];
    enumerator = [clefList objectEnumerator];
    while ((clef = [enumerator nextObject])) [clef writeNWImage:outStream];
    enumerator = [systemSpine objectEnumerator];
    while ((spine = [enumerator nextObject])) [[spine barline] writeNWImage:outStream];
    for (i = 0; i < mInSystem; i++) {
        if ([[[score mInfoList] objectAtIndex:firstMeasure + i] displayKeySig]) {
            [[[[score mInfoList] objectAtIndex:firstMeasure + i] keySigObj]
             writeNWImage:outStream];
        }
    }
    for (i = firstMeasure; i < firstMeasure + mInSystem; i++) {
        [score writeNWImagesInMeasure:outStream :i];
    }
}
/*********************************/
- (void)linkObjects:(ScoreView *)theScore
{
    NSEnumerator *enumerator = [staffList objectEnumerator];
    NSEnumerator *cEnumerator = [clefList objectEnumerator];
    NSEnumerator *bEnumerator = [staffButtons objectEnumerator];
    NSEnumerator *lEnumerator = [lyricButtons objectEnumerator];
    NWStaff *staff;
    id clef, sButton, lButton;
	MSpine *spine;
	score = theScore;
	int i;
    [brace linkObjects:theScore :self];
    while ((staff = [enumerator nextObject])) {
        clef = [cEnumerator nextObject];
        sButton = [bEnumerator nextObject];
        lButton = [lEnumerator nextObject];
        [staff setNAScore:theScore];
        [staff setSystem:self];
        [clef setNAScore:theScore];
        [clef setStaffAssoc:staff];
        [sButton setTheStaff:staff];
        [sButton setSystem:self];
        [lButton setTheStaff:staff];
        [lButton setSystem:self];
    }
    enumerator = [hiddenStaffList objectEnumerator];
    while ((staff = [enumerator nextObject])) {
        [staff setNAScore:theScore];
        [staff setSystem:self];
    }
    enumerator = [systemSpine objectEnumerator];
    while ((spine = [enumerator nextObject])) {
        [spine linkObjects:theScore :self];
    }
    [systemButtonH setSystem:self];
    [systemButtonV setSystem:self];
    [systemLabelButton setSystem:self];
    [self initSystemShiftButtons:[systemButtonH superview]]; 
    [self initLockButton:[systemButtonH superview]];
	[self initFormatButton:[systemButtonH superview]];
	for (i = 0; i < [staffList count]; ++i) [self createSoloMuteButtonAt:i inView:[systemButtonH superview]];
}
/*********************************/
- (void)setDistanceBelow:(int)sNum to:(float)distance
{
    NWStaff *secondStaff;
    //    float newPos =  [[staffList objectAtIndex:sNum] bottom] - distance;
    float newPos =  [[staffList objectAtIndex:sNum] y1] - distance;
    if (sNum + 1 < [staffList count]) {
        secondStaff = [staffList objectAtIndex:sNum + 1];
        [secondStaff sety1:newPos - [secondStaff pointSize]];
        [secondStaff sety2:newPos - [secondStaff pointSize]];
    }
}
/*********************************/
- (void)setSpaceAfter:(int)gNum to:(float)distance
{
    NWStaff *secondStaff;
    float newPos;
    int sNum = [self findStaffWithGNum:gNum];
    if (sNum != NO_STAFF) {
        //        newPos =  [[staffList objectAtIndex:sNum] bottom] - distance;
        newPos =  [[staffList objectAtIndex:sNum] y1] - distance;
        if (sNum + 1 < [staffList count]) {
            secondStaff = [staffList objectAtIndex:sNum + 1];
            [secondStaff sety1:newPos - [secondStaff pointSize]];
            [secondStaff sety2:newPos - [secondStaff pointSize]];
            [self recalcStaffButtons];
            [self recalcBrace];
            [self recalcClefs];
            [self recalcBarlines];
        }
    }
}
/*********************************/
- (void)setSpaceBelow:(int)gNum to:(float)distance
{
    NWStaff *nextStaff;
    register int i;
    float offset;
    int sNum = [self findStaffWithGNum:gNum];
    if (sNum != NO_STAFF) {
        if (sNum + 1 < [staffList count]) {
            offset = distance - ([[staffList objectAtIndex:sNum] y1] -
                                 [[staffList objectAtIndex:sNum + 1] y1] + [(NWStaff *)[staffList objectAtIndex:sNum + 1] pointSize]);
            for (i = sNum + 1; i < [staffList count]; i++) {
                nextStaff = [staffList objectAtIndex:i];
                [nextStaff sety1:[nextStaff y1] - offset];
                [nextStaff sety2:[nextStaff y1] - offset];
            }
            [self recalcStaffButtons];
            [self recalcBrace];
            [self recalcClefs];
            [self recalcBarlines];
        }
    }
}
/*********************************/
/* distribute the dist over the remaining measures */
/* removed because it is not working properly  */
/*
 - (void)shiftMeasures:(float)dist from:(MSpine *)thisSpine
 {
     register int i;
     MSpine *nextSpine;
     int mNum = [thisSpine measureNum];
     int remainingMeasures = [self lastMeasure] - mNum;
     float eachMeasure = (dist / remainingMeasures);
     float adjustCounter = dist - eachMeasure;
     [thisSpine setNextMeasureStart:thisSpine];
     for (i = 0; i < remainingMeasures; i++) {
         nextSpine = [systemSpine objectAt:(mNum - firstMeasure) + i];
         if (adjustCounter > 0.0) [nextSpine shiftBarlineBy:adjustCounter];
         adjustCounter -= eachMeasure;
         [nextSpine adjustMeasure];
         [nextSpine adjustAllBeats];
     }
 }
 */
/*********************************/
- (void)checkStaffBreaks
{
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    while ((spine = [enumerator nextObject])){
        [spine checkStaffBreaks];
    }
}
/*********************************/
- (void)setUpdated:(BOOL)yesOrNo
{
    updated = yesOrNo;
}
/*********************************/
- (BOOL)updated
{
    return updated;
}
/*********************************/
- (float)lastBarline
{
    return [[[[systemSpine lastObject] spineButtons] lastObject] xPos];
}
/*********************************/
- (void)setLabelJustification:(int)newJust
{
    staffLabelJust = newJust;
}
/*********************************/
- (float)leftEdge
{
    return [[self topStaff] x1];
}
/*********************************/
- (float)leftEdgeAfterClef
{
    float xPos = CLEF_OFFSET + ([[[score mInfoList] objectAtIndex:firstMeasure]
		displayKeySig] ? [[[[score mInfoList] objectAtIndex:firstMeasure]
		keySigObj] width] : 0.0);
	return [[self topStaff] x1] + xPos;
}
/*********************************/
- (float)rightEdge
{
    return [[self topStaff] x2];
}
/*********************************/
- (NWClef *)getClefObjAt:(int)sNum
{
    if (sNum < [clefList count])
        return [clefList objectAtIndex:sNum];
    else return NULL;
}
/*********************************/
/* reset the measureNums of spine after measure insertion/deletion */
/*********************************/
- (void)resetMeasures
{
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    int i = 0;
    while ((spine = [enumerator nextObject])){
        [spine setMeasureNum:firstMeasure + i];
        i++;
    }
}
/*********************************/
- (float)getDistanceAboveStaff:(int)sNum
{
	int whichStaff = [self findStaffWithGNum:sNum];
	if (whichStaff == 0 || whichStaff == NO_STAFF) return 0.0;
	return [(NWStaff *)[staffList objectAtIndex:whichStaff-1] bottom] - [(NWStaff *)[staffList objectAtIndex:whichStaff] top];
}
/*********************************/
- (void)getStaffDistance:(id)staff :(float *)distance1 :(float *)distance2
{
    System *prev, *next;
    NSInteger index = [staffList indexOfObject:staff];
    *distance1 = 0.0;
    *distance2 = 0.0;
    if (index == NSNotFound) return;
    else if (index == 0) {
        prev = [[score page] prevSystem:self];
        if (prev != nil) *distance1 = [(NWStaff *)[prev bottomStaff] y1] -
            [(NWStaff *)[staffList objectAtIndex:0] top];
        if ([staffList count] > 1) 
            *distance2 = [staff y1] - [(NWStaff *)[staffList objectAtIndex:1] top];
        else {
            next = [[score page] nextSystem:self];
            if (next != nil) *distance2 = [staff y1] - [[next topStaff] top]; 
        }
        return;
    }
    else { 
        *distance1 = [[staffList objectAtIndex:index-1] y1] - [(NWStaff *)staff top];
        if (index < [staffList count] - 1) {
            *distance2 = [staff y1] - [(NWStaff *)[staffList objectAtIndex:index+1] top];
        }
        else {
            next = [[score page] nextSystem:self];
            if (next != nil) *distance2 = [staff y1] - [(NWStaff *)[next topStaff] top];
        }
    }
}
/*********************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	isLocked = [self isLocked];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeBool:nSystemUpdate forKey:@"nSystemUpdate"];
		[aCoder encodeBool:pSystemUpdate forKey:@"pSystemUpdate"];
		[aCoder encodeInt:mInSystem forKey:@"mInSystem"];
		[aCoder encodeInt:firstMeasure forKey:@"firstMeasure"];
		[aCoder encodeInt:staffLabelJust forKey:@"staffLabelJust"];
		[aCoder encodeFloat:staffLabelOffset forKey:@"staffLabelOffset"];
		[aCoder encodeFloat:systemRect.origin.x forKey:@"systemRect.x"];
		[aCoder encodeFloat:systemRect.origin.y forKey:@"systemRect.y"];
		[aCoder encodeFloat:systemRect.size.width forKey:@"systemRect.w"];
		[aCoder encodeFloat:systemRect.size.height forKey:@"systemRect.h"];

		[aCoder encodeObject:brace forKey:@"brace"];
		[aCoder encodeObject:staffList forKey:@"staffList"];
		[aCoder encodeObject:hiddenStaffList forKey:@"hiddenStaffList"];
		[aCoder encodeObject:clefList forKey:@"clefList"];
		[aCoder encodeObject:staffButtons forKey:@"staffButtons"];
		[aCoder encodeObject:lyricButtons forKey:@"lyricButtons"];
		[aCoder encodeObject:systemButtonH forKey:@"systemButtonH"];
		[aCoder encodeObject:systemButtonV forKey:@"systemButtonV"];
		[aCoder encodeObject:systemLabelButton forKey:@"systemLabelButton"];
		[aCoder encodeObject:systemSpine forKey:@"systemSpine"];
		[aCoder encodeBool:isLocked forKey:@"isLocked"];
		[aCoder encodeBool:displayCautionaryTimeSig forKey:@"displayCautionaryTimeSig"];
		[aCoder encodeBool:displayCautionaryKeySig forKey:@"displayCautionaryKeySig"];
		[aCoder encodeFloat:tsWidth forKey:@"tsWidth"];
		[aCoder encodeFloat:ksWidth forKey:@"ksWidth"];
		[aCoder encodeBool:hideCautionaryTimeSig forKey:@"hideCautionaryTimeSig"];
		[aCoder encodeBool:hideCautionaryKeySig forKey:@"hideCautionaryKeySig"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"cciiif",&nSystemUpdate,&pSystemUpdate,&mInSystem,
			&firstMeasure,&staffLabelJust,&staffLabelOffset];
		[aCoder encodeRect:systemRect];
		[aCoder encodeObject:brace];
		[aCoder encodeObject:staffList];
		[aCoder encodeObject:hiddenStaffList];
		[aCoder encodeObject:clefList];
		[aCoder encodeObject:staffButtons];
		[aCoder encodeObject:lyricButtons];
		[aCoder encodeObject:systemButtonH];
		[aCoder encodeObject:systemButtonV];
		[aCoder encodeObject:systemLabelButton];
		[aCoder encodeObject:systemSpine];
		[aCoder encodeValueOfObjCType:"c" at:&isLocked];
		[aCoder encodeValuesOfObjCTypes:"ccffcc", &displayCautionaryTimeSig, &displayCautionaryKeySig, &tsWidth, &ksWidth, &hideCautionaryTimeSig, &hideCautionaryKeySig];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		nSystemUpdate = [aDecoder decodeBoolForKey:@"nSystemUpdate"]; 
		pSystemUpdate = [aDecoder decodeBoolForKey:@"pSystemUpdate"]; 
		mInSystem = [aDecoder decodeIntForKey:@"mInSystem"]; 
		firstMeasure = [aDecoder decodeIntForKey:@"firstMeasure"]; 
		staffLabelJust = [aDecoder decodeIntForKey:@"staffLabelJust"]; 
		staffLabelOffset = [aDecoder decodeFloatForKey:@"staffLabelOffset"]; 
		systemRect.origin.x = [aDecoder decodeFloatForKey:@"systemRect.x"];  // WAS IOS_MULT
		systemRect.origin.y = [aDecoder decodeFloatForKey:@"systemRect.y"];  // WAS IOS_MULT
		systemRect.size.width = [aDecoder decodeFloatForKey:@"systemRect.w"];  // WAS IOS_MULT
		systemRect.size.height = [aDecoder decodeFloatForKey:@"systemRect.h"];  // WAS IOS_MULT
		brace = [aDecoder decodeObjectForKey:@"brace"];
		staffList = [aDecoder decodeObjectForKey:@"staffList"];
		hiddenStaffList = [aDecoder decodeObjectForKey:@"hiddenStaffList"];
		clefList = [aDecoder decodeObjectForKey:@"clefList"];
		staffButtons = [aDecoder decodeObjectForKey:@"staffButtons"];
		lyricButtons = [aDecoder decodeObjectForKey:@"lyricButtons"];
		systemButtonH = [aDecoder decodeObjectForKey:@"systemButtonH"];
		systemButtonV = [aDecoder decodeObjectForKey:@"systemButtonV"];
		systemLabelButton = [aDecoder decodeObjectForKey:@"systemLabelButton"];
		systemSpine = [aDecoder decodeObjectForKey:@"systemSpine"];
		if (activity == OPENING_FILE && rVersion < 207) isLocked = NO;
		else isLocked = [aDecoder decodeBoolForKey:@"isLocked"];
		systemAddButton = nil;
		systemSubButton = nil;
		lockButton = nil;
		formatButton = nil;
		muteButtons = [[NSMutableArray alloc] initWithCapacity:2];
		soloButtons = [[NSMutableArray alloc] initWithCapacity:2];
		if (activity == OPENING_FILE && rVersion < 297) {
			displayCautionaryTimeSig = NO;
			displayCautionaryKeySig = NO;
			tsWidth = 0.0;
			ksWidth = 0.0;
			hideCautionaryKeySig = NO;
			hideCautionaryTimeSig = NO;
		}
		else {
			displayCautionaryTimeSig = [aDecoder decodeBoolForKey:@"displayCautionaryTimeSig"]; 
			displayCautionaryKeySig = [aDecoder decodeBoolForKey:@"displayCautionaryKeySig"]; 
			tsWidth = [aDecoder decodeFloatForKey:@"tsWidth"]; 
			ksWidth = [aDecoder decodeFloatForKey:@"ksWidth"]; 
			hideCautionaryTimeSig = [aDecoder decodeBoolForKey:@"hideCautionaryTimeSig"]; 
			hideCautionaryKeySig = [aDecoder decodeBoolForKey:@"hideCautionaryKeySig"];        
    	}
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"cciiif",&nSystemUpdate,&pSystemUpdate,&mInSystem,
			&firstMeasure,&staffLabelJust,&staffLabelOffset];
		systemRect = [aDecoder decodeRect];
		brace = [aDecoder decodeObject];
		staffList = [aDecoder decodeObject];
		hiddenStaffList = [aDecoder decodeObject];
		clefList = [aDecoder decodeObject];
		staffButtons = [aDecoder decodeObject];
		lyricButtons = [aDecoder decodeObject];
		systemButtonH = [aDecoder decodeObject];
		systemButtonV = [aDecoder decodeObject];
		systemLabelButton = [aDecoder decodeObject];
		systemSpine = [aDecoder decodeObject];
		if (activity == OPENING_FILE && rVersion < 207) isLocked = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&isLocked];
		systemAddButton = nil;
		systemSubButton = nil;
		lockButton = nil;
		formatButton = nil;
		muteButtons = [[NSMutableArray alloc] initWithCapacity:2];
		soloButtons = [[NSMutableArray alloc] initWithCapacity:2];
		if (activity == OPENING_FILE && rVersion < 297) {
			displayCautionaryTimeSig = NO;
			displayCautionaryKeySig = NO;
			tsWidth = 0.0;
			ksWidth = 0.0;
			hideCautionaryKeySig = NO;
			hideCautionaryTimeSig = NO;
		}
		else [aDecoder decodeValuesOfObjCTypes:"ccffcc", &displayCautionaryTimeSig, &displayCautionaryKeySig, &tsWidth, &ksWidth, &hideCautionaryTimeSig, &hideCautionaryKeySig];
	}
	return self;
}
/*******************************/
/*******************************/
- (void)dealloc
{
    [systemSpine removeAllObjects];
    [staffList removeAllObjects];
    [hiddenStaffList removeAllObjects];
    [clefList removeAllObjects];
    [staffButtons removeAllObjects];
    [lyricButtons removeAllObjects];
	[soloButtons removeAllObjects];
	[muteButtons removeAllObjects];
}
/*******************************/
- (float)undoStaffButton:(int)staffNum :(float)bLoc
{
	id button;
	LyricButton *lyricButton;
	float lyricOffset;
 	float originalPos = NO_POSITION;
	if (staffNum < [staffButtons count]) {
		button = [staffButtons objectAtIndex:staffNum];
	    lyricButton = [lyricButtons objectAtIndex:staffNum];
		originalPos = [button yPos];
		lyricOffset = originalPos - [lyricButton yPos];
		[button setYPos:bLoc];
		[lyricButton setYPos:bLoc - lyricOffset];
        [self adjustStaff:[button staff] :button];
		[score setCursor];
	}
	return originalPos;
}
/*******************************/
- (float)undoLyricButton:(int)staffNum :(float)bLoc
{
	id button;
//	float lyricOffset;
 	float originalPos = NO_POSITION;
	if (staffNum < [lyricButtons count]) {
		button = [lyricButtons objectAtIndex:staffNum];
		originalPos = [button yPos];
		[button setYPos:bLoc];
        [self adjustLyrics:[staffList objectAtIndex:staffNum] :button];
	}
	return originalPos;
}
/*********************************/
- (float)undoSystemVButton:(float)bLoc
{
	float originalPos = [systemButtonV yPos];
	[systemButtonV setYPos:bLoc];
	[self adjustSystemV];
	[score setCursor];	
	return originalPos;
}
/*********************************/
- (float)undoSystemHButton:(float)bLoc
{
	float originalPos = [systemButtonH xPos];
	[systemButtonH setXPos:bLoc];
	[self adjustSystemH];
	[score setCursor];	
	return originalPos;
}
/*********************************/
- (float)undoSysLabelButton:(float)bLoc
{
	float originalPos = [systemLabelButton xPos];
	[systemLabelButton setXPos:bLoc];
	[self adjustLabels];
	[score setCursor];	
	return originalPos;
}
/*********************************/
- (int)measureNum { return firstMeasure; }
/*********************************/
- (int)lastMeasuresAreEmpty:(int)addNum
{
	int emptyCounter = 0;
	int i;
	int whichMeasure = [self lastMeasure];
    NSEnumerator *enum1;
    NSMutableArray *aVoice, *nList;
	if (addNum >= mInSystem) addNum = mInSystem - 1;
	for (i = 0 ; i < addNum; i++) {
		enum1 = [[score voices] objectEnumerator];
		whichMeasure = [self lastMeasure] - i;		
		if ([[systemSpine objectAtIndex:(mInSystem - 1) - i] compressionFactor] > 0) return emptyCounter;
		while ((aVoice = [enum1 nextObject])) {
			nList = [[aVoice objectAtIndex:whichMeasure] noteList];
			if ([nList count] > 1) return emptyCounter;
		}
		emptyCounter++;
	}
	return emptyCounter;
}
/*********************************/
- (void)updateMeasuresStartingAt:(int)sMeasure
{
	firstMeasure = sMeasure;
	[self resetMeasures];
}
/*********************************/
#ifdef SMART_CRESC

/*********************************/
- (void)drawCrescTrillCrossing:(int)mNum
{
	int i;
	id image;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
	NSEnumerator *nEnumerator;
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
		for (i = firstMeasure; i <= [self lastMeasure]; i++) {
            nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
			while ((image = [nEnumerator nextObject])) {
				if (isAGraphic([image routineCode])) {
					if ([image isSplitGraphic]) {
						if ([self crossesMeasure:image :mNum]) [image drawImage];
					}
				}
			}
        }
    }
}
/*********************************/
- (BOOL)crossesMeasure:(id)image :(int)mNum
{
	int sNum, eNum;
	if([image isSplit] == SPLIT_DECRESC) {
		sNum = [image measureNum2];
		eNum = [image measureNum];
	}
	else {
		sNum = [image measureNum];
		eNum = [image measureNum2];
	}
	if (eNum < mNum) return NO;
	if (sNum >= mNum) return NO;
	return YES;
}
/*********************************/
- (void)drawCrescEndings
{
	int i;
	id image;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
	NSEnumerator *nEnumerator;
    NSMutableArray *aVoice;
	NSLog(@"DEPreCATED drawCrescEndings");
    while ((aVoice = [enumerator nextObject])) {
		for (i = firstMeasure; i <= [self lastMeasure]; i++) {
            nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
			while ((image = [nEnumerator nextObject])) {
				if ([image isSplitCresc]) {
					if ([image isSplit] == SPLIT_CRESC && [score findSystemFromMeasure:[image measureNum2]] != self) [image drawImage];
				}
				if ([image isSplitTrill] && [score findSystemFromMeasure:[image measureNum2]] != self) [image drawImage];
				if ([image isSplitLine] && [score imageCrossesSystem:image :self]) [image drawImage];
				if ([image isSplitPedal] && [score findSystemFromMeasure:[image measureNum2]] != self) [image drawImage];
				if ([image isSplitOctava] && [score findSystemFromMeasure:[image measureNum2]] != self) [image drawImage];
			}
        }
    }	
}
/**************************************/
- (void)drawDecrescBeginnings
{
	int i;
	id image;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
	NSEnumerator *nEnumerator;
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
		for (i = firstMeasure; i <= [self lastMeasure]; i++) {
            nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
			while ((image = [nEnumerator nextObject])) {
				if ([image isSplitCresc]) {
					if ([image isSplit] == SPLIT_DECRESC && [score findSystemFromMeasure:[image measureNum2]] != self) [image drawImage];
				}
			}
        }
    }	
}
/*********************************/
- (void)checkBPFThroughSystem
{
	[score quickBPFCheck];
}
/*********************************/
// This method actually deals with all the split images -- lines, octava, trills and cresc....
// KAH HERE __ THIS NEEDS TO BE FIXED>>>>>  LETS CHECK ALL SYSTEMS ON THIS PAGE.... and ALL SYSTEMS ON THE PREVIOUS PAGE...

- (void)checkNextAndPreviousCresc
{
	Page *thisPage, *prevPage;
	int fNum = [self firstMeasure];
	int mNum = fNum;
	thisPage = [score pageFromMeasure:mNum];
	[thisPage adjustCrescAndTrillsCrossing:fNum];
	mNum = [thisPage firstMeasure] - 1;
	if (mNum > 0) {
		prevPage = [score pageFromMeasure:mNum];
		[prevPage adjustCrescAndTrillsCrossing:fNum];
	}
}
/**************************************/
- (void)adjustCrescTrillCrossing:(int)mNum
{
	int i;
	id image;
	NSEnumerator *enumerator = [[score voices] objectEnumerator];
	NSEnumerator *nEnumerator;
	NSMutableArray *aVoice;
	while ((aVoice = [enumerator nextObject])) {
		for (i = firstMeasure; i <= [self lastMeasure]; i++) {
			nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
			while ((image = [nEnumerator nextObject])) {
				if (isAGraphic([image routineCode])) {
					if ([image isSplitGraphic]) {
						if ([self crossesMeasure:image :mNum]) {
							[image adjustToStaff];
						}
					}
				}
			}
		}
	}
}
/*
- (void)checkNextAndPreviousCresc
{
	System *nextSystem = [score  nextSystem:self];
	System *prevSystem = [score previousSystem:self];
	if (nextSystem) [nextSystem adjustStaffInSplitDecresc];
	if (prevSystem) [prevSystem adjustStaffInSplitCresc];
}
*/
/**************************************/

- (void)adjustStaffInSplitDecresc
{
	int i;
	id image;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
	NSEnumerator *nEnumerator;
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
		for (i = firstMeasure; i <= [self lastMeasure]; i++) {
            nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
			while ((image = [nEnumerator nextObject])) {
				if ([image isSplitCresc]) {
					if ([image isSplit] == SPLIT_DECRESC && [score findSystemFromMeasure:[image measureNum2]] != self) 
						[image adjustToStaff];
				}
			}
        }
    }		
}
/**************************************/
// This method actually deals with all the split images -- lines, octava, trills and cresc....
- (void)adjustStaffInSplitCresc
{
	int i;
	id image;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
	NSEnumerator *nEnumerator;
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
		for (i = firstMeasure; i <= [self lastMeasure]; i++) {
            nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
			while ((image = [nEnumerator nextObject])) {
				if ([image isSplitCresc]) {
					if ([image isSplit] == SPLIT_CRESC && [score findSystemFromMeasure:[image measureNum2]] != self) 
						[image adjustToStaff];
				}
				if ([image isSplitTrill] || [image isSplitOctava] || [image isSplitLine] || [image isSplitPedal]) {
					if ([score findSystemFromMeasure:[image measureNum2]] != self) [image adjustToStaff];
				}
			}
        }
    }	
}
/**************************************/
- (void)truncateSplitCresc
{
	int i, mNum;
	id image;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
	NSEnumerator *nEnumerator;
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
		for (i = firstMeasure; i <= [self lastMeasure]; i++) {
            nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
			while ((image = [nEnumerator nextObject])) {
				if (([image isSplitCresc] && [image isSplit] == SPLIT_CRESC) || [image isSplitTrill] || [image isSplitLine] || [image isSplitOctava] || [image isSplitPedal]) {
					mNum = [self lastMeasure];
					[image setBeatPos2:((float)([[[score mInfoList] objectAtIndex:mNum]
						numBeats]) - SECOND_POINT_INSET)];
					[image setMeasureNum2:mNum];
					[image setx2:[score getXPosFromBeatPos: [image beatPos2] inMeasure:mNum]];
					[image setStaffAssoc2:nil];
					[image setIsSplit:NO_SPLIT];
					[image adjustToStaff];
				}
			}
        }
    }	
}
/**************************************/
- (void)truncateSplitDecresc
{
	int i, mNum;
	id image;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
	NSEnumerator *nEnumerator;
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
		for (i = firstMeasure; i <= [self lastMeasure]; i++) {
            nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
			while ((image = [nEnumerator nextObject])) {
				if ([image isSplitCresc]) {
					if ([image isSplit] == SPLIT_DECRESC) {
						mNum = firstMeasure;
						[image setMeasureNum2:mNum];
						[image setBeatPos2:SECOND_POINT_START];
						[image setx2:[score getXPosFromBeatPos: [image beatPos2] inMeasure:mNum]];
						[image setStaffAssoc2:nil];
						[image setIsSplit:NO_SPLIT];	
						[image adjustToStaff];
					}					
				}
			}
        }
    }	
}
/**************************************/
- (void)adjustAfterDeletion
{
	int i;
	id image;
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
	NSEnumerator *nEnumerator;
    NSMutableArray *aVoice;
    while ((aVoice = [enumerator nextObject])) {
		for (i = firstMeasure; i <= [self lastMeasure]; i++) {
            nEnumerator = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
			while ((image = [nEnumerator nextObject])) {
				if ([image routineCode] == CRESC) [image checkSecondSystem];
				if ([image routineCode] == TRILL || [image routineCode] == OCTAVA || 
					[image routineCode] == OCTAVAB || [image routineCode] == LINEHOR || [image routineCode] == EXTENDED_PEDAL) [image checkSecondSystemTrillLine];
			}
		}
	}				
}
#endif
/*********************************/
- (int)setBarlinesFromMeasuresWidth:(int *)mArray :(int)mCounter
{
	int i;
	MSpine *spine;
	float width = 0.0;
	float xPos = 0.0;
	float staffStart = [[staffList objectAtIndex:0] x1];
	float totalArraySize = 0.0;
	for (i = 0; i < mInSystem; ++i) {
		totalArraySize += mArray[i] * ([score currentImageSize] / 8.0);
	}
	for (i = 0; i < mInSystem - 1; ++i) {
		if (mArray[i] > 0) { 
			spine = [systemSpine objectAtIndex:i];
			width = mArray[i] * ([score currentImageSize] / 8.0);
			xPos += width;
			[spine setBarlineTo:xPos + staffStart];
		}
	}
	[[[score controller] formatter] formatMeasuresWithinSystem:self];
	return mInSystem;
}
/*********************************/
// for the formatter -- count the total 32nd beats in the system...
- (int)totalBeats32nds
{
	int i;
	int num32 = 0;
	MeasureInfo *mInfo;
	for (i = 0; i < mInSystem; i++) {
		mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
        num32 += [mInfo num32nds];
	}
	return num32;
}
/*********************************/
- (float)availableWidth
{
	int i;
	float notCounted = CLEF_OFFSET;
	MeasureInfo *mInfo;
	for (i = 0; i < mInSystem; i++) {
		mInfo = [[score mInfoList] objectAtIndex:firstMeasure + i];
		if ([mInfo displayKeySig]) notCounted += [[mInfo keySigObj] width];
		if ([mInfo displayTimeSig]) notCounted += [[mInfo timeSig] width];
		if ([mInfo displayBeginRepeat]) notCounted += [mInfo beginRepeatWidth];
	}
	return (([[self topStaff] x2]-[[self topStaff] x1]) - notCounted);		
}
/*********************************/
- (LockButton *)lockButton { return lockButton; }
/*********************************/
/*********************************/
- (void)resetSoloMuteYPos
{	
	id staff, mButton, sButton;
	float yPos;
	NSEnumerator *enum1 = [staffList objectEnumerator];
	NSEnumerator *enum2 = [muteButtons objectEnumerator];
	NSEnumerator *enum3 = [soloButtons objectEnumerator];
	while ((staff = [enum1 nextObject])) {
		yPos = [(NWStaff *)staff top];
		if ((mButton = [enum2 nextObject])) [mButton setYPos:yPos];
		if ((sButton = [enum3 nextObject])) [sButton setYPos:yPos-MUTE_BUTTON_HEIGHT];
	}
}
/*********************************/
- (void)resetSoloMuteXPos
{	
	id mButton;
	float xPos = [[self topStaff] x2] + SHIFTXMID1_SOLO;
	NSEnumerator *enum1 = [muteButtons objectEnumerator];
	NSEnumerator *enum2 = [soloButtons objectEnumerator];
	while ((mButton = [enum1 nextObject])) [mButton setXPos:xPos];
	while ((mButton = [enum2 nextObject])) [mButton setXPos:xPos];
}
/*********************************/
- (void)resetSoloMuteXYPos
{	
	id staff, mButton, sButton;
	float xPos = [[self topStaff] x2] + SHIFTXMID1_SOLO;
	float yPos;
	NSEnumerator *enum1 = [staffList objectEnumerator];
	NSEnumerator *enum2 = [muteButtons objectEnumerator];
	NSEnumerator *enum3 = [soloButtons objectEnumerator];
	while ((staff = [enum1 nextObject])) {
		yPos = [(NWStaff *)staff top];
		if ((mButton = [enum2 nextObject])) {
			[mButton setYPos:yPos];
			[mButton setXPos:xPos];
		}
		if ((sButton = [enum3 nextObject])) {
			[sButton setYPos:yPos-MUTE_BUTTON_HEIGHT];
			[sButton setXPos:xPos];
		}
	}
}
- (BOOL)displayCautionaryTimeSig { return displayCautionaryTimeSig; }
- (BOOL)displayCautionaryKeySig { return displayCautionaryKeySig; }
- (void)setDisplayCautionaryTimeSig:(BOOL)yesOrNo { displayCautionaryTimeSig = yesOrNo; }
- (void)setDisplayCautionaryKeySig:(BOOL)yesOrNo { displayCautionaryKeySig = yesOrNo; }
- (BOOL)hideCautionaryTimeSig { return hideCautionaryTimeSig; }
- (BOOL)hideCautionaryKeySig { return hideCautionaryKeySig; }
/*********************************/
- (void)setHideCautionaryTimeSig:(BOOL)yesOrNo 
{ 
	hideCautionaryTimeSig = yesOrNo; 
	if (hideCautionaryTimeSig && displayCautionaryTimeSig) {
		[self removeCautionaryTimeSig];
		displayCautionaryTimeSig = NO;
	}
}
/*********************************/
- (void)setHideCautionaryKeySig:(BOOL)yesOrNo 
{
	hideCautionaryKeySig = yesOrNo; 
	if (hideCautionaryKeySig && displayCautionaryKeySig) {
		[self removeCautionaryKeySig];
		displayCautionaryKeySig = NO;
	}
}
/*********************************/
- (void)createCautionaryTimeSigWith:(MeasureInfo *)mInfo
{
    SpineButton *lButton;
    MSpine *lSpine = [systemSpine lastObject];
	lButton = [[lSpine spineButtons] lastObject];
	tsWidth = [self getTSWidth:[mInfo encodeNum] :[mInfo encodeDenom] :[(NWStaff *)[staffList objectAtIndex:0] pointSize]];
	[lButton setXPos:[lButton xPos] - tsWidth];
	[lSpine adjustOneMeasure];	
}
/*********************************/
- (void)createCautionaryKeySigWith:(MeasureInfo *)mInfo
{
    SpineButton *lButton, *lButton2;
	MSpine *pSpine;
	MeasureInfo *prevMInfo = [[score mInfoList] objectAtIndex:[self lastMeasure]];
    MSpine *lSpine = [systemSpine lastObject];
	lButton = [[lSpine spineButtons] lastObject];
	ksWidth = [self getKeySigWidth:[prevMInfo keySigOn:0] :[mInfo keySigOn:0] :[(NWStaff *)[staffList objectAtIndex:0] pointSize]];
	[lButton setXPos:[lButton xPos] - ksWidth];
	if (mInSystem > 1) {
		pSpine = [systemSpine objectAtIndex:mInSystem-2];
		lButton2 = [[pSpine spineButtons] lastObject];
		[lButton2 setXPos:[lButton2 xPos] - (ksWidth / 2.0)];
//		[lSpine adjustOneMeasure];
		[pSpine adjustTwoMeasures:lSpine];
	}
	else [lSpine adjustOneMeasure];
}
/*********************************/
- (void)removeCautionaryTimeSig
{
    SpineButton *lButton;
    MSpine *lSpine = [systemSpine lastObject];
	lButton = [[lSpine spineButtons] lastObject];
	[lButton setXPos:[lButton xPos] + tsWidth];
	[lSpine adjustOneMeasure];
	tsWidth = 0.0;	
}
/*********************************/
- (void)removeCautionaryKeySig
{
    SpineButton *lButton, *lButton2;
	MSpine *pSpine;
    MSpine *lSpine = [systemSpine lastObject];
	lButton = [[lSpine spineButtons] lastObject];
	[lButton setXPos:[lButton xPos] + ksWidth];
	if (mInSystem > 1) {
		pSpine = [systemSpine objectAtIndex:mInSystem-2];
		lButton2 = [[pSpine spineButtons] lastObject];
		[lButton2 setXPos:[lButton2 xPos] + (ksWidth / 2.0)];
//		[lSpine adjustOneMeasure];
		[pSpine adjustTwoMeasures:lSpine];
	}
	else [lSpine adjustOneMeasure];
	ksWidth = 0.0;	
}
/*********************************/
- (void)drawCautionaries
{
	NSEnumerator *enum1;
	MeasureInfo *mInfo, *thisMInfo;
	float xPos, yPos;
	int prevKey, nextKey, clef, gNum;
	NWStaff *staff;
	float imageSize;
//	float positionOffset = 0.0;
	int encodeNum, encodeDenom;
	int nextMeasure = [self lastMeasure] + 1;	
	if (displayCautionaryKeySig && !hideCautionaryKeySig) {
		thisMInfo = [[score mInfoList] objectAtIndex:[self lastMeasure]];
		mInfo = [[score mInfoList] objectAtIndex:nextMeasure];
		prevKey = [mInfo encodeNum];
		encodeDenom = [mInfo encodeDenom];
		enum1 = [staffList objectEnumerator];
		xPos = [[[[systemSpine lastObject] spineButtons] lastObject] xPos];
		while ((staff = [enum1 nextObject])) {
			gNum = [staff gStaffNum];
			prevKey = [thisMInfo keySigOn:gNum];
			nextKey = [mInfo keySigOn:gNum];
			clef = [mInfo clefOn:gNum at:0.0];
			yPos = [staff midLine];
			[self drawKeySig:xPos :yPos :prevKey :nextKey :clef :[staff pointSize]];
		}
	}
	if (displayCautionaryTimeSig && !hideCautionaryTimeSig) {
		if ([[score mInfoList] count] > nextMeasure) {
			mInfo = [[score mInfoList] objectAtIndex:nextMeasure];
			encodeNum = [mInfo encodeNum];
			encodeDenom = [mInfo encodeDenom];
			enum1 = [staffList objectEnumerator];
			imageSize = [mInfo getTimeSignatureSizeOnStaff:0];
		
			xPos = [[[[systemSpine lastObject] spineButtons] lastObject] xPos] + ksWidth + [self startLocationOfTS:encodeNum :encodeDenom :imageSize];
			while ((staff = [enum1 nextObject])) {
				imageSize = [mInfo getTimeSignatureSizeOnStaff:[staff gStaffNum]];
				yPos = [staff midLine];
				[self drawTimeSig:xPos :yPos :encodeNum :encodeDenom :imageSize];
				
			}
		}
	}
}

/*********************************/
/*********************************/
/*********************************/
/*********************************/
/*********************************/
/*********************************/
#define TS_INCREMENT (pointSize *.85)
#define TS_INCREMENT2 (pointSize * 1.7)
#define PLUS_SIZE (pointSize * .6)
#define PLUSY_OFFSET (pointSize / 6)
#define PLUS_INCREMENT (pointSize * .3)
#define PLUS_INCREMENT2 (pointSize * 1.15)
#define TS_EXTRA (pointSize * .85)
#define DOUBLE_WIDTH (pointSize * 1.3)
#define TRIPLE_WIDTH (pointSize * 2.5)
#define QUAD_WIDTH (pointSize * 3.5)
#define QUINT_WIDTH (pointSize * 4.5)
#define SEX_WIDTH (pointSize * 5.5)
#define COFF_X (pointSize / 6)
#define COFF_Y (pointSize / 4)
#define TS_WIDTH2 (pointSize * .5)
#define TS_DOUBLEWIDTH (pointSize * .9)

/*******************************/
- (void)drawTimeSig:(float)x1 :(float)y1 :(int)num :(int)type :(float)pointSize
{
    int n1,n2,n3,n4,n5,n6,de1,de2,de3,de4,de5,de6,val;
	n1 = n2 = n3 = n4 = n5 = n6 = de1 = de2 = de3 = de4 = de5 = de6 = 0;
	val = num;
	if (val == NEW_COMMON_CODE) {
		n1 = NEW_COMMON_CODE;
		val -= NEW_COMMON_CODE;		
	}
	else if (val == NEW_CUT_CODE) {
		n1 = NEW_CUT_CODE;
		val -= NEW_CUT_CODE;		
	}
	else {
		if (val >= TSSIX_MULT) {
			n6 = val / TSSIX_MULT;
			val = val % TSSIX_MULT;
		}
		if (val >= TSFIVE_MULT) {
			n5 = val / TSFIVE_MULT;
			val = val % TSFIVE_MULT;
		}
		if (val >= TSFOUR_MULT) {
			n4 = val / TSFOUR_MULT;
			val = val % TSFOUR_MULT;
		}
		if (val >= TSTHREE_MULT) {
			n3 = val / TSTHREE_MULT;
			val = val % TSTHREE_MULT;
		}
		if (val >= TSTWO_MULT) {
			n2 = val / TSTWO_MULT;
			val = val % TSTWO_MULT;
		}
		n1 = val;
		val = type;
		if (val >= TSSIX_MULT) {
			de6 = val / TSSIX_MULT;
			val = val % TSSIX_MULT;
		}
		if (val >= TSFIVE_MULT) {
			de5 = val / TSFIVE_MULT;
			val = val % TSFIVE_MULT;
		}
		if (val >= TSFOUR_MULT) {
			de4 = val / TSFOUR_MULT;
			val = val % TSFOUR_MULT;
		}
		if (val >= TSTHREE_MULT) {
			de3 = val / TSTHREE_MULT;
			val = val % TSTHREE_MULT;
		}
		if (val >= TSTWO_MULT) {
			de2 = val / TSTWO_MULT;
			val = val % TSTWO_MULT;
		}
		de1 = val;
	}
	[[NSColor blackColor] set];
	[self drawTSAt:n1 :de1 :x1 :y1 :pointSize];
	if (n2 && de2) {
		[self drawPlusAt:x1 + PLUS_INCREMENT :y1 :pointSize];
		[self drawTSAt:n2 :de2 :x1 + TS_INCREMENT :y1 :pointSize];
	}
	if (n3 && de3) {
		[self drawPlusAt:x1 + PLUS_INCREMENT2 :y1 :pointSize];
		[self drawTSAt:n3 :de3 :x1 + TS_INCREMENT2 :y1 :pointSize];      
	}
	if (n4 && de4) {
		[self drawPlusAt:x1 + PLUS_INCREMENT2 + TS_EXTRA :y1 :pointSize];
		[self drawTSAt:n4 :de4 :x1 + TS_INCREMENT2 + TS_EXTRA :y1 :pointSize];      
	}
	if (n5 && de5) {
		[self drawPlusAt:x1 + PLUS_INCREMENT2 + TS_EXTRA + TS_EXTRA :y1 :pointSize];
		[self drawTSAt:n5 :de5 :x1 + TS_INCREMENT2 + TS_EXTRA + TS_EXTRA :y1 :pointSize];      
	}
	if (n6 && de6) {
		[self drawPlusAt:x1 + PLUS_INCREMENT2 + TS_EXTRA + TS_EXTRA + TS_EXTRA :y1 :pointSize];
		[self drawTSAt:n6 :de6 :x1 + TS_INCREMENT2 + TS_EXTRA + TS_EXTRA + TS_EXTRA :y1 :pointSize];      
	}
}
/*******************************/
- (void)drawPlusAt:(float)x :(float)y1 :(float)pointSize
{
    x -= (pointSize * .06);
    [DRAWER placeCharAt:"+" : x : y1 - PLUSY_OFFSET : [NSFont fontWithName:@"Helvetica-Bold" size:PLUS_SIZE]];
}
/*******************************/
- (void)drawTSAt:(int)n :(int)d :(float)xPos :(float)y1 :(float)pointSize
{
    if (n == NEW_CUT_CODE) {
        [DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_CUTTIME : 1 : xPos-COFF_X : y1 : pointSize];
    }
    else if (n == NEW_COMMON_CODE) {
         [DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_COMMONTIME : 1 : xPos-COFF_X : y1 : pointSize];
    }
    else {
        [DRAWER PSDrawTS:xPos : y1 : n : d : pointSize :  [DRAWER musicFont]];
    }
}
/*********************************/
- (float)startLocationOfTS:(int)encodeNum :(int)encodeDenom :(float)pointSize
{
	if (encodeNum > 9 || encodeDenom > 9) return 10.0;
    else return 6.0;
}
/*******************************/
- (float)getTSWidth:(int)num :(int)type :(float)pointSize
{
    if (num > TSSIX_MULT) return SEX_WIDTH;
    else if (num > TSFIVE_MULT) return QUINT_WIDTH;
    else if (num > TSFOUR_MULT) return QUAD_WIDTH;
    else if (num > TSTHREE_MULT) return TRIPLE_WIDTH;
    else if (num > TSTWO_MULT) return DOUBLE_WIDTH;
    else if (num > 9 || type > 9) return TS_DOUBLEWIDTH;
    else return TS_WIDTH2;
}
/*******************************/
/*******************************/
#define ACCWIDTH (pointSize * .3)
#define SHARP_WIDTH (pointSize * .3)
#define FLAT_WIDTH (pointSize * .3)
#define NAT_WIDTH (pointSize * .3)
#define INSET (pointSize * .1)
#define INSET2 (pointSize * .12)
#define MAX_ACC 7
#define SHARPSTEP (pointSize / 13)
#define FLATSTEP (pointSize / 11)
#define NATSTEP (pointSize / 12)
#define NATWIDTH (pointSize * .27)

static int sharpTreble[MAX_ACC] = {4,-3,4,-3,-3,4,-3};
static int sharpAlto[MAX_ACC] = {3,-3,4,-3,-3,4,-3};
static int sharpTenor[MAX_ACC] = {-2,4,-3,4,-3,4,-3};
static int sharpBaritone[MAX_ACC] = {0,-3,4,-3,4,-3,4};
static int sharpBass[MAX_ACC] = {2,-3,4,-3,-3,4,-3};
static int sharpCAlto[MAX_ACC] = {1,-3,4,-3,-3,4,-3};
static int sharpSoprano[MAX_ACC] = {-1,-3,4,-3,4,4,-3};
static int flatTreble[MAX_ACC] = {0,3,-4,3,-4,3,-4};
static int flatAlto[MAX_ACC] = {-1,3,-4,3,-4,3,-4};
static int flatTenor[MAX_ACC] = {1,3,-4,3,-4,3,-4};
static int flatBass[MAX_ACC] = {-2,3,-4,3,-4,3,-4};
static int flatBaritone[MAX_ACC] = {3,-4,3,-4,3,-4,3};
static int flatCAlto[MAX_ACC] = {-3,3,-4,3,3,-4,3};
static int flatSoprano[MAX_ACC] = {2,-4,3,-4,3,3,-4};

/*******************************/
- (float)getKeySigWidth:(int)pKey :(int)keySig :(float)pointSize
{
	BOOL useNaturals = YES;
    float width = 0.0;
	if (keySig > MAX_SHARP) {
		return [self calcCustomWidth:keySig :pKey :pointSize];
	}
	else {
		if (useNaturals) {
			if (pKey != keySig) {
				if (pKey == C_MAJOR) width = ACCWIDTH * [self countAccidentals:keySig];
				else if (keySig == C_MAJOR) width = ACCWIDTH * [self countAccidentals:pKey];
				else if (keySig < C_MAJOR && pKey > C_MAJOR)
					width = ACCWIDTH * ([self countAccidentals:keySig] + [self countAccidentals:pKey]);
				else if (keySig > C_MAJOR && pKey < C_MAJOR)
					width = ACCWIDTH * ([self countAccidentals:keySig] + [self countAccidentals:pKey]);
				else if (keySig > C_MAJOR) {
					if (keySig > pKey) width = ACCWIDTH * [self countAccidentals:keySig];
					else width = ACCWIDTH * [self countAccidentals:pKey];
				}
				else {
					if (keySig < pKey) width = ACCWIDTH * [self countAccidentals:keySig];
					else width = ACCWIDTH * [self countAccidentals:pKey];
				}
				width += INSET2;
			}
		}
		else width = ACCWIDTH * [self countAccidentals:keySig];
	}
	return width;
}
/*******************************/

- (int)countAccidentals:(int)kSig
{
	if (kSig > MAX_SHARP) {
		if (kSig == CUSTOM_1) return [[score customKeySig1] keySigWidth];
		else return [[score customKeySig2] keySigWidth];
	}
	return khAbs(kSig);
}
/*******************************/
- (float)calcCustomWidth:(int)keySig :(int)pKey :(float)pointSize
{
	CustomKeySig *customKS = nil;
	float width = 0.0;
	BOOL useNaturals = YES;
	if (keySig == CUSTOM_1) customKS = [score customKeySig1];
	else customKS = [score customKeySig2];
	if (useNaturals) width = ACCWIDTH * [self countAccidentals:pKey];
	if (customKS) {
		width += ACCWIDTH * ([customKS keySigWidth]);
	}
	return width;
}
/*******************************/
- (void)drawKeySig:(float)x1 :(float)y1 :(int)pKey :(int)keySig :(int)clefType :(float)pointSize
{
	float startPos = x1;
	[[NSColor blackColor] set];
	[DRAWER setMusicFont:pointSize];
	if (pKey != keySig && keySig) {
		[self drawCombination :x1 :y1 :pKey :keySig :clefType :pointSize];
	}
	else {
		if (keySig < 0) [self drawFlats :x1 :y1 :keySig startingAt:startPos :clefType :pointSize];
		else if (keySig > 0 && keySig <= MAX_SHARP) [self drawSharps:x1 :y1 :keySig startingAt:startPos :clefType :pointSize];
		else if (keySig > MAX_SHARP) [self drawCustomKeySig:x1 :y1 :keySig :startPos :clefType :pointSize]; 
	}
}
/*******************************/
#define STEP (pointSize / 8.0)
#define CUSTOMKEY_YOFFSET (STEP * 5.0)
/*******************************/
- (void)drawCustomKeySig:(float)x1 :(float)y1 :(int)kSig :(float)startPos :(int)clefType :(float)pointSize
{
	CustomKeySig *customKS = nil;
	CustomAccArray *accArray;
	float yPos = y1 - CUSTOMKEY_YOFFSET;  // moves us to the staff below the bottom line
	if (kSig == CUSTOM_1) customKS = [score customKeySig1];
	else customKS = [score customKeySig2];	
	if (customKS) {
		accArray = [customKS getAccArray];
        [DRAWER PSDrawCustomKeySig:startPos : yPos : clefType : pointSize : accArray];
	}
}
/*******************************/
- (void)drawCustomKeySigNaturals:(float)x1 :(float)y1 :(int)kSig :(float)startPos :(int)clefType :(float)pointSize
{
	CustomKeySig *customKS = nil;
	CustomAccArray *accArray;
	float yPos = y1 - CUSTOMKEY_YOFFSET; 
	if (kSig == CUSTOM_1) customKS = [score customKeySig1];
	else customKS = [score customKeySig2];	
	if (customKS) {
		accArray = [customKS getAccArray];
        [DRAWER PSDrawCustomKeySigNaturals:startPos : yPos : clefType : pointSize : accArray];
	}	
}
/*******************************/
- (void)drawCombination:(float)x1 :(float)y1 :(int)pKey :(int)keySig :(int)clefType :(float)pointSize
{
    float startPos = x1;
	
	if (keySig > MAX_SHARP || pKey > MAX_SHARP) {
		[self drawNaturals:x1 :y1 :pKey startingAt:startPos :0 :clefType :pointSize];
        startPos += NATWIDTH * [self countAccidentals:pKey];
		if (keySig > MAX_SHARP) 
			[self drawCustomKeySig:x1 :y1 :keySig :startPos + INSET2 :clefType :pointSize];
		else if (keySig > C_MAJOR) 
			[self drawSharps:x1 :y1 :keySig startingAt:startPos + INSET2 :clefType :pointSize];
		else if (keySig < C_MAJOR) 
			[self drawFlats:x1 :y1 :keySig startingAt:startPos + INSET2 :clefType :pointSize];
	}
    else if (keySig == C_MAJOR) {
        [self drawNaturals:x1 :y1 :pKey startingAt:startPos :0 :clefType :pointSize];
    }
    else if (keySig < C_MAJOR && pKey > C_MAJOR) {
        [self drawNaturals:x1 :y1 :pKey startingAt:startPos :0 :clefType :pointSize];
        startPos += NATWIDTH * [self countAccidentals:pKey];
        [self drawFlats:x1 :y1 :keySig startingAt:startPos + INSET2 :clefType :pointSize];
     }
    else if (keySig > C_MAJOR && pKey < C_MAJOR) {
        [self drawNaturals:x1 :y1 :pKey startingAt:startPos :0 :clefType :pointSize];
        startPos += NATWIDTH * [self countAccidentals:pKey];
        [self drawSharps:x1 :y1 :keySig startingAt:startPos + INSET2 :clefType :pointSize];
    }
    else if (keySig > C_MAJOR) {
        if (keySig > pKey) {
            [self drawSharps:x1 :y1 :keySig startingAt:startPos :clefType :pointSize];
        }
        else {
            [self drawNaturals:x1 :y1 :pKey startingAt:startPos :keySig :clefType :pointSize];
            startPos += (NATWIDTH * ([self countAccidentals:pKey] - [self countAccidentals:keySig]));
            [self drawSharps:x1 :y1 :keySig startingAt:startPos + INSET2 :clefType :pointSize];
        }
    }
    else {
        if (keySig < pKey) {
            [self drawFlats:x1 :y1 :keySig startingAt:startPos :clefType :pointSize];
         }
        else {
            [self drawNaturals:x1 :y1 :pKey startingAt:startPos :keySig :clefType :pointSize];
            startPos += (NATWIDTH * ([self countAccidentals:pKey] - [self countAccidentals:keySig]));
            [self drawFlats:x1 :y1 : keySig startingAt:startPos + INSET2 :clefType :pointSize];
        }
    }
}
/*******************************/
- (void)drawNaturals:(float)x1 :(float)y1 :(int)numNat startingAt:(float)startPos :(int)index :(int)clefType :(float)pointSize
{
    int i;
    int (*arrayPtr)[];
    float step = STEP;
    float accStep = NAT_WIDTH;
    float xPos = startPos+INSET;
    float yPos = y1;
    if (clefType != NULLIMAGE && clefType != PERCCLEF && clefType != PERC2CLEF){
		if (numNat > MAX_SHARP) {		
			[self drawCustomKeySigNaturals:x1 :y1 :numNat :startPos :clefType :pointSize];	
		}
        else if (numNat < C_MAJOR) {
            switch (clefType) {
                case TREBLECLEF: arrayPtr = &flatTreble; break;
                case BASSCLEF: arrayPtr = &flatBass; break;
                case ALTOCLEF: arrayPtr = &flatAlto; break;
                case TENORCLEF: arrayPtr = &flatTenor; break;
                case SOPRANOCLEF: arrayPtr = &flatTreble; break;
                case TTREBLECLEF: arrayPtr = &flatTreble; break;
                case BASSOCTCLEF: arrayPtr = &flatBass; break;
                case TREBLEDOUBLECLEF: arrayPtr = &flatTreble; break;
                case BASSDOUBLECLEF: arrayPtr = &flatBass; break;
                case FRENCHCLEF: arrayPtr = &flatBass; break;
                case CALTOCLEF: arrayPtr = &flatCAlto; break;
                case CSOPRANOCLEF: arrayPtr = &flatSoprano; break;
                case CBARITONECLEF: arrayPtr = &flatBaritone; break;
                case BARITONECLEF: arrayPtr = &flatBaritone; break;
                case BASSOCLEF: arrayPtr = &flatTreble; break;
                case BASSOCTUPCLEF: arrayPtr = &flatBass; break;
                default: arrayPtr = &flatTreble; break;
            }
            numNat = khAbs(numNat);
            index = khAbs(index);
            for (i = 0; i < index; i++) yPos += (*arrayPtr)[i]*step;
            for (i = index ; i < numNat; i++) {
                yPos += (*arrayPtr)[i]*step;
                [DRAWER placeMusicCharCodeAt:CG_NATURAL :1 :xPos :yPos :pointSize];
                xPos += accStep;
            }
        }
        else {
            switch (clefType) {
                case TREBLECLEF: arrayPtr = &sharpTreble; break;
                case BASSCLEF: arrayPtr = &sharpBass; break;
                case ALTOCLEF: arrayPtr = &sharpAlto; break;
                case TENORCLEF: arrayPtr = &sharpTenor; break;
                case SOPRANOCLEF: arrayPtr = &sharpTreble; break;
                case TTREBLECLEF: arrayPtr = &sharpTreble; break;
                case BASSOCTCLEF: arrayPtr = &sharpBass; break;
                case TREBLEDOUBLECLEF: arrayPtr = &sharpTreble; break;
                case BASSDOUBLECLEF: arrayPtr = &sharpBass; break;
                case FRENCHCLEF: arrayPtr = &sharpBass; break;
                case CALTOCLEF: arrayPtr = &sharpCAlto; break;
                case CSOPRANOCLEF: arrayPtr = &sharpSoprano; break;
                case CBARITONECLEF: arrayPtr = &sharpBaritone; break;
                case BARITONECLEF: arrayPtr = &sharpBaritone; break;
                case BASSOCLEF: arrayPtr = &sharpTreble; break;
                default: arrayPtr = &sharpTreble; break;
            }
            for (i = 0; i < index; i++) yPos += (*arrayPtr)[i]*step;
            for (i = index ; i < numNat; i++) {
                yPos += (*arrayPtr)[i]*step;
                [DRAWER placeMusicCharCodeAt:CG_NATURAL :1 :xPos :yPos :pointSize];
                xPos += accStep;
            }
        }
    }
}
/*******************************/
- (void)drawSharps:(float)x1 :(float)y1 :(int)numSharps startingAt :(float)startPos :(int)clefType :(float)pointSize
{
    int i;
    int (*arrayPtr)[];
    float step = STEP;
    float accStep = SHARP_WIDTH;  // CHANGED JULY 15/99
    float xPos = startPos+INSET;
    float yPos = y1;
    if (clefType != NULLIMAGE && clefType != PERCCLEF && clefType != PERC2CLEF){
        switch (clefType){
            case TREBLECLEF: arrayPtr = &sharpTreble; break;
            case BASSCLEF: arrayPtr = &sharpBass; break;
            case ALTOCLEF: arrayPtr = &sharpAlto; break;
            case TENORCLEF: arrayPtr = &sharpTenor; break;
            case SOPRANOCLEF: arrayPtr = &sharpTreble; break;
            case TTREBLECLEF: arrayPtr = &sharpTreble; break;
            case BASSOCTCLEF: arrayPtr = &sharpBass; break;
            case TREBLEDOUBLECLEF: arrayPtr = &sharpTreble; break;
            case BASSDOUBLECLEF: arrayPtr = &sharpBass; break;
            case FRENCHCLEF: arrayPtr = &sharpBass; break;
            case CALTOCLEF: arrayPtr = &sharpCAlto; break;
            case CSOPRANOCLEF: arrayPtr = &sharpSoprano; break;
            case CBARITONECLEF: arrayPtr = &sharpBaritone; break;
            case BARITONECLEF: arrayPtr = &sharpBaritone; break;
            case BASSOCLEF: arrayPtr = &sharpTreble; break;
            case BASSOCTUPCLEF: arrayPtr = &sharpBass; break;
            default: arrayPtr = &sharpTreble; break;
        }
        for (i = 0 ; i < numSharps; i++) {
            yPos += (*arrayPtr)[i]*step;
            [DRAWER placeMusicCharCodeAt:CG_SHARP :1 :xPos :yPos :pointSize];
            xPos += accStep;
        }
    }
}
/*******************************/
- (void)drawFlats:(float)x1 :(float)y1 :(int)numFlats startingAt:(float)startPos :(int)clefType :(float)pointSize
{
    int i;
    int (*arrayPtr)[];
    float step = STEP;
    float accStep = FLAT_WIDTH;
    float xPos = startPos+INSET;
    float yPos = y1;
    if (clefType != NULLIMAGE && clefType != PERCCLEF && clefType != PERC2CLEF){
        switch (clefType){
            case TREBLECLEF: arrayPtr = &flatTreble; break;
            case BASSCLEF: arrayPtr = &flatBass; break;
            case ALTOCLEF: arrayPtr = &flatAlto; break;
            case TENORCLEF: arrayPtr = &flatTenor; break;
            case SOPRANOCLEF: arrayPtr = &flatTreble; break;
            case TTREBLECLEF: arrayPtr = &flatTreble; break;
            case BASSOCTCLEF: arrayPtr = &flatBass; break;
            case TREBLEDOUBLECLEF: arrayPtr = &flatTreble; break;
            case BASSDOUBLECLEF: arrayPtr = &flatBass; break;
            case FRENCHCLEF: arrayPtr = &flatBass; break;
            case CALTOCLEF: arrayPtr = &flatCAlto; break;
            case CSOPRANOCLEF: arrayPtr = &flatSoprano; break;
            case CBARITONECLEF: arrayPtr = &flatBaritone; break;
            case BARITONECLEF: arrayPtr = &flatBaritone; break;
            case BASSOCLEF: arrayPtr = &flatTreble; break;
            case BASSOCTUPCLEF: arrayPtr = &flatBass; break;
            default: arrayPtr = &flatTreble; break;
        }
        for (i = 0 ; i > numFlats; i--) {
            yPos += (*arrayPtr)[-i]*step;
            [DRAWER placeMusicCharCodeAt:CG_FLAT :1 :xPos :yPos :pointSize];
            xPos += accStep;
        }
    }
}

/*********************************/
/*********************************/
- (void)drawPaulGrid:(int)gType
{
    NSEnumerator *enumerator = [systemSpine objectEnumerator];
    MSpine *spine;
    while ((spine = [enumerator nextObject])) [spine drawGridLines:gType];

}

/*********************************/
/*********************************/
@end
