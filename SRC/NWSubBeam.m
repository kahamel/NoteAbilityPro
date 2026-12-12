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
/*******************************/
/*******************************/
/*******************************/
@implementation NWSubBeam

#define BEAM_HEIGHT ([(NWBeam *)masterBeam pointSize] / 8)
#define BEAM_DISTANCE ([(NWBeam *)masterBeam pointSize] / 5)
#define SHORT_BEAM_WIDTH ([(NWBeam *)masterBeam pointSize] / 4)
#define BEAM_ADJUSTOR 4
#define BEAMSADD ([(NWNote *)startNote pointSize] / 48)
#define BEAMADD ([(NWNote *)endNote pointSize] / 48)

enum {NO_FEATHER = 0, FEATHER_RIGHT, FEATHER_LEFT, FEATHER_RIGHT2, FEATHER_LEFT2, FEATHER_RIGHT3, FEATHER_LEFT3};
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        x1 = x2 = y1 = y2 = 0.0;
        shortBeamDirection = SB_LEFT;
        featherType = NO_FEATHER;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    if (startNote && endNote) {
        if (startNote == endNote) [self drawShortBeam];
        else {
            x1 = [startNote stemPos];
            x2 = [endNote stemPos];
            y1 = [masterBeam calcMasterIntersection:startNote with:self];
            y2 = [masterBeam calcMasterIntersection:endNote with:self];
            [self drawBeams];
			if (featherType) [self drawFeatherBeams];
        }
    }
}
/*******************************/
- (BOOL)isShortBeam
{
	if (startNote == endNote) return YES;
	else return NO;
}
/*******************************/
- (void)clearFeatherBeams
{
	featherType = NO_FEATHER; 
}
/*******************************/
- (void)setFeatherType:(int)fType
{
	featherType = fType;
}
- (int)featherType { return featherType; }
/*******************************/
- (void)drawFeatherBeams
{
	float x1Pos, x2Pos, y1Pos, y2Pos;
	float bHeight = [NSApp beamThickness] * [(NWBeam *)masterBeam pointSize];
    float bDistance = [NSApp beamSpacing] * [(NWBeam *)masterBeam pointSize];
	x1Pos = [startNote stemPos];
	x2Pos = [endNote stemPos];
	y1Pos = [masterBeam calcMasterIntersection:startNote with:self];
	y2Pos = [masterBeam calcMasterIntersection:endNote with:self];
    y1Pos -= bHeight;
    y2Pos -= bHeight;
    if ([startNote direction] == UP) x1Pos -= BEAMSADD;
    if ([endNote direction] == DOWN) x2Pos += BEAMADD;
	switch (featherType) {
        case FEATHER_RIGHT:
            y1Pos += ((numBeams - 1) * (bDistance *direction));
            y2Pos += (numBeams * (bDistance *direction));
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            break;
        case FEATHER_LEFT:
            y2Pos += ((numBeams - 1) * (bDistance *direction));
            y1Pos += (numBeams * (bDistance *direction));
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            break;
        case FEATHER_RIGHT2:
            y1Pos += ((numBeams - 1) * (bDistance *direction));
            y2Pos += (numBeams * (bDistance *direction));
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            y2Pos += (bDistance *direction);
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            break;
        case FEATHER_LEFT2:
            y2Pos += ((numBeams - 1) * (bDistance *direction));
            y1Pos += (numBeams * (bDistance *direction));
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            y1Pos += (bDistance *direction);
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            break;
        case FEATHER_RIGHT3:
            y1Pos += ((numBeams - 1) * (bDistance *direction));
            y2Pos += (numBeams * (bDistance *direction));
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            y2Pos += (bDistance *direction);
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            y2Pos += (bDistance *direction);
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            break;
        case FEATHER_LEFT3:
            y2Pos += ((numBeams - 1) * (bDistance *direction));
            y1Pos += (numBeams * (bDistance *direction));
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            y1Pos += (bDistance *direction);
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            y1Pos += (bDistance *direction);
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
            break;
    }

}
/*******************************/
- (void)drawShortBeam
{
    if(shortBeamDirection == SB_RIGHT) {
        x1 = [startNote stemPos];
		y1 = [masterBeam calcIntersection:startNote];
        x2 = x1 + SHORT_BEAM_WIDTH;
		y2 = [masterBeam calcShortBeamY:x1 :x2 :y1];
    }
    else {
        
        x1 = [startNote stemPos];
        y1 = [masterBeam calcIntersection:startNote];
        x2 = x1 - SHORT_BEAM_WIDTH;
		y2 = [masterBeam calcShortBeamY:x1 :x2 :y1];
    }
    [self drawBeams];
}
/*******************************/
#define END_STEMWIDTH ([endNote pointSize] *.02)
/*******************************/
- (void)checkEndBeamDraw
{
/*    float distance = [self beamHeight] * direction;
    if ([startNote direction] != [endNote direction]) {
        [DRAWER drawRLineWithWidth:[endNote stemPos], [endNote y2], 0.0, distance, END_STEMWIDTH);
    }
*/
}
/*******************************/
/*
	try drawing from the middle of the stem and adjusting up or down
 */
/*******************************/
- (void)drawBeams
{
    int i;
    float bHeight = [NSApp beamThickness] * [(NWBeam *)masterBeam pointSize];
    float bDistance = [NSApp beamSpacing] * [(NWBeam *)masterBeam pointSize];
    y1 -= bHeight;
    y2 -= bHeight;
    if ([startNote direction] == UP) x1 -= BEAMSADD;
    if ([endNote direction] == DOWN) x2 += BEAMADD;
    for (i = 0; i < numBeams; i++) {
        [DRAWER PSDrawBeam:x1 :y1 :x2 :y2 :bHeight];
        y1 += (bDistance *direction);
        y2 += (bDistance *direction);
    }
}
/*******************************/
/* this is needed for flipped beams - to reset the stem height */
- (float)beamHeight
{
    float bDistance = [NSApp beamSpacing] * [(NWBeam *)masterBeam pointSize];
    return bDistance * (numBeams-1);
}
/*******************************/
- (void)setBeamDirection:(int)dir
{
    direction = dir;
}
/*******************************/
- (void)calcDirection
{
    direction = [startNote direction] * -1;
}
/*******************************/
- (void)setMasterBeam:(NWBeam *)mBeam
{
    masterBeam = mBeam;
}
/*******************************/
- (NWBeam *)masterBeam { return masterBeam; }
/*******************************/
- (void)setStartNote:(id)sNote
{
    startNote = sNote;
}
/*******************************/
- (void)setEndNote:(id)eNote
{
    endNote = eNote;
    if (startNote == endNote) {
        if (startNote == [masterBeam startNote]) shortBeamDirection = SB_RIGHT;
		else shortBeamDirection = [masterBeam decideOnShortBeamDirectionFor:eNote];
//        else if (startNote != [masterBeam endNote] &&
//                 (fmod([startNote beatPos], 0.5) == 0.0)) shortBeamDirection = SB_RIGHT;
//        else shortBeamDirection = SB_LEFT;
    }
}
/*******************************/
- (void)setNumBeams:(int)nBeams
{
    numBeams = nBeams;
}
/*******************************/
- (int)numBeams
{
    return numBeams;
}
/*******************************/
- (id)startNote
{
    return startNote;
}
/*******************************/
- (id)endNote
{
    return endNote;
}
/*******************************/
- (int)direction
{
    return direction;
}
/*******************************/
- (void)setShortBeamDirection:(int)bDir
{
    shortBeamDirection = bDir;
}
/*******************************/
- (int)shortBeamDirection
{
    return shortBeamDirection;
}
/*******************************/
#define NW_SHORTBEAM_WIDTH 8
- (void)writeNWImage:(NSMutableData *)outStream	/* assumes that x1, x2, y1 and y2 have been set */
{

    short x1Pos = (short)(nWGrid(nWXCoord((int)[startNote x1])));
    short x2Pos = (short)(nWGrid(nWXCoord((int)[endNote x1])));
    short y1Pos = (short)[CONVERTER nWYCoord:(int)[startNote y2]];
    short y2Pos = (short)[CONVERTER nWYCoord:(int)[endNote y2]];
    short dir = (direction == DOWN ? NWBEAM_DRAWS_DOWN : NWBEAM_DRAWS_UP);
    short num = (short)numBeams;
    if (dir == NWBEAM_DRAWS_DOWN) {
        x1Pos += NWBEAM_OFFSET;
        x2Pos += NWBEAM_OFFSET;
    }
    else {
        x1Pos -= NWBEAM_OFFSET;
        x2Pos -= NWBEAM_OFFSET;
    }
    if (startNote == endNote) {
        if(shortBeamDirection == SB_RIGHT) {
            x2Pos += NW_SHORTBEAM_WIDTH;
            y2Pos = (short)[CONVERTER nWYCoord:(int)y2];
        }
        else {
            x2Pos -= NW_SHORTBEAM_WIDTH;
            y2Pos = (short)[CONVERTER nWYCoord:(int)y2];
        }
    }
    if (x1Pos <= x2Pos) writeNWSubBeam(x1Pos, y1Pos, x2Pos, y2Pos, num, dir, outStream);
    else writeNWSubBeam(x2Pos, y2Pos, x1Pos, y1Pos, num, dir, outStream);
}
/*******************************/
- (void)nWGraceBeam:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWGrid(nWXCoord((int)[startNote x1])));
    short x2Pos = (short)(nWGrid(nWXCoord((int)[endNote x1])));
    short y1Pos = (short)[CONVERTER nWYCoord:(int)[startNote y2]];
    short y2Pos = (short)[CONVERTER nWYCoord:(int)[endNote y2]];
    short dir = (direction == DOWN ? NWBEAM_DRAWS_DOWN : NWBEAM_DRAWS_UP);
    if (dir == NWBEAM_DRAWS_DOWN) {
        x1Pos += NWBEAM_OFFSET;
        x2Pos += NWBEAM_OFFSET;
    }
    else {
        x1Pos -= NWBEAM_OFFSET;
        x2Pos -= NWBEAM_OFFSET;
    }
    if (x1Pos <= x2Pos)
        writeNWGraceBeam(x1Pos, y1Pos, x2Pos, y2Pos, numBeams, dir, outStream);
    else writeNWGraceBeam(x2Pos, y2Pos, x1Pos, y1Pos, numBeams, dir, outStream);
}
/*******************************/
- (void)findStartEndNotesFrom:(NSMutableArray *)pasteList
{
    id image, cImage;
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    BOOL foundStart = NO;
    BOOL foundEnd = NO;
    while ((image = [enum1 nextObject])) {
        if ([image imageID] == saveStartNote) {
            startNote = image;
            foundStart = YES;
        }
        if ([image imageID] == saveEndNote) {
            endNote = image;
            foundEnd = YES;
        }
        if (isAChord([image routineCode])) {            
            enum2 = [[image noteList] objectEnumerator];
            while ((cImage = [enum2 nextObject])) {
                 if ([cImage imageID] == saveStartNote) {
                    startNote = image;
                    foundStart = YES;
                }
                if ([cImage imageID] == saveEndNote) {
                    endNote = image;
                    foundEnd = YES;
                }
            }
        }

        if (foundStart && foundEnd) break;
    }
    if (!startNote) {
        startNote = [pasteList lastObject];
        endNote = [pasteList lastObject];
    }
    else if (!endNote) endNote = [pasteList lastObject];
}
/*******************************/
- (void)findStartEndNotesFrom:(NSMutableArray *)pasteList andScore:(ScoreView *)theScore
{
    id image, cImage;
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    BOOL foundStart = NO;
    BOOL foundEnd = NO;
    while ((image = [enum1 nextObject])) {
        if ([image score] == theScore) {
            if ([image imageID] == saveStartNote) {
                startNote = image;
                foundStart = YES;
            }
            if ([image imageID] == saveEndNote) {
                endNote = image;
                foundEnd = YES;
            }
            if (isAChord([image routineCode])) {
                enum2 = [[image noteList] objectEnumerator];
                while ((cImage = [enum2 nextObject])) {
                     if ([cImage imageID] == saveStartNote) {
                        startNote = image;
                        foundStart = YES;
                    }
                    if ([cImage imageID] == saveEndNote) {
                        endNote = image;
                        foundEnd = YES;
                    }
                }
            }
        }
        if (foundStart && foundEnd) break;
    }
    if (!startNote) {
        startNote = nil;
        endNote = nil;
    }
    else if (!endNote) {
        endNote = startNote;
    }
}
/*******************************/
- (void)findStartEndNotes
{
    startNote = [[masterBeam score] findNoteImageWithID:saveStartNote];
    endNote = [[masterBeam score] findNoteImageWithID:saveEndNote];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    saveStartNote = [startNote imageID];
    saveEndNote = [endNote imageID];
    if ([CONTROLLER activity] == COPYING ||
        [CONTROLLER activity] == EXTRACTING) {
        if (isAChord([startNote routineCode]))
            saveStartNote = [[[startNote noteList] objectAtIndex:0] imageID];
        if (isAChord([endNote routineCode]))
            saveEndNote = [[[endNote noteList] objectAtIndex:0] imageID];
    }
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:numBeams forKey:@"numBeams"];
		[aCoder encodeInt:direction forKey:@"direction"];
		[aCoder encodeInt:saveStartNote forKey:@"saveStartNote"];
		[aCoder encodeInt:saveEndNote forKey:@"saveEndNote"];
		[aCoder encodeInt:shortBeamDirection forKey:@"shortBeamDirection"];
		[aCoder encodeFloat:x1 forKey:@"x1"];
		[aCoder encodeFloat:y1 forKey:@"y1"];
		[aCoder encodeFloat:x2 forKey:@"x2"];
		[aCoder encodeFloat:y2 forKey:@"y2"];
		[aCoder encodeInt:featherType forKey:@"featherType"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iiiiiffff",&numBeams,&direction,&saveStartNote,
			&saveEndNote,&shortBeamDirection,&x1,&y1,&x2,&y2];
		[aCoder encodeValueOfObjCType:"i" at:&featherType];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		numBeams = [aDecoder decodeIntForKey:@"numBeams"];
		direction = [aDecoder decodeIntForKey:@"direction"];
		saveStartNote = [aDecoder decodeIntForKey:@"saveStartNote"];
		saveEndNote = [aDecoder decodeIntForKey:@"saveEndNote"];
		shortBeamDirection = [aDecoder decodeIntForKey:@"shortBeamDirection"];
		x1 = [aDecoder decodeFloatForKey:@"x1"];
		y1 = [aDecoder decodeFloatForKey:@"y1"];
		x2 = [aDecoder decodeFloatForKey:@"x2"];
		y2 = [aDecoder decodeFloatForKey:@"y2"];
		if (activity == OPENING_FILE && rVersion < 240) featherType = NO_FEATHER;
		else featherType = [aDecoder decodeIntForKey:@"featherType"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"iiiiiffff",&numBeams,&direction,&saveStartNote,
			&saveEndNote,&shortBeamDirection,&x1,&y1,&x2,&y2];
		if (activity == OPENING_FILE && rVersion < 240) featherType = NO_FEATHER;
		else [aDecoder decodeValueOfObjCType:"i" at:&featherType];
	}
	return self;
}
/*******************************/
- (void)setSaveNotes:(int)sN :(int)eN { saveStartNote = sN; saveEndNote = eN; }
/*******************************/
- (void)setSBCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos
{
    x1 = x1Pos; y1 = y1Pos; x2 = x2Pos; y2 = y2Pos;
}
/*******************************/
- (void)copyDataTo:(id)newObj	// no call to super...
{
    [newObj setStartNote:startNote];
    [newObj setEndNote:endNote];
    [newObj setMasterBeam:masterBeam];
    [newObj setNumBeams:numBeams];
    [newObj setBeamDirection:direction];
    [newObj setSaveNotes:saveStartNote :saveEndNote];
    [newObj setShortBeamDirection:shortBeamDirection];
    [newObj setSBCoords:x1 :y1 :x2 :y2];
	[newObj setFeatherType:featherType];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWSubBeam *newObj = [[NWSubBeam allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWSubBeam\n");
#endif	

}
/*******************************/
@end
