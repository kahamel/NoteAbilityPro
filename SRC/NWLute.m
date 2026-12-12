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
#define LUTE_XOFFSET (pointSize * .25)
#define LUTE_YOFFSET (pointSize * .25)
#define LUTE_WIDTH (pointSize)
#define LUTE_HEIGHT (pointSize)

#define LUTE_X_OFFSET (pointSize * .14)

#define FLAG_Y_OFFSET (pointSize * .125)

/* OSX ONLY */
#ifdef _OSX_
#define LUTE_Y_OFFSET (pointSize * .25)
// was .14
#else
#define LUTE_Y_OFFSET 0.0
#endif
/*****************/
#define BASS_COL 12
#define LUTE_LOWEST 36
#define LUTE_HIGHEST 78
#define LOW_G 43
#define MAX_COLUMN 12

//static int bassCourses[NUM_BASS_COURSES] = {41, 40, 38, 36};
//static int otherCourses[LUTE_COURSES] = {67, 62, 57, 53, 48, 43};

/*******************************/

@implementation NWLute : NWImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) type = LUTE_OTHER;
    return self;
}
/*******************************/
- (void)drawImage
{
    float yPos = (type == LUTE_FLAG ? y1 + FLAG_Y_OFFSET : y1 - LUTE_Y_OFFSET);
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        if (isSelected) [DRAWER placeColouredStringAt:[NSString stringWithCString:(char *)luteChar encoding:NSMacOSRomanStringEncoding] :x1 - LUTE_X_OFFSET :yPos :[NSFont fontWithName:@"Tablature" size:pointSize*.6] :[CONTROLLER selectionColour]];
        else  [DRAWER placeColouredStringAt:[NSString stringWithCString:(char *)luteChar encoding:NSMacOSRomanStringEncoding] :x1 - LUTE_X_OFFSET :yPos :[NSFont fontWithName:@"Tablature" size:pointSize*.6] :imageColor];
    }
}
/*******************************/
- (void)setCharacter:(int)charValue
{
    switch (charValue) {
        case 0: luteChar[0] = 'a'; break;
        case 1: luteChar[0] = 'b'; break;
        case 2: luteChar[0] = 'c'; break;
        case 3: luteChar[0] = 'd'; break;
        case 4: luteChar[0] = 'e'; break;
        case 5: luteChar[0] = 'f'; break;
        case 6: luteChar[0] = 'g'; break;
        case 7: luteChar[0] = 'h'; break;
        case 8: luteChar[0] = 'i'; break;
        case 9: luteChar[0] = 'j'; break;
        case 10: luteChar[0] = 'k'; break;
        case 11: luteChar[0] = 'l'; break;
        case 12: luteChar[0] = 'a'; break;
        case 13: luteChar[0] = 65; break;	/*     /a      */
        case 14: luteChar[0] = (char)140; break;	/*   	//a      */
        case 15: luteChar[0] = (char)129; break;	/*    ///a     */
        case 20: luteChar[0] = (char)188; break;	/*  	 4  	   */
        case 21: luteChar[0] = (char)234; break;	/*   dot 8     */
        case 22: luteChar[0] = (char)167; break;	/*     8       */
        case 23: luteChar[0] = (char)235; break;	/*   dot 16    */
        case 24: luteChar[0] = (char)182; break;	/*     16      */
        case 25: luteChar[0] = (char)230; break;	/*   dot 32    */
        case 26: luteChar[0] = (char)160; break;	/*     32      */
        case 27: luteChar[0] = (char)196; break;	/*     64      */
    }
    luteChar[1] = 0;
}
/*******************************/
- (void)setTypeAndPitch:(int)row :(int)col
{
    if (col >= LUTE_FLAG_CODE) {
        type = LUTE_FLAG;
        pitch = 0;
		return;
    }
	if (row >= 0 && row <= LUTE_BASS) {
		type = LUTE_NOTE;
		pitch = [CONTROLLER getPitchOfLuteString:row fret:col];
	}
    else {
        type = LUTE_OTHER;
        pitch = 0;
    }
}
/*******************************/
- (void)setFromKeyNum:(int)keyNum
{
    int col = 0;
    int row = 0;
     if (keyNum < LUTE_LOWEST) keyNum = LUTE_LOWEST;
    else if (keyNum > LUTE_HIGHEST) keyNum = LUTE_HIGHEST;
    pitch = keyNum;
    type = LUTE_NOTE;	
	[CONTROLLER setLuteString:&row fret:&col from:keyNum];
	if (row == LUTE_BASS) [self setCharacter:col + LUTE_BASS_CODE];
    else [self setCharacter:col];
    if (row == LUTE_BASS)
        [self setSteps:(((LUTE_COURSES - 1) - row) * 2) - 1];
    else [self setSteps:((LUTE_COURSES - 1) - row) * 2];
}
/*******************************/
- (void)shiftLower
{
    int newRow, newCol;
    int row = (LUTE_COURSES-1) - (steps / 2);
    if (row < LUTE_COURSES-1) {
        newRow = row + 1;
        newCol = pitch - [CONTROLLER getLuteString:newRow];
        if (newCol >= 0 && newCol < MAX_COLUMN) {
            [self setCharacter:newCol];
            steps -= 2;
            [self adjustToStaff];
        }
    }
}
/*******************************/
- (void)shiftHigher
{
    int newRow, newCol;
    int row = (LUTE_COURSES-1) - (steps / 2);
    if (row > 0) {
        newRow = row - 1;
        newCol = pitch - [CONTROLLER getLuteString:newRow];
        if (newCol >= 0 && newCol < MAX_COLUMN) {
            [self setCharacter:newCol];
            steps += 2;
            [self adjustToStaff];
        }
    }
}
/*******************************/
- (int)luteType
{
    return type;
}
/*******************************/
- (int)lutePitch
{
    return pitch;
}
/*******************************/
- (int)keyNote
{
    return pitch;
}
/*******************************/
- (int)accidental
{
    return NATURAL;
}
/*******************************/
- (float)noteDuration
{
    return noteDuration;
}
/*******************************/
- (float)midiDuration
{
    return noteDuration;
}
/*******************************/
- (void)setNADuration:(float)theDur
{
    noteDuration = theDur;
}
/*******************************/
- (void)setChar:(char)theChar;
{
    luteChar[0] = theChar;
    luteChar[1] = 0;
    noteDuration = 0.0;
    type = LUTE_OTHER;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = y2 = pos.y;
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
    y1 = y2 = y1Pos;
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
}
/*******************************/
- (NSRect)getEraseRect
{
	NSRect theRect;
	if (type == LUTE_NOTE) 
		theRect = NSMakeRect(x1 - LUTE_XOFFSET, y1 - LUTE_YOFFSET, LUTE_WIDTH, LUTE_HEIGHT);
	else theRect = NSMakeRect(x1 - LUTE_XOFFSET, y1 - LUTE_YOFFSET, LUTE_WIDTH, LUTE_HEIGHT*2);
    return theRect;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeBytes:(const uint8_t *)&luteChar length:2 forKey:@"luteChar"];
		[aCoder encodeInt:type forKey:@"type"];
		[aCoder encodeInt:pitch forKey:@"pitch"];
		[aCoder encodeFloat:noteDuration forKey:@"noteDuration"];    
	}
	else {
		[aCoder encodeArrayOfObjCType:"c" count:2 at:&luteChar];
		[aCoder encodeValuesOfObjCTypes:"iif", &type, &pitch, &noteDuration];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
        NSUInteger length;
		int i;
		const uint8_t *data = [aDecoder decodeBytesForKey:@"luteChar" returnedLength:&length];
		for (i = 0; i < length && i < 2; ++i) luteChar[i] = data[i];
		if (activity == OPENING_FILE && rVersion <= 58) {
			type = [aDecoder decodeIntForKey:@"type"];
			pitch = [aDecoder decodeIntForKey:@"pitch"];
			noteDuration = 0.5;
		}
		else {
			type = [aDecoder decodeIntForKey:@"type"];
			pitch = [aDecoder decodeIntForKey:@"pitch"];
			noteDuration = [aDecoder decodeFloatForKey:@"noteDuration"];
		}
	}
	else {
		[aDecoder decodeArrayOfObjCType:"c" count:2 at:&luteChar];
		if (activity == OPENING_FILE && rVersion <= 58) {
			[aDecoder decodeValuesOfObjCTypes:"ii", &type, &pitch];
			noteDuration = 0.5;
		}
		else [aDecoder decodeValuesOfObjCTypes:"iif", &type, &pitch, &noteDuration];
	}
    return self;
}
/*******************************/
- (void)setType:(int)t andPitch:(int)p { type = t; pitch = p; }
 /*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setChar:luteChar[0]];
    [newObj setType:type andPitch:pitch];
    [newObj setNADuration:noteDuration];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWLute *newObj = [[NWLute allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
- (int)tuningValue { return 0; }
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWLute\n");
#endif	

}

/*******************************/
@end
