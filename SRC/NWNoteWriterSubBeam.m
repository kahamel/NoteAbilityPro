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
#import "NWNoteWriterSubBeam.h"
#import "NWNoteWriterMultiBeam.h"

/*******************************/
/*******************************/
/*******************************/
@implementation NWNoteWriterSubBeam

#define BEAM_HEIGHT ([masterBeam pointSize] / 8)
#define BEAM_DISTANCE ([masterBeam pointSize] / 5)
#define SHORT_BEAM_WIDTH ([masterBeam pointSize] / 4)
#define BEAM_ADJUSTOR 4
#define BEAMSADD ([masterBeam pointSize] / 48)
#define BEAMADD ([masterBeam pointSize] / 48)

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        x1 = x2 = y1 = y2 = 0.0;
    }
    return self;
}
/*******************************/
- (void)drawImage
{

	[self drawBeams];
}
/*******************************/
- (void)drawBeams
{
    int i;
	float x1Pos, x2Pos, y1Pos, y2Pos;
    float bHeight = [NSApp beamThickness] * [masterBeam pointSize];
    float bDistance = [NSApp beamSpacing] * [masterBeam pointSize];
	y1 = [masterBeam calcMasterIntersection:x1];
	y2 = [masterBeam calcMasterIntersection:x2];

    y1Pos = y1 - bHeight;
    y2Pos = y2 - bHeight;
	x1Pos = x1;
	x2Pos = x2;
    if (direction == UP) x1Pos -= BEAMSADD;
    if (direction == DOWN) x2Pos += BEAMADD;
	y1Pos += (bDistance *direction);
	y2Pos += (bDistance *direction);
    for (i = 1; i < numBeams; i++) {
        [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
        y1Pos += (bDistance *direction);
        y2Pos += (bDistance *direction);
    }
}
/*******************************/
/* this is needed for flipped beams - to reset the stem height */
- (float)beamHeight
{
    float bDistance = [NSApp beamSpacing] * [masterBeam pointSize];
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
    direction = [masterBeam direction];
}
/*******************************/
- (void)setMasterBeam:(NWNoteWriterMultiBeam *)mBeam
{
    masterBeam = mBeam;
}
- (void)setx1:(float)xPos { x1 = xPos; }
- (void)setx2:(float)xPos { x2 = xPos; }
- (void)sety1:(float)xPos { y1 = xPos; }
- (void)sety2:(float)xPos { y2 = xPos; }
- (float)x1 { return x1; }
- (float)x2 { return x2; }
- (float)y1 { return y1; }
- (float)y2 { return y2; }

/*******************************/
#define SB_CP_HALFWIDTH ([masterBeam pointSize] / 12.0)
#define SB_CP_WIDTH ([masterBeam pointSize] / 6.0)
- (NSRect)getControlRect1
{
    NSRect theRect = NSMakeRect(x1-SB_CP_WIDTH, y1-SB_CP_WIDTH, SB_CP_WIDTH * 2.0, SB_CP_WIDTH * 2.0);
    return theRect;
}
/*******************************/
- (NWNoteWriterMultiBeam *)masterBeam { return masterBeam; }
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
- (int)direction
{
    return direction;
}
/*******************************/
-(void)writeNWImage:(NSMutableData *)outStream	/* assumes that x1, x2, y1 and y2 have been set */
{

    short x1Pos = (short)(nWGrid(nWXCoord((int) x1)));
    short x2Pos = (short)(nWGrid(nWXCoord((int) x2)));
    short y1Pos = (short)[CONVERTER nWYCoord:(int)y1];
    short y2Pos = (short)[CONVERTER nWYCoord:(int)y2];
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
    if (x1Pos <= x2Pos) writeNWSubBeam(x1Pos, y1Pos, x2Pos, y2Pos, num, dir, outStream);
    else writeNWSubBeam(x2Pos, y2Pos, x1Pos, y1Pos, num, dir, outStream);
}
/*******************************/
- (void)nWGraceBeam:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWGrid(nWXCoord((int)x1)));
    short x2Pos = (short)(nWGrid(nWXCoord((int)x2)));
    short y1Pos = (short)[CONVERTER nWYCoord:(int)y1];
    short y2Pos = (short)[CONVERTER nWYCoord:(int)y2];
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
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:numBeams forKey:@"numBeams"];
		[aCoder encodeInt:direction forKey:@"direction"];
		[aCoder encodeFloat:x1 forKey:@"x1"];
		[aCoder encodeFloat:y1 forKey:@"y1"];
		[aCoder encodeFloat:x2 forKey:@"x2"];
		[aCoder encodeFloat:y2 forKey:@"y2"];
		[aCoder encodeFloat:deltaPos1.x forKey:@"deltaPos1.x"];
		[aCoder encodeFloat:deltaPos1.y forKey:@"deltaPos1.y"];
		[aCoder encodeFloat:deltaPos2.x forKey:@"deltaPos2.x"];
		[aCoder encodeFloat:deltaPos2.y forKey:@"deltaPos2.y"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iiffff",&numBeams,&direction,&x1,&y1,&x2,&y2];
		[aCoder encodePoint:deltaPos1];
		[aCoder encodePoint:deltaPos2];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
		numBeams = [aDecoder decodeIntForKey:@"numBeams"];
		direction = [aDecoder decodeIntForKey:@"direction"];
		x1 = [aDecoder decodeFloatForKey:@"x1"];
		y1 = [aDecoder decodeFloatForKey:@"y1"];
		x2 = [aDecoder decodeFloatForKey:@"x2"];
		y2 = [aDecoder decodeFloatForKey:@"y2"];
		deltaPos1.x = [aDecoder decodeFloatForKey:@"deltaPos1.x"];
		deltaPos1.y = [aDecoder decodeFloatForKey:@"deltaPos1.y"];
		deltaPos2.x = [aDecoder decodeFloatForKey:@"deltaPos2.x"];
		deltaPos2.y = [aDecoder decodeFloatForKey:@"deltaPos2.y"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"iiffff",&numBeams,&direction,&x1,&y1,&x2,&y2];
		deltaPos1 = [aDecoder decodePoint];
		deltaPos2 = [aDecoder decodePoint];
	}
	return self;
}
/*******************************/
- (void)setSBCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos
{
    x1 = x1Pos; y1 = y1Pos; x2 = x2Pos; y2 = y2Pos;
}
/*******************************/
 - (void)calcDeltaPosFrom:(float)x1Pos :(float)y1Pos
{
	deltaPos1.x = x1 - x1Pos;
	deltaPos1.y = y1 - y1Pos;
	deltaPos2.x = x2 - x1Pos;
	deltaPos2.y = y2 - y1Pos;
}
/*******************************/
- (void)recalcPos:(float)x1Pos :(float)y1Pos
{
	x1 = deltaPos1.x + x1Pos;
	y1 = deltaPos1.y + y1Pos;
	x2 = deltaPos2.x + x1Pos;
	y2 = deltaPos2.y + y1Pos;	
}
/*******************************/
- (void)setDeltaPos1:(NSPoint)pos { deltaPos1 = pos; }
- (void)setDeltaPos2:(NSPoint)pos { deltaPos2 = pos; }
/*******************************/
- (void)copyDataTo:(id)newObj	// no call to super...
{
    [newObj setMasterBeam:(NWBeam *)masterBeam];
    [newObj setNumBeams:numBeams];
    [newObj setBeamDirection:direction];
 	[newObj setSBCoords:x1 :y1 :x2 :y2];
	[newObj setDeltaPos1:deltaPos1];
	[newObj setDeltaPos2:deltaPos2];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterSubBeam *newObj = [[NWNoteWriterSubBeam allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNoteWriterSubBeam\n");
#endif	

}
/*******************************/
@end
