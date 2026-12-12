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
#define BARLINE_WIDTH (pointSize / 48)
#define BL_DOUBLE_WIDTH (pointSize / 8)
#define REPEAT_WIDTH (pointSize * .12)
#define DOUBLE_BARLINE_WIDTH (pointSize * .18)
#define DOUBLE_BARLINE_OFFSET (pointSize * .28)
#define BACK_BARLINE_OFFSET (pointSize * .2)
#define RBACK_BARLINE_OFFSET (pointSize * .24)
#define REP_OFFSET (pointSize * .5)
#define REP_START_OFFSET (pointSize * .1)
#define NW_THIN_OFFSET 3
#define RFOR_BARLINE_OFFSET (pointSize * .032)

@implementation NWBarline : NWImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        isHidden = NO;
        prevType = BARLINE;
    }
    return self;
}
/*******************************/
- (void)savePrevBarline
{
    prevType = routineCode;
}
/*******************************/
- (void)setFromPrevType
{
    int temp = routineCode;
    routineCode = prevType;
    prevType = temp;
}
/*******************************/
- (int)prevType
{
    return prevType;
}
/*******************************/
- (void)drawImage
{
    if (!isHidden) {
        if ([systemBarline barlineType] == MENSUR_BL) [self drawMensur];
        else if ([systemBarline barlineType] == TICK_BL && routineCode != DOTTEDBARLINE) [self drawTickBarline];
        else {
            switch (routineCode) {
                case BARLINE: [self drawBarline]; break;
                case DOTTEDBARLINE: [self drawDotted]; break;
                case THINDOUBLEBARLINE: [self drawThinDouble]; break;
                case DOUBLEBARLINE: [self drawDouble]; break;
                case REPEATSTART: [self drawRepStart]; break;
                case REPEATEND: [self drawRepEnd]; break;
                case REPEATBOTH: [self drawRepBoth]; break;
				case THINTRIPLEBARLINE: [self drawThinTriple]; break;
                case NOBARLINE: break;
				case TICKBARLINE: [self drawTickBarline]; break;
                default: [self drawBarline];
            }
        }
    }
}
/*******************************/
#define TICK_HEIGHT (pointSize * .25)
- (void)drawTickBarline
{
	float yPos = [[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]];
    x1 = (float)(int)[systemBarline x1];
//	[[NSColor redColor] set];
    [DRAWER drawLineWithWidth:x1 :yPos :x1 :yPos + TICK_HEIGHT :BARLINE_WIDTH];
//	[[NSColor blackColor] set];
}
/*******************************/
- (void)drawBeginRepeat
{
    float xPos;
    MSpine *spine = [score spineFromMeasure:[systemBarline measureNum]];
    if (spine) {
        xPos = [[[spine spineButtons] objectAtIndex:0] xPos] - (pointSize * 0.75);
        [DRAWER drawLineWithWidth:xPos :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :xPos :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :BARLINE_WIDTH];
        [DRAWER drawLineWithWidth:xPos - BACK_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :xPos - BACK_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :DOUBLE_BARLINE_WIDTH];
        [self drawRepeatDotsAt:xPos + REP_START_OFFSET];
    }
}	
/*******************************/
- (void)drawMensur
{
    switch (routineCode) {
        case BARLINE: [self drawBarlineM]; break;
        case DOTTEDBARLINE: [self drawDottedM]; break;
        case THINDOUBLEBARLINE: [self drawThinDoubleM]; break;
        case THINTRIPLEBARLINE: [self drawThinTripleM]; break;
        case DOUBLEBARLINE: [self drawDoubleM]; break;
        case REPEATSTART: [self drawRepStartM]; break;
        case REPEATEND: [self drawRepEndM]; break;
        case REPEATBOTH: [self drawRepBothM]; break;
        case NOBARLINE: break;
        default: [self drawBarlineM];
    }
}
/*******************************/
- (void)drawBarlineM
{
    NSMutableArray *sList = [[systemBarline system] staffList];
    int sStaff = startStaff;
    int nStaff = startStaff + 1;
    x1 = [systemBarline x1];
    if (startStaff != endStaff) {
        while (nStaff <= endStaff) {
            [DRAWER drawLineWithWidth:x1 :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]]
                    :x1 :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :BARLINE_WIDTH];
            nStaff++;
            sStaff++;
        }
    }
}
/*******************************/
- (void)drawDottedM
{
    NSMutableArray *sList = [[systemBarline system] staffList];
    int sStaff = startStaff;
    int nStaff = startStaff + 1;
    if (startStaff != endStaff) {
        x1 = x2 = [systemBarline x1];
        while (nStaff <= endStaff) {
            y1 = [[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]];
            y2 = [[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]];
            [DRAWER PSDottedBarline:x1 :y1 :x2 :y2 :pointSize];
            nStaff++;
            sStaff++;
        }
    }
}
/*******************************/
- (void)drawThinDoubleM
{
    NSMutableArray *sList = [[systemBarline system] staffList];
    int sStaff = startStaff;
    int nStaff = startStaff + 1;
    x1 = [systemBarline x1];
    if (startStaff != endStaff) {
        while (nStaff <= endStaff) {
            [DRAWER drawLineWithWidth:x1 :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :BARLINE_WIDTH];
             [DRAWER drawLineWithWidth:x1 - BL_DOUBLE_WIDTH :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 - BL_DOUBLE_WIDTH :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :BARLINE_WIDTH];
            nStaff++;
            sStaff++;
        }
    }
}
/*******************************/
- (void)drawThinTripleM
{
    NSMutableArray *sList = [[systemBarline system] staffList];
    int sStaff = startStaff;
    int nStaff = startStaff + 1;
    x1 = [systemBarline x1];
    if (startStaff != endStaff) {
        while (nStaff <= endStaff) {
            [DRAWER drawLineWithWidth:x1 :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :BARLINE_WIDTH];
            [DRAWER drawLineWithWidth:x1 - BL_DOUBLE_WIDTH :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 - BL_DOUBLE_WIDTH :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :BARLINE_WIDTH];
            [DRAWER drawLineWithWidth:x1 - (BL_DOUBLE_WIDTH * 2) :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 - (BL_DOUBLE_WIDTH * 2) :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :BARLINE_WIDTH];
            nStaff++;
            sStaff++;
        }
    }
}
/*******************************/
- (void)drawDoubleM
{
    NSMutableArray *sList = [[systemBarline system] staffList];
    int sStaff = startStaff;
    int nStaff = startStaff + 1;
    x1 = [systemBarline x1];
    if (startStaff != endStaff) {
        while (nStaff <= endStaff) {
            [DRAWER drawLineWithWidth:x1 - (DOUBLE_BARLINE_WIDTH * .3) :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 - (DOUBLE_BARLINE_WIDTH *.3) :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :DOUBLE_BARLINE_WIDTH];
            [DRAWER drawLineWithWidth:x1 - DOUBLE_BARLINE_OFFSET :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 - DOUBLE_BARLINE_OFFSET :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :BARLINE_WIDTH];
            nStaff++;
            sStaff++;
        }
    }
}
/*******************************/
- (void)drawRepStartM
{
    NSMutableArray *sList = [[systemBarline system] staffList];
    int sStaff = startStaff;
    int nStaff = startStaff + 1;
    x1 = [systemBarline x1];
    if (startStaff != endStaff) {
        while (nStaff <= endStaff) {
            [DRAWER drawLineWithWidth:x1 :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :BARLINE_WIDTH];
            [DRAWER drawLineWithWidth:x1 - BACK_BARLINE_OFFSET :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 - BACK_BARLINE_OFFSET :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :DOUBLE_BARLINE_WIDTH];
            nStaff++;
            sStaff++;
        }
    }
}
/*******************************/
- (void)drawRepEndM
{
    [self drawDoubleM];
}
/*******************************/
- (void)drawRepBothM
{
    NSMutableArray *sList = [[systemBarline system] staffList];
    int sStaff = startStaff;
    int nStaff = startStaff + 1;
    x1 = [systemBarline x1];
    if (startStaff != endStaff) {
        while (nStaff <= endStaff) {
            [DRAWER drawLineWithWidth:x1 - RBACK_BARLINE_OFFSET
                                     :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 - RBACK_BARLINE_OFFSET
                                     :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :REPEAT_WIDTH];
            [DRAWER drawLineWithWidth:x1 - RFOR_BARLINE_OFFSET
                                     :[[sList objectAtIndex:sStaff] bottomAt:[systemBarline measureNum]] :x1 - RFOR_BARLINE_OFFSET
                                     :[[sList objectAtIndex:nStaff] topAt:[systemBarline measureNum]] :REPEAT_WIDTH];
            nStaff++;
            sStaff++;
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBarline
{
    x1 = (float)(int)[systemBarline x1];
    [DRAWER drawLineWithWidth:x1 :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :BARLINE_WIDTH];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDotted
{
    x1 = x2 = (float)(int)[systemBarline x1];
    y1 = [[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]];
    y2 = [[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]];
    [DRAWER PSDottedBarline:x1 :y1 :x2 :y2 :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawThinDouble
{
    x1 = (float)(int)[systemBarline x1];
    [DRAWER drawLineWithWidth:x1 :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :BARLINE_WIDTH];
    [DRAWER drawLineWithWidth:x1 - BL_DOUBLE_WIDTH : [[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 - BL_DOUBLE_WIDTH :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :BARLINE_WIDTH];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawThinTriple
{
    x1 = (float)(int)[systemBarline x1];
    [DRAWER drawLineWithWidth:x1 :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :BARLINE_WIDTH];
    [DRAWER drawLineWithWidth:x1 - BL_DOUBLE_WIDTH : [[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 - BL_DOUBLE_WIDTH :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :BARLINE_WIDTH];
    [DRAWER drawLineWithWidth:x1 - (BL_DOUBLE_WIDTH * 2) : [[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 - (BL_DOUBLE_WIDTH * 2) :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :BARLINE_WIDTH];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDouble
{
    x1 = (float)(int)[systemBarline x1];
    [DRAWER drawLineWithWidth:x1 - (DOUBLE_BARLINE_WIDTH * .3) :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 - (DOUBLE_BARLINE_WIDTH *.3) : [[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :DOUBLE_BARLINE_WIDTH];
    [DRAWER drawLineWithWidth:x1 - DOUBLE_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 - DOUBLE_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :BARLINE_WIDTH];
}
/*******************************/
- (void)drawRepStart
{
     x1 = (float)(int)[systemBarline x1];
    [DRAWER drawLineWithWidth:x1 :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :BARLINE_WIDTH];
    [DRAWER drawLineWithWidth:x1 - BACK_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 - BACK_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :DOUBLE_BARLINE_WIDTH];
    [self drawRepeatDotsAt:[systemBarline x1] + REP_START_OFFSET];
}
/*******************************/
- (void)drawRepeatDotsAt:(float)xPos
{
    register int i;
    float pSize;
    NSMutableArray *sList = [[systemBarline system] staffList];
    for (i = startStaff; i <= endStaff && i < [sList count]; i++) {
        pSize = [(NWImage *)[sList objectAtIndex:i] pointSize];
        [DRAWER setScriabin:pointSize];
        [DRAWER placeScriabinCharCodeAt:CG_REPEATDOTS :1 :xPos :[[sList objectAtIndex:i] y1] :pSize];
    }
}
/*******************************/
- (void)drawRepEnd
{
    [self drawDouble];
    [self drawRepeatDotsAt:[systemBarline x1] - REP_OFFSET];
}
/*******************************/
- (void)drawRepBoth
{
    x1 = (float)(int)[systemBarline x1];
    [DRAWER drawLineWithWidth:x1 - RBACK_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 - RBACK_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :REPEAT_WIDTH];
     [DRAWER drawLineWithWidth:x1 - RFOR_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]] :x1 - RFOR_BARLINE_OFFSET :[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]] :REPEAT_WIDTH];
    [self drawRepeatDotsAt:x1 - REP_OFFSET];
    [self drawRepeatDotsAt:x1 + REP_START_OFFSET];
}
/*******************************/
- (void)toggleIsHidden
{
    isHidden = (isHidden ? NO : YES);
}
/*******************************/
- (void)setSystemBarline:(NWSystemBarline *)theSystemBarline
{
    systemBarline = theSystemBarline;
}
/*******************************/
- (void)setStartStaff:(int)startNum
{
    startStaff = startNum;
}
/*******************************/
- (void)setEndStaff:(int)endNum
{
    endStaff = endNum;
}
/*******************************/
- (int)startStaff
{
    return startStaff;
}
/*******************************/
- (int)endStaff
{
    return endStaff;
}
/*******************************/
- (void)decStartStaff
{
    if (startStaff) startStaff--;
}
/*******************************/
- (void)decEndStaff
{
    if (endStaff) endStaff--;
}
/*******************************/
- (void)incStartStaff
{
    startStaff++;
}
/*******************************/
- (void)incEndStaff
{
    endStaff++;
}
/*******************************/
- (NWStaff *)staffAssoc
{
    return [[[systemBarline system] staffList] objectAtIndex:startStaff];
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short y1Pos = (short)(nWGrid([CONVERTER nWYCoord:
        (int)[[[[systemBarline system] staffList] objectAtIndex:startStaff] topAt:[systemBarline measureNum]]]));
    short x1Pos = (short)(nWXCoord((int)[systemBarline x1]));
    short y2Pos = (short)(nWGrid([CONVERTER nWYCoord:
        (int)[[[[systemBarline system] staffList] objectAtIndex:endStaff] bottomAt:[systemBarline measureNum]]]));
    switch (routineCode) {
        case BARLINE:
            writeNWBarline(x1Pos, y1Pos, y2Pos, outStream); break;
        case DOTTEDBARLINE:
            writeNWLine(x1Pos, y1Pos, x1Pos, y2Pos, 0, outStream); break;
        case THINDOUBLEBARLINE:
            writeNWBarline(x1Pos, y1Pos, y2Pos, outStream);
            writeNWBarline(x1Pos + NW_THIN_OFFSET, y1Pos, y2Pos, outStream); break;
        case DOUBLEBARLINE:
            writeNWDBarline(x1Pos, y1Pos, y2Pos, outStream); break;
        case REPEATSTART:
            writeNWRepeatStart(x1Pos, y1Pos, y2Pos, outStream); break;
        case REPEATEND:
            writeNWRepeatEnd(x1Pos, y1Pos, y2Pos, outStream); break;
        case NOBARLINE: break;
    }
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:startStaff forKey:@"startStaff"];
	    [aCoder encodeInt:endStaff forKey:@"endStaff"];
	    [aCoder encodeBool:isHidden forKey:@"isHidden"];
	}
	else {
	    [super encodeWithCoder:aCoder];
	}
    [aCoder encodeValuesOfObjCTypes:"iic",&startStaff,&endStaff,&isHidden];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
	if ([CONTROLLER importFromIPad] == YES) {
        if (activity == OPENING_FILE && [CONTROLLER readVersion] <= 88) {
			startStaff = [aDecoder decodeIntForKey:@"startStaff"];
			endStaff = [aDecoder decodeIntForKey:@"endStaff"];
			isHidden = NO;
		}
		else {
			startStaff = [aDecoder decodeIntForKey:@"startStaff"];
			endStaff = [aDecoder decodeIntForKey:@"endStaff"];
			isHidden = [aDecoder decodeBoolForKey:@"isHidden"];
	    }
	}
	else {
		if (activity == OPENING_FILE && [CONTROLLER readVersion] <= 88) {
			[aDecoder decodeValuesOfObjCTypes:"ii",&startStaff,&endStaff];
			isHidden = NO;
		}
		else [aDecoder decodeValuesOfObjCTypes:"iic",&startStaff,&endStaff,&isHidden];
	}
    systemBarline = nil;
    return self;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1-(pointSize*.25),y1-(pointSize*.25),pointSize*.5,
         (y2-y1)+(pointSize*.5));
    return theRect;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWBarline\n");
#endif	
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setSystemBarline:systemBarline];
    [newObj setStartStaff:startStaff];
    [newObj setEndStaff:endStaff];
    [newObj setIsHidden:isHidden];
    [newObj setPrevType:prevType];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWBarline *newObj = [[NWBarline allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)setPrevType:(int)pT { prevType = pT; }
    /*******************************/
- (void)setIsHidden:(BOOL)yesOrNo { isHidden = yesOrNo; }
    /*******************************/
#define COND_BL_HEIGHT 24.0
#define COND_BL_HHEIGHT 12.0
- (void)addConductor
{
    float y1Pos = [[[[systemBarline system] staffList] objectAtIndex:startStaff]
        y1] + CONDUCTOR_HEIGHT + COND_BL_HHEIGHT;
    float x1Pos = (float)(int)[systemBarline x1];
     [DRAWER setMusicFont:pointSize];
    switch (routineCode) {
        case BARLINE:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x1Pos :y1Pos - COND_BL_HEIGHT :BARLINE_WIDTH];
            break;
        case DOTTEDBARLINE:
            [DRAWER PSDottedBarline:x1Pos :y1Pos :x1Pos :y1Pos - COND_BL_HEIGHT :pointSize];
            break;
        case THINDOUBLEBARLINE:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x1Pos :y1Pos - COND_BL_HEIGHT :BARLINE_WIDTH];
            [DRAWER drawLineWithWidth:x1Pos - BL_DOUBLE_WIDTH :y1Pos :x1Pos - BL_DOUBLE_WIDTH :y1Pos - COND_BL_HEIGHT :BARLINE_WIDTH];
            break;
        case DOUBLEBARLINE:
            [DRAWER drawLineWithWidth:x1Pos - (DOUBLE_BARLINE_WIDTH * .3) :y1Pos :x1Pos - (DOUBLE_BARLINE_WIDTH * .3) :y1Pos - COND_BL_HEIGHT :DOUBLE_BARLINE_WIDTH];
            [DRAWER drawLineWithWidth:x1Pos - DOUBLE_BARLINE_OFFSET :y1Pos :x1Pos - DOUBLE_BARLINE_OFFSET :y1Pos - COND_BL_HEIGHT :BARLINE_WIDTH];
            break;
        case NOBARLINE:
            break;
        case REPEATEND:
            [DRAWER drawLineWithWidth:x1Pos - (DOUBLE_BARLINE_WIDTH * .3) :y1Pos :x1Pos - (DOUBLE_BARLINE_WIDTH * .3) :y1Pos - COND_BL_HEIGHT :DOUBLE_BARLINE_WIDTH];
            [DRAWER drawLineWithWidth:x1Pos - DOUBLE_BARLINE_OFFSET :y1Pos :x1Pos - DOUBLE_BARLINE_OFFSET :y1Pos - COND_BL_HEIGHT :BARLINE_WIDTH];
            [DRAWER setScriabin:pointSize];
            [DRAWER placeScriabinCharCodeAt:CG_REPEATDOTS :1 :x1Pos - REP_OFFSET :y1Pos - COND_BL_HEIGHT :pointSize ];
            break;
        case REPEATSTART:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x1Pos :y1Pos - COND_BL_HEIGHT :BARLINE_WIDTH];
            [DRAWER drawLineWithWidth:x1Pos - BACK_BARLINE_OFFSET :y1Pos :x1Pos - BACK_BARLINE_OFFSET :y1Pos - COND_BL_HEIGHT :DOUBLE_BARLINE_WIDTH];
            [DRAWER setScriabin:pointSize];
            [DRAWER placeScriabinCharCodeAt:CG_REPEATDOTS :1 :x1Pos + REP_START_OFFSET :y1Pos - COND_BL_HEIGHT :pointSize];
            break;
        case REPEATBOTH:
            [DRAWER drawLineWithWidth:x1Pos - RBACK_BARLINE_OFFSET : y1Pos :x1Pos - RBACK_BARLINE_OFFSET :y1Pos - COND_BL_HEIGHT :REPEAT_WIDTH];
            [DRAWER drawLineWithWidth:x1Pos - RFOR_BARLINE_OFFSET :y1Pos :x1Pos - RFOR_BARLINE_OFFSET :y1Pos - COND_BL_HEIGHT :REPEAT_WIDTH];
            [DRAWER setScriabin:pointSize];
            [DRAWER placeScriabinCharCodeAt:CG_REPEATDOTS :1 :x1Pos - REP_OFFSET :y1Pos - COND_BL_HEIGHT :pointSize ];
            [DRAWER placeScriabinCharCodeAt:CG_REPEATDOTS :1 :x1Pos + REP_START_OFFSET :y1Pos - COND_BL_HEIGHT :pointSize];
            break;
        default:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x1Pos :y1Pos - COND_BL_HEIGHT :BARLINE_WIDTH];
            break;
    }
}
@end
