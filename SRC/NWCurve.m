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
#define MAX_SLUR (pointSize / 1.5)
#define MIN_SLUR (pointSize / 8)
#define SLUR_DIV 5
/*******************************/

@implementation NWCurve : NWSlur

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 5;
        hasArrow = NO;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    //    CGContextRef  cg;
	if ([self isNewSlur] && !drawing) {
		[self calcExtraPointsOnNew];
		[self realignMidPoint];
	}

    if (NSIntersectsRect(imageBounds,updateRect)) {
		BOOL isPrinting = (![NSGraphicsContext currentContextDrawingToScreen] ? YES : NO);
        if (dashLineType == DASH1)  [DRAWER PSSetDotted:pointSize];
         if (dashLineType == DASH2)  [DRAWER PSSetDotted:pointSize/2];
         if (dashLineType == DASH3)  [DRAWER PSSetDotted:pointSize*2];
         [self setLineColor];
         if (hasArrow) {
             if (x3 != x1)
                 [DRAWER PSCurve5Arrow:x1 :y1 :x2 :y2 :x3 :y3 :x4 :y4 :x5 :y5 :lineWidth :pointSize];
         }
         else {
             if (x3 != x1) [DRAWER PSCurve5:x1 :y1 :x2 :y2 :x3 :y3 :x4 :y4 :x5 :y5 :lineWidth];
         }
         if (dashLineType == DASH1)  [DRAWER PSSetSolid:pointSize];
         if (dashLineType == DASH2)  [DRAWER PSSetSolid:pointSize/2];
         if (dashLineType == DASH3)  [DRAWER PSSetSolid:pointSize*2];
         if (!drawing && !isPrinting && [score whatFlag] == SELECT) [self drawOutline];
         [self drawCP];
    }
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWXCoord((int)x1));
    short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
    short x2Pos = (short)(nWXCoord((int)x2));
    short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
    short x3Pos = (short)(nWXCoord((int)x3));
    short y3Pos = (short)([CONVERTER nWYCoord:(int)y3]);
    short width = (short)(int)lineWidth;
    writeNWCurve(x1Pos,y1Pos,x2Pos,y2Pos,x3Pos,y3Pos,width, outStream);
}
/*******************************/
- (void)setHasArrow:(BOOL)yesOrNo
{
	hasArrow = yesOrNo;
}
/*******************************/
- (BOOL)hasArrow
{
	return hasArrow;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
	    [aCoder encodeInt:hasArrow forKey:@"hasArrow"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"c", &hasArrow];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
        if (activity == OPENING_FILE && rVersion < 259) hasArrow = NO;
        else hasArrow = [aDecoder decodeIntForKey:@"hasArrow"];
	}
	else {
		if (activity == OPENING_FILE && rVersion < 259) hasArrow = NO;
		else [aDecoder decodeValuesOfObjCTypes:"c", &hasArrow];
	}
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
	[newObj setHasArrow:hasArrow];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWCurve *newObj = [[NWCurve allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWCurve\n");
#endif

}
/*******************************/
@end
