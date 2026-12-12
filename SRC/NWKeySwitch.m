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
#import "NWKeySwitch.h"

extern char guidoString[];

#define PC_XOFFSET (pointSize * .5)
#define PC_YOFFSET (pointSize * .5)
#define PC_WIDTH (pointSize)
#define PC_HEIGHT (pointSize)
#define KEYSWITCH_BASE 12

/******************************/

@implementation NWKeySwitch : NWPatchChange

/*******************************/
- (id)init
{
    if (!(self = [super init])) return nil;
	hexData[0] = 0;
	num = -1;
	return self;
}
/*******************************/
- (void)setHexDataFrom:(char *)str
{
	int base = 0;
	int octave = 0;
	if (strlen(str) >= HEXDATA_SIZE) str[HEXDATA_SIZE-1] = 0;
	strcpy((char *)hexData, str);
	if (str[0] >= '0' && str[0] <='9') {
		num = atoi(str);
	}
	else {
		if (str[0] == 'C' || str[0] == 'c') {
			if (str[1] == '#') {
				base = 1;
				octave = atoi(&str[2]);
			}
			else if (str[1] == 'b') {
				base = -1;
				octave = atoi(&str[2]);
			}
			else {
				base = 0;
				octave = atoi(&str[1]);
			}
		}
		else if (str[0] == 'D' || str[0] == 'd') {
			if (str[1] == '#') {
				base = 3;
				octave = atoi(&str[2]);
			}
			else if (str[1] == 'b') {
				base = 1;
				octave = atoi(&str[2]);
			}
			else {
				base = 2;
				octave = atoi(&str[1]);
			}
		}
		else if (str[0] == 'E' || str[0] == 'e') {
			if (str[1] == '#') {
				base = 5;
				octave = atoi(&str[2]);
			}
			else if (str[1] == 'b') {
				base = 3;
				octave = atoi(&str[2]);
			}
			else {
				base = 4;
				octave = atoi(&str[1]);
			}
		}
		else if (str[0] == 'F' || str[0] == 'f') {
			if (str[1] == '#') {
				base = 6;
				octave = atoi(&str[2]);
			}
			else if (str[1] == 'b') {
				base = 4;
				octave = atoi(&str[2]);
			}
			else {
				base = 5;
				octave = atoi(&str[1]);
			}
		}		
		else if (str[0] == 'G' || str[0] == 'g') {
			if (str[1] == '#') {
				base = 8;
				octave = atoi(&str[2]);
			}
			else if (str[1] == 'b') {
				base = 6;
				octave = atoi(&str[2]);
			}
			else {
				base = 7;
				octave = atoi(&str[1]);
			}
		}
		else if (str[0] == 'A' || str[0] == 'a') {
			if (str[1] == '#') {
				base = 10;
				octave = atoi(&str[2]);
			}
			else if (str[1] == 'b') {
				base = 8;
				octave = atoi(&str[2]);
			}
			else {
				base = 9;
				octave = atoi(&str[1]);
			}
		}
		else if (str[0] == 'B' || str[0] == 'b') {
			if (str[1] == '#') {
				base = 12;
				octave = atoi(&str[2]);
			}
			else if (str[1] == 'b') {
				base = 10;
				octave = atoi(&str[2]);
			}
			else {
				base = 11;
				octave = atoi(&str[1]);
			}
		}
		num = ((octave * SEMITONES_PER_OCTAVE) + KEYSWITCH_BASE) + base;
	}	
		
}

/*******************************/
- (void)drawImage
{
	if (num >= 0 ) {
		if (NSIntersectsRect(imageBounds,updateRect)) {    
			if ([NSGraphicsContext currentContextDrawingToScreen]) {
                [self setColor];
                if (isSelected)
                    [DRAWER PSKeySwitch:x1 :y1  :pointSize / 2.4 :num :[CONTROLLER selectionColour]];
                else [DRAWER PSKeySwitch:x1 :y1  :pointSize / 2.4 :num :[NSColor redColor]];
				[self drawCP];
			}
			else if([[CONTROLLER getPreferences] shouldPrintPatches]) {
                [[NSColor blackColor] set];
                [DRAWER PSKeySwitch:x1 :y1  :pointSize / 2.4 :num :[NSColor blackColor]];
			}
			[[NSColor blackColor] set];
		}
	}
}
/*******************************/
- (void)setColor
{
    if (isSelected) [[CONTROLLER selectionColour] set];
    else [[NSColor redColor] set];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = y2 = [staffAssoc y1] - ( pointSize * .25 );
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
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = [staffAssoc y1] - ( pointSize * .25 );
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    [stream appendFormat:@"\"#X\", \"insert\", \"keySwitch\", %d, \";\", \";\"",num];
	return YES;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
	[newObj setHexData:hexData];
}
/*******************************/
- (void)setHexData:(char *)str
{
	strcpy((char *)hexData, str);
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWKeySwitch *newObj = [[NWKeySwitch allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeBytes:(const uint8_t *)&hexData length:HEXDATA_SIZE forKey:@"hexData"];
	}
	else {
		[aCoder encodeArrayOfObjCType:"c" count:HEXDATA_SIZE at:&hexData];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    if (!(self = [super initWithCoder:aDecoder])) return nil;
	if ([CONTROLLER importFromIPad] == YES) {
		NSUInteger length;
		int i;
		const uint8_t *data = [aDecoder decodeBytesForKey:@"hexData" returnedLength:&length];
		for (i = 0; i < length && i < HEXDATA_SIZE; ++i) hexData[i] = data[i];	
	} 
	else {
		[aDecoder decodeArrayOfObjCType:"c" count:HEXDATA_SIZE at:&hexData];
	}
    return self;
}
/*******************************/
#define WIDTH_1 pointSize
#define WIDTH_2 pointSize * 1.5

- (NSRect)getEraseRect
{
	float sWidth = (num > 100 ? WIDTH_2 : WIDTH_1);
    NSRect theRect = NSMakeRect(x1 - (sWidth * .5), y1 - PC_YOFFSET, sWidth, PC_HEIGHT);
    return theRect;
}

/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWKeySwitch\n");
#endif	
    {  return; };
}
/*******************************/
/*******************************/
@end
