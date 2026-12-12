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
#import "ornamentDefs.h"
#import "Drawer.h"
extern char guidoString[];
/*******************************/
#define LV_WIDTH (pointSize * 1.0)
#define LV_HALFWIDTH (pointSize * .5)
#define LV_HEIGHT (pointSize * .25)
/*******************************/

@implementation NWOrnament : NWImage

/*******************************/
/*******************************/
- (id)init
{
    self = [super init];
    if (self) xOffset = 0.0;	/* used as a y offset in this object */
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        [DRAWER setMusicFont:pointSize];
        switch(routineCode) {
            case SIGNA: [self drawSigna]; break;
            case COMMA: [self drawComma]; break;
            case STACCATO: [self drawStaccato]; break;
            case FERMATAABOVE: [self drawFermata1]; break;
            case FERMATABELOW: [self drawFermata2]; break;
            case TURN:[self drawTurn]; break;
            case MORDENT:[self drawMordent]; break;
            case RMORDENT:[self drawReverseMordent]; break;
            case CODA:[self drawCoda]; break;
            case UPBOW:[self drawUpbow]; break;
            case DOWNBOW:[self drawDownbow];	break;
            case REPEATSIGN:[self drawRepeatSign];	break;
            case PED:[self drawPed]; break;
            case PEDOFF:[self drawPedOff]; break;
            case LVUP: [self drawLVUp]; break;
            case LVDOWN: [self drawLVDown]; break;
            case TREMOLO: [self drawTremolo]; break;
            case TRILLSIMPLE: [self drawTrillSimple]; break;
			case HOOK: [self drawHook]; break;
            case NEUME_BL0:
            case NEUME_BL1:
            case NEUME_BL2:
            case NEUME_BL3:
            case NEUME_BL4:
            case NEUME_BL5:
            case NEUME_BL6:
            case NEUME_BL7:
            case NEUME_BL8:
            case NEUME_BL9: [self drawNeumeRests]; break;
            
        }
        [self drawCP];
    }
}
#define STAFFLINE (pointSize * 0.25)
#define REST_THICKNESS (pointSize / 48.0)
/*******************************/
- (void) drawNeumeRests
{
    switch (routineCode) {
        case NEUME_BL0:
            [DRAWER drawLineWithWidth:x1 :y1 + (STAFFLINE * 2) : x1 :y1 - (STAFFLINE * 2) :REST_THICKNESS];
            break;
        case NEUME_BL1:
            [DRAWER drawLineWithWidth:x1 :y1 + (STAFFLINE * 1) : x1 :y1 - (STAFFLINE * 1) :REST_THICKNESS];
            break;
        case NEUME_BL2:
            [DRAWER drawLineWithWidth:x1 :y1 + (STAFFLINE * 1) : x1 :y1 - (STAFFLINE * 0.5) :REST_THICKNESS];
            break;
        case NEUME_BL3:
            [DRAWER drawLineWithWidth:x1 :y1 + (STAFFLINE * 1) : x1 :y1 :REST_THICKNESS];
            break;
        case NEUME_BL4:
            [DRAWER drawLineWithWidth:x1 :y1 + (STAFFLINE * 1) : x1 :y1 + (STAFFLINE * 0.5) :REST_THICKNESS];
            break;
        case NEUME_BL5:
            [DRAWER drawLineWithWidth:x1 :y1 + (STAFFLINE * .5) : x1 :y1 :REST_THICKNESS];
            break;
    }
}
/*******************************/
- (void)drawHook
{
    [DRAWER PSDrawHook:x1 : y1 : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTremolo
{
    if (numTrem > 0) {
        [DRAWER PSDrawTrem:x1 : y1 : pointSize : numTrem];
    }
}
/*******************************/
- (void)drawLVDown
{
 float x2Pos, x3Pos, y2Pos, y3Pos;
    y3Pos = y1;
    x3Pos = x1 + LV_WIDTH;
    x2Pos = x1 + LV_HALFWIDTH;
    y2Pos = y1 - LV_HEIGHT;
    [DRAWER PSSlur:x1 :y1 :x2Pos :y2Pos :x3Pos :y3Pos :pointSize :pointSize * [NSApp slurThickness]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawLVUp
{
    float x2Pos, x3Pos, y2Pos, y3Pos;
    y3Pos = y1;
    x3Pos = x1 + LV_WIDTH;
    x2Pos = x1 + LV_HALFWIDTH;
    y2Pos = y1 + LV_HEIGHT;
    [DRAWER PSSlur:x1 :y1 :x2Pos :y2Pos :x3Pos :y3Pos :pointSize :pointSize * [NSApp slurThickness]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSigna
{
    [DRAWER placeMusicCharCodeAt:CG_SIGNA : 1 : x1 + SIGNA_XOFF : y1 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)drawRepeatSign
{
    [DRAWER placeMusicCharCodeAt:CG_REPEATSIGN : 1 : x1 + REPEAT_XOFF : y1 + REPEAT_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawComma
{
    [DRAWER placeMusicCharCodeAt:CG_COMMA : 1 : x1 + COMMA_XOFF : y1 + COMMA_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawStaccato
{
    [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + ORNDOT_XOFF : y1 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFermata1
{
    [DRAWER placeMusicCharCodeAt:CG_FERMATAA : 1 : x1 + FERMATA1_XOFF : y1 + FERMATA1_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFermata2
{
    [DRAWER placeMusicCharCodeAt:CG_FERMATAB : 1 : x1 + FERMATA2_XOFF : y1 + FERMATA2_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTurn
{
    [DRAWER placeMusicCharCodeAt:CG_TURN : 1 : x1 + TURN_XOFF : y1 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMordent
{
    [DRAWER placeMusicCharCodeAt:CG_MORDENT : 1 : x1 + MORDENT_XOFF : y1 + MORDENT_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawReverseMordent
{
    [DRAWER placeMusicCharCodeAt:CG_REVERSEMORDENT : 1 : x1 + MORDENT_XOFF : y1 + MORDENT_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCoda
{
    [DRAWER placeMusicCharCodeAt:CG_CODA: 1 : x1 + CODA_XOFF : y1 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawUpbow
{
    [DRAWER placeMusicCharCodeAt:CG_UPBOW : 1 : x1 + UPBOW_XOFF : y1 + UPBOW_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDownbow
{
    [DRAWER placeMusicCharCodeAt:CG_DOWNBOW : 1 : x1 + DOWNBOW_XOFF : y1 + DOWNBOW_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawPed
{
    [DRAWER placeMusicCharCodeAt:CG_PED : 1 : x1 + PED_XOFF : y1 + PED_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTrillSimple
{
    [DRAWER placeMusicCharCodeAt:CG_TRILL : 1 : x1 - (pointSize/3.42) : y1 - (pointSize/6.0) : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawPedOff
{
    [DRAWER placeMusicCharCodeAt:CG_PEDOFF : 1 :  x1 + PEDOFF_XOFF : y1 + PEDOFF_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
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
- (void)setNumTrem:(int)nTrem
{
    numTrem = nTrem;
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
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace]) + xOffset];
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    if (routineCode == LVUP)
        theRect = NSMakeRect(x1 - pointSize * .25, y1 - pointSize * .25, pointSize * 1.5, pointSize);
    else if (routineCode == LVDOWN)
       theRect = NSMakeRect(x1 - pointSize * .25, y1 - pointSize * .75, pointSize * 1.5, pointSize);
    else if (routineCode == TREMOLO)
        theRect = NSMakeRect(x1 - pointSize * .5, y1 - pointSize, pointSize, pointSize * 1.5);
    else theRect = NSMakeRect(x1 - pointSize * .5, y1 - pointSize * .5, pointSize, pointSize);
     return theRect;
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    [stream appendFormat:@"\"#X\", \"insert\", \"symbol\", %d, \";\", \";\"", routineCode - SIGNA];
 	return YES;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short xPos = (short)(nWXCoord((int)x1));
    short yPos = (short)([CONVERTER nWYCoord:(int)y1]);
    switch (routineCode) {
        case SIGNA: writeNWSigna(xPos, yPos, outStream); break;
        case COMMA: writeNWComma(xPos, yPos, outStream); break;
        case STACCATO: writeNWDots(xPos, yPos, 1, outStream); break;
        case FERMATAABOVE: writeNWFermataAbove(xPos, yPos, outStream); break;
        case FERMATABELOW: writeNWFermataBelow(xPos, yPos, outStream); break;
        case TURN: writeNWTurn(xPos, yPos, outStream); break;
        case MORDENT: writeNWMordent(xPos, yPos, outStream); break;
        case RMORDENT: writeNWMordent(xPos, yPos, outStream); break;
        case CODA: writeNWCoda(xPos, yPos, outStream); break;
        case UPBOW: writeNWUpBow(xPos, yPos, outStream); break;
        case DOWNBOW: writeNWDownBow(xPos, yPos, outStream); break;
        case REPEATSIGN: writeNWRepeat(xPos, yPos, outStream); break;
        case PED: writeNWPedal(xPos, yPos, outStream); break;
        case PEDOFF: writeNWPedOff(xPos, yPos, outStream); break;
    }
}
- (void)buildGuido:(NSMutableString *)stream
{
    guidoString[0] = 0;
    switch (routineCode) {
        case SIGNA: sprintf((char *)guidoString, "\\signa\n");break;
        case COMMA:sprintf((char *)guidoString, "\\breathMark\n");break;
        case STACCATO:sprintf((char *)guidoString, "\\stacc\n");break;
        case FERMATAABOVE:sprintf((char *)guidoString, "\\fermata\n");break;
        case FERMATABELOW:sprintf((char *)guidoString, "\\fermata\n");break;
        case TURN:sprintf((char *)guidoString, "\\turn\n");break;
        case MORDENT:sprintf((char *)guidoString, "\\mord\n");break;
        case RMORDENT:sprintf((char *)guidoString, "\\mord\n");break;
        case CODA:sprintf((char *)guidoString, "\\coda\n");break;
        case UPBOW:sprintf((char *)guidoString, "\\upBow\n");break;
        case DOWNBOW:sprintf((char *)guidoString, "\\downBow\n");break;
        case REPEATSIGN:sprintf((char *)guidoString, "\\repeatMeasure\n");break;
        case PED: sprintf((char *)guidoString, "\\pedal\n");break;
        case PEDOFF:sprintf((char *)guidoString, "\\pedalOff\n");break;
        case LVUP:sprintf((char *)guidoString, "\\lv\n");break;
        case LVDOWN:sprintf((char *)guidoString, "\\lv\n");break;
        case TREMOLO:
            if (numTrem == 1)sprintf((char *)guidoString, "\\trem<8>\n");
            else if (numTrem == 2)sprintf((char *)guidoString, "\\trem<16>\n");
            else if (numTrem >= 3)sprintf((char *)guidoString, "\\trem<32>\n");
                break;
    }
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setNumTrem:numTrem];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWOrnament *newObj = [[NWOrnament allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:numTrem forKey:@"numTrem"];
	}
	else {
 	   [aCoder encodeValueOfObjCType:"i" at:&numTrem];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
	    if (activity == OPENING_FILE && rVersion < 100) numTrem = 0;
	    else numTrem = [aDecoder decodeIntForKey:@"numTrem"];
	}
	else {
	    if (activity == OPENING_FILE && rVersion < 100) numTrem = 0;
	    else [aDecoder decodeValuesOfObjCTypes:"i", &numTrem];
	}
    return self;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWOrnament\n");
#endif	

}
/*******************************/
@end
