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
#define TAB_XOFFSET (pointSize * .5)
#define TAB_YOFFSET (pointSize * .35)
#define TAB_WIDTH (pointSize * 1.5)
#define TAB_HEIGHT (pointSize)
//#define TAB_X (pointSize * .6)
//#define TAB_Y (pointSize * .15)
#define TAB_X (pointSize * .5)
#define TAB_Y (pointSize * .20)
#define TAB_XERASE (pointSize * .55)
#define TAB_X2ERASE (pointSize * .56)
#define TAB_YERASE (pointSize * .15)
#define TAB_WIDTHERASE (pointSize * .37)
#define TAB_HEIGHTERASE (pointSize * .4)
#define TAB_LINE_OFFSET (pointSize * .18)
#define TAB_WIDTH2ERASE (pointSize * .7)
#define TAB_WIDTH3ERASE (pointSize * 1.0)
/*******************************/
/*******************************/
/*******************************/

@implementation NWTab : NWImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        xOffset = 0.0;
        tabType = TAB_NORMAL;
        relDur = NEW_DEF_RELDUR;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    float yPos = y1;
    float xPos = x1;
    NSRect eraseRect;
    NSFont *font = [CONTROLLER tablatureFont];
    pointSize = [font pointSize] * 2;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        if (tabType == TAB_ABOVE) yPos += TAB_LINE_OFFSET;
        if (!strcmp((char *)tabChar, "6+") ||
            !strcmp((char *)tabChar, "10") ||
            !strcmp((char *)tabChar, "11") ||
            !strcmp((char *)tabChar, "12") ||
            !strcmp((char *)tabChar, "13") ||
            !strcmp((char *)tabChar, "14") ||
            !strcmp((char *)tabChar, "15") ||
            !strcmp((char *)tabChar, "16") ||
            !strcmp((char *)tabChar, "17") ||
            !strcmp((char *)tabChar, "18") ||
            !strcmp((char *)tabChar, "19") ||
            !strcmp((char *)tabChar, "20") ||
            !strcmp((char *)tabChar, "21") ||
            !strcmp((char *)tabChar, "22") ||
			!strcmp((char *)tabChar, "23") ||
			!strcmp((char *)tabChar, "24")) xPos -= (pointSize * .13);
        else if (!strcmp((char *)tabChar, "13+")) xPos -= (pointSize * .19);
        [self setColor];
        if (tabType == TAB_GAP) {
            if (!strcmp((char *)tabChar, "6+") ||
                !strcmp((char *)tabChar, "10") ||
                !strcmp((char *)tabChar, "11") ||
                !strcmp((char *)tabChar, "12") ||
                !strcmp((char *)tabChar, "13") ||
                !strcmp((char *)tabChar, "14") ||
                !strcmp((char *)tabChar, "15") ||
                !strcmp((char *)tabChar, "16") ||
				!strcmp((char *)tabChar, "17") ||
				!strcmp((char *)tabChar, "18") ||
				!strcmp((char *)tabChar, "19") ||
				!strcmp((char *)tabChar, "20") ||
				!strcmp((char *)tabChar, "21") ||
				!strcmp((char *)tabChar, "22") ||
				!strcmp((char *)tabChar, "23") ||
				!strcmp((char *)tabChar, "24")) {
                eraseRect = NSMakeRect(xPos - TAB_X2ERASE + xOffset, yPos - TAB_YERASE, TAB_WIDTH2ERASE, TAB_HEIGHTERASE);
            }
            else if (!strcmp((char *)tabChar, "13+"))
                eraseRect = NSMakeRect(xPos - TAB_X2ERASE + xOffset, yPos - TAB_YERASE, TAB_WIDTH3ERASE, TAB_HEIGHTERASE);

           else {	
                eraseRect = NSMakeRect(xPos - TAB_XERASE + xOffset, yPos - TAB_YERASE, TAB_WIDTHERASE, TAB_HEIGHTERASE);
            }
            NSEraseRect(eraseRect);
        }
        if (isSelected) {
            [DRAWER placeColouredCharAt:(char *)tabChar : xPos - TAB_X + xOffset : yPos - TAB_Y : font : [CONTROLLER selectionColour]];
        }
        else {
            [DRAWER placeColouredCharAt:(char *)tabChar : xPos - TAB_X + xOffset : yPos - TAB_Y : font : imageColor];
        }
    }
}
/*******************************/
- (int)keyNote
{
    return pitch;
}
/*******************************/
- (int)lutePitch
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
- (void)addDuration:(float)newDur
{
    noteDuration += newDur;
}
/*******************************/
- (void)setNADuration:(float)theDur
{
    noteDuration = theDur;
}
/*******************************/
- (void)setTabChar:(const char *)str
{
    strcpy((char *)tabChar, str);
}
/*******************************/
- (int)tabType
{
    return tabType;
}
/*******************************/
- (void)setTabType:(int)type
{
    tabType = type;
}
/*******************************/
- (void)passChar:(char *)passTab
{
    register int i;
    for (i = 0; i < 4; i++) tabChar[i] = passTab[i];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
//    y1 = y2 = pos.y; // don't allow the string to change...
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
    NSRect theRect = NSMakeRect(x1  + xOffset - TAB_XOFFSET, y1 - TAB_YOFFSET, TAB_WIDTH, TAB_HEIGHT);
    return theRect;
}
/*******************************/
- (float)tieLeft { return x1 + xOffset - (pointSize * .35); }
/*******************************/
- (float)tieRight { return x1 + xOffset - (pointSize * .35); }
/*******************************/
- (float) tieTop { return y1 + (pointSize * .3); }
/*******************************/
- (float) tieBottom { return y1 - (pointSize * .3); }
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
}
/*******************************/
- (void)setRelDuration:(float)newRelDur
{
    relDur = newRelDur;
}
/*******************************/
- (float)relDur
{
    return relDur;
}
/*******************************/
- (float)midiDuration
{
    return [self noteDuration] * relDur;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
 	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeBytes:(const uint8_t *)&tabChar length:4 forKey:@"tabChar"];
		[aCoder encodeInt:string forKey:@"string"];
		[aCoder encodeInt:pitch forKey:@"pitch"];
		[aCoder encodeFloat:noteDuration forKey:@"noteDuration"];
		[aCoder encodeInt:tabType forKey:@"tabType"];
		[aCoder encodeFloat:relDur forKey:@"relDur"];  
	}
	else {
		[aCoder encodeArrayOfObjCType:"c" count:4 at:&tabChar];
		[aCoder encodeValuesOfObjCTypes:"iif", &string, &pitch, &noteDuration];
		[aCoder encodeValuesOfObjCTypes:"i", &tabType];
		[aCoder encodeValuesOfObjCTypes:"f", &relDur];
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
    const uint8_t *data = [aDecoder decodeBytesForKey:@"tabChar" returnedLength:&length];
    for (i = 0; i < length && i < 4; ++i) tabChar[i] = data[i];
    string = [aDecoder decodeIntForKey:@"string"];
    pitch = [aDecoder decodeIntForKey:@"pitch"];
    noteDuration = [aDecoder decodeFloatForKey:@"noteDuration"];
    if (activity == OPENING_FILE && rVersion < 198) tabType = TAB_NORMAL;
    else tabType = [aDecoder decodeIntForKey:@"tabType"];
    if (activity == OPENING_FILE && rVersion < 199) relDur = NEW_DEF_RELDUR;
    else relDur = [aDecoder decodeFloatForKey:@"relDur"];
	}
	else {
		[aDecoder decodeArrayOfObjCType:"c" count:4 at:&tabChar];
		[aDecoder decodeValuesOfObjCTypes:"iif", &string, &pitch, &noteDuration];
		if (activity == OPENING_FILE && rVersion < 198) tabType = TAB_NORMAL;
		else [aDecoder decodeValueOfObjCType:"i" at:&tabType];
		if (activity == OPENING_FILE && rVersion < 199) relDur = NEW_DEF_RELDUR;
		else [aDecoder decodeValueOfObjCType:"f" at:&relDur];
	}
    return self;
}
/*******************************/
- (void)setString:(int)s andPitch:(int)p { string = s; pitch = p; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj passChar:(char *)tabChar];
    [newObj setString:string andPitch:pitch];
    [newObj setNADuration:noteDuration];
    [newObj setTabType:tabType];
    [newObj setRelDuration:relDur];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWTab *newObj = [[NWTab allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
- (BOOL)isExtendedNote { return NO; }
- (int)tuningValue { return 0; }

/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWTab\n");
#endif	

}

/*******************************/
@end
