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
#import "NWTremoloBeam.h"

extern char guidoString[];
#define BEAMSADD ([(NWNote *)startNote pointSize] / 48)
#define BEAMADD ([(NWNote *)endNote pointSize] / 48)
#define TREMBEAM_Y_OFFSET ([(NWNote *)startNote pointSize] * .20)
#define TREMBEAM_Y_OFFSET2 ([(NWNote *)startNote pointSize] * .5)
#define TREMBEAM_X_OFFSET ([(NWNote *)startNote pointSize] * .35)
#define TREM_INCREMENT_S ([(NWNote *)startNote pointSize] * .125)
#define TREM_INCREMENT_E ([(NWNote *)endNote pointSize] * .125)

enum {NO_FEATHER = 0, FEATHER_RIGHT, FEATHER_LEFT, FEATHER_RIGHT2, FEATHER_LEFT2, FEATHER_RIGHT3, FEATHER_LEFT3};

/*******************************/

@implementation NWTremoloBeam : NWSubBeam

/*******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*******************************/
- (void)drawImage
{
	if (startNote && endNote) {
		if (startNote == endNote) { }
		else {
			direction = [startNote direction] * -1;
			if ([startNote isAWholeNote] || ![startNote stemOn]) x1 = [startNote x1];
			else x1 = [startNote stemPos];
			if ([endNote isAWholeNote] || ![endNote stemOn]) x2 = [endNote x1];
			else x2 = [endNote stemPos];
			y1 = [startNote y2];
			y2 = [endNote y2];
			y1 += TREM_INCREMENT_S * [startNote tremYOffset];
			y2 += TREM_INCREMENT_E * [endNote tremYOffset2];
			x1 += TREM_INCREMENT_S * [startNote tremStartXOffset];
			x2 += TREM_INCREMENT_E * [endNote tremEndXOffset];
			[self drawBeams];
			if (featherType) [self drawFeatherBeams];
		}
	}
}
/*******************************/
float calcYPos(float x1Pos, float midX, float x2Pos, float y1Pos, float y2Pos)
{
	float deltaX = x2Pos - x1Pos;
	float newY = y1Pos;
 	if (deltaX >= 0.0) newY =  y1Pos - (((y1Pos - y2Pos) / deltaX) * (midX - x1Pos));
	return newY;
}
	
/*******************************/
- (void)drawBeams
{
    int i;
	int numStartBeams = 1;
	int numEndBeams = 1;
	int direction1 = ([startNote y2] > [startNote y1] ? -1 : 1);
	int direction2 = ([endNote y2] > [endNote y1] ? -1 : 1);
	float x1Pos, x2Pos, y1Pos, y2Pos;
    float bHeight = [NSApp beamThickness] * [(NWNote *)startNote pointSize];
    float bDistance = [NSApp beamSpacing] * [(NWNote *)startNote pointSize];
	if (direction1 == 1) y1 -= TREMBEAM_Y_OFFSET;
	if (direction2 == 1) y2 -= TREMBEAM_Y_OFFSET;
	
	if ([startNote isBeamed]) numStartBeams = [[[startNote beam] findSubBeamWith:endNote] numBeams];
	if ([endNote isBeamed]) numEndBeams = [[[endNote beam] findSubBeamWith:endNote] numBeams];
	y1 += (bDistance * (numStartBeams + 1) * direction1);
	y2 += (bDistance * (numEndBeams + 1) * direction2);
	if (direction1 != direction2) y2 += (bDistance * (numBeams-1) * direction2);
	
	x1Pos = x1 + TREMBEAM_X_OFFSET;
	x2Pos = x2 - TREMBEAM_X_OFFSET;
	y1Pos = calcYPos(x1, x1Pos, x2, y1, y2);
	y2Pos = calcYPos(x1, x2Pos, x2, y1, y2);
    for (i = 0; i < numBeams; i++) {
       [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
        y1Pos += (bDistance *direction1);
        y2Pos += (bDistance *direction1);
    }
}
/*******************************/
- (void)drawFeatherBeams
{
	float x1Pos, x2Pos, y1Pos, y2Pos;
	float bHeight = [NSApp beamThickness] * [(NWNote *)startNote pointSize];
    float bDistance = [NSApp beamSpacing] * [(NWNote *)startNote pointSize];
	x1Pos = [startNote stemPos];
	x2Pos = [endNote stemPos];
	y1Pos = [startNote y2];
	y2Pos = [endNote y2];	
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
- (float)beamHeight
{
    float bDistance = 0.0;
	if (startNote) bDistance = [NSApp beamSpacing] * [(NWNote *)startNote pointSize];
    return bDistance * (numBeams-1);
}
/*******************************/
- (void)setEndNote:(id)eNote
{
    endNote = eNote;
}

/*******************************/
- (NSRect)getEraseRect
{
	float pSize = (startNote ? [(NWNote *)startNote pointSize] : DEFAULT_PTSIZE);
	float y1Pos = (y1 < y2 ? y1 - (pSize * .25) : y2 - (pSize * .25));
	float y2Pos = (y1 < y2 ? y2 + (pSize * .25) : y1 + (pSize * .25));	
    return NSMakeRect(x1 - (pSize * .5), y1Pos, (x2 - x1) + pSize, y2Pos - y1Pos);
}
/*******************************/
- (void)copyDataTo:(id)newObj	
{
	[super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWTremoloBeam *newObj = [[NWTremoloBeam allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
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
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNoteWriterAcc\n");
#endif	

}

/*******************************/
@end
