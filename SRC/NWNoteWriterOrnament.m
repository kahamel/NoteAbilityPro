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
#import "NWNoteWriterOrnament.h"
#import "ornamentDefs.h"
#import "moveArticDefs.h"
extern char guidoString[];
/*******************************/

#define NOTEWIDTH (.3 * pointSize)
#define NOTEHALFWIDTH (.15 * pointSize)
#define LV_WIDTH (pointSize * 1.0)
#define LV_HALFWIDTH (pointSize * .5)
#define LV_HEIGHT (pointSize * .25)
/*******************************/
#define LUTE_XOFFSET (pointSize * .25)
#define LUTE_YOFFSET (pointSize * .25)
#define LUTE_WIDTH (pointSize)
#define LUTE_HEIGHT (pointSize)
#define LUTE_X_OFFSET (pointSize * .14)
#define FLAG_Y_OFFSET (pointSize * .125)
#define LUTE_Y_OFFSET (pointSize * .14)

/*******************************/

@implementation NWNoteWriterOrnament : NWNoteWriterImage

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
            case NW_SIGNA: [self drawSigna]; break;
            case NW_COMMA: [self drawComma]; break;
            case NW_FERM: [self drawFermata1]; break;
            case NW_FERMU: [self drawFermata2]; break;
            case NW_TURN:[self drawTurn]; break;
            case NW_LV: [self drawLVUp]; break;
            case NW_MORD:[self drawMordent]; break;
			case NW_CODA:[self drawCoda]; break;
            case NW_UB:[self drawUpbow]; break;
            case NW_PED:[self drawPed]; break;
            case NW_PEDOFF:[self drawPedOff]; break;
            case NW_DB:[self drawDownbow];	break;
			case NW_TREM1: [self drawTremolo:1]; break;
            case NW_TREM2: [self drawTremolo:2]; break;
            case NW_TREM3: [self drawTremolo:3]; break;
            case NW_REPEAT:[self drawRepeatSign];	break;
			case NW_LUTECHAR: [self drawLute]; break;
			case NW_DOT: [self drawDots]; break;
			case NW_AC:	[self drawAccent]; break;
			case NW_AC2: [self drawAccent]; break;
			case NW_HAT: [self drawHat]; break;
			case NW_HAT2: [self drawHatR]; break;
			case NW_TENUTO: [self drawTenuto]; break;
			case NW_DOTTENUTO: [self drawDotTenuto]; break;
			case NW_TENUTODOT: [self drawTenutoDot]; break;
			case NW_O: [self drawHnOpen]; break;
			case NW_SPIKE: [self drawSpike]; break;
			case NW_SPIKER: [self drawSpikeR]; break;
			case NW_GBR: [self drawGraceBracket]; break;
			case NW_GTR: [self drawGuitarChart]; break;
			case NW_LEDGERU: [self drawLedgerU]; break;
			case NW_LEDGERD: [self drawLedgerD]; break;
			case LVDOWN: [self drawLVDown]; break;
			case TRILLSIMPLE: [self drawTrillSimple]; break;
			case RMORDENT:[self drawReverseMordent]; break;
        }
        [self drawCP];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawLedgerU
{
    float lineHeight = pointSize / 4;
    float yTop = y1 + (numDots * lineHeight);
    float xPos = x1 - NOTEHALFWIDTH;
    [DRAWER PSDrawLedgersUp:xPos : y1 : lineHeight : yTop : pointSize : pointSize :  [DRAWER musicFont]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawLedgerD
{
    float lineHeight = pointSize / 4;
    float yBot = y1 - (numDots * lineHeight);
    float xPos = x1 - NOTEHALFWIDTH;
    [DRAWER PSDrawLedgersDown:xPos : y1 : lineHeight : yBot : pointSize : pointSize :  [DRAWER musicFont]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawGuitarChart
{
    [DRAWER PSGuitarChar:x1 : y1 : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
#define GBR_OFFSET (pointSize * .48)
#define GBR_Y_OFFSET (pointSize * .25)
static char bracketString[7] = {'(',32,32,32,32,')', 0};
- (void)drawGraceBracket
{
    [DRAWER setMusicFont:pointSize * .666];
    [DRAWER placeMusicCharCodeAt:CG_QUARTERHEAD : 1 : x1 - (pointSize * .125) : y1 : pointSize];
    if (isSelected) [DRAWER placeColouredStringAt:[NSString stringWithCString:(char *)bracketString encoding:NSUTF8StringEncoding] : x1 - GBR_OFFSET : y1-GBR_Y_OFFSET : [NSFont fontWithName:@"Helvetica" size:pointSize*.5] : [CONTROLLER selectionColour]];
    else  [DRAWER placeColouredStringAt:[NSString stringWithCString:(char *)bracketString encoding:NSUTF8StringEncoding] : x1 - GBR_OFFSET : y1-GBR_Y_OFFSET : [NSFont fontWithName:@"Helvetica" size:pointSize*.5] : imageColor];
}
/*---------------------------------------*/
/*---------------------------------------*/
#define NW_ACC_YOFFSET (pointSize / 12.0)
- (void)drawAccent
{
    [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 + MACC_XOFF : y1 + MACC_YOFF - NW_ACC_YOFFSET + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSpike
{
    [DRAWER PSspikeAbove:x1 : y1 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSpikeR
{
    [DRAWER PSspikeBelow:x1 : y1 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
#define MDOT3_YOFF (pointSize * -0.05)
- (void)drawDot
{
    [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenuto
{
    [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 + MTENUTO_XOFF : y1 + MTENUTO_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawHat
{
    [DRAWER placeMusicCharCodeAt:CG_HATA : 1 : x1 + MHAT_XOFF : y1 + MHAT_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawHatR
{
    [DRAWER placeMusicCharCodeAt:CG_HATB : 1 : x1 + MHAT_XOFF : y1 + MHAT_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenutoDot
{
    [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_YOFF + xOffset : pointSize];
    [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 - MDOT_XOFF + MTENUTOD_XOFF : y1 - MDOT_YOFF + MTENUTOD_YOFF +
                     xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDotTenuto
{
    [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_BELOW + xOffset : pointSize];
    [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 - MDOT_XOFF + MTENUTOD_XOFF : y1 - MDOT_BELOW +
                     MTENUTOD_YOFF2 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawAccentDot
{
    [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_YOFF + xOffset : pointSize];
    [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 - MDOT_XOFF + MACCENTD_XOFF : y1 - MDOT_YOFF + MACCENTD_YOFF +
                     xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDotAccent
{
    [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_BELOW + xOffset : pointSize];
    [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 - MDOT_XOFF + MACCENTD_XOFF : y1 - MDOT_BELOW + MACCENTD_YOFF2 +
                     xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawAccentTenuto
{
    [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 + MTENUTO_XOFF : y1 + MTENUTO_YOFF + xOffset : pointSize];
    [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 - MTENUTO_XOFF + MACCENTTEN_XOFF : y1 - MTENUTO_YOFF +
                     MACCENTTEN_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenutoAccent
{
    [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 + MTENUTO_XOFF : y1 + MTENUTO_BELOW + xOffset : pointSize];
    [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 - MTENUTO_XOFF + MACCENTTEN_XOFF : y1 - MTENUTO_BELOW +
                     MACCENTTEN_YOFF2 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawHnClosed
{
    [DRAWER placeMusicCharCodeAt:CG_PLUS : 1 : x1 + MHNCLOSED_XOFF : y1 + MHNCLOSED_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawHnOpen
{
    [DRAWER setMusicFont:pointSize / .75];
    [DRAWER placeMusicCharCodeAt:CG_HARMONIC : 1 : x1 + MHNOPEN_XOFF : y1 + MHNOPEN_YOFF + xOffset : (pointSize / .75)];
}

/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawLute
{
    if (isSelected) [DRAWER placeColouredStringAt:[NSString stringWithCString:(char *)luteChar encoding:NSUTF8StringEncoding] : x1 - LUTE_X_OFFSET : y1 : [NSFont fontWithName:@"Tablature" size:pointSize*.6] : [CONTROLLER selectionColour]];
    else [DRAWER placeColouredStringAt:[NSString stringWithCString:(char *)luteChar encoding:NSUTF8StringEncoding] : x1 - LUTE_X_OFFSET : y1 : [NSFont fontWithName:@"Tablature" size:pointSize*.6] : imageColor];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTremolo:(int)numTrem
{
    if (numTrem > 0) {
        [DRAWER PSDrawTrem:x1 : y1 : pointSize : numTrem];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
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
#define NW_FERM_XOFF (pointSize / 12.0)
- (void)drawFermata1
{
    [DRAWER placeMusicCharCodeAt:CG_FERMATAA : 1 : x1 + FERMATA1_XOFF + NW_FERM_XOFF : y1 + FERMATA1_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFermata2
{
    [DRAWER placeMusicCharCodeAt:CG_FERMATAB : 1 : x1 + FERMATA2_XOFF + NW_FERM_XOFF : y1 + FERMATA2_YOFF + xOffset : pointSize];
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
    [DRAWER placeMusicCharCodeAt:CG_CODA : 1 : x1 + CODA_XOFF : y1 + xOffset : pointSize];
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
#define NW_STACC_XOFF (pointSize / 24.0)
#define NW_STACC_YOFF (pointSize / 24.0)

- (void)drawDots
{
    int i;
    float spacing = pointSize * .2;
    for (i = 0; i < numDots; i++)
        [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + (i * spacing) - NW_STACC_XOFF : y1 + NW_STACC_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)setNumDots:(int)num
{
	numDots = num;
}
/*******************************/
- (void)setChar:(char)theChar;
{
    luteChar[0] = theChar;
    luteChar[1] = 0;
}
/*******************************/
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
	float dist;
    if (routineCode == LVUP)
        theRect = NSMakeRect(x1 - pointSize * .25, y1 - pointSize * .25, pointSize * 1.5, pointSize);
    else if (routineCode == LVDOWN)
       theRect = NSMakeRect(x1 - pointSize * .25, y1 - pointSize * .75, pointSize * 1.5, pointSize);
    else if (routineCode == TREMOLO)
        theRect = NSMakeRect(x1 - pointSize * .5, y1 - pointSize, pointSize, pointSize * 1.5);
	else if (routineCode == NW_LEDGERD) {
		dist = (numDots * pointSize * .26);
		theRect = NSMakeRect(x1 - pointSize * .5, y1 - dist, pointSize, dist + 2.0);
	}
	else if (routineCode == NW_LEDGERU) {
		dist = (numDots * pointSize * .26);
		theRect = NSMakeRect(x1 - pointSize * .5, y1 - 2.0, pointSize, dist + 2.0);
	}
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
//            if (numTrem == 1)sprintf((char *)guidoString, "\\trem<8>\n");
//            else if (numTrem == 2)sprintf((char *)guidoString, "\\trem<16>\n");
//            else if (numTrem >= 3)sprintf((char *)guidoString, "\\trem<32>\n");
                break;
    }
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
	[newObj setChar:luteChar[0]];
	[newObj setNumDots:numDots];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterOrnament *newObj = [[NWNoteWriterOrnament allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeBytes:(const uint8_t *)&luteChar length:2 forKey:@"luteChar"];
	    [aCoder encodeInt:numDots forKey:@"numDots"];
	}
	else {
		[aCoder encodeArrayOfObjCType:"c" count:2 at:&luteChar];
		[aCoder encodeValuesOfObjCTypes:"i", &numDots];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		NSUInteger length;
		int i;
		const uint8_t *data = [aDecoder decodeBytesForKey:@"luteChar" returnedLength:&length];
		for (i = 0; i < length && i < 2; ++i) luteChar[i] = data[i];
		numDots = [aDecoder decodeIntForKey:@"numDots"];
	}
	else {
	    [aDecoder decodeArrayOfObjCType:"c" count:2 at:&luteChar];
		[aDecoder decodeValuesOfObjCTypes:"i", &numDots];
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
