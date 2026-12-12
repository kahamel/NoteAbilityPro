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

/*******************************/
#import "NWAll.h"
/*******************************/

#define SINGLE_SPACE (pointSize / 8)
#define NOTEWIDTH (.3 * pointSize)
#define NOTEHALFWIDTH (.15 * pointSize)
#define WHOLENOTEWIDTH (pointSize * .4)
#define WHOLENOTEHALFWIDTH (pointSize * .2)
#define DOUBLEWHOLENOTEWIDTH (pointSize * .6)
#define DOUBLEWHOLENOTEHALFWIDTH (pointSize * .3)
#define STEM_ADD (pointSize / 8)
#define STEMWIDTH (.02  * pointSize)

extern NSArray *gColorArray;

/*******************************/
@implementation NWGraceNote

/*******************************/
- (id)init
{
    if (!(self = [super init])) return nil;
	graceNoteType = REGULAR_GRACENOTE; 
    return self;
}
/*********************************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) { 
        [self setColor];
        switch (routineCode) {
            case GRACEDOUBLEWHOLENOTE: [self drawDoubleWhole]; break;
            case GRACEWHOLENOTE: [self drawWhole]; break;
            case GRACEHALFNOTE: [self drawHalf]; break;
            case GRACEQUARTERNOTE: [self drawQuarter]; break;
            case GRACEEIGHTHNOTE: [self drawEighth]; break;
            case GRACESIXTEENNOTE: [self drawSixteenth]; break;
            case GRACETHIRTYNOTE: [self drawThirtySecond]; break;
            case GRACESIXTYNOTE: [self drawSixtyFourth]; break;
            case GRACEONETWENTYNOTE: [self drawOneTwentyEighth]; break;
        }
		if (drawsDuration) [self drawDuration];
    }
}
/*******************************/
- (void)setColor
{
	int chan;
	if (isSelected) [[CONTROLLER selectionColour] set];
	else if (isGFWDNote) {
		if (isMainGFWDNote) [(NSColor *)[gColorArray objectAtIndex:8] set];
		else [(NSColor *)[gColorArray objectAtIndex:7] set];
	}
	else if (isExtendedNote && extendedData) {
		chan = [extendedData getChannel];
		if (gColorArray) [(NSColor *)[gColorArray objectAtIndex:((chan - 1) % 8)] set];
		else [[NSColor blueColor] set];
		if (chan == 1 || chan == 4) [self drawExtendedInfo];
	}
	else [super setColor];
}
/*******************************/
- (void)halveDuration
{
	switch (routineCode) {
		case GRACEDOUBLEWHOLENOTE: routineCode = GRACEWHOLENOTE; break;
		case GRACEWHOLENOTE: routineCode = GRACEHALFNOTE; break;
		case GRACEHALFNOTE: routineCode = GRACEQUARTERNOTE; break;
		case GRACEQUARTERNOTE: routineCode = GRACEEIGHTHNOTE; break;
		case GRACEEIGHTHNOTE: routineCode = GRACESIXTEENNOTE; break;
		case GRACESIXTEENNOTE: routineCode = GRACETHIRTYNOTE; break;
		case GRACETHIRTYNOTE: routineCode = GRACESIXTYNOTE; break;
		case GRACESIXTYNOTE: routineCode = GRACEONETWENTYNOTE; break;
	}
	[self recalcDuration];
	if (chord) [chord setNADuration:noteDuration];		
}
/*******************************/
- (void)doubleDuration
{
	switch (routineCode) {
		case GRACEWHOLENOTE: routineCode = GRACEDOUBLEWHOLENOTE; break;
		case GRACEHALFNOTE: routineCode = GRACEWHOLENOTE; break;
		case GRACEQUARTERNOTE: routineCode = GRACEHALFNOTE; break;
		case GRACEEIGHTHNOTE: routineCode = GRACEQUARTERNOTE; break;
		case GRACESIXTEENNOTE: routineCode = GRACEEIGHTHNOTE; break;
		case GRACETHIRTYNOTE: routineCode = GRACESIXTEENNOTE; break;
		case GRACESIXTYNOTE: routineCode = GRACETHIRTYNOTE; break;
		case GRACEONETWENTYNOTE: routineCode = GRACESIXTYNOTE; break;
	}
	[self recalcDuration];
	if (chord) [chord setNADuration:noteDuration];		
}
/*********************************************/
- (void)drawInChord
{
    float xPos;
    [DRAWER setMusicFont:pointSize];
    [self setColor];
    if (y2 > y1) {
        if (shiftFlag == RIGHT) xPos = [chord stemPos] + NOTEHALFWIDTH;
        else xPos = [chord stemPos] - NOTEHALFWIDTH;
    }
    else {
        if (shiftFlag == LEFT) xPos = [chord stemPos] - NOTEHALFWIDTH;
        else  xPos = [chord stemPos] + NOTEHALFWIDTH;
    }
    switch(routineCode) {
        case GRACEDOUBLEWHOLENOTE:
             if ([CONTROLLER breveType] == KEITH_BREVE) {
                 [DRAWER placeMusicCharCodeAt:CG_DOUBLEWHOLENOTE : 1 : xPos - DOUBLEWHOLENOTEHALFWIDTH : y1 : pointSize];
             }
             else [DRAWER PSDrawBreve:x1 :y1 :pointSize];
             break;
         case GRACEWHOLENOTE:
             [DRAWER placeMusicCharCodeAt:CG_WHOLENOTE : 1 : xPos - WHOLENOTEHALFWIDTH : y1 : pointSize];break;
         case GRACEHALFNOTE:
             [DRAWER placeMusicCharCodeAt:CG_HALFHEAD : 1 : xPos - NOTEHALFWIDTH : y1 : pointSize]; break;
         default: [self drawHead:xPos :y1];
    }
    [self addAccidental];
    [self drawLedgers];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (drawsDuration) [self drawDuration];
    [self drawCP];
}
/*********************************************/
- (void)calcValuesInMove
{
    int prevSteps;
    prevSteps = steps;
    [self calcOffsets];
    [self countSteps];
    if (steps != prevSteps) {
        accidental = NOACC;
        [self calcAccidental:[[[score mInfoList] objectAtIndex:measureNum]
                        keySigOn:[staffAssoc gStaffNum]]];
        [self calcKeyNote:[[[score mInfoList] objectAtIndex:measureNum]
                        keySigOn:[staffAssoc gStaffNum]]];
    }
}
/*******************************/
- (void)calcOffsets
{
    [score checkGraceInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:measureNum] adjustGracePos:self];	
    if (chord) {
        [chord offsetAllNotesTo:xOffset];
        [chord setBeatPos:beatPos];
        if (selectedCP != SELECT_SECOND) {
			if (chord) [chord adjustFromNote];
			if (![score howardLock]) {
				if (!isBeamed) [chord setDefaultStem];
				else [beam resetStems];
			}
        }
    }
	if (drawsDuration) [self calculateDuration];
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1]];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif	
	if (drawsDuration) [self calculateDuration];	
    [self getExtendedEraseRect];
}
/*********************************************/
- (float)calcDefaultStem
{
    float length = pointSize;
    if (routineCode == GRACETHIRTYNOTE) length += STEM_ADD;
    if (routineCode == GRACESIXTYNOTE) length += (STEM_ADD * 2);
    if (routineCode == GRACEONETWENTYNOTE) length += (STEM_ADD * 3);
    return length;
}

/*********************************************/
- (int)minimumSteps
{
    int octSteps = (int)((pointSize / [staffAssoc pointSize]) * 7.0);
    if (routineCode < GRACETHIRTYNOTE) return octSteps;
    else if (routineCode == GRACETHIRTYNOTE) return octSteps + 1;
    else if (routineCode == GRACESIXTYNOTE) return octSteps + 2;
    else if (routineCode == GRACEONETWENTYNOTE) return octSteps + 3;
    else return octSteps;
}
/*******************************/
- (void)setRhythm:(int)newRhythm
{
    routineCode = newRhythm + GRACEWHOLENOTE;
    [self recalcDuration];
    if (chord) [chord setNADuration:noteDuration];
}
/*******************************/
- (void)recalcDuration
{
    noteDuration = durRound(durTable[routineCode-GRACEDOUBLEWHOLENOTE] * 
		((float)inTimeOf / (float)tuplet) * ((float)inTimeOf2 / (float)tuplet2) * multForDots(dotted));
	if (drawsDuration) [self calculateDuration];
}
/*******************************/
- (void)calcTremoloFrom:(int)maxTrem
{
    if (maxTrem > 4) {
        tremolo = maxTrem;
        if (routineCode < GRACEEIGHTHNOTE) {
            if (direction == UP) tremOffset = 1;
            else tremOffset = 1;
        }
        else tremOffset = 0;
        return;
    }
    switch (routineCode) {
        case GRACEDOUBLEWHOLENOTE: tremolo = maxTrem; break;
        case GRACEWHOLENOTE: tremolo = maxTrem; break;
        case GRACEHALFNOTE: tremolo = maxTrem; break;
        case GRACEQUARTERNOTE: tremolo = maxTrem; break;
        case GRACEEIGHTHNOTE: tremolo = maxTrem - 1; break;
        case GRACESIXTEENNOTE: tremolo = maxTrem - 2;
            tremOffset = 1; break;
        case GRACETHIRTYNOTE: tremolo = maxTrem - 3;
            tremOffset = 2; break;
        case GRACESIXTYNOTE: tremolo = 0; tremOffset = 0; break;
        case GRACEONETWENTYNOTE: tremolo = 0; tremOffset = 0; break;
    }
    if (tremolo < 0) tremolo = 0;
}
/*********************************************/
- (void)writeNWInChord:(NSMutableData *)outStream
{
    float saveY2 = y2;
    y2 = y1;
    [self writeNWImage:outStream];
    y2 = saveY2;
}
/**************************************/
- (int)nWOrigNoteType
{
    switch (routineCode) {
        case GRACEEIGHTHNOTE: return WasEighth;
        case GRACESIXTEENNOTE: return WasSixteenth;
        case GRACETHIRTYNOTE: return WasThirtySecond;
        case GRACESIXTYNOTE: return WasSixtyFourth;
    }
    return WasQuarter;
}
/**************************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short y1Pos = (short)(nWGrid([CONVERTER nWYCoord:(int)y1]));
    short x1Pos = (short)(nWGrid(nWXCoord((int)x1)));
    short y2Pos = (short)(nWGrid([CONVERTER nWYCoord:(int)y2]));
    short aType = (short)[self calcNWAcc];
    short aPos = (short)[self calcNWAccPos];
    short sNum = [[score findPageOfMeasure:measureNum]
                countStavesTo:staffAssoc];
    char dot;
    if (dotted) dot = NWTRUE; else dot = NWFALSE;
    if (drawsTuplet && tupletImage) [tupletImage writeNWImage:outStream];
    if (isBeamed) {
        writeNWGBNote(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
        if (isFirstNote && beam) [beam writeNWGBeam:outStream];
        return;
    }
    else {
        switch (routineCode) {
            case GRACEDOUBLEWHOLENOTE:
                writeNWDWhole(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case GRACEWHOLENOTE:
                writeNWWhole(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case GRACEHALFNOTE:
                writeNWHalf(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case GRACEQUARTERNOTE:
                writeNWQuarter(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum,
                               WasQuarter, outStream); break;
            case GRACEEIGHTHNOTE:
                writeNWEighth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case GRACESIXTEENNOTE:
                writeNWSixteenth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
            case GRACETHIRTYNOTE:
                writeNWThirtySecond(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
            case GRACESIXTYNOTE:
                writeNWSixtyFourth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
        }
    }
    if (startsTie && (tiedTo != nil)) {
        [self nWTie:outStream];
    }
    if (endsTie && (beatPos == 0.0) &&
        [[score page] firstInSystem:measureNum]) {
        [self nWShortTie:outStream];
    }
    if (hasArticulation && articulation) [articulation writeNWImage:outStream];
}
/*******************************/
- (void)restrainMove:(NSPoint *)newPos
{
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:graceNoteType forKey:@"graceNoteType"];
	}
	else {
		[aCoder encodeValueOfObjCType:"i" at:&graceNoteType];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	int temp1;
	float temp2, temp3;
    int activity = [CONTROLLER activity];
	int rVersion = [CONTROLLER readVersion];
    if (!(self = [super initWithCoder:aDecoder])) return nil;
	if ([CONTROLLER importFromIPad] == YES) {
		if (activity == OPENING_FILE && rVersion < 273) graceNoteType = REGULAR_GRACENOTE;
		else     graceNoteType = [aDecoder decodeIntForKey:@"graceNoteType"];
		if (activity == OPENING_FILE && rVersion < 275) {
			if (graceNoteType == DURATION_GRACENOTE || graceNoteType == NOSTEM_DURATION_GRACENOTE) drawsDuration = YES;
		}
		if (activity == OPENING_FILE && rVersion == 275) {
			if (graceNoteType == DURATION_GRACENOTE || graceNoteType == NOSTEM_DURATION_GRACENOTE) drawsDuration = YES;
			measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
			xBarEnd = [aDecoder decodeFloatForKey:@"xBarEnd"];
			yBarEnd = [aDecoder decodeFloatForKey:@"yBarEnd"];
		}
	}
	else {
		if (activity == OPENING_FILE && rVersion < 273) graceNoteType = REGULAR_GRACENOTE;
		else [aDecoder decodeValueOfObjCType:"i" at:&graceNoteType];
		if (activity == OPENING_FILE && rVersion < 275) {
			if (graceNoteType == DURATION_GRACENOTE || graceNoteType == NOSTEM_DURATION_GRACENOTE) drawsDuration = YES;
		}
		if (activity == OPENING_FILE && rVersion == 275) {
			if (graceNoteType == DURATION_GRACENOTE || graceNoteType == NOSTEM_DURATION_GRACENOTE) drawsDuration = YES;
			[aDecoder decodeValuesOfObjCTypes:"iff", &temp1, &temp2, &temp3];
			measureNum2 = temp1;
			xBarEnd = temp2;
			yBarEnd = temp3;
		}
	}
    return self;
}
/*******************************/
- (void)copyDataTo:newObj
{
    [super copyDataTo:newObj];
//	[newObj setGraceNoteType:graceNoteType];
//	[newObj setXBarEnd:xBarEnd];
//	[newObj setYBarEnd:yBarEnd];
//	[newObj setMeasureNum2:measureNum2];
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	[super linkObjects:theScore];
	[self getExtendedEraseRect];
}
/*******************************/
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWGraceNote *newObj = [[NWGraceNote allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)setGraceNoteType:(int)newType 
{ 
	graceNoteType = newType;
	switch (graceNoteType) {
		case REGULAR_GRACENOTE:
			stemOn = YES;
			drawsDuration = NO;
			break;
		case DURATION_GRACENOTE:
			stemOn = YES;
			drawsDuration = YES;
			break;
		case NOSTEM_GRACENOTE:
			stemOn = NO;
			drawsDuration = NO;
			break;
		case NOSTEM_DURATION_GRACENOTE:
			stemOn = NO;
			drawsDuration = YES;
			break;
		default:
			stemOn = YES;
			drawsDuration = NO;
			break;
	}
	if (newType == DURATION_GRACENOTE || newType == NOSTEM_DURATION_GRACENOTE) [self calculateDuration];
}
/*******************************/
- (int)graceNoteType { return graceNoteType; }
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
	// DO NOT INCLUDE GRACE NOTES FOR NOW....
}
/*******************************
- (NSRect)getEraseRect
{
	float leftEdge, rightEdge, topEdge, bottomEdge;
    NSRect theRect = [super getEraseRect];
	System *system1;
	System *system2;
	if (drawsDuration) {
		system1 = [score findSystemFromMeasure:measureNum];
		system2 = [score findSystemFromMeasure:measureNum2];
		if (system1 == system2) {		
			if (xBarEnd - theRect.origin.x > pointSize)theRect.size.width = xBarEnd - theRect.origin.x;
		}	
		else if ([score findPageOfSystem:system1] == [score findPageOfSystem:system2]) {
			leftEdge = [system2 leftEdge];
			rightEdge = [system1 rightEdge];
			topEdge = NSMaxY(theRect) + (pointSize * .5);
			bottomEdge = yBarEnd - (pointSize * .5);
			theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
		}
		else {
			leftEdge = [system2 leftEdge];
			rightEdge = [system1 rightEdge];
			topEdge =  [[score topStaffOnThisPage] y1] + EXTRA_SPACE_AT_TOP;
			bottomEdge = 0.0;
			theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
		}
	}
	return NSInsetRect(theRect, pointSize*-.25, pointSize * -.25);	
}
******************************/
- (float)durationFromGraceNote
{
	switch (routineCode) {
		case GRACEDOUBLEWHOLENOTE: return 8.0;
		case GRACEWHOLENOTE: return 4.0;
		case GRACEHALFNOTE: return 2.0;
		case GRACEQUARTERNOTE: return 1.0;
		case GRACEEIGHTHNOTE: return 0.5;
		case GRACESIXTEENNOTE: return 0.25;
		case GRACETHIRTYNOTE: return 0.125;
		case GRACESIXTYNOTE: return 0.0625;
		case GRACEONETWENTYNOTE: return 0.03125;
		default: return 1.0;
	}
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWGraceNote\n");
#endif	
    {  return; };
}
/*******************************/
@end
