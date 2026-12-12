/*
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
 */


#import "NWAll.h"
#import "CypherView.h"
#import "NWCypher.h"
#import "SymbolView.h"
#include "fontEnums.h"
#import "CypherSymbolsDefs.h"


static NWCypher *savedImage = nil;


@implementation CypherView

/*********************************************************************/


static float noteDurationArray[CC_NUM_DUR_VALS] = {4.0, 3.0, 2.0, 1.5, 1.0, 0.75, 0.5, 0.375, 0.25, 0.125};
static NSString *keyArray[NUM_KEYS] = { @"Cb", @"Gb", @"Db", @"Ab", @"Eb", @"Bb", @"F", @"C", @"G", @"D", @"A", @"E", @"B", @"F#", @"C#" };
static int keyStartArray[NUM_KEYS] = { 59, 66, 61, 68, 63, 70, 65, 60, 67, 62, 69, 64, 59, 66, 61};

/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
	
	self = [super initWithFrame:frameRect];
    if (self) {
        mainCypher = [[CypherStruct alloc] init];
        pointSize = CC_VIEW_PT_SIZE;
        keyStart = keyStartArray[KEYS_OFFSET];
    }
    return self;
}
/*********************************************************************/
- (IBAction)sendMatrixOrnValue:(id)selectedCell; //gets the matrix ornament value
{
    [self setNeedsDisplay:YES];
}

- (IBAction)setExtender:(id)sender
{
    [mainCypher setScaleDegree:EXTENDER];
    [self setNeedsDisplay:YES];
}

/*********************************************************************/
- (void)setNumber:(int)whichCypher :(int)whichNumber
{
 	if (whichCypher == MAIN) [mainCypher setScaleDegree:whichNumber];
	else if (whichCypher == ORN1) {
		if (![mainCypher orn1]) {
			[mainCypher passOrnStruct:[[OrnStruct alloc] init] :ORN1];
			int oct = (int)[orn1Octaves selectedTag];
			[[mainCypher orn1] setOctave: oct];
		}
		[[mainCypher orn1] setScaleDegree:whichNumber];
	}
	else if (whichCypher == ORN2) {
		if (! [mainCypher orn2]) {
			[mainCypher passOrnStruct:[[OrnStruct alloc] init] :ORN2];
			int oct = (int)[orn2Octaves selectedTag];
			[[mainCypher orn2] setOctave: oct];
		}
		[[mainCypher orn2] setScaleDegree:whichNumber];
	}
	else if (whichCypher == ORN3) {
		if (! [mainCypher orn3]) {
			[mainCypher passOrnStruct:[[OrnStruct alloc] init] :ORN3];
			int oct = (int)[orn3Octaves selectedTag];
			[[mainCypher orn3]  setOctave: oct];
		}
		[[mainCypher orn3] setScaleDegree:whichNumber];
    }
    else if (whichCypher == GIFT) {
		if (! [mainCypher gift]) {
 			[mainCypher passOrnStruct:[[OrnStruct alloc] init] :GIFT];
            int oct = (int)[giftOctaves selectedTag];
			[[mainCypher gift]  setOctave:oct];
        }
        [[mainCypher gift] setScaleDegree:whichNumber];
        
	}
	[self setNeedsDisplay:YES];
}
/*********************************************************************/
- (IBAction)sendPitchNumber:(id)sender; //gets the pitch number
{
    [self setNumber:(int)[sender tag] :(int)[sender selectedTag]];
}
/*********************************************************************/
- (IBAction)sendDurationTagValue:(id)sender; //gets duration of note
{
	NSInteger tag = [sender selectedTag];
	
	[mainCypher setNoteType:(int)tag];
	[self setNeedsDisplay:YES];
}
/*********************************************************************/

- (IBAction)sendAccidentalTagValue:(id)sender;
{
	NSInteger whichCypher = [sender tag];
    
    if ([sender selectedTag] == ACC_BUTTON) {
        BOOL state = [(NSButtonCell *)[sender selectedCell] state];
        switch (whichCypher) {
            case MAIN: [mainCypher setAccBracketOn:state]; break;
            case ORN1: if (![mainCypher orn1]) [mainCypher passOrnStruct:[[OrnStruct alloc] init] :ORN1];
                [[mainCypher orn1] setAccBracketOn:state]; break;
            case ORN2: if (![mainCypher orn2]) [mainCypher passOrnStruct:[[OrnStruct alloc] init] :ORN2];
                [[mainCypher orn2] setAccBracketOn:state]; break;
            case ORN3: if (![mainCypher orn3]) [mainCypher passOrnStruct:[[OrnStruct alloc] init] :ORN3];
                [[mainCypher orn3] setAccBracketOn:state]; break;
            case GIFT: if (![mainCypher gift]) [mainCypher passOrnStruct:[[OrnStruct alloc] init] :GIFT];
                [[mainCypher gift] setAccBracketOn:state]; break;
         }
    }
    else {
        switch (whichCypher) {
            case MAIN: [mainCypher setCypherAccidental:(int)[sender selectedTag]]; break;
            case ORN1: if (![mainCypher orn1]) [mainCypher passOrnStruct:[[OrnStruct alloc] init] :ORN1];
                [[mainCypher orn1] setCypherAccidental:(int)[sender selectedTag]]; break;
            case ORN2: if (![mainCypher orn2]) [mainCypher passOrnStruct:[[OrnStruct alloc] init] :ORN2];
                [[mainCypher orn2] setCypherAccidental:(int)[sender selectedTag]]; break;
            case ORN3: if (![mainCypher orn3]) [mainCypher passOrnStruct:[[OrnStruct alloc] init] :ORN3];
                [[mainCypher orn3] setCypherAccidental:(int)[sender selectedTag]]; break;
            case GIFT: if (![mainCypher gift]) [mainCypher passOrnStruct:[[OrnStruct alloc] init] :GIFT];
                [[mainCypher gift] setCypherAccidental:(int)[sender selectedTag]]; break;
        }
    }
	[self setNeedsDisplay:YES];
}
/*********************************************************************/
- (IBAction)sendRegisterNumber:(id)sender; //gets the register number
{
	int tag = (int)[sender selectedTag];
	if ([sender tag] == MAIN) [mainCypher setOctave:tag];
	else if ([sender tag] == ORN1 && [mainCypher orn1]) {
		[[mainCypher orn1] setOctave: tag];
	}
	else if ([sender tag] == ORN2 && [mainCypher orn2]) {
		[[mainCypher orn2] setOctave: tag];
	}
	else if ([sender tag] == ORN3 && [mainCypher orn3]) {
		[[mainCypher orn3] setOctave: tag];
	}
	else if ([sender tag] == GIFT && [mainCypher gift]) {
		[[mainCypher gift] setOctave: tag];
	}
	[self setNeedsDisplay:YES];
}
/******************************************************************/
- (int)beamsFromType:(int) type
{
    if (![includeDurationOutlet state]) return 0;
	if (type <= CYPHER_Q) return 0;
	else if (type <= CYPHER_E) return 1;
	else if (type <= CYPHER_S) return 2;
	else return 3;
}
/*********************************************************************/
- (void)drawMainCypher:(CypherStruct *)cypherStruct :(float)xPos :(float)yPos
{
	int numDots = abs([cypherStruct octave]);
	BOOL above = ([cypherStruct octave] > 0 ? YES : NO);
	int numberOfBeams = [self beamsFromType:[cypherStruct noteType]];
	
	int i;
	char lString[4];
    int scaleDegree = [cypherStruct scaleDegree];

    
     if (scaleDegree == EXTENDER) {
        [DRAWER PSDrawBeam:xPos - (pointSize * EXTENDER_XOFF) : yPos - (pointSize * EXTENDER_YOFF) : xPos + (pointSize * EXTENDER_XOFF2) : yPos - (pointSize * EXTENDER_YOFF) : pointSize * EXTENDER_THICKNESS];
    }
    else if (scaleDegree == CCPERCUSSIONSYMBOL) {
        sprintf((char *)lString, "X");
        if ([imageSizeOutlet selectedTag] == 0) {
            [DRAWER placeNormalCharAt:(char *)lString : xPos - (pointSize * X_CHAR_XOFF) : yPos - (pointSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pointSize]];
        }
        else {
            [DRAWER placeFatCharAt:(char *)lString : xPos - (pointSize * X_CHAR_XOFF) : yPos - (pointSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pointSize]];
        }
        
    }
	else {
		sprintf((char *)lString, "%d", [cypherStruct scaleDegree]);
        
        if ([imageSizeOutlet selectedTag] == 0) {
               [DRAWER placeNormalCharAt:(char *)lString : xPos - (pointSize * CHAR_XOFF) : yPos - (pointSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pointSize]];
            }
            else {
                [DRAWER placeFatCharAt:(char *)lString : xPos - (pointSize * CHAR_XOFF) : yPos - (pointSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pointSize]];
            }
    }
    if ([includeDurationOutlet state])[self drawDurationFromNoteType:xPos  :yPos  :[mainCypher noteType] :pointSize];
    sprintf((char *)lString,".");
    float dotPos = yPos;
    if ([imageSizeOutlet selectedTag] == 1) dotPos -= (pointSize * DOT_POS_OFF);
    if ([mainCypher scaleDegree] != 0 && [mainCypher scaleDegree] < CCPERCUSSIONSYMBOL) {
        for (i= 1;i<=numDots;i++) {
            if (above) {
                [DRAWER placeNormalCharAt:(char *)lString : xPos - (pointSize * REGISTER_DOT_XOFF) : dotPos + (pointSize * REGISTER_DOT_Y_ABOVE)+ (i * (pointSize * DOT_SPACING))  : [NSFont fontWithName:@"Times-Roman" size:(DOT_SIZE * pointSize)]];
            }
            else {
                [DRAWER placeNormalCharAt:(char *)lString : xPos - (pointSize * REGISTER_DOT_XOFF) : yPos - (pointSize * REGISTER_DOT_Y_BELOW) - ((numberOfBeams * (pointSize * CYPHER_BEAM_DIST)) + (i * (pointSize * DOT_SPACING))) : [NSFont fontWithName:@"Times-Roman" size:(DOT_SIZE * pointSize)]];
            }
        }
        if ([mainCypher cypherAccidental] != NOACC) {
          if ([imageSizeOutlet selectedTag] == 0) {
               [self drawCypherAcc:xPos :yPos :[mainCypher cypherAccidental] :[mainCypher accBracketOn] :pointSize];
            }
            else {
                [self drawCypherAcc:xPos - (pointSize * CYPHER_ACC_XOFF) :yPos - (pointSize * CYPHER_ACC_YOFF) :[mainCypher cypherAccidental] :[mainCypher accBracketOn] :pointSize * CYPHER_POINTSIZE];
            }
        }
    }

}
/*********************************************************************/
- (void)drawHook:(float)xPos :(float)yPos :(float)xPos2 :(float)yPos2
{
    float dx = xPos2 - xPos;
    float dy = yPos - yPos2;
    [[mainCypher orn1] setHookType:(int)[ornHookMatrix selectedTag]];
    switch ([ornHookMatrix selectedTag]) {
        case 0:
             [DRAWER PSCurve5:xPos : yPos : xPos : yPos : xPos2 : yPos2 : xPos : yPos2 + (dy * HOOK_CURVE)  : xPos + (dx * HOOK_CURVE) : yPos2 : (pointSize * HOOK_POINTSIZE)];
             break;
         case 1:
              [DRAWER drawSquareHook:xPos : yPos : xPos2 : yPos2 : (pointSize * HOOK_POINTSIZE)];
             break;
         case 2:
             xPos2 -= (pointSize * HOOK_XOFF);
              [DRAWER PSCurve5Arrow:xPos : yPos : xPos : yPos : xPos2 : yPos2 : xPos : yPos2 + (dy * HOOK_CURVE)  : xPos + (dx * HOOK_CURVE) : yPos2 : (pointSize * HOOK_POINTSIZE) : pointSize * HOOK_ARROW];
             break;
         case 3:
             xPos2 -= (pointSize * HOOK_XOFF);
              [DRAWER drawSquareHookArrow:xPos : yPos : xPos2 : yPos2 : (pointSize * HOOK_POINTSIZE) : pointSize * HOOK_ARROW];
             break;
         case 4:
             xPos2 -= (pointSize * HOOK_XOFF);
              [DRAWER drawAngleArrow:xPos : yPos : xPos2 : yPos2 : (pointSize * HOOK_POINTSIZE) : pointSize * HOOK_ARROW];
             break;
         default:
             break;
	}
}
/*********************************************************************/
- (void)drawGiftHook:(float)xPos :(float)yPos :(float)xPos2 :(float)yPos2
{
    float dx = xPos2 - xPos;
    float dy = yPos2 - yPos;
    [[mainCypher gift] setHookType:(int)[giftHookMatrix selectedTag]];
    switch ([giftHookMatrix selectedTag]) {
        case 0:
         [DRAWER PSCurve5:xPos : yPos : xPos : yPos : xPos2 : yPos2 : xPos2 - (dx * .3) : yPos  : xPos2 : yPos2 - (dy * HOOK_CURVE) : (pointSize * HOOK_POINTSIZE)];
            break;
        case 1:
             [DRAWER drawSquareGiftHook:xPos : yPos : xPos2 : yPos2 : (pointSize * HOOK_POINTSIZE)];
            break;
}
}

/*********************************************************************/
// the noteType will be between 3 and 9
// this should work properly both for the top note and bottom note if needed...

- (void)drawDurationFromNoteType:(float)xPos :(float)yPos :(int)noteType :(float)pSize
{
	char lString[4];
    int numberOfBeams = [self beamsFromType:noteType];
    int i;
	sprintf((char *)lString,".");
  	if (noteType == CYPHER_QDOT || noteType == CYPHER_EDOT || noteType == CYPHER_SDOT) {
        float dotPos = ([imageSizeOutlet selectedTag] == 0 ? yPos - (pSize * DOT_TALL_YOFF) : yPos - pSize * DOT_FAT_YOFF);
    
        [DRAWER placeCharAt:(char *)lString :xPos + (pSize * DOT_XOFFSET) :dotPos :[NSFont fontWithName:@"Times-Roman" size:(DOT_SIZE * pSize)]];
    }
	for (i=1; i <= numberOfBeams;i++){
        [DRAWER PSDrawBeam:xPos - (pSize * CYPHER_BEAM_XOFF) :yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST)
                          :xPos + (CYPHER_BEAM_XOFF2 * pSize) :yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST) :pSize * CYPHER_BEAM_THICK];
    }
}
/*********************************************************************/
// the cypher accidental should be pinned to the number xa nd y location and offset by the pointSize of the number
// this should work properly both for full sized accidentals and ornament accidentals

- (void)drawCypherAcc:(float) xPosition :(float)yPosition :(int)accType :(BOOL)brackOn :(float)pSize
{
    xPosition -= (pSize * ACC_XPOS);
    yPosition += (pSize * ACC_YPOS);
    
    float bracketXOffset = pSize * ACC_BRACK_XOFF;
    float bracketXExtra = pSize * ACC_BRACK_EXTRA;
    float bracketYOffset = pSize * ACC_BRACK_YOFF;
    
    
    float actualFontSize = pSize;
    float doubleFlatExtra = pSize * ACC_DFL_EXTRA;
    
    float dsExtra = pSize * ACC_DS_EXTRA;
    float shExtra = pSize * ACC_SH_EXTRA;
    float natExtra = pSize * ACC_NAT_EXTRA;
	[DRAWER setMusicFont:actualFontSize];
    
    switch (accType) {
        case DBLSHARP:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 : xPosition-(bracketXExtra + dsExtra) : yPosition : actualFontSize];
            }
            else [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 : xPosition-dsExtra : yPosition : actualFontSize];
            break;
        case SHARP:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPosition-(bracketXExtra + shExtra) : yPosition : actualFontSize];
            }
            else
                [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPosition-shExtra : yPosition : actualFontSize];
            break;
        case NATURAL:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : xPosition-(bracketXExtra + natExtra) : yPosition : actualFontSize];
            }
            else
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 :xPosition-natExtra : yPosition : actualFontSize];
            break;
        case FLAT:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : xPosition-bracketXExtra : yPosition : actualFontSize];
            }
            else
                [DRAWER placeMusicCharCodeAt:CG_FLAT :  1 : xPosition : yPosition : actualFontSize];
            break;
        case DBLFLAT:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPosition-(doubleFlatExtra + bracketXExtra) : yPosition : actualFontSize];
            }
            else
                [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPosition-doubleFlatExtra : yPosition : actualFontSize];
            break;
        default: break;
    }
}
/*********************************************************************/
- (void)drawOrnCypher:(OrnStruct *)cypherStruct :(float)xPos :(float)yPos withExtension:(BOOL)hasExtension
{
	int numberOfBeams = 2;
	int numDots = abs([cypherStruct octave]);
	BOOL above = ([cypherStruct octave] > 0 ? YES : NO);
	int i;

    float pSize = pointSize * CYPHER_ORN_SIZE;
    
	[DRAWER setMusicFont:pSize];
    
    char lString[4];
    int scaleDegree = [cypherStruct scaleDegree];
    if (scaleDegree == EXTENDER) {
        [DRAWER PSDrawBeam:xPos - (pSize * EXTENDER_XOFF) : yPos - (pSize * EXTENDER_YOFF) : xPos + (pSize * EXTENDER_XOFF2) : yPos - (pSize * EXTENDER_YOFF) : pSize * EXTENDER_THICKNESS];
    }
    else if (scaleDegree == CCPERCUSSIONSYMBOL) {
        sprintf((char *)lString, "X");
        [DRAWER placeNormalCharAt:(char *)lString : xPos - (pSize * X_CHAR_XOFF) : yPos - (pSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pSize]];
    }
    else {
        sprintf((char *)lString, "%d", [cypherStruct scaleDegree]);
        [DRAWER placeNormalCharAt:(char *)lString : xPos - (pSize * CHAR_XOFF) : yPos - (pSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pSize]];
    }
    if (scaleDegree < EXTENDER) {
        sprintf((char *)lString,".");
        for (i = 1;i <= numDots; i++) {
            if (above) {
                [DRAWER placeNormalCharAt:(char *)lString : xPos - (pSize * REGISTER_DOT_XOFF) : yPos + (pSize * REGISTER_DOT_Y_ABOVE) + (i * (pSize * DOT_SPACING))  : [NSFont fontWithName:@"Times-Roman" size:pSize * DOT_SIZE]];
            }
            else {
                [DRAWER placeNormalCharAt:(char *)lString : xPos - (pSize * REGISTER_DOT_XOFF) : yPos - (pSize * REGISTER_DOT_Y_BELOW) - ((numberOfBeams * (pSize * CYPHER_BEAM_DIST)) + (i * (pSize * DOT_SPACING))) : [NSFont fontWithName:@"Times-Roman" size:pSize * DOT_SIZE]];
            }
        }
        if ([cypherStruct cypherAccidental] != NOACC) {
            [self drawCypherAcc:xPos :yPos :[cypherStruct cypherAccidental] :[cypherStruct accBracketOn] :pSize];
        }
    }
    for (i=1; i <= numberOfBeams;i++){
        if (hasExtension) [DRAWER PSDrawBeam:xPos - (pSize * CYPHER_BEAM_XOFF) : yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST) : xPos + (CYPHER_BEAM_EXT_X * pSize) :
                                     yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST) : (pSize* CYPHER_BEAM_THICK)];
        else [DRAWER PSDrawBeam:xPos - (pSize * CYPHER_BEAM_XOFF) : yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST) : xPos + (CYPHER_BEAM_XOFF2 * pSize) :
                        yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST) : (pSize * CYPHER_BEAM_THICK)];
    }
}
/*********************************************************************/

#define MID_X 150.0
#define MID_Y 100.0

- (void)drawOrnamentsAndGift:(float)xPos :(float)yPos :(float)pSize
{
    if ([imageSizeOutlet selectedTag] == 1) yPos -= (pSize * ORN_FAT_OFFSET);
    float ornamentY = yPos + (pSize * ORN_YOFFSET);
    float toX, toY;
    toX = xPos - (pSize * ORN_X_OFFSET);
    toY = yPos;
    float relPointSize = pSize * CYPHER_ORN_SIZE;
    
    if ([mainCypher orn1] && [[mainCypher orn1] octave] < 0) {
        ornamentY -= [[mainCypher orn1] octave] * (relPointSize * ORN_DOT_YOFF);
    }
    else if  ([mainCypher gift] && [[mainCypher gift] octave] < 0) {
        ornamentY -= [[mainCypher gift] octave] * (relPointSize * ORN_DOT_YOFF);
    }
    
    
    if ([mainCypher scaleDegree] == EXTENDER) toX -= (pSize * ORN_EXTENDER_OFF);
    else if ([mainCypher hasAccidental]) {
        if ([mainCypher accBracketOn]) toX -= (pSize * ORN_ACC_BRACK);
        else toX -= (pSize * ORN_ACC);
	}
    float nextXLocation = toX - (pSize * ORN_BACK_X);
    if ([mainCypher orn1] && [mainCypher orn2] && [mainCypher orn3]) nextXLocation += (relPointSize * ORN_BACK3);
    else if ([mainCypher orn1] && [mainCypher orn2]) nextXLocation += (relPointSize * ORN_BACK2);
    float endLocation = nextXLocation + (relPointSize * ORN_BACK_ALL);
    float startLocation = endLocation;
    
	if ([mainCypher orn1]) {
		[self drawOrnCypher:[mainCypher orn1] :nextXLocation :ornamentY withExtension:NO];
        startLocation -= relPointSize * ORN_START2;
	}
	if ([mainCypher orn1] && [mainCypher orn2]) {
        if ([[mainCypher orn1] hasAccidental]) {
            if ([[mainCypher orn1] accBracketOn]) startLocation -= (relPointSize * ORN_START2_ACCBRACK);
            else startLocation -= (relPointSize * ORN_START2_ACC);
        }
        else startLocation -= relPointSize * ORN_START_NONE;
       
        nextXLocation = startLocation + (relPointSize * .3);
		[self drawOrnCypher:[mainCypher orn2] :nextXLocation :ornamentY withExtension:YES];
        
	}
	if ([mainCypher orn1] && [mainCypher orn2] && [mainCypher orn3]) {
        if ([[mainCypher orn2] hasAccidental]) {
            if ([[mainCypher orn2] accBracketOn]) startLocation -= (relPointSize * ORN_START2_ACCBRACK);
            else startLocation -= (relPointSize * ORN_START2_ACC);
        }
        else startLocation -= relPointSize * ORN_START_NONE;
        nextXLocation = startLocation + (relPointSize * ORN_BACK_ALL);
		[self drawOrnCypher:[mainCypher orn3] :nextXLocation :ornamentY withExtension:YES];
    }
    
    float fromX = (startLocation + endLocation) / 2.0;
    float fromY = ornamentY - (pSize * HOOK_END);
    if ([mainCypher orn1]) {
        if ([[mainCypher orn1] octave] < 0) {
            fromY += ([[mainCypher orn1] octave] * (relPointSize * ORN_DOT_YOFF));
         }
    }
    if ([mainCypher orn1]) [self drawHook:fromX :fromY :toX :toY];
    
    
    if ([mainCypher gift]) {
        float giftX = xPos + (pSize * GIFT_XOFF);
        if ([mainCypher scaleDegree] == EXTENDER) giftX += (pSize * GIFT_EXTENDER_XOFF);
        else if ([mainCypher hasAugDot]) {
            giftX += (pSize * GIFT_DOT_XOFF);
        }
        [self drawOrnCypher:[mainCypher gift] :giftX :ornamentY withExtension:NO];
        float giftFromX = giftX - (pSize * GIFT_FROM_X);
        float giftFromY = yPos;
        float giftToX = giftX;
        float giftToY = ornamentY - (pSize * GIFT_TO_Y);
        
        if ([[mainCypher gift] octave] < 0) {
            giftToY += ([[mainCypher gift] octave] * (relPointSize * ORN_DOT_YOFF));
        }
        
        [self drawGiftHook:giftFromX :giftFromY :giftToX :giftToY];
    }
}

#define SYMBOL_GRID 8.0

/*********************************************************************/
#define GRID_MAX 400.0
#define GRID_LINE 0.5
#define GRID_THICK_LINE 1.5
#define NUM_VERT 20
#define NUM_HOR 16
#define LINE_SPACING (SYMBOL_GRID * 2.0)

- (void)drawRect:(NSRect)rects
{
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    
    int i;
    [[NSColor lightGrayColor] set];
    float xPos = MID_X - (SYMBOL_GRID * NUM_VERT);
    float yPos = MID_Y - (SYMBOL_GRID * NUM_HOR);
    for (i = 0; i < NUM_VERT; ++i) {
        [DRAWER drawLineWithWidth:xPos : 0 : xPos : GRID_MAX : GRID_LINE];
        xPos += LINE_SPACING;
        [DRAWER drawLineWithWidth:0 : yPos : GRID_MAX : yPos : GRID_LINE];
        yPos += LINE_SPACING;
    }
    [[NSColor colorWithCalibratedRed:0.8 green:0.0 blue:0.0 alpha:1.0] set];
    [DRAWER drawLineWithWidth:0 : MID_Y : GRID_MAX : MID_Y : GRID_THICK_LINE];
    [DRAWER drawLineWithWidth:MID_X : 0 : MID_X : GRID_MAX : GRID_THICK_LINE];
    [[NSColor darkGrayColor] set];
    [DRAWER drawLineWithWidth:0 : MID_Y + SYMBOL_GRID * SYMBOL_GRID : GRID_MAX : MID_Y + SYMBOL_GRID * SYMBOL_GRID : GRID_LINE];
    [DRAWER drawLineWithWidth:MID_X + SYMBOL_GRID * SYMBOL_GRID : 0 : MID_X + SYMBOL_GRID * SYMBOL_GRID : GRID_MAX : GRID_LINE];
    [DRAWER drawLineWithWidth:0 : MID_Y - SYMBOL_GRID * SYMBOL_GRID : GRID_MAX : MID_Y - SYMBOL_GRID * SYMBOL_GRID : GRID_LINE];
    [DRAWER drawLineWithWidth:MID_X - SYMBOL_GRID * SYMBOL_GRID : 0 : MID_X - SYMBOL_GRID * SYMBOL_GRID : GRID_MAX : GRID_LINE];

    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
    float x1 = MID_X;
    float y1 = MID_Y;
	if (mainCypher) {
		[self drawMainCypher:mainCypher :x1 :y1];
        if ([mainCypher scaleDegree] != 0) [self drawOrnamentsAndGift: x1 :y1 :pointSize];
        NSEnumerator *enum1 = [[mainCypher symbols] objectEnumerator];
        CypherSymbol *sym;
        while ((sym = [enum1 nextObject])) {
            if (sym && [sym type] != NOSYMBOL) {
                 [self drawSymbol: sym];
            }
        }
    }

}
/**********************************/
- (void) drawSymbol: (CypherSymbol *)sym
{
	int type = [sym type];
    NSPoint drawPoint;
	CGGlyph lString[2] = {0,0};
    if (type < NUM_CYPHER_SYMBOLS) {
        NSPoint location = [sym location];
        drawPoint.x = (location.x * pointSize / SYMBOL_GRID) + MID_X;
        drawPoint.y = (location.y * pointSize / SYMBOL_GRID) + MID_Y;
        float pSize = pointSize * [sym relativeSize];
        float offX = (pSize * CYPHER_SYMBOL_MULT * symbolXOffsets[type]);
        float offY = (pSize * CYPHER_SYMBOL_MULT * symbolYOffsets[type]);
        NSFont *erhuFont = [NSFont fontWithName:@"Cypher" size:pSize * CYPHER_SYMBOL_MULT];
        lString[0] = [erhuFont glyphWithName:symbolNames[type]];
        [DRAWER placeCypherCharAt:lString :1 :drawPoint.x + offX :drawPoint.y + offY :erhuFont];
    }
}

/**********************************/
/**********************************/
- (IBAction) clearLastSym:(id)sender
{	
    if ([[mainCypher symbols] count] > 0) [[mainCypher symbols] removeLastObject];
	[self setNeedsDisplay:YES];
}
/**********************************/
- (void)adjustToGrid:(NSPoint *)pt
{
    float gridSize = pointSize / 8.0;
    pt->x = (round(pt->x * gridSize)) / gridSize;
    pt->y = (round(pt->y * gridSize)) / gridSize;
}

- (void)mouseDown:(NSEvent *)event
{
    BOOL waiting = YES;
    NSPoint lastLoc;
    NSPoint store = NSMakePoint(0,0);
    NSPoint mLoc = [event locationInWindow];
    int checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
	mLoc = [self convertPoint:mLoc fromView:nil];
	lastLoc = mLoc;
	NSRect viewBounds = [self bounds];
    CypherSymbol *sym = [[CypherSymbol alloc] init];
    [mainCypher addSymbol:sym];
    
	[sym setType:[symbolView getSymbolType]];
    [sym setRelativeSize:[symbolView getRelativeSize]];
    
    [self adjustToGrid:&mLoc];
    store.x = (int)((mLoc.x - MID_X) / (pointSize / SYMBOL_GRID));
    store.y = (int)((mLoc.y - MID_Y) / (pointSize / SYMBOL_GRID));
	[sym setLocation:store];
	[self setNeedsDisplay:YES];
	while (waiting) {
		event = [[self window] nextEventMatchingMask:checkMask];
		mLoc = [event locationInWindow];
		mLoc = [self convertPoint:mLoc fromView:nil];
		if (mLoc.y < 0.0) mLoc.y = 0.0;
		if (mLoc.y > NSMaxY(viewBounds)) mLoc.y = NSMaxY(viewBounds);
		if (mLoc.x < 0.0) mLoc.x = 0.0;
		if (mLoc.x > NSMaxX(viewBounds)) mLoc.x = NSMaxX(viewBounds);
		
        [self adjustToGrid:&mLoc];
		if (mLoc.x != lastLoc.x || mLoc.y != lastLoc.y) {
            store.x = (int)((mLoc.x - MID_X) / SYMBOL_GRID);
            store.y = (int)((mLoc.y - MID_Y) / SYMBOL_GRID);
            [sym setLocation:store];
			[self setNeedsDisplay:YES];
			lastLoc = mLoc;
		}
		waiting = ([event type] != NSEventTypeLeftMouseUp);
	}
    [sym setLocation:store];
}
/*********************************************************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent
{
	return YES;
}
/*********************************************************************/
- (BOOL)acceptsFirstResponder
{
	return YES;
}
/*********************************************************************/


- (void)passKeyStroke:(unichar)c
{
    if (c == RETURN_KEY || c == ENTER_KEY) [self enterCypher:self];
    else if (c == MAC_ARR_UP) [self changeRegister:UP];
    else if (c == MAC_ARR_DOWN) [self changeRegister:DOWN];
    else if (c == MAC_ARR_LEFT) [self changeTab:DOWN];
    else if (c == MAC_ARR_RIGHT) [self changeTab:UP];
    else if (c >= '0' && c <= '9') {
        [self processNumber:c - '0'];
    }
}
/*********************************************************************/
- (void)keyDown:(NSEvent *)event
{
    ScoreView *score = SCORE;
    if (score) {
        [score keyDown:event];
    }
    else {
        if ([[event characters] length]) {
            [self passKeyStroke:[[event characters] characterAtIndex:0]];
        }
    }
}
/*********************************************************************/
- (void)changeTab:(int)leftOrRight
{
    NSInteger cButton = [buttonMatrix selectedTag];
    cButton += leftOrRight;
    if (cButton < 0) cButton = 0;
    if (cButton > SYMBOL) cButton = SYMBOL;
    NSTabViewItem *item = [tabView tabViewItemAtIndex:cButton];
    [tabView selectTabViewItem:item];
    [buttonMatrix selectCellWithTag:cButton];
}
/*********************************************************************/
- (void)changeRegister:(int)direction
{
    int cButton;
    int whichView = (int)[buttonMatrix selectedTag];
    if (whichView == MAIN) {
        cButton = (int)[[mainOctaves selectedCell] tag];
        cButton += direction;
        if (cButton <= 3 && cButton >= -3) {
            [mainOctaves selectCellWithTag:cButton];
            [mainCypher setOctave: cButton];
        }
    }
    else if (whichView == ORN3) {
        cButton = (int)[[orn3Octaves selectedCell] tag];
        cButton += direction;
        if (cButton <= 3 && cButton >= -3){
            [orn3Octaves selectCellWithTag:cButton];
            [[mainCypher orn3] setOctave: cButton];
        }
    }
    else if (whichView == ORN2) {
        cButton = (int)[[orn2Octaves selectedCell] tag];
        cButton += direction;
        if (cButton <= 3 && cButton >= -3) {
            [orn2Octaves selectCellWithTag:cButton];
            [[mainCypher orn2] setOctave: cButton];
        }
    }
    else if (whichView == ORN1) {
        cButton = (int)[[orn1Octaves selectedCell] tag];
        cButton += direction;
        if (cButton <= 3 && cButton >= -3) {
            [orn1Octaves selectCellWithTag:cButton];
            [[mainCypher orn1] setOctave: cButton];
        }
    }
    else if (whichView == GIFT) {
        cButton = (int)[[giftOctaves selectedCell] tag];
        cButton += direction;
        if (cButton <= 3 && cButton >= -3) {
            [giftOctaves selectCellWithTag:cButton];
            [[mainCypher gift] setOctave:cButton];
        }
    }
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (void)passMessage:(char *)string
{
    if (!strcmp(string, "q.") || !strcmp(string, "qe")) {
        [durationMatrix selectCellWithTag:3];
        [mainCypher setNoteType:3];
    }
    else if (!strcmp(string, "q")) {
        [durationMatrix selectCellWithTag:4];
        [mainCypher setNoteType:4];
        
    }
    else if (!strcmp(string, "e.") ||  !strcmp(string, "es")) {
        [durationMatrix selectCellWithTag:5];
        [mainCypher setNoteType:5];
        
    }
    else if (!strcmp(string, "e")) {
        [durationMatrix selectCellWithTag:6];
        [mainCypher setNoteType:6];
        
    }
    else if (!strcmp(string, "s.") || !strcmp(string, "st")) {
        [durationMatrix selectCellWithTag:7];
        [mainCypher setNoteType:7];
        
    }
    else if (!strcmp(string, "s")) {
        [durationMatrix selectCellWithTag:8];
        [mainCypher setNoteType:8];
        
    }
    else return;
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (void)processNumber:(int)number
{
    int whichView = (int)[buttonMatrix selectedTag];
    if (whichView > GIFT) whichView = MAIN;
    [self setNumber:whichView :number];
    
}
/*********************************************************************/
- (IBAction)passTabView:(id)sender
{
    NSInteger tag = [sender selectedTag];
    [tabView selectTabViewItemAtIndex:tag];
}
/*********************************************************************/
- (IBAction)clearCypherSegment:(id)sender
{
    NSInteger tag = [sender tag];
    switch (tag) {
        case MAIN:
            mainCypher = nil; break;
        case ORN1:
            [mainCypher passOrnStruct:nil :ORN1]; break;
        case ORN2:
            [mainCypher passOrnStruct:nil :ORN2]; break;
        case ORN3:
            [mainCypher passOrnStruct:nil :ORN3]; break;
        case GIFT:
            [mainCypher passOrnStruct:nil :GIFT]; break;
    }
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (void)resetInterface
{
    [tabView selectTabViewItemAtIndex:MAIN];
    [buttonMatrix selectCellWithTag:MAIN];
	[orn1Octaves selectCellWithTag:0];
 	[orn2Octaves selectCellWithTag:0];
 	[orn3Octaves selectCellWithTag:0];
 	[giftOctaves selectCellWithTag:0];
    [mainBracketOutlet setState:NO];
    [orn1BracketOutlet setState:NO];
    [orn2BracketOutlet setState:NO];
    [orn3BracketOutlet setState:NO];
    [giftBracketOutlet setState:NO];
 
    [self setNeedsDisplay:YES];
}
/*********************************************************************/
- (IBAction)enterCypher:(id)sender
{
    ScoreView *score = SCORE;
    if (score) {
        int oct = [mainCypher octave];
        CypherStruct *newStruct = [mainCypher copy];
        float duration = noteDurationArray[[newStruct noteType]];
        int tuplet = 1;
        int inTimeOf = 1;
        if ([tripletButton state]) {
            tuplet = 3;
            inTimeOf = 2;
        }
        else if ([quintupletButton state]) {
            tuplet = 5;
            inTimeOf = 4;
        }
        [newStruct setKey:[keyView keySig]];
        [self calcPitches:newStruct];
        int pitch = [newStruct pitch];
        BOOL hasDur = [includeDurationOutlet state];
        int nSize = (int)[imageSizeOutlet selectedTag];
        [[CONTROLLER chooser] enterCypher:newStruct :duration :tuplet :inTimeOf :(int)[verticalPositionMatrix selectedTag] :pitch :hasDur :nSize];
        mainCypher = [[CypherStruct alloc] init];
        [mainCypher setNoteType:(int)[durationMatrix selectedTag]];
        [mainCypher setScaleDegree:[newStruct scaleDegree]];
        [mainCypher setOctave:oct];
        [self resetInterface];
        savedImage = nil;
    }

}
#define DIATONIC_SCALE 7
#define KEY_C 60
int scaleDiatonic[DIATONIC_SCALE] = {0, 2, 4, 5, 7, 9, 11};
/**********************************************/
- (int)getPitch:(int)scaleDegree :(int)octave :(int)keyPitch :(int)acc
{
    if (scaleDegree == CCPERCUSSIONSYMBOL || scaleDegree == 0) return 0;
    else if (scaleDegree == EXTENDER) return -1;
    else {
        int baseNote = scaleDiatonic[scaleDegree-1];
        int p = keyPitch + baseNote + (octave * SEMITONES_PER_OCTAVE);
        if (acc != NOACC) p += acc;
        return p;
    }
}

/**********************************************/
- (void)calcPitches:(CypherStruct *)cypher
{
    if (cypher) {
        [cypher setPitch:[self getPitch:[cypher scaleDegree] :[cypher octave] :keyStart :[cypher cypherAccidental]]];

        if ([cypher orn1]) {
            [[cypher orn1] setPitch:[self getPitch:[[cypher orn1] scaleDegree] :[[cypher orn1] octave] :keyStart :[[cypher orn1] cypherAccidental]]];
        }
        if ([cypher orn2]) {
            [[cypher orn2] setPitch:[self getPitch:[[cypher orn2] scaleDegree] :[[cypher orn2] octave] :keyStart :[[cypher orn2] cypherAccidental]]];
        }
        if ([cypher orn3]) {
            [[cypher orn3] setPitch:[self getPitch:[[cypher orn3] scaleDegree] :[[cypher orn3] octave] :keyStart :[[cypher orn3] cypherAccidental]]];
        }
        if ([cypher gift]) {
            [[cypher gift] setPitch:[self getPitch:[[cypher gift] scaleDegree] :[[cypher gift] octave] :keyStart :[[cypher gift] cypherAccidental]]];
        }
    }
}
/**********************************************/
- (void)passCursorPosition:(int)mNum :(float)bPos
{
    [measureOutlet setIntValue:mNum + 1];
    [beatOutlet setFloatValue:bPos + 1.0];
}
/**********************************************/
- (IBAction)setMeasure:(id)sender
{
    ScoreView *score = SCORE;
    if (score) [score setScoreMeasure:[sender intValue]];
}
/**********************************************/
- (IBAction)setBeat:(id)sender
{
    ScoreView *score = SCORE;
    if (score) [score setScoreBeat:[sender floatValue]];

}
/**********************************************/
- (IBAction)incementCursor:(id)sender
{
    ScoreView *score = SCORE;
    if (score) {
        [score scoreNextSubBeat:(int)[(NSButton *)sender tag]];
    }
}
/**********************************************/
- (IBAction)doTriplet:(id)sender
{
    [quintupletButton setState:NO];
}
/**********************************************/
- (IBAction)doQuintuplet:(id)sender
{
    [tripletButton setState:NO];
}
/**********************************************/
- (IBAction)setSymbolSize:(id)sender
{
    float startValue = [symbolSizeOutlet floatValue];
    float inc = SYMBOL_INCREMENT;
    [symbolSizeOutlet setFloatValue:startValue + (float)(inc * [sender tag])];
    if ([[mainCypher symbols] count]) [[[mainCypher symbols] lastObject] setRelativeSize:startValue + (float)(inc * [sender tag])];
    
}
/**********************************************/

- (IBAction)passKey:(id)sender
{
    NSInteger index = [sender intValue] + KEYS_OFFSET;
    if (index >= 0 && index < NUM_KEYS) {
        
        [keyOutlet setStringValue:keyArray[index]];
        keyStart = keyStartArray[index];
        [keyView drawKeySig:sender];
    
    }
}
/**********************************************/
- (IBAction)doUndo:(id)sender;
{
    ScoreView *score = SCORE;
    if (score) [[score undoer] undoLast];
    
}
/**********************************************/
- (IBAction)doRedo:(id)sender
{
    ScoreView *score = SCORE;
    if (score) [[score undoer] redoLast];

}
/**********************************************/


/**********************************************/
- (IBAction)loadFromScore:(id)sender
{
    NWCypher *image;
    NSInteger index = 0;
    NSInteger i;
    ScoreView *score = SCORE;
    if (score) {
        NSMutableArray *eList = [CONTROLLER editList];
        [[score pageView] removeEditRect];
        [[[score controller] editor] makeSelected:eList :NO];
        [[[score controller] editor] setRedrawMeasures:eList];

        if ([eList count]) {
            if (savedImage) {
                index = [eList indexOfObject:savedImage];
                if (index == NSNotFound) index = 0;
                else index++;
            }
            savedImage = nil;
            for (i = index; i < [eList count]; ++i) {
                image = [eList objectAtIndex:i];
                if ([image routineCode] == CYPHER) {
                    savedImage = image;
                    [self loadSavedImage];
                    return;
                }
            }
        }
    }
}
/**********************************************/
- (void)loadSavedImage
{
    if (savedImage) {
        [savedImage setSelectedCP:SELECT_FIRST];
        [savedImage setIsSelected:YES];
        [[savedImage score] doCache:[savedImage imageBounds]];
        NSInteger steps = [savedImage steps];
        NSInteger whichLayer = ((steps * -1) + 4) / 6;
        [verticalPositionMatrix selectCellWithTag:whichLayer];
        mainCypher = [[savedImage cypher] copy];
        if ([savedImage tupletValue] == 3) {
            [tripletButton setState:YES];
        }
        else if ([savedImage tupletValue] == 5) {
            [quintupletButton setState:YES];
        }
        [durationMatrix selectCellWithTag:[[savedImage cypher] noteType]];
        [keyView setKeyTo:[mainCypher key]];
        [keySlider setIntValue:[mainCypher key]];
        [keyView setNeedsDisplay:YES];
        [keyOutlet setStringValue:keyArray[[mainCypher key] + KEYS_OFFSET]];
        [imageSizeOutlet selectCellWithTag:[mainCypher noteSize]];
        [includeDurationOutlet setState:[mainCypher durationBar]];
        
        [self setNeedsDisplay:YES];
    }
}
/**********************************************/
#define MID_STAFF_STEPS 4
#define VERTICAL_STEPS 6
- (IBAction)returnToScore:(id)sender
{
    ScoreView *score = SCORE;
    if (score) {
        if (savedImage) {
            int oct = [mainCypher octave];
            CypherStruct *newStruct = [mainCypher copy];
            float duration = noteDurationArray[[newStruct noteType]];
            NSInteger tuplet = 1;
            NSInteger inTimeOf = 1;
            if ([tripletButton state]) {
                tuplet = 3;
                inTimeOf = 2;
            }
            else if ([quintupletButton state]) {
                tuplet = 5;
                inTimeOf = 4;
            }
            NSInteger index = [keyView keySig] + KEYS_OFFSET;
            keyStart = keyStartArray[index];
            [newStruct setKey:[keyView keySig]];
            [self calcPitches:newStruct];
            [savedImage setPitch:[newStruct pitch]];
            [savedImage setNADuration:duration * (float)inTimeOf / (float)tuplet];
            [savedImage setSteps:MID_STAFF_STEPS - ((int)[verticalPositionMatrix selectedTag] * VERTICAL_STEPS)];
            [savedImage setCypher:newStruct];
            [[savedImage cypher] setDurationBar:[includeDurationOutlet state]];
            [[savedImage cypher] setNoteSize:(int)[imageSizeOutlet selectedTag]];
            [savedImage adjustToStaff];
            [savedImage setIsSelected:NO];
            [[score pageView] removeEditRect];
            [[CONTROLLER editor] setRedrawMeasures:[NSMutableArray arrayWithObject:savedImage]];
            mainCypher = [[CypherStruct alloc] init];
            [mainCypher setNoteType:(int)[durationMatrix selectedTag]];
            [mainCypher setScaleDegree:[newStruct scaleDegree]];
            [mainCypher setOctave:oct];
            [self resetInterface];
            [savedImage setSelectedCP:SELECT_NONE];
            [savedImage setIsSelected:NO];
        }
    }
}
/**********************************************/
- (IBAction)convertToCypher:(id)sender
{
    int currentKey = [keyView keySig];
    [[CONTROLLER editor] convertToCypher:[CONTROLLER editList] inKey:currentKey];
}
/**********************************************/
- (IBAction)convertToWestern:(id)sender
{
    [[CONTROLLER editor] convertToWestern:[CONTROLLER editList]];
    
}
/**********************************************/
/**********************************************/
- (IBAction)tieCypherNotes:(id)sender
{
    ScoreView *score = SCORE;
    if (score) {
        [[CONTROLLER editor] tieCypherNotes:[CONTROLLER editList]];
    }  
    
}
- (IBAction)updateDisplay:(id)sender { [self setNeedsDisplay:YES]; }

/**********************************************/
- (void) dealloc
{
    if (savedImage) savedImage = nil;
}
/**********************************************/

@end
