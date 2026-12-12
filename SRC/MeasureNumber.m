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

#import <stdio.h>
#import "NWAll.h"
/*******************************/
/*******************************/

/***************************/
@implementation MeasureNumber
/***************************/

/***************************/
#define SPACE_V ([font pointSize] * .25)
#define SPACE_H ([font pointSize] * .25)
#define BYHALF 2
#define DOUBLE 2
#define WIDTH_MULT 1.5
#define FONT_HEIGHT_MULT .75
#define CIRCLE_DIV 2.75
#define FULL_CIRCLE 360
#define CONDUCTOR_OFFSET 12.0
#define LW_DIV 24
/***************************/
- (id)init
{
    self = [super init];
    if (self) {
        where = MNUM_ABOVECODE;	// ALTERED IN 1.540
        position = OVER_BARLINE;
        distance = DEFAULT_DISTANCE;
        style = PLAIN;
        above1 = above2 = 0;
        numWidth = 0.0;
        mNumberType = REGULAR_MNUMBER;
        isVisible = YES;
    }
    return self;
}
/***************************/
// ALTERED FOR 1.540
// USE the where variable to hold info about the code (previous had 0, 1, 2 or 3
- (void)setWhere:(int)theCode :(int)a1Val :(int)a2Val
{
    //    where = above + (DOUBLE * below);
    where = theCode;
    above1 = a1Val;
    above2 = a2Val;    
}
/***************************/
- (void)setImageFrameStyle:(int)theStyle
{
    style = theStyle;
}
/***************************/
- (void)setHOffset:(int)hOff
{
    hOffset = hOff;
}
/***************************/
- (void)calcWidth
{
	char drawString [12];
	int min, sec;
	NSFont *font = [score measureNumberFont];
	if (font) {
		if (mNumberType == REGULAR_MNUMBER) {
			numWidth = [CONTROLLER widthOfString:font :[NSString stringWithCString:pNum encoding:NSUTF8StringEncoding]] + (SPACE_H * DOUBLE);
			if (numWidth < [font pointSize] * WIDTH_MULT) numWidth = [font pointSize] * WIDTH_MULT;
		}
		else {
			sec = actualNumber % 60;
			min = actualNumber / 60;
			if (min) sprintf((char *)drawString,"%d\'%02d\"",min,sec);
			else sprintf((char *)drawString,"%02d\"",sec);
			numWidth = [CONTROLLER widthOfString:font :[NSString stringWithCString:drawString encoding:NSUTF8StringEncoding]] + (SPACE_H * DOUBLE);
			if (numWidth < [font pointSize] * WIDTH_MULT) numWidth = [font pointSize] * WIDTH_MULT;
		}	
	}
	else numWidth = 12.0;
}
/***************************/
/*
 - (void)setSystem:(System *)theSystem
 {
     system = theSystem;
 }
 */
/***************************/
- (void)setPosition:(int)thePosition
{
    position = thePosition;
	[self calcWidth];
}
MSpine *lastSpine = nil;
/***************************/
- (void)setDistance:(int)theDistance
{
    distance = theDistance;
	[self calcWidth];
}
/***************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
	[self calcWidth];
}
/***************************/
- (void)setNumber:(int)num
{
	actualNumber = num;		// 2.003 this was added to allow timing
	sprintf((char *)pNum,"%d",num);
	[self calcWidth];
	lastSpine = [score spineFromMeasure:[mInfo measureNum]];
}
/***************************/
- (void)setMInfo:(MeasureInfo *)theMInfo
{
    mInfo = theMInfo;
}
/***************************/
- (void)drawImage
{
    id font;
    id mSpine = lastSpine;
    int code = where;
	if (isVisible) {
		[[NSColor blackColor] set];
		if (code) {
		   font = [score measureNumberFont];
 		   mSpine = [score spineFromMeasure:[mInfo measureNum]];
		   if (code >= MNUM_ABOVE2CODE) {
				[self drawAboveID:font :mSpine :above2];
				code -= MNUM_ABOVE2CODE;
			}
			if (code >= MNUM_ABOVE1CODE) {
				 [self drawAboveID:font :mSpine :above1];
				 code -= MNUM_ABOVE1CODE;
			}
			if (code >= MNUM_ALLCODE) {
				 [self drawAll:font :mSpine];
				 code -= MNUM_ALLCODE;
			}
			if (code >= MNUM_BELOWCODE) {
				[self drawBelow:font :mSpine];
				code -= MNUM_BELOWCODE;
			}
			if (code >= MNUM_ABOVECODE) {
				[self drawAbove:font :mSpine];
				code -= MNUM_ABOVECODE;
			}
		}
	}
}
/***************************/
- (void)drawAboveID:(NSFont *)font :(MSpine *)mSpine :(int)aboveID
{
    float staffTop = [mSpine staffTopWithID:aboveID];
    float space = [[mSpine systemStaff] staffSpace];
    float y1 = staffTop + (distance * space);
    float centreX = (position == OVER_BARLINE ? [mSpine leftMeasure]  + (hOffset * space):
                     [mSpine midMeasure] + (hOffset * space));
    float x1 = centreX - numWidth / 2;
    [font set];
    [self drawIt:font :numWidth :centreX :x1 :y1];
}
/***************************/
- (void)drawAll:(NSFont *)font :(MSpine *)mSpine
{
    float y1;
    float space = [[mSpine systemStaff] staffSpace];
    float centreX = (position == OVER_BARLINE ? [mSpine leftMeasure] + (hOffset * space) :
                     [mSpine midMeasure] + (hOffset * space));
    float x1 = centreX - (numWidth / BYHALF);
	NSMutableArray *sList = [[mSpine system] staffList];
    NSEnumerator *enumerator = [sList objectEnumerator];
    NWStaff *staff;
    [font set];
    while ((staff = [enumerator nextObject]))  {
        y1 = [staff top] + (distance * space);
       [self drawIt:font :numWidth :centreX :x1 :y1];
   }
}
/***************************/
- (void)drawAbove:(NSFont *)font :(MSpine *)mSpine
{
    float space = [[mSpine systemStaff] staffSpace];
    float y1 = [[mSpine systemStaff] braceTop] + (distance * space);
    float centreX = (position == OVER_BARLINE ? [mSpine leftMeasure] + (hOffset * space) :
                     [mSpine midMeasure] + (hOffset * space));
    float x1 = centreX - (numWidth / BYHALF);
    if ([[score controller] shouldDrawConductor]) y1 += (CONDUCTOR_HEIGHT - CONDUCTOR_OFFSET);
    [font set];
    [self drawIt:font :numWidth :centreX :x1 :y1];
}
/***************************/
- (void)drawBelow:(NSFont *)font :(MSpine *)mSpine
{
    id bStaff = [[mSpine system] bottomStaff];
    float space = [bStaff staffSpace];
    float y1 = [bStaff y1] - ((distance * space) + ([font pointSize] * FONT_HEIGHT_MULT));
    float centreX = (position == OVER_BARLINE ? [mSpine leftMeasure]  + (hOffset * space) :
                     [mSpine midMeasure] + (hOffset * space));
    float x1 = centreX - (numWidth / BYHALF);
    [font set];
    [self drawIt:font :numWidth :centreX :x1 :y1];
}
/***************************/
- (void)drawIt :(NSFont *)font :(float)width :(float)centreX :(float)x1 :(float)y1
{
    NSRect aRect;
	int min, sec;
	char drawString[12];
    float pSize = [font pointSize];	
#ifdef NA_VERSION_3
    float xPos = x1 + (pSize * .25);
#elif NA_VERSION_2
    float xPos = x1 + (pSize * .25);
#else
    float xPos = x1 - (pSize * .125);
#endif
	float yPos = y1;
	width = width *.9;
	if (mNumberType == REGULAR_MNUMBER && actualNumber < 10) xPos += pSize * .2;
    if (mNumberType == REGULAR_MNUMBER) [DRAWER placeCharAt:(char *)pNum :xPos :yPos :font];
	else {
		sec = actualNumber % 60;
		min = actualNumber / 60;
		if (min) {
			sprintf((char *)drawString,"%d\'%02d\"",min,sec);
			[DRAWER placeCharAt:(char *)drawString : xPos : yPos : font];
		}		
		else {
			sprintf((char *)drawString,"%02d\"",sec);
			[DRAWER placeCharAt:(char *)drawString : xPos : yPos : font];
		}
	}
    switch (style) {
        case PLAIN: break;
        case BOXED:
            [[NSColor blackColor] set];
            aRect = NSMakeRect(centreX - (width / BYHALF), y1 - SPACE_H,
                               width, pSize + SPACE_H);
            NSFrameRectWithWidth(aRect, pSize / LW_DIV);
            break;
        case CIRCLED:
            [[NSColor blackColor] set];
			yPos = y1 - ((width / 2) - (pSize / 2));
            [DRAWER PSFrameOval:centreX - (width / BYHALF) : yPos : width : width : pSize / LW_DIV];
            break;
    }
}
/***************************/
- (void)setMeasureNumberFormat:(int)type
{
	mNumberType = type;
}
/***************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    MSpine *mSpine = [score spineFromMeasure:[mInfo measureNum]];
    switch (where) {
        case ABOVE_ONLY:
            [self writeNWAbove :mSpine :outStream]; break;
        case BELOW_ONLY:
            [self writeNWBelow :mSpine :outStream]; break;
        case ABOVE_AND_BELOW:
            [self writeNWAbove :mSpine :outStream];
            [self writeNWBelow :mSpine :outStream]; break;
    }
}
/***************************/
- (void)writeNWAbove:(MSpine *)mSpine :(NSMutableData *)outStream
{
    float y1 = [[mSpine systemStaff] braceTop] + (distance *
                                             [[mSpine systemStaff] staffSpace]);
    float x1 = (position == OVER_BARLINE ? [mSpine leftMeasure] :
                [mSpine midMeasure]);
    writeNWOldText((short)(nWXCoord((int)x1)),
                    (short)([CONVERTER nWYCoord:(int)y1]),
                    (short)(int)([[score measureNumberFont] pointSize] * NW_TEXT /
                                 NA_TEXT ),[mInfo measureNum]+1, outStream);
}
/***************************/
- (void)writeNWBelow:(MSpine *)mSpine :(NSMutableData *)outStream
{
    id bStaff = [[mSpine system] bottomStaff];
    float y1 = [bStaff y1] - ((distance * [bStaff staffSpace]) +
                              [[score measureNumberFont] pointSize] * FONT_HEIGHT_MULT);
    float x1 = (position == OVER_BARLINE ? [mSpine startMeasure] :
                [mSpine midMeasure]);
    writeNWOldText ((short)(nWXCoord((int)x1)),
                    (short)([CONVERTER nWYCoord:(int)y1]),
                    (short)(int)([[score measureNumberFont] pointSize] * NW_TEXT /
                                 NA_TEXT),[mInfo measureNum]+1, outStream);
}
/*******************************/
- (void)setMNumberTypeTo:(int)newType;
{
	if (mNumberType != newType) {
		mNumberType = newType;
		[self setNumber:actualNumber];
	}
}
- (void)setIsVisible:(BOOL)yesOrNo { isVisible = yesOrNo; }
- (BOOL)isVisible { return isVisible; }

/***************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:style forKey:@"style"];
		[aCoder encodeInt:position forKey:@"position"];
		[aCoder encodeInt:where forKey:@"where"];
		[aCoder encodeInt:distance forKey:@"distance"];
		[aCoder encodeBytes:(const uint8_t *)&pNum length:6 forKey:@"pNum"];
		[aCoder encodeInt:above1 forKey:@"above1"];
		[aCoder encodeInt:above2 forKey:@"above2"];
		[aCoder encodeInt:hOffset forKey:@"hOffset"];
		[aCoder encodeInt:actualNumber forKey:@"actualNumber"];
		[aCoder encodeInt:mNumberType forKey:@"mNumberType"];
		[aCoder encodeBool:isVisible forKey:@"isVisible"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iiii",&style,&position,&where,&distance];
		[aCoder encodeArrayOfObjCType:"c" count:6 at:&pNum];
		[aCoder encodeValuesOfObjCTypes:"iii", &above1, &above2, &hOffset];
		[aCoder  encodeValuesOfObjCTypes:"ii", &actualNumber, &mNumberType];
		[aCoder  encodeValueOfObjCType:"c" at:&isVisible];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		style = [aDecoder decodeIntForKey:@"style"];
		position = [aDecoder decodeIntForKey:@"position"];
		where = [aDecoder decodeIntForKey:@"where"];
		distance = [aDecoder decodeIntForKey:@"distance"];
		NSUInteger length;
		int i;
		const uint8_t *data = [aDecoder decodeBytesForKey:@"pNum" returnedLength:&length];
		for (i = 0; i < 6 && i< length; ++i) pNum[i] = data[i];
		if (activity == OPENING_FILE && rVersion < 154) {
			above1 = 0;
			above2 = 0;
			hOffset = 0;
		}
		else {
			above1 = [aDecoder decodeIntForKey:@"above1"];
			above2 = [aDecoder decodeIntForKey:@"above2"];
			hOffset = [aDecoder decodeIntForKey:@"hOffset"];
		}
		if (activity == OPENING_FILE && rVersion < 210) {
			mNumberType = REGULAR_MNUMBER;
			actualNumber = atoi((char*)pNum);
		}
		else {
			actualNumber = [aDecoder decodeIntForKey:@"actualNumber"];
			mNumberType = [aDecoder decodeIntForKey:@"mNumberType"];
		}
		if (activity == OPENING_FILE && rVersion < 256) isVisible = YES;
		else  isVisible = [aDecoder decodeBoolForKey:@"isVisible"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"iiii",&style,&position,&where,&distance];
		[aDecoder decodeArrayOfObjCType:"c" count:6 at:&pNum];
		if (activity == OPENING_FILE && rVersion < 154) {
			above1 = 0;
			above2 = 0;
			hOffset = 0;
		}
		else [aDecoder decodeValuesOfObjCTypes:"iii", &above1, &above2, &hOffset];
		if (activity == OPENING_FILE && rVersion < 210) {
			mNumberType = REGULAR_MNUMBER;
			actualNumber = atoi((char*)pNum);
		}
		else [aDecoder decodeValuesOfObjCTypes:"ii", &actualNumber, &mNumberType];
		if (activity == OPENING_FILE && rVersion < 256) isVisible = YES;
		else  [aDecoder decodeValueOfObjCType:"c" at:&isVisible];
	}
    score = nil;
    mInfo = nil;
	[self calcWidth];
    return self;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC MeasureNumber\n");
#endif	
}
/*******************************/

@end
