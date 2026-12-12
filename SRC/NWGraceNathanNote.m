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

/*******************************/
@implementation NWGraceNathanNote
/*******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*********************************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        switch (routineCode) {
            case N_GRACEDOUBLEWHOLENOTE: [self drawDoubleWhole]; break;
            case N_GRACEWHOLENOTE: [self drawWhole]; break;
            case N_GRACEHALFNOTE: [self drawHalf]; break;
            case N_GRACEQUARTERNOTE: [self drawQuarter]; break;
            case N_GRACEEIGHTHNOTE: [self drawEighth]; break;
            case N_GRACESIXTEENNOTE: [self drawSixteenth]; break;
            case N_GRACETHIRTYNOTE: [self drawThirtySecond]; break;
            case N_GRACESIXTYNOTE: [self drawSixtyFourth]; break;
            case N_GRACELONGNOTE: [self drawLong]; break;
        }
    }
 }
/*******************************/
- (void)halveDuration
{
	switch (routineCode) {
		case N_GRACEDOUBLEWHOLENOTE: routineCode = N_GRACEWHOLENOTE; break;
		case N_GRACEWHOLENOTE: routineCode = N_GRACEHALFNOTE; break;
		case N_GRACEHALFNOTE: routineCode = N_GRACEQUARTERNOTE; break;
		case N_GRACEQUARTERNOTE: routineCode = N_GRACEEIGHTHNOTE; break;
		case N_GRACEEIGHTHNOTE: routineCode = N_GRACESIXTEENNOTE; break;
		case N_GRACESIXTEENNOTE: routineCode = N_GRACETHIRTYNOTE; break;
		case N_GRACETHIRTYNOTE: routineCode = N_GRACESIXTYNOTE; break;
		case N_GRACELONGNOTE: routineCode = N_GRACEDOUBLEWHOLENOTE; break;
	}
	[self recalcDuration];
	if (chord) [chord setNADuration:noteDuration];		
}
/*******************************/
- (void)doubleDuration
{
	switch (routineCode) {
		case N_GRACEDOUBLEWHOLENOTE: routineCode = N_GRACELONGNOTE; break;
		case N_GRACEWHOLENOTE: routineCode = N_GRACEDOUBLEWHOLENOTE; break;
		case N_GRACEHALFNOTE: routineCode = N_GRACEWHOLENOTE; break;
		case N_GRACEQUARTERNOTE: routineCode = N_GRACEHALFNOTE; break;
		case N_GRACEEIGHTHNOTE: routineCode = N_GRACEQUARTERNOTE; break;
		case N_GRACESIXTEENNOTE: routineCode = N_GRACEEIGHTHNOTE; break;
		case N_GRACETHIRTYNOTE: routineCode = N_GRACESIXTEENNOTE; break;
		case N_GRACESIXTYNOTE: routineCode = N_GRACETHIRTYNOTE; break;
	}
	[self recalcDuration];
	if (chord) [chord setNADuration:noteDuration];		
}

/*********************************************/
- (void)drawInChord
{
}
/*********************************************/
- (void)calcValuesInMove
{
    int prevSteps;
    prevSteps = steps;
    [self calcOffsets];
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
    [self countSteps];
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1]];
    [self getExtendedEraseRect];
}
/*********************************************/
- (float)calcDefaultStem
{
    float length = pointSize;
    if (routineCode == N_GRACETHIRTYNOTE) length += STEM_ADD;
    if (routineCode == N_GRACESIXTYNOTE) length += (STEM_ADD * 2);
    return length;
}
/*********************************************/
- (int)minimumSteps
{
    int octSteps = (int)((pointSize / [staffAssoc pointSize]) * 7.0);
    if (routineCode < N_GRACETHIRTYNOTE) return octSteps;
    else if (routineCode == N_GRACETHIRTYNOTE) return octSteps + 1;
    else if (routineCode == N_GRACESIXTYNOTE) return octSteps + 2;
    else return octSteps;
}
/*******************************/
- (void)setRhythm:(int)newRhythm
{
    routineCode = newRhythm + N_GRACEWHOLENOTE;
    [self recalcDuration];
	if (chord) [chord setNADuration:noteDuration];
}
/*******************************/
- (void)recalcDuration
{
    float dur;
    if (routineCode == N_GRACELONGNOTE) dur = 8.0;
    else dur = durTable[routineCode-N_GRACEDOUBLEWHOLENOTE];
    noteDuration = durRound(dur * ((float)inTimeOf / (float)tuplet) * ((float)inTimeOf2 / (float)tuplet2) 
		* multForDots(dotted));
	if (drawsDuration) [self calculateDuration];
}
/*******************************/
- (void)calcTremoloFrom:(int)maxTrem
{
    if (maxTrem > 4) {
        tremolo = maxTrem;
        if (routineCode > N_GRACEEIGHTHNOTE) {
            if (direction == UP) tremOffset = 2;
            else tremOffset = 2;
        }
        else tremOffset = 1;
        return;
    }
    switch (routineCode) {
        case N_GRACEDOUBLEWHOLENOTE: tremolo = maxTrem; break;
        case N_GRACEWHOLENOTE: tremolo = maxTrem; break;
        case N_GRACEHALFNOTE: tremolo = maxTrem; break;
        case N_GRACEQUARTERNOTE: tremolo = maxTrem; break;
        case N_GRACEEIGHTHNOTE: tremolo = maxTrem - 1; break;
        case N_GRACESIXTEENNOTE: tremolo = maxTrem - 2;
            tremOffset = 1; break;
        case N_GRACETHIRTYNOTE: tremolo = maxTrem - 3;
            tremOffset = 2; break;
        case N_GRACESIXTYNOTE: tremolo = maxTrem - 4; tremOffset = 3; break;
        case N_GRACELONGNOTE: tremolo = maxTrem; break;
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
        case N_GRACEEIGHTHNOTE: return WasEighth;
        case N_GRACESIXTEENNOTE: return WasSixteenth;
        case N_GRACETHIRTYNOTE: return WasThirtySecond;
        case N_GRACESIXTYNOTE: return WasSixtyFourth;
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
            case N_GRACEDOUBLEWHOLENOTE:
                writeNWDWhole(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case N_GRACEWHOLENOTE:
                writeNWWhole(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case N_GRACEHALFNOTE:
                writeNWHalf(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case N_GRACEQUARTERNOTE:
                writeNWQuarter(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum,
                               WasQuarter, outStream); break;
            case N_GRACEEIGHTHNOTE:
                writeNWEighth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case N_GRACESIXTEENNOTE:
                writeNWSixteenth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
            case N_GRACETHIRTYNOTE:
                writeNWThirtySecond(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
            case N_GRACESIXTYNOTE:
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
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    return self;
}
/*******************************/
- (void)copyDataTo:newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWGraceNathanNote *newObj = [[NWGraceNathanNote allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWGraceNathanNote\n");
#endif	

}
/*******************************/
@end
