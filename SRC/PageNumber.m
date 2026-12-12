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

#define DEF_DISTANCE 36
#define BYHALF 2
#define DOUBLE 2
#define SPACE_V ([font pointSize] * .25)
#define SPACE_H ([font pointSize] * .25)

enum {ALWAYS_RIGHT,ALWAYS_LEFT,EVEN_ODD,ODD_EVEN};
enum {CENTERED_BOTTOM,CENTERED_TOP,CORNER_BOTTOM,CORNER_TOP,NO_PAGE_NUMBERS};
/******************************/
@implementation PageNumber
/******************************/
- (id)init
{
    self = [super init];
    if (self) {
        pCorner = EVEN_ODD;
        pLoc = CORNER_TOP;
        insetX = 0.5 * INCH;
        insetY = 0.5 * INCH;
        isVisible = YES;
        numWidth = 0.0;
    }
    return self;
}
/******************************/
- (void)calcWidth
{
    NSFont *font = [score pageNumberFont];
	if (font) numWidth = [CONTROLLER widthOfString:font :[NSString stringWithUTF8String:pNum]];
	else numWidth = 24.0;
}
/******************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/******************************/
- (void)setThePage:(Page *)thePage
{
    page = thePage;
}
/******************************/
- (void)resetPageTo:(id)thePage
{
	page = thePage;
    sprintf((char *)pNum,"%d",[page pageNumber] + [score startPageNumber]);
	[self calcWidth];
}	
/******************************/
- (void)setPageNumberData:(int)pNumLoc :(int)pNumCorner :(float)XOffset
     :(float)YOffset
{
    insetX = XOffset;
    insetY = YOffset;
    pLoc = pNumLoc;
    pCorner = pNumCorner;
    sprintf((char *)pNum,"%d",[page pageNumber] + [score startPageNumber]);
	[self calcWidth];
}
/***************************/
- (void)drawImage
{
    if (isVisible) {
        switch (pLoc) {
            case CENTERED_BOTTOM:
                [self drawBottomCentre]; break;
            case CENTERED_TOP:
                [self drawTopCentre]; break;
            case CORNER_BOTTOM:
                [self drawBottomCorner]; break;
            case CORNER_TOP:
                [self drawTopCorner]; break;
            case NO_PAGE_NUMBERS: break;
        }
    }
}
/******************************/
- (void)drawBottomCentre
{
    NSFont *font = [score pageNumberFont];
    xPos = ([page pageWidth] / 2) - (numWidth / 2);
    [DRAWER placeCharAt:(char *)pNum : xPos : insetY : font];
}
/******************************/
- (void)drawTopCentre
{
    NSFont *font = [score pageNumberFont];
    xPos = ([page pageWidth] / 2) - (numWidth / 2);
    [DRAWER placeCharAt:(char *)pNum : xPos : [page pageHeight] - insetY : font];
}
/******************************/
- (void)drawBottomCorner
{
    NSFont *font = [score pageNumberFont];
    xPos = 0.0;
    yPos = insetY;
    switch (pCorner) {
        case ALWAYS_RIGHT:
            xPos = ([page pageWidth] - insetX) - numWidth; break;
        case ALWAYS_LEFT:
            xPos = insetX; break;
        case EVEN_ODD:
            if ([self thisPageEven]) xPos = insetX;
            else xPos = ([page pageWidth] - insetX) - numWidth;
            break;
        case ODD_EVEN:
            if ([self thisPageEven]) xPos = ([page pageWidth] - insetX)
                - numWidth;
            else xPos = insetX;
            break;
    }
    [DRAWER placeCharAt:(char *)pNum : xPos : yPos : font ];
}
/******************************/
- (void)drawTopCorner
{
    NSFont *font = [score pageNumberFont];
    xPos = 0.0;
    yPos = [page pageHeight] - insetY;
    switch (pCorner) {
        case ALWAYS_RIGHT:
            xPos = ([page pageWidth] - insetX) - numWidth; break;
        case ALWAYS_LEFT:
            xPos = insetX; break;
        case EVEN_ODD:
            if ([self thisPageEven]) xPos = insetX;
            else xPos = ([page pageWidth] - insetX) - numWidth;
            break;
        case ODD_EVEN:
            if ([self thisPageEven]) xPos = ([page pageWidth] - insetX)
                - numWidth;
            else xPos = insetX;
            break;
    }
    [DRAWER placeCharAt:(char *)pNum : xPos : yPos : font];
}
/******************************/
- (float)getYPos
{
	switch (pLoc) {
		case CENTERED_BOTTOM:
		case CORNER_BOTTOM:
			return insetY;
		case CENTERED_TOP:
		case CORNER_TOP:
			return [page pageHeight] - insetY;
		case NO_PAGE_NUMBERS: 
			return 0.0;
	}
	return 0.0;
}
/******************************/
- (float)getXPos
{
	switch (pLoc) {
		case CENTERED_BOTTOM:
		case CENTERED_TOP:
			return ([page pageWidth] / 2) - (numWidth / 2);
			break;
		case CORNER_BOTTOM:
			switch (pCorner) {
				case ALWAYS_RIGHT:
					return ([page pageWidth] - insetX) - numWidth;
				case ALWAYS_LEFT:
					return insetX;
				case EVEN_ODD:
					if ([self thisPageEven]) return insetX;
					else return ([page pageWidth] - insetX) - numWidth;
				case ODD_EVEN:
					if ([self thisPageEven]) return ([page pageWidth] - insetX) - numWidth;
					else return insetX;
			}
			break;
		case CORNER_TOP:
			switch (pCorner) {
				case ALWAYS_RIGHT:
					return ([page pageWidth] - insetX) - numWidth;
				case ALWAYS_LEFT:
					return insetX;
				case EVEN_ODD:
					if ([self thisPageEven]) return insetX;
					else return ([page pageWidth] - insetX) - numWidth;
				case ODD_EVEN:
					if ([self thisPageEven]) return ([page pageWidth] - insetX) - numWidth;
					else return insetX;
			}
			break;
		case NO_PAGE_NUMBERS: 
			return 0.0;
	}
	return 0.0;
}
/******************************/
- (BOOL)isVisible
{
    return isVisible;
}
/******************************/
- (void)setIsVisible:(BOOL)yesOrNo;
{
    isVisible = yesOrNo;
}
/******************************/
- (BOOL)thisPageEven
{
    if ((([page pageNumber] + [score startPageNumber]) % 2) == 0) return YES;
    else return NO;
}
/******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    NSFont *font;
    float sWidth;
    NSUInteger tLength,tSize;
    short x1Pos,y1Pos,x2Pos,y2Pos;
    if (pLoc != NO_PAGE_NUMBERS && isVisible) {
        font = [score pageNumberFont];
        sWidth = numWidth;
        tSize = (int)([font pointSize] * NW_TEXT / NA_TEXT);
        y2Pos = (short)[CONVERTER nWYCoord:(int)yPos];
        y1Pos = y2Pos - (short)tSize;
        x1Pos = (short)(nWXCoord(xPos - (sWidth / 2)));
        x2Pos = (short)(nWXCoord(xPos + (sWidth / 2)));
        tLength = strlen((char *)pNum);
        writeNWText(x1Pos, y1Pos, x2Pos, y2Pos,(short)tSize,(short)tLength,
                    (short)[CONVERTER getNWFont:font],
                    (short)[CONVERTER getNWFace:font], NW_LEFT_JUSTIFY, outStream);
        writeTextData(outStream, (char *)pNum, (int)tLength);
    }
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeFloat:insetY forKey:@"insetY"];
		[aCoder encodeFloat:insetX forKey:@"insetX"];
		[aCoder encodeFloat:yPos forKey:@"yPos"];
		[aCoder encodeFloat:xPos forKey:@"xPos"];
		[aCoder encodeInt:pLoc forKey:@"pLoc"];
		[aCoder encodeInt:pCorner forKey:@"pCorner"];
		[aCoder encodeBytes:(const uint8_t *)&pNum length:4 forKey:@"pNum"];
		[aCoder encodeBool:isVisible forKey:@"isVisible"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ffffii",&insetY,&insetX,&yPos,&xPos,&pLoc,&pCorner];
		[aCoder encodeArrayOfObjCType:"c" count:4 at:&pNum];
		[aCoder encodeValueOfObjCType:"c" at:&isVisible];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		insetY = [aDecoder decodeFloatForKey:@"insetY"];
		insetX = [aDecoder decodeFloatForKey:@"insetX"];
		yPos = [aDecoder decodeFloatForKey:@"yPos"];
		xPos = [aDecoder decodeFloatForKey:@"xPos"];
		pLoc = [aDecoder decodeIntForKey:@"pLoc"];
		pCorner = [aDecoder decodeIntForKey:@"pCorner"];
		NSUInteger length;
		int i;
		const uint8_t *data = [aDecoder decodeBytesForKey:@"pNum" returnedLength:&length];
		for (i = 0; i < 4 && i < length; ++i) pNum[i] = data[i];

    	if (activity == OPENING_FILE && rVersion >= 57)  isVisible = [aDecoder decodeBoolForKey:@"isVisible"];
    	else isVisible = YES;    
	}
	else {
	    [aDecoder decodeValuesOfObjCTypes:"ffffii",&insetY,&insetX,&yPos,&xPos,&pLoc,&pCorner];
		[aDecoder decodeArrayOfObjCType:"c" count:4 at:&pNum];
		if (activity == OPENING_FILE && rVersion >= 57)
			[aDecoder decodeValueOfObjCType:"c" at:&isVisible];
		else isVisible = YES;
	}
	[self calcWidth];
    return self;
}
/*******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC PageNumber\n");
#endif	

}
/*******************************/
@end
