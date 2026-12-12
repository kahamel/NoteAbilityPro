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
#import "NWImages.h"
#import "NWGlobals.h"
#import "NWCodes.h"
#import "NAApp.h"
/*******************************/
/*******************************/

/*******************************/
@implementation NWMoveableTuplet : NWGraphics
/*******************************/
/*******************************/
- (id)init
{
    isHidden = NO;
    hasBracket = YES;
    showRatio = NO;
	showNoteRatio = NO;
    if (!(self = [super init])) return nil;
    return self;
}
/*******************************/
- (void)drawImage
{
    float centreX,centreY,numberWidth;
	int noteType;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        if (!isHidden) {
			centreX = x1 + ((x2 - x1) / 2);
            centreY = y1 + ((y2 - y1) / 2);
           [self setColor];
            [DRAWER setMusicFont:pointSize];
            if (tupletValue == 0) {
                if (direction == UP) [DRAWER PSMTupletAbove:x1 : y1 : x2 : y2 : pointSize];
                else [DRAWER PSMTupletBelow:x1 : y1 : x2 : y2 : pointSize];
            }
            else {
				if (hasBracket) {
					numberWidth = (tupletValue < DOUBLE_DIGITS ? SINGLE_NUM : DOUBLE_NUM);
					if (showNoteRatio) numberWidth += (inTimeOf < DOUBLE_DIGITS ? RATIO_ADD2 : D_RATIO_ADD2);
					else if (showRatio) numberWidth +=(inTimeOf < DOUBLE_DIGITS ? RATIO_ADD : D_RATIO_ADD);
					if (x2 - x1 > numberWidth) [DRAWER PSTupletBracket:x1 : y1 : x2 : y2 : pointSize : numberWidth : direction];
					if (showNoteRatio) {
						noteType = EIGHTHNOTE;
                        [DRAWER PSDrawNoteTuplet:centreX :centreY :pointSize :tupletValue :inTimeOf : noteType : noteType];
					}
                    else if (showRatio)  [DRAWER PSDrawRatio:centreX :centreY :pointSize :tupletValue :inTimeOf];
                                          else  [DRAWER PSDrawTuplet:centreX : centreY : pointSize : tupletValue];
				}
				else {
					if (showNoteRatio) {
						noteType = EIGHTHNOTE;
                        [DRAWER PSDrawNoteTuplet:centreX :centreY :pointSize :tupletValue :inTimeOf : noteType : noteType];
					}
                    else if (showRatio)  [DRAWER PSDrawRatio:centreX :centreY :pointSize :tupletValue :inTimeOf];
                    else  [DRAWER PSDrawTuplet:centreX : centreY : pointSize : tupletValue];
				}
            }
        }
        [self drawCP];
    }
}
/*******************************/
- (void)setTupletDirection:(int)upOrDown
{
    direction = upOrDown;
}
/*******************************/
- (void)flipTuplet
{
    direction = direction * -1;
}
/*******************************/
- (void)setTupletValue:(int)tValue
{
    tupletValue = tValue;
}
/*******************************/
- (void)setInTimeOf:(int)timeOf;
{
    inTimeOf = timeOf;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    if (x2 > x1) {
        if (y2 > y1)
            theRect = NSMakeRect(x1, y1, x2 - x1, y2 - y1);
        else theRect = NSMakeRect(x1, y2, x2 - x1, y1 - y2);
    }
    else {
        if (y2 > y1)
            theRect = NSMakeRect(x2, y1, x1 - x2, y2 - y1);
        else theRect = NSMakeRect(x2, y2, x1 - x2, y1 - y2);
    }
    return NSInsetRect(theRect, pointSize * -.25, pointSize * -.25);
}
/*******************************/
- (void)toggleIsHidden
{
    isHidden = !isHidden;
}
/*******************************/
- (void)toggleHasBracket
{
    hasBracket = !hasBracket;
}
/*******************************/
- (void)toggleShowRatio
{
    showRatio = !showRatio;
}
/*******************************/
- (void)toggleShowNoteRatio
{
	showNoteRatio = !showNoteRatio;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWXCoord((int)x1));
    short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
    short x2Pos = (short)(nWXCoord((int)x2));
    short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
    if (direction == UP)
        writeNWBracketAbove(x1Pos, y1Pos, x2Pos, y2Pos, (short)tupletValue, outStream);
    else writeNWBracketBelow(x1Pos, y1Pos, x2Pos, y2Pos, (short)tupletValue, outStream);
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setTupletDirection:direction];
    [newObj setTupletValue:tupletValue];
    [newObj setInTimeOf:inTimeOf];
    if (isHidden) [newObj toggleIsHidden];
    if (hasBracket) [newObj toggleHasBracket];
    if (showRatio) [newObj toggleShowRatio];
	if (showNoteRatio) [newObj toggleShowNoteRatio];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWMoveableTuplet *newObj = [[NWMoveableTuplet allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
    	[aCoder encodeInt:tupletValue forKey:@"tupletValue"];
		[aCoder encodeInt:inTimeOf forKey:@"inTimeOf"];
		[aCoder encodeInt:direction forKey:@"direction"];
		[aCoder encodeBool:showRatio forKey:@"showRatio"];
		[aCoder encodeBool:hasBracket forKey:@"hasBracket"];
		[aCoder encodeBool:isHidden forKey:@"isHidden"];
		[aCoder encodeBool:showNoteRatio forKey:@"showNoteRatio"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iiiccc",&tupletValue,&inTimeOf,&direction,&showRatio,
			&hasBracket, &isHidden];
		[aCoder encodeValueOfObjCType:"c" at:&showNoteRatio];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    if (!(self = [super initWithCoder:aDecoder])) return nil;
	if ([CONTROLLER importFromIPad] == YES) {
	   if (activity == OPENING_FILE && [CONTROLLER readVersion] <= 74) {
			tupletValue = [aDecoder decodeIntForKey:@"tupletValue"];
			inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];
			direction = [aDecoder decodeIntForKey:@"direction"];
			showRatio = [aDecoder decodeBoolForKey:@"showRatio"];
			hasBracket = YES;
			isHidden = NO;
		}
		else {
			tupletValue = [aDecoder decodeIntForKey:@"tupletValue"];
			inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];
			direction = [aDecoder decodeIntForKey:@"direction"];
			showRatio = [aDecoder decodeBoolForKey:@"showRatio"];
			hasBracket = [aDecoder decodeBoolForKey:@"hasBracket"];
			isHidden = [aDecoder decodeBoolForKey:@"isHidden"];
		}
		if (activity == OPENING_FILE && [CONTROLLER readVersion] < 271) showNoteRatio = NO;
		else showNoteRatio = [aDecoder decodeBoolForKey:@"showNoteRatio"];
	}
	else {
		if (activity == OPENING_FILE && [CONTROLLER readVersion] <= 74) {
			[aDecoder decodeValuesOfObjCTypes:"iiic",&tupletValue,&inTimeOf,&direction,
				&showRatio];
			hasBracket = YES;
			isHidden = NO;
		}
		else [aDecoder decodeValuesOfObjCTypes:"iiiccc",&tupletValue,&inTimeOf,&direction,&showRatio,&hasBracket,&isHidden];
		if (activity == OPENING_FILE && [CONTROLLER readVersion] < 271) showNoteRatio = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&showNoteRatio];
	}
    return self;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWMoveableTuplet\n");
#endif	
    {  return; };
}
/*******************************/
@end
