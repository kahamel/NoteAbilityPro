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
extern char guidoString[];
/*******************************/
/*******************************/
/*******************************/
#define TS_WIDTH2 (pointSize * .65)
#define TS_DOUBLEWIDTH (pointSize * .9)
#define TS_HEIGHT (pointSize)
#define TS_XOFFSET2 (pointSize * .25)
#define TS_DOUBLEXOFFSET (pointSize * .375)
#define TS_YOFFSET (pointSize * .5)
#define DOUBLE_DIGIT_ADD (pointSize *.125)
#define BARLINE_XOFFSET (pointSize * .3)
#define BRACE_XOFFSET (pointSize * .3)
#define COFF_X (pointSize / 6)
#define COFF_Y (pointSize / 4)
/*******************************/

@implementation NWTimeSig

/*******************************/
- (id)init
{
    self = [super init];
    if (self) routineCode = TIMESIG;
    return self;
}
/*******************************/
#define TS_INCREMENT (pointSize *.85)
#define TS_INCREMENT2 (pointSize * 1.7)
#define PLUS_SIZE (pointSize * .6)
#define PLUSY_OFFSET (pointSize / 6)
#define PLUS_INCREMENT (pointSize * .3)
#define PLUS_INCREMENT2 (pointSize * 1.15)
#define TS_EXTRA (pointSize * .85)
#define DOUBLE_WIDTH (pointSize * 1.3)
#define TRIPLE_WIDTH (pointSize * 2.5)
#define QUAD_WIDTH (pointSize * 3.5)
#define QUINT_WIDTH (pointSize * 4.5)
#define SEX_WIDTH (pointSize * 5.5)
/*******************************/
- (void)drawImage
{
    int n1,n2,n3,n4,n5,n6,de1,de2,de3,de4,de5,de6,val;
    if (NSIntersectsRect(imageBounds, updateRect)) {
        n1 = n2 = n3 = n4 = n5 = n6 = de1 = de2 = de3 = de4 = de5 = de6 = 0;
        val = num;
        if (val == NEW_COMMON_CODE) {
			n1 = NEW_COMMON_CODE;
			val -= NEW_COMMON_CODE;		
		}
        else if (val == NEW_CUT_CODE) {
			n1 = NEW_CUT_CODE;
			val -= NEW_CUT_CODE;		
		}
        else {
			if (val >= TSSIX_MULT) {
				n6 = val / TSSIX_MULT;
				val = val % TSSIX_MULT;
			}
			if (val >= TSFIVE_MULT) {
				n5 = val / TSFIVE_MULT;
				val = val % TSFIVE_MULT;
			}
			if (val >= TSFOUR_MULT) {
				n4 = val / TSFOUR_MULT;
				val = val % TSFOUR_MULT;
			}
			if (val >= TSTHREE_MULT) {
				n3 = val / TSTHREE_MULT;
				val = val % TSTHREE_MULT;
			}
			if (val >= TSTWO_MULT) {
				n2 = val / TSTWO_MULT;
				val = val % TSTWO_MULT;
			}
			n1 = val;
			val = type;
			if (val >= TSSIX_MULT) {
				de6 = val / TSSIX_MULT;
				val = val % TSSIX_MULT;
			}
			if (val >= TSFIVE_MULT) {
				de5 = val / TSFIVE_MULT;
				val = val % TSFIVE_MULT;
			}
			if (val >= TSFOUR_MULT) {
				de4 = val / TSFOUR_MULT;
				val = val % TSFOUR_MULT;
			}
			if (val >= TSTHREE_MULT) {
				de3 = val / TSTHREE_MULT;
				val = val % TSTHREE_MULT;
			}
			if (val >= TSTWO_MULT) {
				de2 = val / TSTWO_MULT;
				val = val % TSTWO_MULT;
			}
			de1 = val;
		}
        [self setColor];
        [self drawTSAt:n1 :de1 :x1];
        if (n2 && de2) {
            [self drawPlusAt:x1 + PLUS_INCREMENT];
            [self drawTSAt:n2 :de2 :x1 + TS_INCREMENT];
        }
        if (n3 && de3) {
            [self drawPlusAt:x1 + PLUS_INCREMENT2];
            [self drawTSAt:n3 :de3 :x1 + TS_INCREMENT2];      
        }
        if (n4 && de4) {
            [self drawPlusAt:x1 + PLUS_INCREMENT2 + TS_EXTRA];
            [self drawTSAt:n4 :de4 :x1 + TS_INCREMENT2 + TS_EXTRA];      
        }
        if (n5 && de5) {
            [self drawPlusAt:x1 + PLUS_INCREMENT2 + TS_EXTRA + TS_EXTRA];
            [self drawTSAt:n5 :de5 :x1 + TS_INCREMENT2 + TS_EXTRA + TS_EXTRA];      
        }
        if (n6 && de6) {
            [self drawPlusAt:x1 + PLUS_INCREMENT2 + TS_EXTRA + TS_EXTRA + TS_EXTRA];
            [self drawTSAt:n6 :de6 :x1 + TS_INCREMENT2 + TS_EXTRA + TS_EXTRA + TS_EXTRA];      
        }
        [self drawCP];
    }
}
/*******************************/
- (void)drawPlusAt:(float)x
{
//    [[NSFont fontWithName:@"Helvetica-Bold" size:PLUS_SIZE] set];
    x -= (pointSize * .06);
    [DRAWER placeCharAt:"+" : x : y1 - PLUSY_OFFSET : [NSFont fontWithName:@"Helvetica-Bold" size:PLUS_SIZE]];
}
/*******************************/
- (void)drawTSAt:(int)n :(int)d :(float)xPos
{
    if (n == NEW_CUT_CODE) {
        [DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_CUTTIME : 1 : xPos-COFF_X : y1 : pointSize];
    }
    else if (n == NEW_COMMON_CODE) {
        [DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_COMMONTIME : 1 : xPos-COFF_X : y1 : pointSize];
    }
    else {
       [DRAWER PSDrawTS:xPos : y1 : n : d : pointSize : [DRAWER musicFont]];
    }
}
/*******************************/
- (void)setOffset:(System *)system
{
	if (!barline) xOffset = 0.0;
	else  xOffset = ([barline isKindOfClass:[NWSystemBarline class]] ?
					 BRACE_XOFFSET : BARLINE_XOFFSET);
    xOffset += [system pastKeySig:measureNum];
    if (num > 9 || type > 9) xOffset += DOUBLE_DIGIT_ADD;
}
/*******************************/
- (void)setBarline:(id)theBarline
{
    barline = theBarline;
}
/*******************************/
- (void)setNum:(int)theNum
{
    num = theNum;
}
/*******************************/
- (void)setTSType:(int)theType
{
    type = theType;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
	if (num == NEW_CUT_CODE || num == NEW_COMMON_CODE)  
		theRect = NSMakeRect(x1 - TS_DOUBLEXOFFSET, y1 - TS_YOFFSET, TS_DOUBLEWIDTH, TS_HEIGHT);
	else if (num > TSSIX_MULT)
        theRect = NSMakeRect(x1 - TS_DOUBLEXOFFSET, y1 - TS_YOFFSET, SEX_WIDTH+TS_DOUBLEXOFFSET, TS_HEIGHT);
	else if (num > TSFIVE_MULT)
        theRect = NSMakeRect(x1 - TS_DOUBLEXOFFSET, y1 - TS_YOFFSET, QUINT_WIDTH+TS_DOUBLEXOFFSET, TS_HEIGHT);
	else if (num > TSFOUR_MULT)
        theRect = NSMakeRect(x1 - TS_DOUBLEXOFFSET, y1 - TS_YOFFSET, QUAD_WIDTH+TS_DOUBLEXOFFSET, TS_HEIGHT);
    else if (num > TSTHREE_MULT)
        theRect = NSMakeRect(x1 - TS_DOUBLEXOFFSET, y1 - TS_YOFFSET, TRIPLE_WIDTH+TS_DOUBLEXOFFSET, TS_HEIGHT);
    else if (num > TSTWO_MULT)
        theRect = NSMakeRect(x1 - TS_DOUBLEXOFFSET, y1 - TS_YOFFSET, DOUBLE_WIDTH+TS_DOUBLEXOFFSET, TS_HEIGHT);
    else
        theRect = NSMakeRect(x1 - TS_DOUBLEXOFFSET, y1 - TS_YOFFSET, TS_DOUBLEWIDTH, TS_HEIGHT);
    return theRect;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
	if (!barline) x1 = x2 = x1Pos + xOffset;
    else x1 = x2 = [barline x1] + xOffset;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = y1Pos;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
	if (!barline) xOffset = 0.0;
    else xOffset = pos.x - [barline x1];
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
- (void)adjustToSpine
{
	if (barline)  {
		[self setx1:[barline x1] + xOffset];
		[self getExtendedEraseRect];
	}
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self getExtendedEraseRect];
}
/*******************************/
- (float)width
{
    if (num > TSSIX_MULT) return SEX_WIDTH;
    else if (num > TSFIVE_MULT) return QUINT_WIDTH;
    else if (num > TSFOUR_MULT) return QUAD_WIDTH;
    else if (num > TSTHREE_MULT) return TRIPLE_WIDTH;
    else if (num > TSTWO_MULT) return DOUBLE_WIDTH;
    else if (num > 9 || type > 9) return TS_DOUBLEWIDTH;
    else return TS_WIDTH2;
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    if (voiceNum == 0) {
        [stream appendFormat:@"\"#X\", \"insert\", \"timesig\", %d, %d, \";\", \";\"",  num, type];
        return YES;
    }
    return NO;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    if (num == NEW_CUT_CODE) {
        writeNWCutTime((short)(nWXCoord((int)x1)),
                       (short)(nWGrid([CONVERTER nWYCoord:(int)y1])), outStream);
    }
    else if (num == NEW_COMMON_CODE) {
        writeNWCommonTime((short)(nWXCoord((int)x1)),
                          (short)(nWGrid([CONVERTER nWYCoord:(int)y1])), outStream);
    }
    else {
        writeNWTimeSig((short)(nWXCoord((int)x1)),
                       (short)(nWGrid([CONVERTER nWYCoord:(int)y1])),(short)num,
                       (short)type, outStream);
    }
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream;
{
    int displayNum = num;
    int displayType = type;
	
    if (displayNum == NEW_CUT_CODE) {displayNum = CUT_VALUE; type = CUT_VALUE;}
    else if (displayNum == NEW_COMMON_CODE) {displayNum = COMMON_VALUE; displayType = COMMON_VALUE;}
    sprintf((char *)guidoString, "\\meter<\"%d/%d\">\n", displayNum, displayType);
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (id)barline { return barline; }
- (int)num { return num; }
- (int)timeSigType { return type; }
/*******************************/
/* barline needs to be properly connected use a measure number */
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:num forKey:@"num"];
	    [aCoder encodeInt:type forKey:@"type"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ii",&num,&type];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    float dummy;
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		if (activity == OPENING_FILE && rVersion <= 51) {
			num = [aDecoder decodeIntForKey:@"num"];
			type = [aDecoder decodeIntForKey:@"type"];
			dummy = [aDecoder decodeFloatForKey:@"dummy"];
		}
		else {
			num = [aDecoder decodeIntForKey:@"num"];
			type = [aDecoder decodeIntForKey:@"type"];
		}
	}
	else {
		if (activity == OPENING_FILE && rVersion <= 51) {
			[aDecoder decodeValuesOfObjCTypes:"iif",&num,&type,&dummy];
		}
		else [aDecoder decodeValuesOfObjCTypes:"ii",&num,&type];
	}
//    if (activity == OPENING_FILE && rVersion < 151){
//        encodeNum = num;
//       encodeDenom = type;
//    }
//    else [aDecoder decodeValuesOfObjCTypes:"ii",&encodeNum,&encodeDenom];
    if (activity == OPENING_FILE && rVersion < 293) {
		if (num == CUT_CODE || num == 3300 ) {
			NSLog(@"TS updated Cut Code");
			num = NEW_CUT_CODE;
		}
		else if(num == COMMON_CODE || num == 3400) {
			NSLog(@"TS updated Common Code");
			num = NEW_COMMON_CODE;
		}
		
	}
    barline = nil;
    return self;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
    score = theScore;
    [self setBarline:[theScore barlineBeforeMeasure:measureNum]];
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setNum:num];
    [newObj setTSType:type];
//    [newObj setEncodeNum:encodeNum];
//    [newObj setEncodeDenom:encodeDenom];
    [newObj setBarline:barline];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWTimeSig *newObj = [[NWTimeSig allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWTimeSig\n");
#endif	

}
/*******************************/

@end
