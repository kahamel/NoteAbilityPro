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
#import "NWNoteWriterImage.h"

/*******************************/
/*******************************/

@implementation NWNoteWriterImage : NWImage

/*******************************/
- (id)init
{
    if (!(self = [super init])) return nil;
	nwData.RoutineCode = 0;	
	return self;
}
/*******************************/
- (void)drawImage
{
}
/*******************************/
- (void)setNWData:(NoteWriterImage *)data
{
	nwData.RoutineCode = data->RoutineCode;
	nwData.DSSpecial = data->DSSpecial;
	nwData.Mouse1 = data->Mouse1;
	nwData.Mouse2 = data->Mouse2;
	nwData.Mouse3 = data->Mouse3;
}
/*******************************/
- (void)convertNWData
{
	
}
/*******************************/
- (void)reConvertNWData
{
	
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
    [score checkInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self setStaffAssoc:[score closestStaff:y1]];
    [self countSteps];
    xOffset = y1 - ([staffAssoc y1] + (steps * [staffAssoc staffSpace]));
}
/*******************************/
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x1Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setx2:(float)x2Pos
{
    x2 = x2Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y1Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    y2 = y2Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]]];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    if (!(self = [super initWithCoder:aDecoder])) return nil;
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterImage *newObj = [[NWNoteWriterImage allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (NSRect)getControlRect1
{
    NSRect theRect = NSMakeRect(x1-CP_WIDTH, y1-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
    return theRect;
}
/*******************************/
- (NSRect)getControlRect2
{
    NSRect theRect = NSMakeRect(x2-CP_WIDTH, y2-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
    return theRect;
}
/*******************************/
- (void)dealloc
{
    return;
}
/*******************************/
@end
