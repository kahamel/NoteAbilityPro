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

#import <stdio.h>
#import "NWAll.h"
#import "buttonDefs.h"
/*********************************/

@implementation MSpine

/*********************************/
#define DEFAULT_OFFSET 2000
#define B_ABOVE_STAFF 16.0
#define FIRST_BEAT_MIN 8.0
#define FIRST_BEAT_MAX 18.0
#define BELOW_ONE .999
#define BARLINE_TYPES 9
#define DEFAULT_INDENT ([systemStaff pointSize] * [CONTROLLER firstBeatDistance] * 1.25)
#define SPATIAL_INDENT 0.0
/*********************************/
static int blArray[BARLINE_TYPES] = {BARLINE, DOUBLEBARLINE, THINDOUBLEBARLINE,
    DOTTEDBARLINE, REPEATEND, REPEATSTART, REPEATBOTH, NOBARLINE, THINTRIPLEBARLINE};
/*********************************/
- (id)init
{
    self = [super init];
	if (self) compressionFactor = 0;
    return self;
}
- (float)defaultIndentDistance { return DEFAULT_INDENT; }
/*********************************/
- (int)calcFirstBeatOffset
{
	if ([system score] && [[system score] spatialScore]) return (int)(SPATIAL_INDENT / unitSize);
    else return (int)(DEFAULT_INDENT / unitSize);
}
/*********************************/
- (int)calcExistingFirstBeatOffset
{
	if ([beats count]) return [[beats objectAtIndex:0] startOffset];
	else return DEFAULT_OFFSET;
}
/*********************************/
- (void)setValues:(NWStaff *)theStaff :(float)xPos :(float)theWidth :(int)bUnits
				 :(int)num :(int)denom :(NSView *)theView :(System *)theSystem :(int)mNum
{
    NSRect bRect;
    id newBeat, newButton;
    register int i;
    int theOffset = DEFAULT_OFFSET;
    measureNum = mNum;
    systemStaff = theStaff;
    system = theSystem;
    xStart = xPos;
    mWidth = theWidth;
    mUnits = (bUnits * num) + DEFAULT_OFFSET;
    unitSize = mWidth / mUnits;
    numBeats = num;
    beatType = denom;
    tSVisible = NO;
    theOffset = [self calcFirstBeatOffset];
    bUnits = (int)((mUnits - theOffset) / numBeats);
    beats = [[NSMutableArray alloc] initWithCapacity:numBeats];
    buttons = [[NSMutableArray alloc] initWithCapacity:numBeats];
    for (i = 0; i <= numBeats; i++) {
        newBeat = [[Beat alloc] init];
        [newBeat setValues:bUnits:theOffset:0];
        [beats addObject:newBeat];
 		if (i == numBeats) {
			[self setBarlineButtonRect:&bRect :i];
			newButton = [[BarlineButton alloc] initFrame:bRect title:@"" tag:0 enabled:YES];
		}
        else {
			[self setButtonRect:&bRect :i];
			newButton = [[SpineButton alloc] initFrame:bRect title:@"" tag:0 enabled:YES];
		}
        [theView addSubview:newButton];
        [newButton setContinuous:NO];
        [newButton setTransparent:YES];
        [newButton setButtonRect];
        [newButton setOrigSpine:self];
        [buttons addObject:newButton];
         theOffset += bUnits;
    }
}

// NEW ONE....
/*********************************/
- (void)recalcBeatPositions:(float)xPos :(float)theWidth :(int)bUnits :(int)num :(int)denom
{
    id newBeat;
    register int i;
	int theOffset = [self calcFirstBeatOffset];
	float originalIndent =  [self firstBeatPos];
    xStart = xPos;
    mWidth = theWidth;
    mUnits = (bUnits * num) + theOffset;
    unitSize = mWidth / mUnits;
    numBeats = num;
    beatType = denom;
    bUnits = (int)((mUnits - theOffset) / numBeats);	
    beats = [[NSMutableArray alloc] initWithCapacity:numBeats];
    for (i = 0; i <= numBeats; i++) {
        newBeat = [[Beat alloc] init];
        [newBeat setValues:bUnits:theOffset:0];
        [beats addObject:newBeat];
		[[buttons objectAtIndex:i] setXPos:[self calcButtonXPos:i]];
        theOffset += bUnits;
    }
	[[buttons objectAtIndex:0] setXPos:xStart + [systemStaff x1] + originalIndent]; 
}
/*********************************/
- (void)removeButtons
{
    NSEnumerator *enum1 = [buttons objectEnumerator];
    id button;
    while ((button = [enum1 nextObject])) {
        [button removeFromSuperview];
    }
}
/*********************************/
- (void)removeSpineButtonsOnly
{
	register int i;
  	for (i = 0; i < [buttons count] - 1; ++i) [[buttons objectAtIndex:i] removeFromSuperview];
}
/*********************************/
- (void)reinstateSpineButtonsOnly
{
	register int i;
	PageView *view = [[system score] findPageViewOfMeasure:measureNum];
  	for (i = 0; i < [buttons count] - 1; ++i) [view addSubview:[buttons objectAtIndex:i]];
}

/*********************************/
- (void)setBarlineButtonRect:(NSRect *)theRect :(int)whichBeat
{
    *theRect = NSMakeRect([systemStaff x1]+[self getBeatPos:(float)whichBeat] -
	(SB_WIDTH / 2), [systemStaff y1] + [systemStaff pointSize] + (B_ABOVE_STAFF - SB_HEIGHT / 2), SB_WIDTH, BB_HEIGHT);
}
/*********************************/
- (void)setButtonRect:(NSRect *)theRect :(int)whichBeat
{
    *theRect = NSMakeRect([systemStaff x1]+[self getBeatPos:(float)whichBeat] -
                          (SB_WIDTH / 2), [systemStaff y1] + [systemStaff pointSize] + (B_ABOVE_STAFF -
                                                                                        SB_HEIGHT / 2), SB_WIDTH, SB_HEIGHT);
}
/*********************************/
- (float)calcButtonXPos:(int)whichBeat
{
	return [systemStaff x1]+[self getBeatPos:(float)whichBeat] - (SB_WIDTH / 2);
}
/*********************************/
/*
Use the barline types from the current barline, but use the
	staffLists to calculate where the staves of the barlines
	and reconstruct the appropriate barline format
 */
/*********************************/
- (void)recalcBarlineFrom:(System *)oldSystem like:(NWSystemBarline *)systemBL
{
    NSEnumerator *enum1, *enum2;
    id bLine, mbLine;
    NSMutableArray *blList = [barline barlineList];
    NSMutableArray *modelBL = [systemBL barlineList];
    NWBarline *subBarline;
    [barline setSystem:system];
    while ([modelBL count] > [blList count]) {
        subBarline = [[NWBarline alloc] init];
        [subBarline setRoutineCode:[[blList lastObject] routineCode]];
		[subBarline setImageID:[[system score] nextID]];
		[subBarline setNAScore:[system score]];
		[subBarline setMeasureNum:measureNum];
		[subBarline setx1:[[blList objectAtIndex:0] x1]];
		[subBarline setx2:[[blList objectAtIndex:0] x2]];
        [barline addBarline:subBarline];
		blList = [barline barlineList];
    }
    while ([modelBL count] < [blList count]) {
        [blList removeLastObject];
  }
    enum1 = [blList objectEnumerator];
    enum2 = [modelBL objectEnumerator];
    while ((bLine = [enum1 nextObject])) {
        mbLine = [enum2 nextObject];
        [bLine setStartStaff:[mbLine startStaff]];
        [bLine setEndStaff:[mbLine endStaff]];
		if ([mbLine startStaff] < [[system staffList] count]) [bLine setStaffAssoc:[[system staffList] objectAtIndex:[mbLine startStaff]]];
		else [bLine setStaffAssoc:[[system staffList] lastObject]];
    }
}
/*********************************/
- (void)newBarline:(int)newType
{
    id oldList = [barline barlineList];
    NSEnumerator *enum1 = [oldList objectEnumerator];
    id bLine;
    while ((bLine = [enum1 nextObject])) {
        [bLine setRoutineCode:blArray[newType]];
    }
}
/*********************************/
- (void)newSystemBarline:(int)newType
{
    [[barline barlineList] removeAllObjects];
    [self createBarline:[system topStaff] :[system bottomStaff] :SYSTEM_BARLINE];
    [self newBarline:newType];
}
/*********************************/
- (void)newStaffBarline:(int)newType
{
    [[barline barlineList] removeAllObjects];
    [self createBarline:[system topStaff] :[system bottomStaff] :STAFF_BARLINE];
    [self newBarline:newType];
}
/*********************************/
- (void)joinBarlineAbove:(int)sNum
{
    register int i;
    NSMutableArray *blList = [barline barlineList];
    if (sNum) {
        for (i = 0; i < [blList count] - 1; i++) {
            if (sNum - 1 == [[blList objectAtIndex:i] endStaff]) {
                [[blList objectAtIndex:i] setEndStaff:[[blList objectAtIndex:i+1] endStaff]];
                [blList removeObjectAtIndex:i+1];
                break;
            }
        }
    }
}
/*********************************/
- (void)breakBarlineAbove:(int)sNum
{
    register int i;
    NWBarline *newBarline;
    NSMutableArray *blList = [barline barlineList];
    if (sNum) {
        for (i = 0; i < [blList count]; i++) {
            if (sNum > [[blList objectAtIndex:i] startStaff] &&
                sNum <= [[blList objectAtIndex:i] endStaff]) {
                newBarline = [[blList objectAtIndex:i] copy];
                [[blList objectAtIndex:i] setEndStaff:sNum-1];
                [newBarline setStartStaff:sNum];
                [blList insertObject:newBarline atIndex:i+1];
                break;
            }
        }
    }
}
/*********************************/
- (void)toggleBarlineAt:(int)sNum
{
    NSMutableArray *blList = [barline barlineList];
    NSEnumerator *enum1 = [blList objectEnumerator];
    id bLine;
    while ((bLine = [enum1 nextObject])) {
        if (sNum >= [bLine startStaff] &&
            sNum <= [bLine endStaff]) {
            [bLine toggleIsHidden];
            break;
        }
    }
}
/*********************************/
- (void)toggleMensurBL
{
    if ([barline barlineType] == MENSUR_BL)
        [barline setBlType:NORMAL_BL];
    else [barline setBlType:MENSUR_BL];
}
/*********************************/
- (void)toggleTickBL
{
    if ([barline barlineType] == TICK_BL)
        [barline setBlType:NORMAL_BL];
    else [barline setBlType:TICK_BL];
}
/*********************************/
- (void)changeBarlineAt:(int)sNum to:(int)type
{
    NSMutableArray *blList = [barline barlineList];
    NSEnumerator *enum1 = [blList objectEnumerator];
    id bLine;
    while ((bLine = [enum1 nextObject])) {
        if (sNum >= [bLine startStaff] &&
            sNum <= [bLine endStaff]) {
            [bLine setRoutineCode:blArray[type]];
            break;
        }
    }
}
/*********************************/
- (void)buildBarline:(NWStaff *)tStaff :(NWStaff *)bStaff :(int)rCode
{
    NWBarline *subBarline;
    int totalStaves = (int)[[system staffList] count];
    barline = [[NWSystemBarline alloc] init];
    [barline setRoutineCode:SYSTEMBARLINE];
    [barline setSystem:system];
    [barline setNAScore:[system score]];
    [barline setImageID:[[system score] nextID]];
    [barline setPointSize:[tStaff pointSize]];
    [barline setStaffAssoc:tStaff];
    [barline setx1:[tStaff x1]+xStart+mWidth];
    [barline setx2:[tStaff x1]+xStart+mWidth];
    [barline setMeasureNum:measureNum];
    if ([[[system score] controller] shouldUseMensur]) [barline setBlType:MENSUR_BL];
    if ([[[system score] controller] shouldUseTickBarlines]) [barline setBlType:TICK_BL];
    subBarline = [[NWBarline alloc] init];
    [subBarline setRoutineCode:rCode];
    [subBarline setStartStaff:0];
    [subBarline setEndStaff:totalStaves - 1];
    [subBarline setNAScore:[system score]];
    [subBarline setImageID:[[system score] nextID]];
    [barline addBarline:subBarline];
 }
/*********************************/
/*********************************/
- (void)duplicateBarline:(NWSystemBarline *)bl
{
    int startStaff, endStaff;
    NWBarline *subBarline, *blObj;
	NSMutableArray *sList = [system staffList];
		int totalStaves = (int)[sList count];
	NWStaff *tStaff = [sList objectAtIndex:0];
//	NWStaff *bStaff = [sList lastObject];
	NSEnumerator *enum1 = [[bl barlineList] objectEnumerator];
    barline = [[NWSystemBarline alloc] init];
    [barline setRoutineCode:SYSTEMBARLINE];
    [barline setSystem:system];
    [barline setNAScore:[system score]];
    [barline setImageID:[[system score] nextID]];
    [barline setPointSize:[tStaff pointSize]];
    [barline setStaffAssoc:tStaff];
    [barline setx1:[tStaff x1]+xStart+mWidth];
    [barline setx2:[tStaff x1]+xStart+mWidth];
    [barline setMeasureNum:measureNum];
	while ((blObj = [enum1 nextObject])) {
		subBarline = [[NWBarline alloc] init];
		[subBarline setRoutineCode:[blObj routineCode]];
		startStaff = [blObj startStaff];
		if (startStaff < totalStaves) [subBarline setStartStaff:startStaff];
		else [subBarline setStartStaff:totalStaves - 1];
			endStaff = [blObj endStaff];
		if (startStaff < totalStaves) [subBarline setEndStaff:endStaff];
		else [subBarline setEndStaff:totalStaves - 1];
		[subBarline setNAScore:[system score]];
		[subBarline setImageID:[[system score] nextID]];
		[barline addBarline:subBarline];
	}
}		
/**************************/
- (void)createBarline:(NWStaff *)tStaff :(NWStaff *)bStaff :(int)bType withType:(int)bl
{
    register int i;
    int startStaff,endStaff;
    NWBarline *subBarline;
    int totalStaves = (int)[[system staffList] count];
    if (bType == CUSTOM_BARLINE && [[system score] entireSystem])
        bType = SYSTEM_BARLINE;
    else if (bType == CUSTOM_BARLINE && [[system score] eachStaff])
        bType = STAFF_BARLINE;
    barline = [[NWSystemBarline alloc] init];
    [barline setRoutineCode:SYSTEMBARLINE];
    [barline setSystem:system];
    [barline setNAScore:[system score]];
    [barline setImageID:[[system score] nextID]];
    [barline setPointSize:[tStaff pointSize]];
    [barline setStaffAssoc:tStaff];
    [barline setx1:[tStaff x1]+xStart+mWidth];
    [barline setx2:[tStaff x1]+xStart+mWidth];
    [barline setMeasureNum:measureNum];
    if ([[[system score] controller] shouldUseMensur]) [barline setBlType:MENSUR_BL];
    if ([[[system score] controller] shouldUseTickBarlines]) [barline setBlType:TICK_BL];
    switch (bType) {
        case SYSTEM_BARLINE:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:bl];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
            [subBarline setNAScore:[system score]];
            [subBarline setImageID:[[system score] nextID]];
            [barline addBarline:subBarline];
//			if (bl == TICK_BARLINE) [barline setBlType:TICK_BL];

            break;
        case STAFF_BARLINE:
            for(i = 0; i < totalStaves; i++) {
                subBarline = [[NWBarline alloc] init];
                [subBarline setRoutineCode:bl];
                [subBarline setStartStaff:i];
                [subBarline setEndStaff:i];
                [subBarline setNAScore:[system score]];
                [subBarline setImageID:[[system score] nextID]];
                [barline addBarline:subBarline];
//				if (bl == TICK_BL) [barline setBlType:TICK_BL];
            }
            break;
        case VOCALPIANO_BARLINE:
            if (totalStaves > 2) {
                for (i = 0; i < totalStaves - 2; i++) {
                    subBarline = [[NWBarline alloc] init];
                    [subBarline setRoutineCode:bl];
                    [subBarline setStartStaff:i];
                    [subBarline setEndStaff:i];
                    [subBarline setNAScore:[system score]];
                    [subBarline setImageID:[[system score] nextID]];
                    [barline addBarline:subBarline];
                 }
           }
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:bl];
            [subBarline setStartStaff:(totalStaves > 1 ? totalStaves -2 :totalStaves - 2)];
            [subBarline setEndStaff:totalStaves - 1];
            [subBarline setNAScore:[system score]];
            [subBarline setImageID:[[system score] nextID]];
            [barline addBarline:subBarline];
//			if (bl == TICK_BL) [barline setBlType:TICK_BL];
           break;
		case DOTTED_BARLINE:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:bl];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
			[subBarline setNAScore:[system score]];
			[subBarline setImageID:[[system score] nextID]];
			[barline addBarline:subBarline];
            break;
		case REPEATSTART:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:REPEATSTART];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
			[subBarline setNAScore:[system score]];
			[subBarline setImageID:[[system score] nextID]];
			[barline addBarline:subBarline];
            break;
		case REPEATEND:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:REPEATEND];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
			[subBarline setNAScore:[system score]];
			[subBarline setImageID:[[system score] nextID]];
			[barline addBarline:subBarline];
            break;
		case REPEATBOTH:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:REPEATBOTH];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
			[subBarline setNAScore:[system score]];
			[subBarline setImageID:[[system score] nextID]];
			[barline addBarline:subBarline];
            break;
		case CUSTOM_BARLINE:
            for (i = 0; i < MAX_BARLINEDATA; i+= 2) {
                startStaff = [[system score] getBarlineDataAt:i];
                endStaff = [[system score] getBarlineDataAt:i+1];
                if (startStaff > totalStaves) startStaff = totalStaves;
                if (endStaff > totalStaves) endStaff = totalStaves;
                if (startStaff && endStaff) {
					subBarline = [[NWBarline alloc] init];
					[subBarline setRoutineCode:bl];
					[subBarline setStartStaff:startStaff - 1];
                    [subBarline setEndStaff:endStaff - 1];
                    [subBarline setNAScore:[system score]];
                    [subBarline setImageID:[[system score] nextID]];
                    [barline addBarline:subBarline];
                }
            }
            break;
        default:
            break;
    }
}
/**************************/
- (void)createBarline:(NWStaff *)tStaff :(NWStaff *)bStaff :(int)bType
{
    register int i;
    int startStaff,endStaff;
    NWBarline *subBarline;
    int totalStaves = (int)[[system staffList] count];
    if (bType == CUSTOM_BARLINE && [[system score] entireSystem])
        bType = SYSTEM_BARLINE;
    else if (bType == CUSTOM_BARLINE && [[system score] eachStaff])
        bType = STAFF_BARLINE;
    barline = [[NWSystemBarline alloc] init];
    [barline setRoutineCode:SYSTEMBARLINE];
    [barline setSystem:system];
    [barline setNAScore:[system score]];
    [barline setImageID:[[system score] nextID]];
    [barline setPointSize:[tStaff pointSize]];
    [barline setStaffAssoc:tStaff];
    [barline setx1:[tStaff x1]+xStart+mWidth];
    [barline setx2:[tStaff x1]+xStart+mWidth];
    [barline setMeasureNum:measureNum];
    if ([[[system score] controller] shouldUseMensur]) [barline setBlType:MENSUR_BL];
    if ([[[system score] controller] shouldUseTickBarlines]) [barline setBlType:TICK_BL];
	if ([[system score] spatialScore] &&  (bType == SYSTEM_BARLINE || bType == STAFF_BARLINE || bType == VOCALPIANO_BARLINE ||
		bType == CUSTOM_BARLINE)) [barline setBlType:TICK_BL];
	switch (bType) {
        case SYSTEM_BARLINE:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:BARLINE];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
            [subBarline setNAScore:[system score]];
            [subBarline setImageID:[[system score] nextID]];
            [barline addBarline:subBarline];
            break;
        case STAFF_BARLINE:
            for(i = 0; i < totalStaves; i++) {
                subBarline = [[NWBarline alloc] init];
                [subBarline setRoutineCode:BARLINE];
                [subBarline setStartStaff:i];
                [subBarline setEndStaff:i];
                [subBarline setNAScore:[system score]];
                [subBarline setImageID:[[system score] nextID]];
                [barline addBarline:subBarline];
            }
            break;
        case VOCALPIANO_BARLINE:
            if (totalStaves > 2) {
                for (i = 0; i < totalStaves - 2; i++) {
                    subBarline = [[NWBarline alloc] init];
                    [subBarline setRoutineCode:BARLINE];
                    [subBarline setStartStaff:i];
                    [subBarline setEndStaff:i];
                    [subBarline setNAScore:[system score]];
                    [subBarline setImageID:[[system score] nextID]];
                    [barline addBarline:subBarline];
                }
            }
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:BARLINE];
            [subBarline setStartStaff:(totalStaves > 1 ? totalStaves -2 :totalStaves - 2)];
            [subBarline setEndStaff:totalStaves - 1];
            [subBarline setNAScore:[system score]];
            [subBarline setImageID:[[system score] nextID]];
            [barline addBarline:subBarline];
            break;
        case DOTTED_BARLINE:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:DOTTEDBARLINE];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
			[subBarline setNAScore:[system score]];
			[subBarline setImageID:[[system score] nextID]];
			[barline addBarline:subBarline];
            break;
		case REPEATSTART:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:REPEATSTART];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
			[subBarline setNAScore:[system score]];
			[subBarline setImageID:[[system score] nextID]];
			[barline addBarline:subBarline];
            break;
		case REPEATEND:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:REPEATEND];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
			[subBarline setNAScore:[system score]];
			[subBarline setImageID:[[system score] nextID]];
			[barline addBarline:subBarline];
            break;
		case REPEATBOTH:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:REPEATBOTH];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:totalStaves - 1];
			[subBarline setNAScore:[system score]];
			[subBarline setImageID:[[system score] nextID]];
			[barline addBarline:subBarline];
            break;
		case NO_BARLINE:
		case NOBARLINE:		
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:NOBARLINE];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:(int)[[system staffList] count] - 1];
            [subBarline setNAScore:[system score]];
            [subBarline setImageID:[[system score] nextID]];
            [barline addBarline:subBarline];
            break;
		case TICKBARLINE:
            subBarline = [[NWBarline alloc] init];
            [subBarline setRoutineCode:BARLINE];
            [subBarline setStartStaff:0];
            [subBarline setEndStaff:(int)[[system staffList] count] - 1];
            [subBarline setNAScore:[system score]];
            [subBarline setImageID:[[system score] nextID]];
            [barline addBarline:subBarline];
			[barline setBlType:TICK_BL];
            break;
        case CUSTOM_BARLINE:
            for (i = 0; i < MAX_BARLINEDATA; i+= 2) {
                startStaff = [[system score] getBarlineDataAt:i];
                endStaff = [[system score] getBarlineDataAt:i+1];
                if (startStaff > totalStaves) startStaff = totalStaves;
                if (endStaff > totalStaves) endStaff = totalStaves;
                if (startStaff && endStaff) {
                    if ([[system score] getBarlineTypeAt:i / 2]) {
                        subBarline = [[NWBarline alloc] init];
                        [subBarline setRoutineCode:DOTTEDBARLINE];
                    }
                    else {
                        subBarline = [[NWBarline alloc] init];
						[subBarline setRoutineCode:BARLINE];                 
 					}
                    [subBarline setStartStaff:startStaff - 1];
                    [subBarline setEndStaff:endStaff - 1];
                    [subBarline setNAScore:[system score]];
                    [subBarline setImageID:[[system score] nextID]];
                    [barline addBarline:subBarline];
                }
            }
            break;
        default:
            break;
    }
}
/*********************************/
- (void)recalcBarline:(NWStaff *)tStaff :(NWStaff *)bStaff
{
   	NSEnumerator *enum1;
	id bl;
	int sNum;
    [barline setx1:[[buttons lastObject] xPos]];
    [barline setx2:[[buttons lastObject] xPos]];
    [barline setSystem:system];
	enum1 = [[barline barlineList] objectEnumerator];
	while ((bl = [enum1 nextObject])) {
		sNum = [bl startStaff];
		if ([bl startStaff]	< [[system staffList] count]) [bl setStaffAssoc:[[system staffList] objectAtIndex:sNum]];
		else [bl setStaffAssoc:[[system staffList] lastObject]];
	}
}
/*********************************/
- (float)leftMeasure
{
    return [system startOfMeasure:measureNum];
}
/*********************************/
- (float)startMeasure
{
    return [systemStaff x1] + xStart;
}
/*********************************/
- (float)endMeasure
{
    return [systemStaff x1] + xStart + mWidth;
}
/*********************************/
- (NSRect)measureArea
{
    NSRect local;
    local.origin.x = [self startMeasure];
    local.size. width = [self endMeasure] - local.origin.x;
    local.origin.y = [[system bottomStaff] y1];
    local.size.height = [[system topStaff] top] - local.origin.y;
    return local;
}
/*********************************/
- (NSRect)beatArea:(int)bNum
{
    NSRect local;
    if (bNum >= [buttons count]) bNum = 0;
        local.origin.x = [[buttons objectAtIndex:bNum] xPos] - 10.0;
        local.size.width = 20.0;
        local.origin.y = [[buttons objectAtIndex:bNum] yPos] - 15.0;
        local.size.height = 30.0;
    return local;
}
/*********************************/
#define SUBBEAT_HWIDTH 1.5
#define SUBBEAT_WIDTH 3.0
#define SUBBEAT_ORIGIN_ADD 20.0
#define SUBBEAT_HEIGHT_ADD 30.0
- (NSRect)subBeatArea:(float)bNum
{
    NSRect local;
	local.origin.x = [self getBeatPos:bNum] + [[system topStaff] x1] - SUBBEAT_HWIDTH;
    local.origin.y = [[system bottomStaff] y1] - SUBBEAT_ORIGIN_ADD;
    local.size.height = [[system topStaff] top] - local.origin.y + SUBBEAT_HEIGHT_ADD;
	local.size.width = SUBBEAT_WIDTH;
    return local;
}
/*********************************/
- (float)midMeasure
{
    return [self startMeasure] + (mWidth / 2);
}
/*********************************/
- (float)midBeat
{
    return (float)(numBeats / 2);
}
/*********************************/
- (void)drawBarline
{
    [barline drawImage];
}
/*********************************/
- (void)drawButtons
{
    NSEnumerator *enum1 = [buttons objectEnumerator];
    id button;
	if (compressionFactor > 0) [[buttons lastObject] display];
	else {
		while ((button = [enum1 nextObject])) {
			[button display];
		}
	}
}
/************************************/
- (float)getStaffBeatPos:(float)bCounter
{
    float xPos = xStart;
    float bFrac;
    int bInt;
    if (bCounter < -1.0) bCounter = -1.0;	// this is the new minimum
    else if (bCounter > (float)numBeats) bCounter = (float)numBeats;
    bInt = (int)bCounter;
    bFrac = bCounter - bInt;
    return (xPos + ([[beats objectAtIndex:bInt] startOffset] * unitSize) +
            ([[beats objectAtIndex:bInt] calcUnits:bFrac] * unitSize));
}
/************************************/
- (float)getBeatPos:(float)bCounter
{
    float xPos = xStart;
    float beatOne;
    int bInt = (int)bCounter;
    float bFrac = bCounter - bInt;
    if (bCounter < 0.0 || bCounter > (float)numBeats) {
        beatOne = ([[beats objectAtIndex:0] startOffset] * unitSize);
        xPos += beatOne;
        return (xPos + ((mWidth - beatOne) * bCounter / (float)numBeats));
    }
	else if (bCounter == (float)numBeats) {
		return xPos + mWidth;
	}
    else {
        return (xPos + ([[beats objectAtIndex:bInt] startOffset] * unitSize) +
                ([[beats objectAtIndex:bInt] calcUnits:bFrac] * unitSize));
    }
}
/************************************/
- (float)closestQuarterBeatTo:(float)xPos
{
	int i, j;
	float thisX, startPos, beatDiff;
	float finalX = xPos;
	float maxDist = 10000.0;
    for (i = 0; i < numBeats; i++) {
		startPos = [systemStaff x1] + xStart + ([[beats objectAtIndex:i] startOffset] * unitSize);
		beatDiff = ([systemStaff x1] + xStart + ([[beats objectAtIndex:i+1] startOffset] * unitSize)) - startPos;
		for (j = 0; j < 4; ++j) {
			thisX = startPos + (.25 * j * beatDiff);	
			if (fabsf(thisX - xPos) < maxDist) {
				maxDist = fabsf(thisX - xPos);
				finalX = thisX;
			}
		}
	}
	return finalX;
}
/************************************/
- (float)closestBeatTo:(float)xPos
{
	int i;
	float thisX;
	float finalX = xPos;
	float maxDist = 10000.0;
    for (i = 0; i <= numBeats; i++) {
		thisX = [systemStaff x1] + xStart + ([[beats objectAtIndex:i] startOffset] * unitSize);
		if (fabsf(thisX - xPos) < maxDist) {
			maxDist = fabsf(thisX - xPos);
			finalX = thisX;
		}
	}
	return finalX;
}

/************************************/
- (float)calBeatPos:(float)xPos
{
    register int i;
    float beatOne = ([[beats objectAtIndex:0] startOffset] * unitSize);
    float dist = xPos - ([systemStaff x1] + xStart + beatOne);
    if (dist < 0.0 || dist > mWidth - beatOne)
        return dist * numBeats / (mWidth - beatOne);
    dist += beatOne;
    for (i = 1; i <= numBeats; i++) {
        if (dist < [[beats objectAtIndex:i] startOffset] * unitSize) {
            return ((dist - [[beats objectAtIndex:i-1] startOffset] * unitSize) /
                    ([[beats objectAtIndex:i-1] maxUnits] * unitSize)) + (float)(i-1);
        }
    }
    return dist * numBeats / mWidth;
}
/*********************************/
- (void)adjustFirstButton
{
    [self adjustAllBeats];
    [[system score] adjustNotesInMeasure:measureNum];
    [system adjustGraphicsExcept:measureNum];
}
/*********************************/
- (void)adjustBeatPos:sender
{
    MSpine *nextMeasure;
    if (sender == [buttons lastObject]) {
        nextMeasure = [system getNextMeasure:self];
        if (nextMeasure == nil) [self adjustOneMeasure];
        else [self adjustTwoMeasures:nextMeasure];
    }
    else {
        [self adjustAllBeats];
        [[system score] adjustNotesInMeasure:measureNum];
        [system adjustGraphicsExcept:measureNum];
        [system updateSingleSystem];	// changed from updateSystem July 16/99
    }
}
/*********************************/
- (void)adjustOneBarline
{
    float indent = [self firstBeatPos];
	mWidth = [[buttons lastObject] xPos] - (xStart + [systemStaff x1]);
    [barline setx1:[[buttons lastObject] xPos]];
    [barline setx2:[[buttons lastObject] xPos]];
    unitSize = mWidth / mUnits;
	[self stretchBeatsFrom:indent];	
    [self setAllBeats];
    [[system score] adjustNotesInMeasure:measureNum];
    [system adjustGraphicsExcept:measureNum];
    [system updateSingleSystem];
}
/*********************************/
- (void)adjustTwoBarlines:(id)nextMeasure
{
	[self adjustMeasure];
	[self setAllBeats];
	[self setNextMeasureStart:self];
	[nextMeasure adjustMeasure];
	[nextMeasure setAllBeats];
	[nextMeasure checkStaffBreaks];
	[[system score] adjustNotesInMeasure:measureNum];
	[[system score] adjustNotesInMeasure:measureNum+1];
	[system adjustGraphicsExcept:measureNum and:measureNum+1];
	[system updateSingleSystem];
}
/*********************************/
- (void)adjustBarlineTo:(float)blPos
{
	id button = [buttons lastObject];
	[button setXPos:blPos];
	[self adjustBeatPos:button];  // REMOVE THE UPDATES LATER....
}
/*********************************/
- (void)resetBarline
{
    MSpine *nextMeasure = [system getNextMeasure:self];
    if (nextMeasure == nil) [self adjustOneMeasure];
    else [self adjustTwoMeasures:nextMeasure];
}
/*********************************/
- (void)setSystemBarline:(NWSystemBarline *)theBarline
{
    barline = theBarline;
}
/*********************************/
- (void)adjustOneMeasure
{
    [[system score] adjustNotesInMeasure:measureNum];
    [self adjustMeasure];
    [self setAllBeats];
    [[system score] adjustNotesInMeasure:measureNum];
    [system adjustGraphicsExcept:measureNum];
    [system updateSingleSystem]; // changed from UpdateSystem JULY 16/99
}
/*********************************/
- (void)adjustTwoMeasures:(MSpine *)nextMeasure
{
    [self adjustMeasure];
    [self setAllBeats];
    [self setNextMeasureStart:self];
    [nextMeasure adjustMeasure];
    [nextMeasure setAllBeats];
    [nextMeasure checkStaffBreaks];	// this was added to check staff breaks...
    [[system score] adjustNotesInMeasure:measureNum];
    [[system score] adjustNotesInMeasure:measureNum+1];
    [system adjustGraphicsExcept:measureNum and:measureNum+1];
    [system updateSingleSystem];// changed from UpdateSystem JULY 16/99
}
/*********************************/
- (void)setMeasureNum:(int)newNum
{
    measureNum = newNum;
}
/*********************************/
- (int)measureNum
{
    return measureNum;
}
/*********************************/
- (float)xStart
{
    return xStart;
}
/*********************************/
- (float)mWidth
{
    return mWidth;
}
/*********************************/
- (void)setXStart:(float)pos
{
    xStart = pos;
}
/*********************************/
- (void)shiftSpineStartBy:(float)indent
{
    xStart = xStart + indent;
    [self adjustMeasure];
    [self setAllBeats];
}
/*********************************/
- (void)shiftBarlineBy:(float)adjustment
{
    float blPos = [[buttons lastObject] xPos];
    [[buttons lastObject] setXPos:blPos + adjustment];
}
/*********************************/
- (void)adjustMeasure
{
// KAH -- this is a huge change -- since it always retains the first beat distance.....

    float indent = [self firstBeatPos];

    mWidth = [[buttons lastObject] xPos] - (xStart + [systemStaff x1]);
    [barline setx1:[[buttons lastObject] xPos]];
    [barline setx2:[[buttons lastObject] xPos]];
    unitSize = mWidth / mUnits;
	
	[self stretchBeatsFrom:indent];	

}
/*********************************/
- (void)setBarlineTo:(float)blPos
{
	MSpine *nextMeasure;
    [[buttons lastObject] setXPos:blPos];
	nextMeasure = [system getNextMeasure:self];
	if (nextMeasure == nil) [self adjustOneMeasure];
	else [self adjustTwoMeasures:nextMeasure];
}
/*********************************/
/*
 Sets the beat button positions from the new unitSize
 This was modified so that the barline position is not recalculated -
 this means that it should ALWAYS have already been set before this
 routine is called.
 */
/*********************************/
- (void)setAllBeats
{
    register int i;
    id beat, button;
    NSEnumerator *enum1 = [beats objectEnumerator];
    NSEnumerator *enum2 = [buttons objectEnumerator];
    int offset;
    for (i = 0; i < numBeats; i++) {	/* THIS WAS <= before */
        beat = [enum1 nextObject];
        button = [enum2 nextObject];
        offset = [beat startOffset];
        [button setXPos:(xStart + [systemStaff x1] + ((float)offset * unitSize))];
    }
}
/*********************************/
- (void)setAllBeatsAndBarline
{
    register int i;
    id beat, button;
    NSEnumerator *enum1 = [beats objectEnumerator];
    NSEnumerator *enum2 = [buttons objectEnumerator];
    int offset;
    for (i = 0; i < numBeats; i++) {
        beat = [enum1 nextObject];
        button = [enum2 nextObject];
        offset = [beat startOffset];
        [button setXPos:(xStart + [systemStaff x1] + (offset * unitSize))];
    }
    [[buttons lastObject] setXPos:(xStart + [systemStaff x1]) + mWidth];
}
/*********************************/
/*
	This is called when measures are stretched.  Set the unitSize, mWidth and
	new barline position by using the ratio calculated in stretchMeasures
 */
/*********************************/
- (void)stretchByRatio:(float)ratio
{
    unitSize = unitSize * ratio;
    mWidth = unitSize * mUnits;
    [[buttons lastObject] setXPos:(xStart + [systemStaff x1]) + mWidth];
}
/*********************************/
- (void)setBarlinePos:(float)blPos
{
	[[buttons lastObject] setXPos:blPos];
}
/*********************************/
- (void)setBarlineFromWidth
{
    [[buttons lastObject] setXPos:(xStart + [systemStaff x1]) + mWidth];
}
/*********************************/
- (NSMutableArray *)buttons { return buttons; }
/*********************************/
/*
	This is called when measures are stretched.  The previous distance between
	the start position and the first button is passed as startDistance.  If the
	current distance is larger (i.e. stretched) then each button is adjusted a
	number of units to spread out the extra distance.
 */
/*********************************/
- (void)stretchBeatsFrom:(float)startDistance
{
    register int i;
    int numUnits;
    float indent = [self firstBeatPos];
    float adjust = (indent - startDistance);
    float subFrac = adjust / (float)numBeats;
    id beat;
    NSEnumerator *enum1 = [beats objectEnumerator];
    if (adjust != 0.0) {
        for (i = 0; i < numBeats; i++) {
            beat = [enum1 nextObject];
            numUnits = (int)(khRound(adjust/unitSize));
            [beat shiftStartOffset:-numUnits];
            adjust -= subFrac;
        }
    }
}
/*********************************/
/*
	Returns the distance between the first beat position and the start
	of the measure.  This distance should be constant unless
	the user adjusts it
 */
/*********************************/
- (float)firstBeatPos
{
    float startOff = [[beats objectAtIndex:0] startOffset];
    return (startOff * unitSize);
}
/*********************************/
- (float)realFirstBeatPos
{
    return [self firstBeatPos] + xStart + [systemStaff x1];
}
/*********************************/
/*
	Called when one or more Beats are adjusted - sets the new values
	from the positions of the buttons
 */
/*********************************/
- (void)adjustAllBeats
{
    register int i;
    int offset,units;
    float nextDistance,distance;
    distance = [[buttons objectAtIndex:0] xPos] - (xStart + [systemStaff x1]);
    for (i = 0; i < numBeats; i++) {
        offset = (int)khRound(distance / unitSize);
        [[beats objectAtIndex:i] setStartOffset:offset];
        nextDistance = [[buttons objectAtIndex:i+1] xPos] -
            (xStart + [systemStaff x1]);
        units = (int)khRound((nextDistance - distance) / unitSize);
        [[beats objectAtIndex:i] adjustMaxUnits:units];
        distance = nextDistance;
    }
    [self checkStaffBreaks]; // check staff Breaks...
}
/*********************************/
- (void)checkStaffBreaks
{
    NSMutableArray *sList = [system staffList];
    NSEnumerator *enumerator = [sList objectEnumerator];
    NWStaff *staff;
     while ((staff = [enumerator nextObject]))  {
        [staff checkSwitchIn:measureNum :self];
    }
}
/*********************************/
- (float)staffTopWithID:(int)theID
{
    NWStaff *staff = [system closestGStaffBelow:theID];
    if (staff) return [staff top];
    else return [systemStaff top];
}
/*********************************/
/*
	Called during formatting. After beats have been set to their default
	size, reset all subBeat positions to their simple percentages of the
	maxUnit size.  This ensures that previous collision adjustments will
	be undone (i.e. accidentals that are no longer present) before the
	checkForCollisions routines are run.
 */
/*********************************/
- (void)resetAllBeats
{
    register int i;
    int max;
    float beatFrac;
    id beat, bPoint;
    NSEnumerator *enum1, *enum2;
    enum1 = [beats objectEnumerator];
    for (i = 0; i < numBeats; i++) {
        beat = [enum1 nextObject];
        max = [beat maxUnits];
        enum2 = [[beat beatPointList] objectEnumerator];
        while ((bPoint = [enum2 nextObject])) {
            beatFrac = [bPoint beatPoint];
            [bPoint setUnits:(int)(khRound(beatFrac * max))];
        }
    }
}
/*********************************/
- (int)numBeats
{
    return numBeats;
}
/*********************************/
- (BOOL)checkDoubleWholeRest
{
    if (numBeats == 4 && beatType == 2) return YES;
    if (numBeats == 2 && beatType == 1) return YES;
    return NO;
}
/*********************************/
- (NWStaff *) systemStaff
{
    return systemStaff;
}
/*********************************/
- (System *) system
{
    return system;
}
/*********************************/
-(NSMutableArray *) spineButtons
{
    return buttons;
}
/*********************************/
- (void)setUnitSize:(float)uSize
{
    unitSize = uSize;
}
/*********************************/
- (float)unitSize
{
    return unitSize;
}
/*********************************/
- (void)recalcButtons
{
    NSEnumerator *enum1 = [buttons objectEnumerator];
    id button;
    while ((button = [enum1 nextObject])) {
        [button setYPos:[systemStaff y1] + [systemStaff pointSize] + B_ABOVE_STAFF];
    }
}
/*********************************/
- (void)calcMWidthFromButtons
{
    mWidth = [[buttons lastObject] xPos] - (xStart + [systemStaff x1]);
    unitSize = mWidth / mUnits;
}
/*********************************/
- (void)calcMWidth
{
    mWidth = unitSize * mUnits;
}
/*********************************/
- (NWSystemBarline *)barline
{
    return barline;
}
/*********************************/
- (float)lastPointInMeasure
{
    return [[[[beats objectAtIndex:[beats count] - 2] beatPointList] lastObject] beatPoint] + ([beats count] - 2);
}
/*********************************/
- (float)beatPointAfter:(float)bPos
{
    int whichBeat = (int)bPos;
    float beatFrac = bPos - whichBeat;
    float next = [[beats objectAtIndex:(int)bPos] getPointAfter:beatFrac];
    if (next == NO_BEAT_POINT) return NO_BEAT_POINT;
    else return next + whichBeat;
}
/*********************************/
- (float)beatPointBefore:(float)bPos
{
    int whichBeat = (int)bPos;
    float beatFrac = bPos - whichBeat;
    float next;
    if (beatFrac == 0.0) {
        whichBeat--;
        beatFrac = BELOW_ONE;
    }
    next = [[beats objectAtIndex:whichBeat] getPointBefore:beatFrac];
    if (next == NO_BEAT_POINT) return NO_BEAT_POINT;
    else return next + whichBeat;
}
/*********************************/
- (void)createBeatPoint:(float)bPos
{
    int whichBeat = (int)bPos;
    float beatFrac = bPos - whichBeat;
	if (whichBeat >= 0)[[beats objectAtIndex:whichBeat] setBeatPoint:beatFrac];
}
/*********************************/
- (void)changeBeatSize:(int)whichBeat to:(float)distance
{
    float startX = [[buttons objectAtIndex:whichBeat] xPos];
    [[buttons objectAtIndex:whichBeat+1] setXPos:khRound(startX + distance)];
    if (whichBeat+1 == numBeats) {
        [self adjustMeasure];
		[self adjustAllBeats];  // moved to here...
    }
//    [self adjustAllBeats];
}
/*********************************/
/*
	Changes the beatPoint by adjusting the next beat.
	does not redraw the second measure at present
 */
/*********************************/
- (void)changeBeatPoint:(float)beatPos by:(float)distance
{
    int whichBeat = (int)beatPos;
    int numUnits = (int)(distance / unitSize);
    float beatFrac = beatPos - whichBeat;
	if (whichBeat >= 0) {
		[[beats objectAtIndex:whichBeat] adjustBeatPoint:beatFrac by:numUnits];
		[self shiftButtonsFrom:whichBeat+1 by:distance];
	}
}
/*********************************/
- (void)changeLocalBeatPoint:(float)beatPos by:(float)distance
{
    int whichBeat = (int)beatPos;
    int numUnits = (int)(distance / unitSize);
    float beatFrac = beatPos - whichBeat;
	if (whichBeat >= 0) {
		if (beatFrac == 0.0) {
			if (beatPos == 0.0) {
			}		
			// THERE IS A PROBLEM IF IT IS THE LAST BEAT....
			else {
				[[beats objectAtIndex:whichBeat-1] stretchBeatPointBy:numUnits]; // THIS WILL ADD SOME UNITS TO THE LAST BEATPOINT...
				[self shiftLocalButtonsFrom:whichBeat by:distance];  // THIS IS THE PROBLEM....
			}
		}		
		else {
			[[beats objectAtIndex:whichBeat] adjustBeatPoint:beatFrac by:numUnits];
			[self shiftLocalButtonsFrom:whichBeat+1 by:distance];
		}
	}
}
/*********************************/
- (void)shiftLocalButtonsFrom:(int)startButton by:(float)dist
{
    register int i;
//	MSpine *nextSpine;
    float portion = dist / (float)numBeats;
    float offset = portion;
    for (i = startButton; i < [buttons count]; i++) {
		[[buttons objectAtIndex:i] setXPos:[[buttons objectAtIndex:i] xPos] + dist];
    }
    for (i = 1; i < [buttons count]; i++) {
        [[buttons objectAtIndex:i] setXPos:[[buttons objectAtIndex:i] xPos] - offset];
        offset += portion;
    }
    [self setNextMeasureStart:self];
    [self adjustMeasure];
    [self adjustAllBeats];
	// NEED TO DO THIS...
    [[system score] adjustNotesInMeasure:measureNum];	
	// NEED TO DO THIS...
}

/*********************************
- (void)shiftLocalButtonsFrom:(int)startButton by:(float)dist
{
    register int i;
    float portion = dist / (float)numBeats;
    float offset = portion;
    for (i = startButton; i < [buttons count]; i++) {
    [[buttons objectAtIndex:i] setXPos:khRound([[buttons objectAtIndex:i]
            xPos] + dist)];
    }
    for (i = 1; i < [buttons count]; i++) {
        [[buttons objectAtIndex:i] setXPos:[[buttons objectAtIndex:i]
            xPos] - offset];
        offset += portion;
    }
    [self setNextMeasureStart:self];
    [self adjustMeasure];
    [self adjustAllBeats];
	
	// NEED TO DO THIS...
    [[system score] adjustNotesInMeasure:measureNum];	
	// NEED TO DO THIS...
}
********************************/
#define MIN_MEASURE_WIDTH 8.0
#define BUTTON_HWIDTH 2.0
/*********************************/
- (float)checkNextAndPrevButton:(float)currentPos :(id)theButton
{
    MSpine *nextSpine, *prevSpine;
    id nextButton, prevButton;
    if (theButton == [buttons lastObject]) {
        nextSpine = [system getNextMeasure:self];
        if (nextSpine) {
            if (currentPos > [[[nextSpine spineButtons] lastObject] xPos] - MIN_MEASURE_WIDTH)
                return [[[nextSpine spineButtons] lastObject] xPos] - MIN_MEASURE_WIDTH;
        }
        prevSpine = [system getPrevMeasure:self];
        if (prevSpine) {
            if (currentPos < [[[prevSpine spineButtons] lastObject] xPos] + MIN_MEASURE_WIDTH)
                return [[[prevSpine spineButtons] lastObject] xPos] + MIN_MEASURE_WIDTH;
        }
        else {
            if (currentPos < MIN_MEASURE_WIDTH + [self startMeasure])
                return MIN_MEASURE_WIDTH + [self startMeasure];
        }
        return currentPos;
    }
    else {
        nextButton = [self getNextButton:theButton];
        if (nextButton) {
            if (currentPos > [nextButton xPos] - BUTTON_HWIDTH)
                return [nextButton xPos] - BUTTON_HWIDTH;
        }
        prevButton = [self getPrevButton:theButton];
        if (prevButton) {
            if (currentPos < [prevButton xPos] + BUTTON_HWIDTH)
                return [prevButton xPos] + BUTTON_HWIDTH;
        }
        else {
            if (currentPos < [self startMeasure] + BUTTON_HWIDTH)
                return [self startMeasure] + BUTTON_HWIDTH;
        }
    }
    return currentPos;
}
/*********************************/
- (id)getNextButton:(id)theButton
{
    if (theButton == [buttons lastObject]) return nil;
    else return [buttons objectAtIndex:([buttons indexOfObject:theButton] + 1)];
}
/*********************************/
- (id)getPrevButton:(id)theButton
{
    if (theButton == [buttons objectAtIndex:0]) return nil;
    else return [buttons objectAtIndex:([buttons indexOfObject:theButton] - 1)];
}

/*********************************/
/*
shifts the positions of the mSpine buttons to the right of
	the startButton and sets the start position of the next
	measure.  If the last measure is altered, stealFromPrevious is
	called to proportionally find space in earlier measures.
 */
/*********************************/
- (void)shiftButtonsFrom:(int)startButton by:(float)dist
{
    register int i;
    MSpine *nextSpine;
	float barLinePos = [[[[[system systemSpine] lastObject] spineButtons] lastObject] xPos];
	for (i = startButton; i < [buttons count]; i++) {
		[[buttons objectAtIndex:i] setXPos:[[buttons objectAtIndex:i] xPos] + dist];
	}
	[self adjustMeasure];
	[self adjustAllBeats];
	nextSpine = [system getNextMeasure:self];
	if (!nextSpine) {
		[self stealFromPrevious:dist using:barLinePos];
		[[[system systemSpine] lastObject] setBarlineTo:barLinePos];
    }
	else {
		[nextSpine adjustMeasure];
		[nextSpine setAllBeats];	
	}
}
/*********************************/
/*
if the last measure needs more space, take a proportional
	amount from all measures in the system (including the last).
	There is a problem if there is not enough room in the system
	and there is no room in the first measures either?????
 */
/*********************************/
- (void)stealFromPrevious:(float)dist using:(float)blPos
{
    register int i;
    int numMeasures = [system mInSystem];
    float distInMeasure = dist / (numMeasures - 1);
    MSpine *theSpine;
	float xPos;
	
	for (i = 0; i < numMeasures - 1; ++i) {
		theSpine = [[system systemSpine] objectAtIndex:i];
		xPos = [[[theSpine spineButtons] lastObject] xPos];
		[theSpine setBarlineTo:xPos - (distInMeasure * (float)(i+1))];
	}
//	theSpine = [[system systemSpine] lastObject];		
//	[theSpine setBarlineTo:blPos];

//	[[[theSpine spineButtons] lastObject] setXPos:blPos];
//	[theSpine adjustMeasure];
//	[theSpine setAllBeats];

}
/*********************************/
- (void)stealFromPrevious:(float)dist
{
    register int i;
    int numMeasures = [system mInSystem];
    float distInMeasure = dist / (numMeasures - 1);
 	float barLinePos = [[[[[system systemSpine] lastObject] spineButtons] lastObject] xPos];
    MSpine *theSpine;
	for (i = 0; i < [system mInSystem]; i++) {
		theSpine = [[system systemSpine] objectAtIndex:i];
		if (i == numMeasures - 1) [[[theSpine spineButtons] lastObject] setXPos:barLinePos];
		else [[[theSpine spineButtons] lastObject] shiftXPos:(-distInMeasure * (float)(i+1))];
		[theSpine adjustMeasure];
		[theSpine setAllBeats];
		[theSpine setNextMeasureStart:theSpine];
	}
//	theSpine = [[system systemSpine] lastObject];
//	[[[theSpine spineButtons] lastObject] setXPos:barLinePos];
//	[theSpine adjustMeasure];
//	[theSpine setAllBeats];

}
/*********************************/
/*
sets the start position of the next measure based calculated from
	the current Spine (passed as thisSpine).
	If the next measure is not on the system it returns. (should be in System)
 */
/*********************************/
- (void)setNextMeasureStart:(MSpine *)thisSpine
{
    MSpine *nextSpine;
    MeasureInfo *theMeasure;
    float newStart = 0.0;
    int thisMeasure = [thisSpine measureNum];
    if (thisMeasure == [system lastMeasure]) return;
    nextSpine = [system getNextMeasure:thisSpine];
    theMeasure = [[[system score] mInfoList] objectAtIndex:thisMeasure+1];
    if ([theMeasure displayTimeSig])
        newStart = [[theMeasure timeSig] width];
    if ([theMeasure displayKeySig])
        newStart += [[theMeasure keySigObj] width];
    [nextSpine setXStart:newStart + ([thisSpine xStart] + [thisSpine mWidth])];
}
/*********************************/
/*
called by the formatter to adjust the position of a single note
	so that other collisions can be calculated.
 */
/*********************************/
- (void)adjustSingleImage:(NWImage *)theImage
{
    float newX = [self getBeatPos:[theImage beatPos]] +
    [systemStaff x1];
    [theImage setx1:newX + [theImage xOffset]];
    [theImage setx2:[theImage x1]];
}
/*********************************/
- (NSMutableArray *)beats
{
    return beats;
}
/*********************************/
- (void)reinstateBeats:(NSMutableArray *)newBeats
{
	if (beats && [beats count]) {
		[beats removeAllObjects];	
	}
    beats = newBeats;
}
/*********************************/ /* NOT REALLY NEEDED */
- (int)beatType
{
    return beatType;
}
/*********************************/
- (void)setSystemStaff:(NWStaff *)theStaff
{
    systemStaff = theStaff;
}
/*********************************/
- (void)setSystem:(System *)theSystem
{
    system = theSystem;
}
/*********************************/
- (NSView *)superview
{
    return [[buttons objectAtIndex:0] superview];
}
/*********************************/
- (void)removeButtonsFromView
{
    NSEnumerator *enum1 = [buttons objectEnumerator];
    id button;
    while ((button = [enum1 nextObject])) {
        [button removeFromSuperview];
    }
}
/*********************************/
- (void)addButtonsToView:(NSView *)theView
{
    NSEnumerator *enum1 = [buttons objectEnumerator];
    id button;
	if (compressionFactor > 0) [theView addSubview:[buttons lastObject]];
	else {
		while ((button = [enum1 nextObject])) {
			[theView addSubview:button];
		}
	}
}
/*********************************/  /* REMOVE REPLACED BEATS */
- (void)setBeats:(NSMutableArray *)bList
{
    NSInteger i;
    NSInteger max = ([bList count] < [beats count] ? [bList count] : [beats count]);
    for (i = 0; i < max; i++) {
        [beats replaceObjectAtIndex:i withObject:[bList objectAtIndex:i]];
    }
}
/*********************************/
- (float)undoBeatButton:(int)beatNum :(float)newPos
{
	id button;
	float originalPos = NO_POSITION;
	if (beatNum < [buttons count]) {
		button = [buttons objectAtIndex:beatNum];
		originalPos = [button xPos];
		[button setXPos:newPos];
        [self checkStaffBreaks];
        [self adjustBeatPos:button];
		[[system score] setCursor];
	}
	return originalPos;
}
/*********************************/
- (void)linkObjects:(ScoreView *)theScore :(System *)theSystem
{
    NSEnumerator *enum1 = [buttons objectEnumerator];
    id button;
    system = theSystem;
    systemStaff = [theSystem topStaff];
    [barline linkObjects :theScore :theSystem];
    while ((button = [enum1 nextObject])) {
        [button setOrigSpine:self];
    }
}
/*********************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeBool:tSVisible forKey:@"tSVisible"];
		[aCoder encodeInt:measureNum forKey:@"measureNum"];
		[aCoder encodeInt:mUnits forKey:@"mUnits"];
		[aCoder encodeInt:numBeats forKey:@"numBeats"];
		[aCoder encodeInt:beatType forKey:@"beatType"];
		[aCoder encodeFloat:xStart forKey:@"xStart"];
		[aCoder encodeFloat:mWidth forKey:@"mWidth"];
		[aCoder encodeFloat:unitSize forKey:@"unitSize"];
		[aCoder encodeObject:beats forKey:@"beats"];
		[aCoder encodeObject:barline forKey:@"barline"];
		[aCoder encodeObject:buttons forKey:@"buttons"];
		[aCoder encodeInt:compressionFactor forKey:@"compressionFactor"];  
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ciiiifff",&tSVisible,&measureNum,&mUnits,
			&numBeats,&beatType,&xStart,&mWidth,&unitSize];
		[aCoder encodeObject:beats];
		[aCoder encodeObject:barline];
		[aCoder encodeObject:buttons];
		[aCoder encodeValuesOfObjCTypes:"i", &compressionFactor];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		tSVisible = [aDecoder decodeBoolForKey:@"tSVisible"]; 
		measureNum = [aDecoder decodeIntForKey:@"measureNum"]; 
		mUnits = [aDecoder decodeIntForKey:@"mUnits"]; 
		numBeats = [aDecoder decodeIntForKey:@"numBeats"]; 
		beatType = [aDecoder decodeIntForKey:@"beatType"]; 
		xStart = [aDecoder decodeFloatForKey:@"xStart"]; // WAS IOS_MULT
		mWidth = [aDecoder decodeFloatForKey:@"mWidth"]; // WAS IOS_MULT
		unitSize = [aDecoder decodeFloatForKey:@"unitSize"]; // WAS IOS_MULT
		beats = [aDecoder decodeObjectForKey:@"beats"] ;
		barline = [aDecoder decodeObjectForKey:@"barline"];
		buttons = [aDecoder decodeObjectForKey:@"buttons"];
		system = nil;
		systemStaff = nil;
		if (activity == OPENING_FILE && rVersion < 287) compressionFactor = 0;
		else compressionFactor = [aDecoder decodeIntForKey:@"compressionFactor"];
	}
	else {
	
		[aDecoder decodeValuesOfObjCTypes:"ciiiifff",&tSVisible,&measureNum,&mUnits,
			&numBeats,&beatType,&xStart,&mWidth,&unitSize];
		beats = [aDecoder decodeObject];
		barline = [aDecoder decodeObject];
		buttons = [aDecoder decodeObject];
		system = nil;
		systemStaff = nil;
		if (activity == OPENING_FILE && rVersion < 287) compressionFactor = 0;
		else [aDecoder decodeValueOfObjCType:"i" at:&compressionFactor];
	}
    return self;
}
/*******************************/
- (int)beatOfButton:(id)theButton
{
	return (int)[buttons indexOfObject:theButton];
}
/*********************************/
- (void)freeButtons
{
    [buttons removeAllObjects];
}
- (void)setCompressionFactor:(int)c { compressionFactor = c; }
- (int)compressionFactor { return compressionFactor; }

/*********************************/
- (void)drawGridLines:(int)gType
{
    float bCounter = 0.0;
    float y1 = [[system topStaff] topLine];
    float y2 = [[system bottomStaff] bottomLine];
    float origin = [systemStaff x1];
    NSColor *thinBlue = [NSColor colorWithCalibratedRed:0.0 green:0.3 blue:1.0 alpha:1.0];
    NSColor *thinRed = [NSColor colorWithCalibratedRed:1.0 green:0.3 blue:0.0 alpha:1.0];
    NSColor *thinGreen = [NSColor colorWithCalibratedRed:0.0 green:1.0 blue:0.3 alpha:1.0];
    if (gType == 1) {
        while (bCounter < numBeats) {
            float xPos = [self getBeatPos:bCounter];
            [thinRed set];
            [DRAWER drawThinLine:xPos + origin : y1 : xPos + origin : y2];
            bCounter += 0.5;
            xPos = [self getBeatPos:bCounter];
            [thinBlue set];
             [DRAWER drawThinLine:xPos + origin :y1 :xPos + origin :y2];
            bCounter += 0.5;
        }
    }
    else if (gType == 2) {
        while (bCounter < numBeats) {
            float xPos = [self getBeatPos:bCounter];
            [thinRed set];
            [DRAWER drawThinLine:xPos + origin : y1 : xPos + origin : y2];
            bCounter += 0.333;
            xPos = [self getBeatPos:bCounter];
            [thinGreen set];
            [DRAWER drawThinLine:xPos + origin : y1 : xPos + origin : y2];
            bCounter += 0.333;
            xPos = [self getBeatPos:bCounter];
            [DRAWER drawThinLine:xPos + origin : y1 : xPos + origin : y2];
            bCounter += 0.334;
        }
   }
}
/*********************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC MSpine\n");
#endif
    [beats removeAllObjects];
    [buttons removeAllObjects];
}
/*******************************/

@end
