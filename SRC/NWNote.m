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
#import "ExtendedData.h"
#import "CustomKeySig.h"
#import "NWTremoloBeam.h"
#import "CustomNoteHead.h"
#import "GFWDData.h"

extern char guidoString[];
extern int flagType;
extern NSArray *gColorArray;
extern int drawingPage;

/*********************************************/
#define WIDENOTEHALFWIDTH (pointSize * .25)
#define WIDENOTEWIDTH (pointSize * .5)

#define MEDNOTEHALFWIDTH (pointSize * .2)
#define MEDNOTEWIDTH (pointSize * .4)

#define UP_EXT_FLAG333 (pointSize * 0.9)
#define DOWN_EXT_FLAG333 (pointSize * 0.9)
#define PET_OFFSET1 (pointSize * .75)
/*******************************/
#define TIE_INCREMENT (pointSize * .125)
#define TIESTART_X (pointSize / 3)
#define TIESTART_X2 (pointSize / 8)
#define TIEEND_X (pointSize / 15)
#define TIEEND_X2 (pointSize / -6)
#define TIESTART_Y ((pointSize / 6) * tieDirection)
#define SHORTTIE_X (pointSize / 4)

#define WHOLENOTEHALFWIDTH2 (pointSize * .15)

#define VARIBLE_POINTSIZE (pointSize * [PREFERENCES relativeNoteSizeMultiplier])

/*********************************************/
#define BRACKET_OFF (pointSize / 6)
#define MAX_TREM_OFFSET 12
#define MIM_TREM_OFFSET -2
#define ENG_NOTEHALFWIDTH (.18 * pointSize)
#define ENG_WHOLENOTEHALFWIDTH (pointSize * .2)
#define ENG_DOUBLEWHOLENOTEHALFWIDTH (pointSize * .3)
#define OPUS_NOTEHALFWIDTH (.17 * pointSize)
#define OPUS_WHOLENOTEHALFWIDTH (pointSize * .19)
#define OPUS_DOUBLEWHOLENOTEHALFWIDTH (pointSize * .28)


#define VIENNA_NOTEHALFWIDTH (.158 * pointSize)

/*********************************************/
#define NW_STEM_ADJUST 2
#define MAX_OFFSET (pointSize / 2)
#define NUM_SAL_ACCS 5
#define SAL_ACC_OFF 2
#define TIE_ARRAY_SIZE 16
/*******************************/
#define GLISSOFFSET_X (pointSize / 24 )
#define GLISS_ANGLE_ADJUST (pointSize / 24)
#define EXTRA_SPACE_AT_TOP 48.0
/*******************************/
static	char salPitches[STEPS_PER_OCTAVE] = {'c','d','e','f','g','a','b'};
static	char xmlPitches[STEPS_PER_OCTAVE] = {'C','D','E','F','G','A','B'};

static	const char* salAccs[NUM_SAL_ACCS] = {"&&","&","","#","##"};
static int guidoFromCode[9] = {1, 1, 2, 4, 8, 16, 32, 64, 128};
static int tieCounter = 0;
static int tieArray[TIE_ARRAY_SIZE] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
/*******************************/
/*******************************/

@implementation NWNote

//@synthesize beam;

- (id)init
{
    self = [super init];
    if (self) {
        accidental = NATURAL;
        accPos = ACC_DEF_POS;
        shiftFlag = NEUTRAL;
        tieDirection = UP;
        direction = DOWN;
        forceDirection = BOTH;
        tiedToID = NO_IMAGE;
        glissToID = NO_IMAGE;
        tremoloBeamToID = NO_IMAGE;
        accOn = NO;
        isBeamed = NO;
        isFirstNote = NO;
        accForce = NO;
        hasArticulation = NO;
        drawsTuplet = NO;
        startsTie = NO;
        endsTie = NO;
        hasSlash = NO;
        dotted = 0;
        dotHor = 0;
        dotVert = 0;
        tremOffset = 0;
        tuplet = 1;
        inTimeOf = 1;
        headType = NORMAL_HEAD;
        tremolo = NO_TREM;
        ledgersOn = YES;
        chord = nil;
        tupletImage = nil;
        articulation = nil;
        beam = nil;
        tiedTo = nil;
        tiedFrom = nil;
        numCP = 2;
        stemOn = YES;
        wasInBeam = nil;
        accBracket = NO;
        noteBracket = NO;
        velocity = DEF_VEL;
        relDur = NEW_DEF_RELDUR;
        isMuted = NO;
        isFicta = NO;
        transInterval = 0;
        glissTo = nil;
        glissFrom = nil;
        startsGliss = NO;
        endsGliss = NO;
        glissType = NO_GLISS_TYPE;
        glissStartOffset = 0;
        glissEndOffset = 0;
        hasFermata = NO;
        fermata = nil;
        dottedTie = NO;
        isExtendedNote = NO;
        extendedData = nil;
        manualDot = NO;
        hasSlur = NO;
        slurObject = nil;
        saveID = 0;
        wasInSlur = nil;
        glissLineType = 0;
        hasAntescofoData = NO;
        antescofoData = nil;
        drawsTuplet2 = NO;
        tupletImage2 = nil;
        tuplet2 = 1;
        inTimeOf2 = 1;
        fivosID = 0;
        drawsDuration = NO;
        isGFWDNote = NO;
        isMainGFWDNote = NO;
        gfwdData = nil;
        tremoloBeam = nil;
        tremoloBeamTo = nil;
        tremoloBeamFrom = nil;
        startsTremoloBeam = NO;
        endsTremoloBeam = NO;
        accAdjusted = NO;
        beamFlag = 0;
        tuningValue = 0;
    }
    return self;
}
/*********************************************/
extern NSRect updateRect;
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {
        if ([NSGraphicsContext currentContext]) {
            [self setColor];
            switch (routineCode) {
                case DOUBLEWHOLENOTE: [self drawDoubleWhole]; break;
                case WHOLENOTE: [self drawWhole]; break;
                case HALFNOTE: [self drawHalf]; break;
                case QUARTERNOTE: [self drawQuarter]; break;
                case EIGHTHNOTE: [self drawEighth]; break;
                case SIXTEENNOTE: [self drawSixteenth]; break;
                case THIRTYNOTE: [self drawThirtySecond]; break;
                case SIXTYNOTE: [self drawSixtyFourth]; break;
                case ONETWENTYNOTE: [self drawOneTwentyEighth]; break;
            }
            if (slurObject && [slurObject nextSlur] && beatPos == 0.0 && [score isFirstMeasure:measureNum onPage:drawingPage])
                [[slurObject nextSlur] drawImage];
            if (drawsDuration) [self drawDuration];
        }
    }
}
/*******************************/
- (void)setColor
{

	int chan;
    if (isSelected) [[CONTROLLER selectionColour] set];
	else if (isGFWDNote) {
		if (isMainGFWDNote) [(NSColor *)[gColorArray objectAtIndex:8] set];
		else [(NSColor *)[gColorArray objectAtIndex:7] set];
	}
    else if (isExtendedNote && extendedData) {
		chan = [extendedData getChannel];
		if (gColorArray) [(NSColor *)[gColorArray objectAtIndex:((chan - 1) % 8)] set];
			else [[NSColor blueColor] set];
		if (chan == 1) [self drawExtendedInfo];
	}
	else [super setColor]; //[imageColor set];
}
/*********************************************/
- (void)setIsSelected:(BOOL)yesOrNo
{
    isSelected = yesOrNo;
	if (!yesOrNo) {
		if (slurObject) [slurObject setIsSelected:yesOrNo];
		if (chord) [chord forceSelected:yesOrNo];	// because of an issue with chords being unselected...
		if (isBeamed && beam) [beam forceSelected:yesOrNo];
        selectedCP = 0;
	}
}

/*********************************************/
- (void)forceSelected:(BOOL)yesOrNo
{
	isSelected = yesOrNo;
}
/*********************************************/
- (void)drawExtendedInfo
{
    char bStr[12];
	float xPos, yPos;
	if (isExtendedNote && extendedData) {
		sprintf((char *)bStr, "%d  %d", [extendedData getPitch], [extendedData getVelocity]);
		xPos = x1 - (pointSize * .5);
		yPos = [staffAssoc y1] - (pointSize * 2);
        [DRAWER placeCharAt:(char *)bStr : xPos : yPos : [NSFont fontWithName:@"Helvetica" size:pointSize/3.0]];
	}
}
/*********************************************/
- (void)drawDoubleWhole
{
    int bType = [CONTROLLER breveType];
    [self drawWideLedgers];
    [DRAWER setMusicFont:pointSize];
    if (headType)[self drawHead:x1 :y1];
    else {
        if (bType == KEITH_BREVE) {
            [DRAWER placeMusicCharCodeAt:CG_DOUBLEWHOLENOTE :1 :  x1 - [self hHeadWidth] :y1 : pointSize];
         }
        else {
            [DRAWER PSDrawBreve:x1 : y1 : pointSize];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self addAccidental];
//    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
- (void)drawWhole
{
    [DRAWER setMusicFont:pointSize];
    [self drawMedLedgers];
    if (headType)[self drawHead:x1 :y1];
    else {
         [DRAWER placeMusicCharCodeAt:CG_WHOLENOTE : 1 : x1 - [self hHeadWidth] :y1 : pointSize];
     }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self addAccidental];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
- (void)drawHalf
{
    [DRAWER setMusicFont:pointSize];
    [self drawLedgers];
    if (headType) [self drawHead:x1 :y1];
    else {
        [DRAWER placeMusicCharCodeAt:CG_HALFHEAD : 1 : x1 - [self hHeadWidth]  :y1 : pointSize];
    }
    [self addAccidental];
    [self checkSlash];
    if (stemOn) {
        if (y1 > y2) {
            [self drawStem:[self stemPos] + XOFFSET :y1 : y2-y1];
         }
        else {
            [self drawStem:[self stemPos] - XOFFSET :y1 : y2-y1];
        }
        if (isFirstNote && beam) {
            [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
 
}
/*********************************************/
- (void)drawNoteHeadAndStem
{
    float yAdd = (beam && !isFirstNote ? BEAM_ADJUST : 0.0);
    if (stemOn) {
        if (headType == X_HEAD) {
            if (y1 > y2) {
                [self drawStem:x1 - NOTEHALFWIDTH + XOFFSET :y1 - XNOTE_OFF :((y2-y1) + XNOTE_OFF) + yAdd];
            }
            else {
                [self drawStem:x1 + NOTEHALFWIDTH - XOFFSET :y1 + XNOTE_OFF :((y2-y1) - XNOTE_OFF) - yAdd];
            }
        }
        else if (headType == INHALE_HEAD || headType == EXHALE_HEAD) {
            if (y1 > y2) {
                [self drawStem:x1 - NOTEHALFWIDTH + XOFFSET :y1 - INHALE_OFF :((y2-y1) + INHALE_OFF) + yAdd];
            }
            else {
                [self drawStem:x1 + NOTEHALFWIDTH - XOFFSET :y1 + INHALE_OFF :((y2-y1) - INHALE_OFF) - yAdd];
            }
        }
        else if (headType == CDIAMOND_HEAD || headType == TRIANGLE_HEAD) {
            if (y1 > y2) {
                [self drawStem:x1 - NOTEHALFWIDTH + XOFFSET :y1 - DIAMOND_OFF :((y2-y1) + DIAMOND_OFF) + yAdd];
            }
            else {
                [self drawStem:x1 + NOTEHALFWIDTH - XOFFSET :y1 + DIAMOND_OFF :((y2-y1) - DIAMOND_OFF) - yAdd];
             }
        }
        else {
            if (y1 > y2) {
                [self drawStem:[self stemPos] + XOFFSET :y1 :(y2-y1) + yAdd];
            }
            else {
                [self drawStem:[self stemPos] - XOFFSET :y1 :(y2-y1) - yAdd];
            }
        }
    }
    [self drawHead:x1 :y1];	
}
/*********************************************/
- (void)drawStem:(float)x1Pos :(float)y1Pos :(float)height
{
    if (isBeamed && [beam endNote] == self) {
		int startDir = ([[beam startNote] y1] > [beam startY] ? DOWN : UP);
		int endDir = ([[beam endNote] y1] > [beam endY] ? DOWN : UP);
		
        if (startDir != endDir) {
			float drawPos = [beam endDrawPosition];
            height = drawPos - y1Pos;
        }
    }
    [DRAWER drawRLineWithWidth:x1Pos : y1Pos : 0.0 : height : STEMWIDTH];
}
/*********************************************/
- (void)drawHead:(float)xPos :(float)yPos
{
    int whichHead;
    switch (headType) {
        case NORMAL_HEAD:
            [DRAWER placeMusicCharCodeAt:CG_QUARTERHEAD : 1 : xPos - [self hHeadWidth] : yPos : pointSize];
            break;
        case DIAMOND_HEAD:
            if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE) [DRAWER placeMusicCharCodeAt:CG_DIAMONDHEAD : 1 : xPos - [self hHeadWidth] : yPos : pointSize];
            else [DRAWER placeMusicCharCodeAt:CG_DIAMONDHEAD : 1 : xPos - DIA_OFF : yPos : pointSize];
            break;
        case X_HEAD:
             [DRAWER PSXNoteHead:xPos : yPos : pointSize];
            break;
        case SDIAMOND_HEAD:
             if ([DRAWER musicFont] == JAZZ_FONT || [DRAWER musicFont] == SWING_FONT )
                [DRAWER PSCSDiamondHead:xPos - DIA_OFF : yPos : pointSize];
            else {
                if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE)
                    [DRAWER placeMusicCharCodeAt:CG_SDIAMONDHEAD : 1 : xPos - [self hHeadWidth] : yPos : pointSize];
                else [DRAWER placeMusicCharCodeAt:CG_SDIAMONDHEAD : 1 : xPos - DIA_OFF : yPos : pointSize];
            }
            break;
        case ODIAMOND_HEAD:
            if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE)    [DRAWER placeMusicCharCodeAt:CG_ODIAMONDHEAD : 1 : xPos - [self hHeadWidth] : yPos : pointSize];
            else [DRAWER placeMusicCharCodeAt:CG_ODIAMONDHEAD : 1 : xPos - DIA_OFF : yPos : pointSize];
            break;
        case CIRCLE_HEAD:
             [DRAWER PSFrameOval:xPos-OVAL_OFF : yPos-OVAL_OFF : OVAL_OFF*2 : OVAL_OFF*2 :CIRCLE_LINE];
            break;
        case TRIANGLE_HEAD:
              if (y1 > y2) [DRAWER PSUpTriangleHead:xPos - NOTEHALFWIDTH : yPos : pointSize];
            else [DRAWER PSDownTriangleHead:xPos + NOTEHALFWIDTH : yPos : pointSize];
            break;
        case ARROW_HEAD:
            if (y1 > y2) [DRAWER PSUpArrowHead:xPos - NOTEHALFWIDTH : yPos : pointSize];
            else [DRAWER PSDownArrowHead:xPos + NOTEHALFWIDTH : yPos : pointSize];
            break;
        case CSDIAMOND_HEAD:
             if (y1 > y2) [DRAWER PSCSDiamondHead:xPos - NOTEHALFWIDTH : yPos : pointSize];
            else [DRAWER PSCSDiamondHead:xPos + NOTEHALFWIDTH : yPos : pointSize];
            break;
        case CDIAMOND_HEAD:
            if (y1 > y2) [DRAWER PSCDiamondHead:xPos - NOTEHALFWIDTH : yPos : pointSize];
            else [DRAWER PSCDiamondHead:xPos + NOTEHALFWIDTH : yPos : pointSize];
            break;
        case CX_HEAD:
            if (y1 > y2) [DRAWER PSXNoteHead:x1 - NOTEHALFWIDTH : yPos : pointSize];
            else [DRAWER PSXNoteHead:x1 + NOTEHALFWIDTH : yPos : pointSize];
            break;
        case INHALE_HEAD:
            if (y1 > y2) [DRAWER PSInhaleHead:x1 - NOTEHALFWIDTH : yPos : pointSize];
            else  [DRAWER PSInhaleHead:x1 + NOTEHALFWIDTH : yPos : pointSize];
            break;
        case EXHALE_HEAD:
            if (y1 > y2) [DRAWER PSExhaleHead:x1 - NOTEHALFWIDTH : yPos : pointSize];
            else [DRAWER PSExhaleHead:x1 + NOTEHALFWIDTH : yPos : pointSize];
            break;
       case STRUM_HEAD:
            if (y1 > y2) [DRAWER PSStrum:x1 - NOTEHALFWIDTH : yPos : pointSize];
            else [DRAWER PSStrumD:x1 + NOTEHALFWIDTH : yPos : pointSize];
            break;
       case OSTRUM_HEAD:
            if (y1 > y2) [DRAWER PSStrumOpen:x1 - NOTEHALFWIDTH : yPos : pointSize];
                  else [DRAWER PSStrumOpenD:x1 + NOTEHALFWIDTH : yPos : pointSize];
            break;
          case NO_HEAD: break;
        default:
            if (headType >= CUSTOM_HEAD1 && headType <= CUSTOM_HEAD1 + NEW_NUM_CUSTOM_HEADS) {
                whichHead = headType - CUSTOM_HEAD1;
                [self drawCustomHead:whichHead :xPos :yPos : direction];
            }
    }
}
/***************************************/
- (void)drawCustomHead:(int)whichHead :(float)xPos :(float)yPos :(int)dir
{
	float scale, xOff, yOff;
	StemOffset stemOff;
	NSSize imageSize;
	NSRect imageRect;
	NSImage *image;
	CustomNoteHead *cHead = [score getNoteHeadAt:whichHead];
	if (cHead) {
		image = [cHead headImage];
		if (image) {
 			scale = [cHead percentage] * pointSize / 24.0;
			imageSize = [image size];
			imageSize.width *= (scale / 100.0);
			imageSize.height *= (scale / 100.0);
			if (dir == UP) stemOff = [cHead upStem];
			else stemOff = [cHead downStem];
			xOff = stemOff.horizontal * pointSize / 48.0;
			yOff = stemOff.vertical * pointSize / 48.0;
			xPos += xOff;
			yPos += yOff;
			imageRect = NSMakeRect(xPos - (imageSize.width / 2.0), yPos - (imageSize.height / 2.0), imageSize.width, imageSize.height);
//            [image drawInRect:NSMakeRect(xPos - (imageSize.width / 2.0), yPos - (imageSize.height / 2.0), imageSize.width, imageSize.height) fromRect:NSMakeRect(0,0,originalSize.width, originalSize.height) operation:NSCompositingOperationSourceOver fraction:1.0];
//            [image drawInRect:NSMakeRect(xPos - (imageSize.width / 2.0), yPos - (imageSize.height / 2.0), imageSize.width, imageSize.height) fromRect:NSMakeRect(0,0,originalSize.width, originalSize.height) operation:NSCompositingOperationSourceOver fraction:1.0];

			[image drawInRect:imageRect];
		}
	}
}
/*********************************************/
- (void)drawQuarter
{
    [DRAWER setMusicFont:pointSize];
    [self drawLedgers];
    [self drawNoteHeadAndStem];
    [self addAccidental];
    if (isFirstNote && beam && stemOn) {
        [beam drawImage];
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self checkSlash];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
#define BEAMFLAG_DISTANCE pointSize
#define BEAMSADD (pointSize / 48)

- (void)drawBeamFlag
{	
	int numBeams = 1;
	int i;
	float xPos2;
	int bDirection = direction * -1;
	float bHeight = [NSApp beamThickness] * pointSize;
	float bDistance = [NSApp beamSpacing] * pointSize;
	float xOff = BEAMFLAG_DISTANCE * beamFlag;
	float xPos1 = [self stemPos];
//	float xPos2 = xPos1 + xOff;
	float yPos1 = y2 - bHeight;
	if (beamFlag > 0) xPos2 = [staffAssoc x2];
	else xPos2 = [staffAssoc x1] + pointSize;

	
	if (routineCode == EIGHTHNOTE || routineCode == GRACEEIGHTHNOTE) numBeams = 1;
	else if (routineCode == SIXTEENNOTE || routineCode == GRACESIXTEENNOTE) numBeams = 2;
	else if (routineCode == THIRTYNOTE || routineCode == GRACETHIRTYNOTE) numBeams = 3;
	else if (routineCode == SIXTYNOTE || routineCode == GRACESIXTYNOTE) numBeams = 4;
	else if (routineCode == ONETWENTYNOTE || routineCode == GRACEONETWENTYNOTE) numBeams = 5;
	if (xOff > 0.0) {
		if (direction == UP) xPos1 -= BEAMSADD;
	}
	else {
		if (direction == DOWN) xPos1 += BEAMSADD;
	}	
	for (i = 0; i < numBeams; i++) {
        [DRAWER PSDrawBeam:xPos1 : yPos1 : xPos2 : yPos1 : bHeight];
		yPos1 += (bDistance * bDirection);
	}
}

/*********************************************/
- (void)drawEighth
{
//    int flagType = [NSApp flagType];
    [DRAWER setMusicFont:pointSize];
    [self drawLedgers];
    [self drawNoteHeadAndStem];
    if (stemOn) {
        if (!isBeamed) {
            [DRAWER setMusicFont:pointSize];
			if (beamFlag) [self drawBeamFlag];              
            else if (y1 > y2) {
                if (flagType == BERIO_FLAG)
                    [DRAWER PSBerioFlagBelow:x1 - NOTEHALFWIDTH : y2 : pointSize : 1];
                else  [DRAWER placeMusicCharCodeAt:CG_EFLAGDOWN : 1 : x1 - NOTEHALFWIDTH :y2 + EFLAG_OFFSET : pointSize];
            }
            else {
                if (flagType == BERIO_FLAG)
                    [DRAWER PSBerioFlagAbove:x1 + NOTEHALFWIDTH : y2 : pointSize : 1];
                else [DRAWER placeMusicCharCodeAt:CG_EFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - EFLAG_OFFSET : pointSize];
             }
        }
        else {
            if (isFirstNote && beam && stemOn){
                [beam drawImage];
            }
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self checkSlash];
    [self addAccidental];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    [self drawCP];

}
/*********************************************/
- (void)drawSixteenth
{
//    int flagType = [NSApp flagType];
    [DRAWER setMusicFont:pointSize];
    [self drawLedgers];
    [self drawNoteHeadAndStem];
    if (stemOn) {
        if (!isBeamed) {
            [DRAWER setMusicFont:pointSize];
            if (beamFlag) [self drawBeamFlag];
            else if (y1 > y2) {
                if (flagType == BERIO_FLAG)
                    [DRAWER PSBerioFlagBelow:x1 - NOTEHALFWIDTH : y2 : pointSize : 2];
                else [DRAWER placeMusicCharCodeAt:CG_SFLAGDOWN : 1 : x1 - NOTEHALFWIDTH :y2 + EFLAG_OFFSET : pointSize];
            }
            else {
                if (flagType == BERIO_FLAG)
                    [DRAWER PSBerioFlagAbove:x1 + NOTEHALFWIDTH : y2 : pointSize : 2];
                else [DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - EFLAG_OFFSET : pointSize];
            }
        }
        else {
            if (isFirstNote && beam) {
                [beam drawImage];
            }
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self checkSlash];
    [self addAccidental];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/

/*********************************************/
- (void)drawThirtySecond
{
    [DRAWER setMusicFont:pointSize];
    int wFont = [DRAWER musicFont];
    float yOffset = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG11 : DOWN_EXT_FLAG11);
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0); 
    [self drawLedgers];
    [self drawNoteHeadAndStem];
    if (stemOn) {
        if (!isBeamed) {
            [DRAWER setMusicFont:pointSize];
             if (beamFlag) [self drawBeamFlag];
             else if (y1 > y2) {
                 if (flagType == BERIO_FLAG)
                     [DRAWER PSBerioFlagBelow:x1 - NOTEHALFWIDTH : y2 : pointSize : 3];
                 else {
                     [DRAWER placeMusicCharCodeAt:CG_SFLAGDOWN : 1 : x1 - NOTEHALFWIDTH :y2 + EFLAG_OFFSET : pointSize];
                     [DRAWER placeMusicCharCodeAt:CG_EXTFLAGDOWN : 1 : x1 - NOTEHALFWIDTH : y2 + yOffset : pointSize];
                 }
             }
             else {
                 if (flagType == BERIO_FLAG)
                     [DRAWER PSBerioFlagAbove:x1 + NOTEHALFWIDTH : y2 : pointSize : 3];
                 else {
                     [DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - EFLAG_OFFSET : pointSize];
                     [DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - (UP_EXT_FLAG + yOffsetAbove) : pointSize];
                 }
             }
        }
        else {
            if (isFirstNote && beam) [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
	if (hasFermata && fermata) [fermata drawImage];
	[self checkSlash];
    [self addAccidental];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/

- (void)drawSixtyFourth
{
    [DRAWER setMusicFont:pointSize];
    int wFont = [DRAWER musicFont];
    float yOffset = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG11 : DOWN_EXT_FLAG11);
    float yOffset2 = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG2 : DOWN_EXT_FLAG2);
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0); 
    [DRAWER setMusicFont:pointSize];
    [self drawLedgers];
    [self drawNoteHeadAndStem];
    [DRAWER setMusicFont:pointSize];
    if (stemOn) {
        if (!isBeamed) {
            [DRAWER setMusicFont:pointSize];
            if (beamFlag) [self drawBeamFlag];
            else if (y1 > y2) {
                if (flagType == BERIO_FLAG)
                    [DRAWER PSBerioFlagBelow:x1 - NOTEHALFWIDTH : y2 : pointSize : 4];
                else {
                    [DRAWER placeMusicCharCodeAt:CG_SFLAGDOWN : 1 : x1 -  NOTEHALFWIDTH :y2 + EFLAG_OFFSET : pointSize];
                    [DRAWER placeMusicCharCodeAt:CG_EXTFLAGDOWN : 1 : x1 - NOTEHALFWIDTH : y2 + yOffset : pointSize];
                    [DRAWER placeMusicCharCodeAt:CG_EXTFLAGDOWN : 1 : x1 - NOTEHALFWIDTH : y2 + yOffset2 : pointSize];
                }
            }
            else {
                if (flagType == BERIO_FLAG)
                    [DRAWER PSBerioFlagAbove:x1 + NOTEHALFWIDTH : y2 : pointSize : 4];
                else {
                    [DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - EFLAG_OFFSET : pointSize];
                    [DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - (UP_EXT_FLAG + yOffsetAbove) : pointSize];
                    [DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - (UP_EXT_FLAG2 + yOffsetAbove) : pointSize];
                }
            }
        }
        else {
            if (isFirstNote && beam) [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self checkSlash];
    [self addAccidental];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/

- (void)drawOneTwentyEighth
{
    [DRAWER setMusicFont:pointSize];
    int wFont = [DRAWER musicFont];
    float yOffset = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG11 : DOWN_EXT_FLAG11);
    float yOffset2 = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG2 : DOWN_EXT_FLAG2); 
    float yOffset3 = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG33 : DOWN_EXT_FLAG333);
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0); 
	//	float yOffsetBelow = (wFont == PETRUCCI_FONT ?  pointSize * -.45 : 0.0); 
	[self drawLedgers];
   	[self drawNoteHeadAndStem];
    if (stemOn) {
        if (!isBeamed) {
             [DRAWER setMusicFont:pointSize];
             if (beamFlag) [self drawBeamFlag];
             else if (y1 > y2) {
                 if (flagType == BERIO_FLAG)
                     [DRAWER PSBerioFlagBelow:x1 - NOTEHALFWIDTH : y2 : pointSize : 5];
                 else {
                     [DRAWER placeMusicCharCodeAt:CG_SFLAGDOWN : 1 : x1 -  NOTEHALFWIDTH :y2 + EFLAG_OFFSET : pointSize];
                     [DRAWER placeMusicCharCodeAt:CG_EXTFLAGDOWN : 1 : x1 - NOTEHALFWIDTH : y2 + yOffset : pointSize];
                     [DRAWER placeMusicCharCodeAt:CG_EXTFLAGDOWN : 1 : x1 - NOTEHALFWIDTH : y2 + yOffset2 : pointSize];
                     [DRAWER placeMusicCharCodeAt:CG_EXTFLAGDOWN : 1 : x1 - NOTEHALFWIDTH : y2 + yOffset3 : pointSize];
                 }
             }
             else {
                 if (flagType == BERIO_FLAG)
                     [DRAWER PSBerioFlagAbove:x1 + NOTEHALFWIDTH : y2 : pointSize : 5];
                 else {
                     [DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - EFLAG_OFFSET : pointSize];
                     [DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - (UP_EXT_FLAG + yOffsetAbove) : pointSize];
                     [DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - (UP_EXT_FLAG2 + yOffsetAbove) : pointSize];
                     [DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1 - NOTEHALFWIDTH :y2 - (UP_EXT_FLAG333 + yOffsetAbove) : pointSize];
                 }
             }
        }
        else {
            if (isFirstNote && beam) [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self addAccidental];
    if (tremolo) [self drawTremolo];
    [self checkSlash];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
- (BOOL)isAWholeNote
{
	if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE) return YES;
	return NO;
}
/*********************************************/
- (void)drawInChord
{
    float xPos;
    [self setColor];
    [DRAWER setMusicFont:pointSize];
    [self drawLedgers];
	if ([chord direction] == UP) {	
		if (shiftFlag == RIGHT) {
			xPos = [chord stemPos] + NOTEHALFWIDTH;
		}	
		else  xPos = [chord stemPos] - [self hHeadWidth];
	}
	else {
		if (shiftFlag == LEFT) {
			xPos = [chord stemPos] - NOTEHALFWIDTH;
		}	
		else  xPos = [chord stemPos] + [self hHeadWidth];		
	}
//	if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE) xPos = x1;  // KAH added this to keep whole notes centred...
	
    if (routineCode == DOUBLEWHOLENOTE) {
        if (headType) [self drawHead:xPos :y1];
        else {
            if ([CONTROLLER breveType] == KEITH_BREVE) {
                [DRAWER placeMusicCharCodeAt:CG_DOUBLEWHOLENOTE : 1 : xPos - [self hHeadWidth] : y1 : pointSize];
            }
            else [DRAWER PSDrawBreve:xPos : y1 : pointSize];
        }
    }
    else if (routineCode == WHOLENOTE) {
        if (headType) [self drawHead:xPos :y1];
        else {
            [DRAWER placeMusicCharCodeAt:CG_WHOLENOTE : 1 : xPos - [self hHeadWidth] : y1 : pointSize];
         }
    }
    else if (routineCode == HALFNOTE) {
        if (headType) [self drawHead:xPos :y1];
        else {
            [DRAWER placeMusicCharCodeAt:CG_HALFHEAD : 1 : xPos - [self hHeadWidth] : y1 : pointSize];
        }
    }
    else [self drawHead:xPos :y1];
	[self drawExtraChordStem];
    [self addAccidental];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (drawsDuration) [self drawDuration];
    [self drawCP];

}
/*********************************************/
- (void)drawExtraChordStem
{
	float xPos;
	int actualDir;
	if (chord) {
		actualDir = (y2 > y1 ? UP : DOWN);
		if (actualDir != [chord direction] && [chord isFirstOrLast:self]) {
			xPos = [chord stemPos];
			if (stemOn) {
				if (y1 > y2) {
					[self drawStem:xPos - XOFFSET :y1 :(y2-y1)];
				}
				else {
					[self drawStem:xPos + XOFFSET :y1 :(y2-y1)];
				}
			}
		}
	}
}
/*********************************************/

- (void)checkSlash
{
    if (hasSlash && stemOn) {
        if (!beam || (beam && isFirstNote)) [self drawSlash];
    }
}
/*********************************************/
- (void)drawSlash
{
    float xPos = [self stemPos];
    float len = (beam ? SLASH_BEAM_LEN : SLASH_LEN);
    if (direction == UP) {
         [DRAWER drawRLineWithWidth:xPos - SLASH_X : y2 - SLASH_Y : len : len : SLASH_LINE_WIDTH];
     }
     else {
         [DRAWER drawRLineWithWidth:xPos - SLASH_X : y2 + SLASH_Y : len : -len : SLASH_LINE_WIDTH];
     }
}
/*********************************************/
- (void)setShiftFlag:(int)shiftPos
{
    shiftFlag = shiftPos;
}
/*******************************/
- (void)setIsBeamed:(BOOL)val
{
    isBeamed = val;
}
/*******************************/
- (void)setBeam:(NWBeam *)theBeam
{
    beam = theBeam;
}
/*******************************/
- (void)setIsFirstNote:(BOOL)val
{
    isFirstNote = val;
}
/*******************************/
- (BOOL)isFirstNote
{
    return isFirstNote;
}
/*******************************/
- (BOOL)isLastNote
{
    if (beam && isBeamed) {
        if (self == [[beam noteList] lastObject]) return YES;
    }
    return NO;
}
/*******************************/
- (id)articulation
{
    return articulation;
}
/*******************************/
- (BOOL)hasArticulation
{
    return hasArticulation;
}
/*******************************/
- (void)toggleFicta
{
    isFicta = (isFicta ? NO : YES);
}
/*******************************/
- (void)setFicta:(BOOL)yesOrNo
{
    isFicta = yesOrNo;
}
/*******************************/
- (BOOL) isFicta
{
    return isFicta;
}
/*******************************/
/*******************************/
- (void)addAccidental
{
    if (accOn) {
        if (isFicta) [self drawFictaAcc];
        else if ([self hasCustomHead] && [PREFS shouldUseNeumes]) [self drawNeumeAcc];
        else [self drawNormalAcc];
    }
    if (dotted) [self drawDots];
    if (startsTie && (tiedTo != nil)) {
        [self drawTie];
    }
    if (endsTie && (beatPos == 0.0)) {
        if ([score shouldDrawShortTie:measureNum]) {
            if (dottedTie) [self drawShortDottedTie];
            else [self drawShortTie];
        }
    }
}
 
/*******************************/
- (void)drawFictaAcc
{
    float sPointSize = pointSize * .8;
    float xPos = x1 - FICTA_INSET;
    float yPos = [staffAssoc top] +
        ((accPos + 2) * [staffAssoc staffSpace]);
    if (accBracket) [DRAWER setMusicFont:pointSize];
    else [DRAWER setMusicFont:sPointSize];
    if (accBracket) {
        xPos += FICTA_BRACK;
        switch (accidental) {
            case DBLSHARP:
                [DRAWER PSBrackDSharp:xPos : yPos : pointSize]; break;
            case SHARP:
                [DRAWER PSBrackSharp:xPos : yPos : pointSize]; break;
            case NATURAL:
                [DRAWER PSBrackNat:xPos : yPos : pointSize]; break;
            case FLAT:
                [DRAWER PSBrackFlat:xPos : yPos : pointSize]; break;
            case DBLFLAT:
                [DRAWER PSBrackDFlat:xPos : yPos : pointSize]; break;
            case THREEQ_SHARP:
                [DRAWER PSBrackTQSharp:xPos : yPos :pointSize]; break;
            case ONEQ_SHARP:
                [DRAWER PSBrackQSharp:xPos : yPos :pointSize]; break;
            case ONEQ_FLAT:
                [DRAWER PSBrackQFlat:xPos : yPos :pointSize]; break;
            case THREEQ_FLAT:
                 [DRAWER PSBrackTQFlat:xPos : yPos :pointSize]; break;
            default: ;
        }
    }
    else {
        switch (accidental) {
            case DBLSHARP:
                [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 : xPos + DSHARP_IN : yPos : pointSize]; break;
            case SHARP:
                [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPos + SHARP_IN : yPos : pointSize]; break;
            case NATURAL:
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : xPos + NAT_FLAT_IN : yPos : pointSize]; break;
            case FLAT:
                [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : xPos + NAT_FLAT_IN : yPos : pointSize]; break;
            case DBLFLAT:
                [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPos + F_DFLAT_OFFSET : yPos : pointSize]; break;
            case THREEQ_SHARP:
                [DRAWER PSThreeQuarterSharp:xPos + TQSHARP_IN : yPos : pointSize]; break;
            case ONEQ_SHARP:
                [DRAWER PSQuarterSharp:xPos + QSHARP_IN : yPos : pointSize]; break;
            case ONEQ_FLAT:
                [DRAWER PSQuarterFlat:xPos + QFLAT_IN : yPos : pointSize]; break;
            case THREEQ_FLAT:
                [DRAWER PSThreeQuarterFlat:xPos + TQFLAT_IN : yPos : pointSize]; break;
            default: ;
        }
    }
    [DRAWER setMusicFont:pointSize];
}
/*******************************/
- (void)drawNormalAcc
{
    float xPos = x1 - NOTEHALFWIDTH - ((accPos*ACC_MULT) + NACC_OFF);
    float yPos = y1;
    [DRAWER setMusicFont:pointSize];
    if (shiftFlag == RIGHT) xPos -= (NOTEWIDTH - STEMWIDTH);
    else if (shiftFlag == LEFT) xPos += (NOTEWIDTH - STEMWIDTH);
    if (routineCode == WHOLENOTE || routineCode == GRACEWHOLENOTE ||
        routineCode == DOUBLEWHOLENOTE ||
        routineCode == GRACEDOUBLEWHOLENOTE)
        xPos += WHOLEACC_OFF;
    if (accBracket) {
        switch (accidental) {
            case DBLSHARP:
                [DRAWER PSBrackDSharp:xPos : yPos : pointSize]; break;
            case SHARP:
                 [DRAWER PSBrackSharp:xPos : yPos : pointSize]; break;
            case NATURAL:
                 [DRAWER PSBrackNat:xPos : yPos : pointSize]; break;
            case FLAT:
                 [DRAWER PSBrackFlat:xPos : yPos : pointSize]; break;
            case DBLFLAT:
                 [DRAWER PSBrackDFlat:xPos : yPos : pointSize]; break;
            case THREEQ_SHARP:
                 [DRAWER PSBrackTQSharp:xPos : yPos : pointSize]; break;
            case ONEQ_SHARP:
                 [DRAWER PSBrackQSharp:xPos : yPos : pointSize]; break;
            case ONEQ_FLAT:
                 [DRAWER PSBrackQFlat:xPos : yPos : pointSize]; break;
            case THREEQ_FLAT:
                 [DRAWER PSBrackTQFlat:xPos : yPos : pointSize]; break;
            case QFLATD:
            case QFLATU:
            case FLATD:
            case FLATU:
            case TQFLATD:
            case TQFLATU:
            case NATD:
            case NATU:
            case QSHARPD:
            case QSHARPU:
            case SHARPD:
            case SHARPU:
            case TQSHARPD:
            case TQSHARPU:
            case NATARROWD:
            case NATARROWU:
                [DRAWER PSBrackEighthAcc:xPos : yPos : accidental : pointSize];
            default: ;
        }
    }
    else {
        switch (accidental) {
            case DBLSHARP:
                [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 :xPos + DSHARP_IN : yPos : pointSize]; break;
            case SHARP:
                [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPos + SHARP_IN : yPos : pointSize]; break;
            case NATURAL:
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : xPos + NAT_FLAT_IN : yPos : pointSize]; break;
            case FLAT:
                [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : xPos + NAT_FLAT_IN : yPos : pointSize]; break;
            case DBLFLAT:
                [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPos + DFLAT_OFFSET : yPos : pointSize]; break;
            case THREEQ_SHARP:
                [DRAWER PSThreeQuarterSharp:xPos + TQSHARP_IN : yPos : pointSize]; break;
            case ONEQ_SHARP:
                [DRAWER PSQuarterSharp:xPos + QSHARP_IN : yPos : pointSize]; break;
            case ONEQ_FLAT:
                [DRAWER PSQuarterFlat:xPos + QFLAT_IN : yPos : pointSize]; break;
            case THREEQ_FLAT:
                [DRAWER PSThreeQuarterFlat:xPos + TQFLAT_IN : yPos : pointSize]; break;
            case QFLATD:
            case QFLATU:
            case FLATD:
            case FLATU:
            case TQFLATD:
            case TQFLATU:
            case NATD:
            case NATU:
            case QSHARPD:
            case QSHARPU:
            case SHARPD:
            case SHARPU:
            case TQSHARPD:
            case TQSHARPU:
            case NATARROWD:
            case NATARROWU:
                [DRAWER PSEighthAcc:xPos : yPos : accidental : pointSize];
            default: ;
        }
    }
}
/*******************************/
- (int)calcDotVertPos
{
	if (!chord) return 0;
	return [chord findVerticalDotPositionFor:self];
//	return 0;
}	
/*******************************/
- (void)drawDots
{
    register int i;
//	int autoDotH = dotHor;
//	int autoDotV = dotVert;
    float yDot, xDot;
    float dotOffset = [CONTROLLER dotPosition:pointSize];
    [DRAWER setMusicFont:pointSize];
#ifdef NA_VERSION_3
	if (chord && !manualDot) dotHor = [chord getDotPos:shiftFlag];
	if (chord && !manualDot) dotVert = [self calcDotVertPos];
#endif
    yDot = ([self onLine] ?  y1 + OFFLINE + DOT_CENTRE: y1 + DOT_CENTRE);
    yDot += dotVert * DOT_VERT_MULT;
    xDot = x1 - NOTEHALFWIDTH + dotOffset;
    xDot += dotHor * DOT_HOR_MULT;
    if ([self hasCustomHead] && [PREFS shouldUseNeumes]) {
        xDot -= (pointSize * .2);
        [DRAWER setMusicFont:pointSize*.667];
        for (i = 0; i < dotted; i++) {
             [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : xDot : yDot : pointSize*.667];
            xDot += (DOT_ADD_X * 0.667);
        }
    }
    else {
        for (i = 0; i < dotted; i++) {
            [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : xDot : yDot : pointSize];
            xDot += DOT_ADD_X;
        }
    }
}
/*******************************/
- (void)drawTie
{
	System *nextSystem;
	System *thisSystem;
    NSRect tsBounds;
	NWTimeSig *crossesTS = nil;
	int tieLocation = [PREFERENCES tieLocation];
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    float addY = TIE_INCREMENT * tieYOffset;
    float addY2 = TIE_INCREMENT * tieYOffset2;
    float addStart = TIE_INCREMENT * tieStartXOffset;
    float addEnd = TIE_INCREMENT * tieEndXOffset;
	float tieStartX = (tieLocation ? TIESTART_X2 : TIESTART_X);
	float tieEndX = (tieLocation ? TIEEND_X2 : TIEEND_X);
	float x1Pos, x2Pos;
	BOOL fixed = [PREFERENCES uniformTieHeight];
	if (chord) {
		x1Pos = [chord getTieStartX];
	}
	else x1Pos = x1;
	nextSystem = [score findSystemFromMeasure:[tiedTo measureNum]];
	thisSystem = [score findSystemFromMeasure: measureNum];
	if (thisSystem != nextSystem) {
		x2Pos = [thisSystem lastBarlineOnSystem];
        if (dottedTie) [DRAWER PSDrawDottedTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                                         y1 + TIESTART_Y + addY : x2Pos : y1 + TIESTART_Y + addY :
                                         pointSize : (float)tieDirection : addHeight : thick : fixed];
          else [DRAWER PSDrawTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                         y1 + TIESTART_Y + addY : x2Pos : y1 + TIESTART_Y + addY :
                         pointSize :(float)tieDirection : addHeight : thick : fixed];
        if ([score findPageOfMeasure:[tiedTo measureNum]] == [score findPageOfMeasure:measureNum]) {
            if (dottedTie) [tiedTo drawShortDottedTie];
            else [tiedTo drawShortTie];
        }
    }
    else {
		if ([tiedTo chord]) {
			x2Pos = [[tiedTo chord] getTieEndX];
		}
		else x2Pos = [tiedTo x1];
	    crossesTS = [self checkForTieTimeSig];
		if (crossesTS) {
			tsBounds = [crossesTS getEraseRect];
			tsBounds.origin.x += [crossesTS pointSize] / 6.0;
			tsBounds.size.width -= [crossesTS pointSize] / 2.4;
            if (dottedTie) [DRAWER PSDrawDottedTieClipped:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                                                  y1 + TIESTART_Y + addY :
                                                  x2Pos - NOTEHALFWIDTH - tieEndX + addEnd :
                                                  [tiedTo y1] + TIESTART_Y + addY2 :
                                                  pointSize : (float)tieDirection : addHeight : thick : fixed : tsBounds];
            else [DRAWER PSDrawTieClipped:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                                  y1 + TIESTART_Y + addY :
                                  x2Pos - NOTEHALFWIDTH - tieEndX + addEnd :
                                  [tiedTo y1] + TIESTART_Y + addY2 :
                               pointSize : (float)tieDirection : addHeight : thick : fixed : tsBounds];
        }
        else {
           if (dottedTie) [DRAWER PSDrawDottedTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                                           y1 + TIESTART_Y + addY :
                                           x2Pos - NOTEHALFWIDTH - tieEndX + addEnd :
                                           [tiedTo y1] + TIESTART_Y + addY2 :
                                           pointSize : (float)tieDirection : addHeight : thick : fixed];
           else [DRAWER PSDrawTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                           y1 + TIESTART_Y + addY :
                           x2Pos - NOTEHALFWIDTH - tieEndX + addEnd :
                           [tiedTo y1] + TIESTART_Y + addY2 :
                           pointSize : (float)tieDirection : addHeight : thick : fixed];
        }
    }
}
/*******************************/
- (NWTimeSig *)checkForTieTimeSig
{
	NWTimeSig *ts = nil;
	MeasureInfo *mInfo;
	if (tiedTo && [tiedTo measureNum] != measureNum) {
		mInfo = [[score mInfoList] objectAtIndex:[tiedTo measureNum]];
		if ([mInfo displayTimeSig]) {
			ts = [[mInfo timeSig] getTSAt:[[tiedTo staffAssoc] gStaffNum]];
			return ts;
		}
	}
	return nil;
}
/*******************************/
- (void)drawShortTie
{
	float x1Pos = (chord ? [chord getTieEndX] : x1);
	float tieEndX = ([PREFERENCES tieLocation] ? TIEEND_X2 : TIEEND_X);
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    [DRAWER PSDrawTie:[[score spineFromMeasure:measureNum] startMeasure] :
              y1 + TIESTART_Y : x1Pos - NOTEHALFWIDTH - tieEndX : y1 + TIESTART_Y :
              pointSize : (float)tieDirection : addHeight : thick : [PREFS uniformTieHeight]];
}
/*******************************/
- (void)drawShortDottedTie
{
	float x1Pos = (chord ? [chord getTieEndX] : x1);
	float tieEndX = ([PREFERENCES tieLocation] ? TIEEND_X2 : TIEEND_X);
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    [DRAWER PSDrawDottedTie:[[score spineFromMeasure:measureNum] startMeasure] :
                     y1 + TIESTART_Y : x1Pos - NOTEHALFWIDTH - tieEndX : y1 + TIESTART_Y :
                     pointSize : (float)tieDirection : addHeight : thick : [PREFS uniformTieHeight]];
}
/*******************************/
- (BOOL)shouldShiftLedgers:(int)hType
{
	CustomNoteHead *cHead;
    if (hType >= TRIANGLE_HEAD && hType < CUSTOM_HEAD1) return YES;
	if (hType >= CUSTOM_HEAD1) {
		cHead = [score getNoteHeadAt:hType - CUSTOM_HEAD1];
		if (cHead) {
			if (direction == UP && [cHead downLedgerShift]) return YES;
			if (direction == DOWN && [cHead upLedgerShift]) return YES;
		}
	}
    return NO;
}
/*******************************/
- (void)drawLedgers
{
    float baseLine =  [staffAssoc bottomLineAt:measureNum :beatPos];
    float lineHeight = [staffAssoc pointSize] / 4;
    float yBot = baseLine - lineHeight;
    float yTop = [staffAssoc topLineAt:measureNum :beatPos] + lineHeight;
    float xPos = x1 - NOTEHALFWIDTH;
    int font = [DRAWER musicFont];

    if (ledgersOn) {
         if ([self hasCustomHead] && [PREFS shouldUseNeumes]) {
             [self drawNeumeLedger:xPos :y1 :lineHeight :yBot :yTop];
         }
         else {
             if (y1 <= yBot) {
                 if ([self shouldShiftLedgers:headType]) xPos += NOTEHALFWIDTH;
                 [DRAWER PSDrawLedgersDown:xPos : yBot : lineHeight : y1 : pointSize : [staffAssoc pointSize] : font];
             }
             else if (y1 >= yTop) {
                 if ([self shouldShiftLedgers:headType]) xPos -= NOTEHALFWIDTH;
                 [DRAWER PSDrawLedgersUp:xPos : yTop : lineHeight : y1 : pointSize : [staffAssoc pointSize] : font];
             }
         }
    }
    if (noteBracket) [self drawNoteBracket];
}
/*******************************/
- (void)drawMedLedgers
{
    float baseLine =  [staffAssoc bottomLineAt:measureNum :beatPos];
    float lineHeight = [staffAssoc pointSize] / 4;
    float yBot = baseLine - lineHeight;
    float yTop = [staffAssoc topLineAt:measureNum :beatPos] + lineHeight;
    float xPos = x1 - MEDNOTEHALFWIDTH;
    int font = [DRAWER musicFont];
    
    if (ledgersOn) {
        if ([self hasCustomHead] && [PREFS shouldUseNeumes]) {
             [self drawNeumeLedger:xPos :y1 :lineHeight :yBot :yTop];
        }
        else {
             if (y1 <= yBot) {
                 if ([self shouldShiftLedgers:headType]) xPos += MEDNOTEHALFWIDTH;
                 [DRAWER PSDrawMedLedgersDown:xPos : yBot : lineHeight : y1 : pointSize : [staffAssoc pointSize] : font];
             }
             else if (y1 >= yTop) {
                 if ([self shouldShiftLedgers:headType]) xPos -= MEDNOTEHALFWIDTH;
                 [DRAWER PSDrawMedLedgersUp:xPos : yTop : lineHeight : y1 : pointSize : [staffAssoc pointSize] : font];
             }
        }
     }
    if (noteBracket) [self drawNoteBracket];
}
/*******************************/
- (void)drawWideLedgers
{
    float baseLine =  [staffAssoc bottomLineAt:measureNum :beatPos];
    float lineHeight = [staffAssoc pointSize] / 4;
    float yBot = baseLine - lineHeight;
    float yTop = [staffAssoc topLineAt:measureNum :beatPos] + lineHeight;
    float xPos = x1 - WIDENOTEHALFWIDTH;
    if (ledgersOn) {
        if ([self hasCustomHead] && [PREFS shouldUseNeumes]) {
            [self drawNeumeLedger:xPos :y1 :lineHeight :yBot :yTop];
}
        else {

            if (y1 <= yBot) {
                if ([self shouldShiftLedgers:headType]) xPos += WIDENOTEHALFWIDTH;
                [DRAWER PSDrawWideLedgersDown:xPos : yBot : lineHeight : y1 : pointSize : [staffAssoc pointSize]];
            }
            else if (y1 >= yTop) {
                if ([self shouldShiftLedgers:headType]) xPos -= WIDENOTEHALFWIDTH;
                [DRAWER PSDrawWideLedgersUp:xPos : yTop : lineHeight : y1 : pointSize : [staffAssoc pointSize]];
            }
        }
    }
    if (noteBracket) [self drawNoteBracket];
}

/*******************************/
/*******************************/
#define WHOLENOTE_BRACKET_EXTRA (pointSize * .14)
#define WHOLENOTE_BRACKET_EXTRA_R (pointSize * .1)
#define DOT_WIDTH (pointSize * .1)
#define DOT_REVERSE (pointSize * .35)
#define EIGHTH_ACC_OFF (pointSize * .2)
#define EIGHTH_EXTRA (pointSize * 0.1)
- (void)drawNoteBracket
{
    float xStart = x1 - (pointSize * .25);
    float xEnd = x1 + (pointSize * .25);
    float yStart = y1 - (pointSize * .25);
    xStart = xStart - ((accOn && !isFicta) ? ACC_ERASE : BRACKET_OFF);
    
    if (accidental >= TQFLATD) xStart -= EIGHTH_ACC_OFF;
    if (accidental == TQFLATD || accidental == TQFLATU) xStart -= EIGHTH_EXTRA;
    if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE ||
        routineCode == GRACEWHOLENOTE || routineCode == GRACEDOUBLEWHOLENOTE ||
        routineCode == N_DOUBLEWHOLENOTE || routineCode == N_GRACEDOUBLEWHOLENOTE) {
        xStart -= WHOLENOTE_BRACKET_EXTRA;
        xEnd += WHOLENOTE_BRACKET_EXTRA_R;
    }
     if (dotted) {
        xEnd -= DOT_REVERSE;
        xEnd += [(Controller *)[NSApp delegate] dotPosition:pointSize];
        xEnd += dotHor * DOT_HOR_MULT;
        xEnd += dotted * DOT_WIDTH;
    }
    if ( [DRAWER musicFont] == OPUS_FONT ||  [DRAWER musicFont] == INKPEN_FONT) [DRAWER setScriabin:pointSize];
    [DRAWER placeMusicCharCodeAt:CG_BRACKSTART :1 : xStart : yStart : pointSize];
    [DRAWER placeMusicCharCodeAt:CG_BRACKEND : 1 : xEnd : yStart : pointSize];
}
/*******************************/
- (void)toggleLedgers
{
    ledgersOn = (ledgersOn == NO ? YES : NO);
}
/*******************************/
- (void)toggleStems
{
    stemOn = (stemOn == NO ? YES : NO);
}
/*******************************/
- (BOOL)accBracket
{
    return accBracket;
}
/*******************************/
- (void)toggleAccBracket
{
    accBracket = (accBracket == NO ? YES : NO);
}
/*******************************/
- (BOOL)noteBracket
{
    return noteBracket;
}
/*******************************/
- (void)toggleNoteBracket
{

    noteBracket = (noteBracket == NO ? YES : NO);
}
/*******************************/
- (void)drawTremolo
{
    float xPos = [self stemPos];
    float yPos;
    if (tremolo < 5) {
        if (direction == UP) yPos = y2 - (TREM_STEP * (tremOffset + 1));
        else yPos = y2 + (TREM_STEP * (tremolo + tremOffset));
    }
    else {
        if (direction == UP) {
			yPos = y2 - (TREM_STEP * (1 + tremOffset));
			xPos -= (pointSize / 48.0);
		}
        else {
			yPos = y2 + (TREM_STEP * (1 + tremOffset));
			xPos += (pointSize / 48.0);
		}
    }
    if (routineCode == WHOLENOTE || routineCode == GRACEWHOLENOTE ||
        routineCode == DOUBLEWHOLENOTE || routineCode == GRACEDOUBLEWHOLENOTE) {
        xPos = x1;
    }
	if (!stemOn) xPos = x1;
    [DRAWER PSDrawTrem:xPos : yPos : pointSize : tremolo];
}
/*******************************/
- (void)calcTremoloFrom:(int)maxTrem
{
    if (maxTrem > 4) {
        tremolo = maxTrem;
        if (routineCode > EIGHTHNOTE) {
            if (direction == UP) tremOffset = 2;
            else tremOffset = 2;
        }
        else tremOffset = 1;
        return;
    }
    switch (routineCode) {
        case DOUBLEWHOLENOTE: tremolo = maxTrem; break;
        case WHOLENOTE: tremolo = maxTrem; break;
        case HALFNOTE: tremolo = maxTrem; break;
        case QUARTERNOTE: tremolo = maxTrem; break;
        case EIGHTHNOTE: tremolo = maxTrem - 1; tremOffset = 1; break;
        case SIXTEENNOTE: tremolo = maxTrem - 2;
            tremOffset = 2; break;
        case THIRTYNOTE: tremolo = maxTrem - 3;
            tremOffset = 3; break;
        case SIXTYNOTE: tremolo = 0; tremOffset = 0; break;
        case ONETWENTYNOTE: tremolo = 0; tremOffset = 0; break;
    }
    if (tremolo < 0) tremolo = 0;
    
    
}
/*******************************/
- (void)adjustTremoloOffset:(int)whichDir
{
    tremOffset += whichDir;
    if (tremOffset < MIM_TREM_OFFSET) tremOffset = MIM_TREM_OFFSET;
    if (tremOffset > MAX_TREM_OFFSET) tremOffset = MAX_TREM_OFFSET;
}
/*******************************/
- (float)accidentalWidth
{    
	return (accOn ? (accPos*ACC_MULT) : 0.0);
}
/*******************************/
- (NSRect)getImageRect
{
    float yStart = y1 - (pointSize * .375);
    float height = (pointSize * .75);
    float accWidth = (accOn ? ACC_ERASE : 0.0);
    NSRect theRect = NSMakeRect(x1-accWidth, yStart, NOTEWIDTH+accWidth, height);
    return theRect;
}

/*******************************/
- (NSRect)getExtendedEraseRect
{
    if (chord) imageBounds = [chord getExtendedEraseRect];
    else {
		if (beam) imageBounds = [beam getGroupEraseRect];
		else imageBounds = [self getEraseRect];
    }
#ifdef SMART_SLUR
	if (hasSlur && slurObject) 
		imageBounds = NSUnionRect(imageBounds, [slurObject getExtendedEraseRect]);
#endif
    return imageBounds;
}
/*******************************/

- (NSRect)getExtendedAndTiedRect
{
    NSRect completeRect;
    NWNote *nextNote = nil;
    if (tiedTo && startsTie) {
        completeRect = [self getExtendedEraseRect];
        nextNote = [self tiedTo];
        while ((nextNote)) {
            completeRect = [nextNote getExtendedEraseRect];
            nextNote = [nextNote tiedTo];
        }
        return completeRect;
    }
    else return [self getExtendedEraseRect];
    
}
/*******************************/
- (void)passImageBounds:(NSRect)ib
{
    imageBounds = ib;
}
/*******************************/
#define ERASE_EXTRA (pointSize * .1)
- (NSRect)getEraseRect
{
    NSRect theRect;
    float xPos = x1;
    float accErase = (accOn ? ACC_ERASE : ERASE_EXTRA);
    float yAdd = NOTEHEAD_HEIGHT + CP_HEIGHT + NACC_HEIGHT;
    if (accBracket) accErase += (pointSize * .2);
    if (y1 < y2) {
        theRect = NSMakeRect(xPos - (CP_HALFWIDTH + accErase), y1 - (NOTEHEAD_HEIGHT + NACC_HEIGHT), NOTEWIDTH + CP_WIDTH + accErase, y2 - y1 + yAdd);
    }
    else {
        theRect = NSMakeRect(xPos - (CP_HALFWIDTH + accErase), y2 - (NOTEHEAD_HEIGHT + NACC_HEIGHT), NOTEWIDTH + CP_WIDTH + accErase, y1 - y2 + yAdd);
    }
    if (hasArticulation && articulation) theRect = NSUnionRect(theRect, [articulation getEraseRect]);
    if (fermata && hasFermata) theRect = NSUnionRect(theRect, [fermata getEraseRect]);
    if (tupletImage) theRect = NSUnionRect(theRect, [tupletImage getEraseRect]);
    if (tupletImage2) theRect = NSUnionRect(theRect, [tupletImage2 getEraseRect]);
    if (tiedTo) theRect = NSUnionRect(theRect, [self getTieEraseRect]);
    if (glissTo) theRect = NSUnionRect(theRect, [self getGlissToEraseRect]);
    if (glissFrom) theRect = NSUnionRect(theRect, [self getGlissFromEraseRect]);
	if (drawsDuration) theRect = NSUnionRect(theRect, [self getDurationEraseRect]);
	if (tremoloBeam && startsTremoloBeam) theRect = NSUnionRect(theRect, [tremoloBeam getEraseRect]);
	if (endsTremoloBeam && tremoloBeamFrom) theRect = NSUnionRect(theRect, [[tremoloBeamFrom tremoloBeam] getEraseRect]);
	if (beamFlag != 0) {
		if (beamFlag > 0.0) theRect = NSUnionRect(theRect, NSMakeRect(xPos, y2 - (pointSize * .5), [staffAssoc x2] - xPos, pointSize));
		else theRect = NSUnionRect(theRect, NSMakeRect([staffAssoc x1], y2 - (pointSize * .5), xPos - [staffAssoc x1], pointSize));
	}
    if ([self hasCustomHead]) {
        theRect = NSInsetRect(theRect, -(pointSize*1.5), -(pointSize*1.5));
    }
    return NSInsetRect(theRect, -4.0, -4.0);
}
/*******************************/
- (NSRect)getDurationEraseRect
{
	NSRect theRect= NSMakeRect(x1, y1, pointSize, pointSize * .5);
	System *system1;
	System *system2;
	float leftEdge, rightEdge, topEdge, bottomEdge;
	if (drawsDuration) {
		system1 = [score findSystemFromMeasure:measureNum];
		system2 = [score findSystemFromMeasure:measureNum2];
		if (system1 == system2) {		
			if (xBarEnd - theRect.origin.x > pointSize) theRect.size.width = xBarEnd - theRect.origin.x;
		}	
		else if ([score findPageOfSystem:system1] == [score findPageOfSystem:system2]) {
			leftEdge = [system2 leftEdgeAfterClef];
			rightEdge = [system1 rightEdge];
			topEdge = NSMaxY(theRect) + (pointSize * .5);
			bottomEdge = yBarEnd - (pointSize * .5);
			theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
		}
		else {
			leftEdge = [system2 leftEdgeAfterClef];
			rightEdge = [system1 rightEdge];
			topEdge =  [[score topStaffOnThisPage] y1] + EXTRA_SPACE_AT_TOP;
			bottomEdge = 0.0;
			theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
		}
	}
	return theRect;
}	
/*******************************/
- (NSRect)getTieEraseRect
{
    float nextPos;
    NSRect theRect = NSMakeRect(0.0,0.0,0.0,0.0);
    if (tiedTo && [tiedTo isKindOfClass:[NWNote class]]) {
        nextPos = [tiedTo x1];
        if (x1 < nextPos) {
            theRect = NSMakeRect(x1, y1 - (pointSize / 2), nextPos - x1, pointSize);
        }
        else {
            theRect = NSMakeRect([[tiedTo staffAssoc] x1], [tiedTo y1] - (pointSize / 2), [staffAssoc x2] - [[tiedTo staffAssoc] x1], y1 - [tiedTo y1] + pointSize);
        }
    }
    return theRect;
}
/*******************************/
- (BOOL)onLine
{
    if (steps % 2 == 0) return YES;
    else return NO;
}
/*******************************/
- (float)getNoteWidth
{
    return NOTEWIDTH - XOFFSET;
}
/*******************************/
- (float)leftEdge
{
    return x1 - NOTEHALFWIDTH;
}
/*******************************/
- (float)rightEdge
{
    return x1 + NOTEHALFWIDTH;
}
/*******************************/
- (float)top
{
    if (direction == UP) return y2;
    else return y1;
}
/*******************************/
- (float)bottom
{
    if (direction == UP) return y1;
    else return y2;
}
/*******************************/
- (float)graceNoteSlurBelow
{
    if (chord) return [chord graceNoteSlurBelow];
	else {
		if (y2 > y1) return [self slurBottom];
		else return y1;
	}
}
/*******************************/
- (float)graceNoteSlurAbove
{
    if (chord) return [chord  graceNoteSlurAbove];
	else {
		if (y1 > y2) return [self slurTop];
		else return y1;	
	}	
}
/*******************************/
- (float)slurBottom
{
    if (chord) return [chord slurBottom];
    else {
        if (hasArticulation && ![articulation isAbove]) {
			if ([PREFERENCES slurPosition] ==  SLUR_OUTSIDE) return [articulation y1];
			else {
				if ([articulation slurInside]) return y1;
				else return [articulation y1];
			}
		}
		if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE || !stemOn) return y1;
        else if (direction == UP) return y1;
        else return y2;
    }
}
/*******************************/
- (float)slurTop
{
    if (chord) return [chord slurTop];
    else {
        if (hasArticulation && [articulation isAbove]) {
			if ([PREFERENCES slurPosition] ==  SLUR_OUTSIDE) return [articulation y1];
			else {
				if ([articulation slurInside]) return y1;
				else return [articulation y1];
			}
		}
		if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE || !stemOn ) return y1;
        else if (direction == UP) return y2;
        else return y1;
    }
}
/*******************************/
- (float)hHeadWidth
{
    if (y2 > y1) {
        if (headType != NORMAL_HEAD) {
			if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE) return WHOLENOTEHALFWIDTH;
			else return NOTEHALFWIDTH;
		}
        else {
            if (routineCode == DOUBLEWHOLENOTE) return WHOLENOTEHALFWIDTH;
            else if (routineCode == WHOLENOTE) return WHOLENOTEHALFWIDTH;
            else {
                if ([DRAWER musicFont] == ENGRAVER_FONT) return ENG_NOTEHALFWIDTH;
                if ([DRAWER musicFont] == VIENNA_FONT) return VIENNA_NOTEHALFWIDTH;
                if ([DRAWER musicFont] == OPUS_FONT || [DRAWER musicFont] == INKPEN_FONT) return OPUS_NOTEHALFWIDTH;
            	else return NOTEHALFWIDTH;
            }
        }
    }
    else {
//        if (headType != NORMAL_HEAD) return NOTEHALFWIDTH;
		if (headType != NORMAL_HEAD) {
			if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE) return WHOLENOTEHALFWIDTH;
			else return NOTEHALFWIDTH;
		}
		else {
            if (routineCode == DOUBLEWHOLENOTE) return WHOLENOTEHALFWIDTH;
            else if (routineCode == WHOLENOTE) return WHOLENOTEHALFWIDTH;
            else return NOTEHALFWIDTH;
        }
    }
    return NOTEHALFWIDTH;
}
/*******************************/
- (float)stemPos
{
    int wFont = [DRAWER musicFont];
    if (y2 > y1) {
 //       if (headType != NORMAL_HEAD) return x1 + NOTEHALFWIDTH;
 //       else {
            if (routineCode == DOUBLEWHOLENOTE) return x1 + WHOLENOTEHALFWIDTH;
            else if (routineCode == WHOLENOTE) return x1 + WHOLENOTEHALFWIDTH;
            else {
                if (wFont == ENGRAVER_FONT) return x1 + ENG_NOTEHALFWIDTH;
                else if (wFont == VIENNA_FONT) return x1 + VIENNA_NOTEHALFWIDTH;
                else if (wFont == OPUS_FONT || wFont == INKPEN_FONT) return x1 + OPUS_NOTEHALFWIDTH;
            	else return x1 + NOTEHALFWIDTH;
 //           }
        }
    }
    else {
//        if (headType != NORMAL_HEAD) return x1 - NOTEHALFWIDTH;
//        else {
            if (routineCode == DOUBLEWHOLENOTE) return x1 - WHOLENOTEHALFWIDTH;
            else if (routineCode == WHOLENOTE) return x1 - WHOLENOTEHALFWIDTH;
            else return x1 - NOTEHALFWIDTH;
//        }
    }
}
/*******************************/
- (void)setClef:(int)cType
{
    clef = cType;
}
/*******************************/
- (void)chooseStemDirection
{
    switch (forceDirection) {
        case UP:
            direction = UP;
            tieDirection = UP; break;
        case DOWN:
            direction = DOWN;
            tieDirection = DOWN; break;
        default:
            direction = (y1 >= [staffAssoc midLine] ? DOWN : UP);
            tieDirection = direction * -1; break;
    }
}
/*******************************/
- (void)setForceDirection:(int)newDirection
{
    if (chord) [chord setForceDirection:newDirection];
    else forceDirection = newDirection;
}
/*******************************/
- (void)setForceDirectionFromChord:(int)newDirection
{
    forceDirection = newDirection;
}
/*******************************/
- (int)forceDirection
{
    return forceDirection;
}
/*******************************/
- (void)setStemDirection:(int)dir
{
    if (chord) [chord setStemDirection:dir];
    else {
        if (forceDirection == BOTH) {
            direction = dir;
            [self setTieDirection: dir * -1];
        }
    }
}
/*******************************/
- (void)setDirectionFromChord:(int)dir
{
    if (forceDirection == BOTH) {
        direction = dir;
        [self setTieDirection: dir * -1];
    }
}
/*******************************/
- (void)setTieDirection:(int)newDirection
{
    tieDirection = newDirection;
}
/*******************************/
- (void)setNADuration:(float)dur
{
    noteDuration = dur;
}
/*******************************/
- (void)setAccidental:(int)acc
{
    accidental = acc;
    if (acc == NATURAL) accOn = NO;
}
/*******************************/
//enum {DBLFLAT = -2, FLAT,NATURAL,SHARP,DBLSHARP,NOACC};
- (void)rotateAccidental:(int)dir
{
    if (accidental == NOACC) {
	accidental = [self getKeySigAccidental];
    }
    accidental += dir;
    if (accidental < DBLFLAT) accidental = DBLFLAT;
    if (accidental > DBLSHARP) accidental = DBLSHARP;
    accOn = YES;	// check this???
    [self calcAccidental:[[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]]];
    [self calcKeyNote:[[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]]];
    [self checkOtherAccidentals];
}
/*******************************/
- (float)noteDuration
{
    return noteDuration;
}
/*******************************/
- (int)direction
{
	if (chord) return [chord direction];  //KAH Added this...
    return direction;
}
/*******************************/
- (void)checkStemFlip:(int)newDir
{
    if (newDir != direction) {
        direction = newDir;
        tieDirection = tieDirection * -1;
        [self setDefaultStem];
#ifdef SMART_SLUR
		if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif
    }
}
/*******************************/
- (void)flipStem
{
    direction = direction * -1;
    tieDirection = tieDirection * -1;
    [self setDefaultStem];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];;
#endif
	
}
/*******************************/
- (void)flipTie
{
    tieDirection = tieDirection * -1;
}
/*******************************/
- (void)calcFlipStem
{
    if (isFirstNote) {
        [beam flipBeam];
    }
    else if (isBeamed) return;
    else {
        forceDirection = forceDirection * -1;
        direction = direction * -1;
        tieDirection = tieDirection * -1;
        [self setDefaultStem];
#ifdef SMART_SLUR
		if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif		
    }
}
/*******************************/
- (void)changeDirection
{
    direction = direction * -1;
    tieDirection = tieDirection * -1;
}
/*******************************/
- (void)setKeyNote:(int)kNote
{
    keyNote = kNote;
	if (isExtendedNote && extendedData) [extendedData setExtendedPitch:kNote];
}
/*******************************/
- (int)keyNote
{
    return keyNote;
}
/*******************************/
- (int)clef
{
    return clef;
}
/*******************************/
- (BOOL)isBeamed
{
    return isBeamed;
}
/*******************************/
- (NWBeam *)beam
{
    return beam;
}
/*******************************/
/*******************************/
- (BOOL)startsTie
{
    return startsTie;
}
/*******************************/
- (BOOL)endsTie
{
    return endsTie;
}
/*******************************/
- (void)setStartsTie:(BOOL)val
{
    startsTie = val;
}
/*******************************/
- (void)setEndsTie:(BOOL)val
{
    endsTie = val;
}
/*******************************/
- (NWNote *)tiedTo
{
    return tiedTo;
}
/*******************************/
- (void)setTiedTo:(NWNote *)note
{
    tiedTo = note;
}
/*******************************/
- (NWNote *)tiedFrom
{
    return tiedFrom;
}
/*******************************/
- (void)setTiedFrom:(NWNote *)note
{
    tiedFrom = note;
}
/*******************************/
- (int)accidental
{
    return accidental;
}
/*******************************/
- (void)changeAccidentalTo:(int)whichAcc
{
    accidental = whichAcc;
    accOn = YES;
    [self calcAccidental:[[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]]];
    [self calcKeyNote:[[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]]];
    [self checkOtherAccidentals];
}
/*******************************/
- (void)calcKeyNote:(int)keySig
{
    int index = steps;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    if (index > KEYTABLE_SIZE) index = KEYTABLE_SIZE;
    if (index < 0) index = 0;
    keyNote = keyNoteTable[index] + [self pitchFromAccidental];
	if (isExtendedNote && extendedData) [extendedData setExtendedPitch:keyNote];
	
}
/*******************************/
//this is called if there is a trill symbol and we need to calculate the pitch of the trill note
- (int)calculateTrillInterval
{
	int kAbove = 0;
	int index = steps + 1;
	if (hasFermata && fermata) {
		if (clef == 0) clef = TREBLECLEF;
		index += getBaseValue(clef);
		if (index > KEYTABLE_SIZE) index = KEYTABLE_SIZE;
		if (index < 0) index = 0;
		kAbove = keyNoteTable[index] + [fermata trillInterval];
	}
	return kAbove * 100;
}
/*******************************/
- (int)pitchFromAccidental
{
    if (accidental < 3) return accidental;
    else if (accidental == 4 || accidental == 5) return -1;
    else if (accidental == 6 || accidental == 7) return 1;
	else if (accidental >= 10 && accidental <= 15) return -1;
	else if (accidental >= 18 && accidental <= 23) return 1;
    else return 0;
}
/*******************************/
- (void)adjustToPitch
{
    int newClef = [[[score mInfoList] objectAtIndex:measureNum]
                clefOn:[staffAssoc gStaffNum] at:beatPos];
    if (newClef == 0) newClef = TREBLECLEF;
    if (newClef != clef) {
        steps += (getBaseValue(clef) - getBaseValue(newClef));
        clef = newClef;
        [self adjustToStaff];
        [self adjustStem];
    }
    //	accidental = NOACC;
    //	[self calcAccidental:[[[score mInfoList] objectAt:measureNum]
    //		keySigOn:[staffAssoc gStaffNum]]];
}
/*******************************/
- (void)newKeyNote
{
    [self calcKeyNote:[[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]]];
}
/*******************************/
- (int)applyKeySig:(int)index :(int)keySig
{
	if (keySig == CUSTOM_1) {
		return [[score customKeySig1] getAccidentalType:(index % STEPS_PER_OCTAVE)];
	}
	else if (keySig == CUSTOM_2) {
		return [[score customKeySig2] getAccidentalType:(index % STEPS_PER_OCTAVE)];
	}
    else  return keySigTable[((keySig+FLAT_KEYS)*STEPS_PER_OCTAVE)+
        (index % STEPS_PER_OCTAVE)];
}
/*******************************/
- (void)calcAcc
{
    NSLog(@"calcAcc on %d", measureNum);
    [self calcAccidental:[[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]]];
	[self checkOtherAccidentals];  

}
/*******************************/
- (void)calcAccSimple
{
    [self calcAccidental:[[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]]];
}

/*******************************/
- (int)getKeySigAccidental
{
    if (measureNum >= [[score mInfoList] count]) return 0;
    int keySig = [[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]];
    int index = steps;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    return [self applyKeySig:index :keySig];
}
/*******************************/
- (void)calcAccidental:(int)keySig
{
    int keySigAcc;
    int index = steps; 
    int checkAccForce;
    int wasAccOn = accOn;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    keySigAcc = [self applyKeySig:index :keySig];
    if (accidental == NOACC) {
        accidental = keySigAcc;
    }
    if (accForce) accOn = YES;
    else if (tiedFrom) accOn = NO;
    else {
        checkAccForce = [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:measureNum] checkAccidental:self];
        if (checkAccForce == YES) accOn = YES;
        else if (checkAccForce == NO) accOn = NO;
        else if (checkAccForce == TIE_EXCEPTION) {
            if (keySigAcc == accidental) accOn = NO;
            else accOn = YES;
        }
        else if (keySigAcc == accidental) accOn = NO;
        else accOn = YES;
    }
    if (accOn != wasAccOn) [[score documentView] setNeedsDisplayInRect:[self getEraseRect]];
}
/*******************************/
- (void)accidentalFromKeyNum
{
    int baseKeyNum;
    int index = steps;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    baseKeyNum = keyNoteTable[index];
    if (accidental < THREEQ_FLAT) accidental = keyNote - baseKeyNum;
}
/*******************************/
- (int)accFromKeyNum
{
    int baseKeyNum;
    int index = steps;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    baseKeyNum = keyNoteTable[index];
    return  keyNote - baseKeyNum;
}
/*******************************/
/// KH - TRY SETTING THE DEFAULT STEM LENGTH HERE....
- (float)calcDefaultStem
{
    float length = [CONTROLLER defaultStemLength] * [staffAssoc staffSpace]; //was DEFAULT_STEM;
    if (routineCode == THIRTYNOTE) length += [staffAssoc staffSpace];
    if (routineCode == SIXTYNOTE) length += ([staffAssoc staffSpace] * 2);
    if (routineCode == ONETWENTYNOTE) length += ([staffAssoc staffSpace] * 3);
    return length;
}
/*******************************/
- (int)minimumSteps
{	
    int mSteps = (int)[CONTROLLER defaultStemLength];
    if (routineCode < THIRTYNOTE) return mSteps;
    else if (routineCode == THIRTYNOTE) return mSteps + 1;
    else if (routineCode == SIXTYNOTE) return mSteps + 2;
    else if (routineCode == ONETWENTYNOTE) return mSteps + 3;
    else return STEPS_PER_OCTAVE;
}
/*******************************/
- (void)setDefaultStem
{
    y2 = (direction == DOWN ? y1 - [self calcDefaultStem] :
          y1 + [self calcDefaultStem]);
    if ((direction == DOWN && y2 >= [staffAssoc midLine]) ||
        (direction == UP && y2 < [staffAssoc midLine]))
        y2 = [staffAssoc midLine];
}
/*******************************/
- (void)recalcStem
{
    if (!forceDirection) {
        direction = (y1 >= [staffAssoc midLine] ? DOWN : UP);
        tieDirection = direction * -1;
    }
    [self setDefaultStem];
}
/*******************************/
- (void)adjustStem
{
    if (!isBeamed) {
        [self recalcStem];
    }
    else {
        [beam adjustAllStems];
    }
}
/*******************************/
- (void)howardAdjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = pos.y;
    if (![score howardLock]) [self adjustStem];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif
	
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = pos.y;
    [self adjustStem];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) {
		[slurObject calcCoordsOfSlurSegment:self];
	}
#endif
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    float prevY = y2;
	
    if (chord) {
		[chord sety2:pos.y];
	}
    else [self sety2: pos.y];
//    if (beam) [beam adjustBeamNoAccAdjust:self :prevY];
//	else if (chord) [chord checkDirectionNoAccAdjust]; // KAH ADDED THIS...  was checkDirection....
    if (beam) [beam adjustBeam:self :prevY];
    else if (chord) [chord checkDirection]; // KAH ADDED THIS...  was checkDirection....
}
/*******************************/
- (void)adjust
{
    [self adjustStem];
}
/*******************************/
- (void)calcValuesInMove
{
    int prevSteps;
    prevSteps = steps;	
    [self countSteps];
    if (steps != prevSteps) {
        accidental = NOACC;
        [self calcAccidental:[[[score mInfoList] objectAtIndex:measureNum]
                        keySigOn:[staffAssoc gStaffNum]]];
        [self calcKeyNote:[[[score mInfoList] objectAtIndex:measureNum]
                        keySigOn:[staffAssoc gStaffNum]]];
		[self checkOtherAccidentals];  // THIS WAS ADDED BACK IN... KAH
        lastSteps = steps;
    }
}
/*******************************/
- (void)checkOtherAccidentals
{
    NSEnumerator *enum1;
    id image;
    if ([CONTROLLER accidentalRule] == CLASSIC_ACC_RULE) {
        enum1 = [[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:measureNum]
            noteList] objectEnumerator];
        while ((image =  [enum1 nextObject])) {
            if (isAnyNote([image routineCode])) {
                [image calcAccidental:[[[score mInfoList] objectAtIndex:measureNum] keySigOn:[[image                staffAssoc] gStaffNum]]];
            }
        }
    }
	else {
		NSLog(@"check for other accidental rules not implemented yet\n");
	}
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1] + xOffset];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif	
	if (drawsDuration) [self calculateDuration];
    
    if (isAChord(routineCode)) {
        [(NWChord *)self calculateAllDurations];
    }
    [self getExtendedEraseRect];
}
/*******************************/
/*
	This is called after the Note has been moved - recount the step, and
	if it really has been moved recalc the accidental.  Also, if the note
	is part of a chord, then adjust all the notes in the chord to the
	Xoffset position of this note`
 */
/*******************************/
- (void)resetAccAdjust:(BOOL)yesOrNo
{
	accAdjusted = yesOrNo;
	if (chord) [chord resetAccAdjust:yesOrNo];
}
/*******************************/
- (void)calcOffsets
{	
    MSpine *spine = [score spineFromMeasure:measureNum];
	float xPos = (chord ? [chord x1] : x1);
	xOffset = xPos - ([spine getBeatPos:beatPos] + [staffAssoc x1]);
	if (chord) [chord offsetAllNotesTo:xOffset];
	
	if (steps != iRound((y1 - [staffAssoc y1]) / ([staffAssoc pointSize] / 8.0))) {
		[self resetAccAdjust:NO];
	}

	if (selectedCP != SELECT_SECOND) {
		if (chord) [chord adjustFromNote];
		if (![score howardLock]) {
			if (!isBeamed) [chord setDefaultStem];
			else [beam resetStems];
		}
	}
	if (drawsDuration) [self calculateDuration];
	
// TO HERE.....
/*
    MSpine *spine = [score spineFromMeasure:measureNum];
// KAH -- I TOOK THIS OUT.....
   float xPos = (chord ? [chord x1] : x1);
//	float xPos = x1;
    xOffset = xPos - ([spine getBeatPos:beatPos] + [staffAssoc x1]);
    if (chord) {
        [chord offsetAllNotesTo:xOffset];
        if (selectedCP != SELECT_SECOND) {
            if (![score howardLock]) {
                if (!isBeamed) [chord setDefaultStem];
                else [beam resetStems];
            }
        }
    }

	if (drawsDuration) [self calculateDuration];
*/
}
/*******************************/
- (void)afterMove
{
    int prevSteps;
    prevSteps = steps;	
    [self countSteps];
	if ([self gotFirstCP] && steps != prevSteps) {
		//accForce = NO;
        accidental = NOACC;
        [self calcAccidental:[[[score mInfoList] objectAtIndex:measureNum]
                        keySigOn:[staffAssoc gStaffNum]]];
        [self calcKeyNote:[[[score mInfoList] objectAtIndex:measureNum]
                        keySigOn:[staffAssoc gStaffNum]]];
        [self checkOtherAccidentals];
        lastSteps = steps;
    }
}
/*******************************/
- (void)afterUndo
{
    [self countSteps];
    [self calcKeyNote:[[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]]];
    [self checkOtherAccidentals];
}
/*******************************/
- (void)setLastSteps
{
    lastSteps = steps;
}
/*******************************/
- (void)adjustToStaff
{
    float imageHeight = [self height];
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self sety2:y1 + imageHeight];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) {
		[slurObject calcCoordsOfSlurSegment:self];
	}
#endif
	if (drawsDuration) [self calculateDuration];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setY1FromSteps:(int)theSteps
{
    float imageHeight = [self height];
    y1 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
	[self sety2:y1 + imageHeight];  // altered 22/06/03  (altering exact paste routines)
}
/*******************************/
- (int)totalSteps
{
    if (clef == 0) clef = TREBLECLEF;
    return steps + getBaseValue(clef);
}
/*******************************/
- (int)stemHeightInSteps
{
    return (int)((y2 - y1) / [staffAssoc staffSpace]);
}
/*******************************/
- (void)alterY2:(int)addSteps
{
    [self sety2:y2 + (addSteps * [staffAssoc staffSpace])];
}
/*******************************/
- (int)tiedToID
{
    return tiedToID;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    if (shiftFlag == RIGHT) x1 = x1Pos + (NOTEWIDTH - STEMWIDTH);
    else if (shiftFlag == LEFT) x1 = x1Pos - (NOTEWIDTH - STEMWIDTH);
    else x1 = x1Pos;
    x2 = x1;
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    y2 = y2Pos;
    direction = (y2 >= y1 ? UP : DOWN);
}
/*******************************/
- (void)setDotted:(int)numDots
{
    dotted = numDots;
    if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE ||
        routineCode == GRACEWHOLENOTE || routineCode == GRACEDOUBLEWHOLENOTE)
        dotHor = 1;
}
/*******************************/
- (void)addDot
{
    if (dotted < 4) {
        dotted++;
        [self recalcDuration];
    }
}
/*******************************/
- (void)removeDot
{
    if (dotted > 0) {
        dotted--;
        [self recalcDuration];
    }
}
/*******************************/
- (void)shiftDotPos:(int)whichDir
{
	manualDot = YES;
    switch (whichDir) {
        case DOT_LEFT: dotHor--; break;
        case DOT_RIGHT: dotHor++; break;
        case DOT_DOWN: dotVert--; break;
        case DOT_UP: dotVert++; break;
    }
}
/*******************************/
- (int) dotHor
{
    return dotHor;
}
/*******************************/
- (int) dotVert
{
    return dotVert;
}
/*******************************/
- (void)setDotHor:(int)newHor
{
    dotHor = newHor;
}
/*******************************/
- (void)setDotVert:(int)newVert
{
    dotVert = newVert;
}
/*******************************/
- (int)dotted
{
    return dotted;
}
/*******************************/
- (int)tieDirection
{
    return tieDirection;
}
/*******************************/
- (float)beamNotePos
{
    return y1;
}
/*******************************/
- (float)connectedDuration
{
    if (tiedTo && startsTie) return noteDuration + [tiedTo connectedDuration];
    else return noteDuration;
}
/*******************************/
- (float)fullDuration
{
    if (endsTie) return 0.0;
    else if (startsTie) return (noteDuration + [tiedTo addDuration]);
    else return noteDuration;
}
/*******************************/
- (float)furthestY1
{
    return y1;
}
/*******************************/
- (float)addDuration
{
    if (startsTie) return noteDuration + [tiedTo addDuration];
    else if (endsTie) return noteDuration;
    else return 0.0;
}
/*******************************/
- (float)endBeatPos
{
    return beatPos + noteDuration;
}
/*******************************/
- (void)setWasInBeam:(NWBeam *)oldBeam
{
    wasInBeam = oldBeam;
}
/*******************************/
- (NWBeam *)wasInBeam
{
    return wasInBeam;
}
/*******************************/
- (void)setDataFromChord:(id)theChord
{
    if (noteDuration < [theChord noteDuration]){
        [theChord setNADuration:noteDuration];
        [theChord setNANoteType:routineCode];
    }
    isBeamed = [theChord isBeamed];
    beatPos = [theChord beatPos];
    forceDirection = [theChord forceDirection];
    pasteOffset = [theChord pasteOffset];
    beam = [theChord beam];

    isFirstNote = [theChord isFirstNote];

    [self setStemDirection:[theChord direction]];
    y2 = [theChord y2];
    tupletImage = [theChord tupletImage];
    tuplet = [theChord tuplet];
    inTimeOf = [theChord inTimeOf];
    drawsTuplet = [theChord drawsTuplet];
    tupletImage2 = [theChord tupletImage2];
    tuplet2 = [theChord tuplet2];
    inTimeOf2 = [theChord inTimeOf2];
    drawsTuplet2 = [theChord drawsTuplet2];
    if ([[theChord noteList] count]) {
        velocity = [(NWNote *)[theChord mainNote] velocity];
        relDur = [[theChord mainNote] relDur];
    }
#ifdef SMART_SLUR
	hasSlur = [theChord hasSlur];
	slurObject = [theChord slurObject];
#endif	
	
}
/*******************************/
- (void)setChord:(id)theChord
{
    chord = theChord;
}
/*******************************/
- (id)chord
{
    return chord;
}
/*******************************/
- (void)setHeadType:(int)newType
{
    headType = newType;
}
/*******************************/
- (int)headType
{
    return headType;
}
/*******************************/
- (void)setTremolo:(int)tremValue
{
    tremolo = tremValue;
    switch (routineCode) {
        case EIGHTHNOTE: tremOffset = 1; break;
        case SIXTEENNOTE: tremOffset = 2; break;
        case THIRTYNOTE: tremOffset = 3; break;
        case SIXTYNOTE: tremOffset = 4; break;
        case ONETWENTYNOTE: tremOffset = 4; break;
        case GRACEEIGHTHNOTE: tremOffset = 1; break;
        case GRACESIXTEENNOTE: tremOffset = 2; break;
        case GRACETHIRTYNOTE: tremOffset = 3; break;
        case GRACESIXTYNOTE: tremOffset = 4; break;
        case GRACEONETWENTYNOTE: tremOffset = 4; break;
    }
}
/*******************************/
- (void)setTremoloValue:(int)trem
{
    tremolo = trem;
}
/*******************************/
- (int)tremolo
{
    return tremolo;
}
/*******************************/
- (void)setTremOffset:(int)tremOffValue
{
    tremOffset = tremOffValue;
}
/*******************************/
- (int)tremOffset
{
    return tremOffset;
}
/*******************************/
- (void)setHasSlash:(BOOL)yesOrNo;
{
    hasSlash = yesOrNo;
}
/*******************************/
- (BOOL)hasSlash
{
    return hasSlash;
}
/*******************************/
- (BOOL)accOn
{
    return accOn;
}
/*******************************/
- (int)accPos
{
    return accPos;
}
/*******************************/
- (void)shiftAcc:(int)leftOrRight
{
    if (leftOrRight == ACC_RIGHT && accPos > 0) accPos += leftOrRight;
    else if (leftOrRight == ACC_LEFT && accPos < ACC_MAX) accPos += leftOrRight;
	accAdjusted = YES;
}
/*******************************/
- (void)setAccPos:(int)newPos
{
    accPos = newPos;
}
/*******************************/
- (void)setAccForce:(BOOL)yesOrNo
{
    accForce = yesOrNo;
}
/*******************************/
- (void)setAccOn:(BOOL)yesOrNo
{
    accOn = yesOrNo;
}
/*******************************/
- (BOOL)accForce
{
    return accForce;
}
/*******************************/
- (void)setPointSize:(float)pSize
{
    pointSize = pSize;
    if (isBeamed && isFirstNote) [beam setPointSize:pSize];
    if (drawsTuplet && tupletImage) [tupletImage setPointSize:pSize];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 setPointSize:pSize];
}
/*******************************/
- (void)setTupletValue:(int)theTuplet
{
    tuplet = theTuplet;
}
/*******************************/
- (void)setInTimeOf:(int)inTime;
{
    inTimeOf = inTime;
}
/*******************************/
- (int)tuplet
{
    return tuplet;
}
/*******************************/
- (int)inTimeOf
{
    return inTimeOf;
}
/*******************************/
- (void)setTupletImage:(NWTuplet *)theImage
{
    tupletImage = theImage;
}
/*******************************/
- (NWTuplet *)tupletImage
{
    return tupletImage;
}
/*******************************/ 
- (void)reinstateTuplet:(NWTuplet *)newTuplet
{
    [self setTupletImage:newTuplet];
    [newTuplet reinstateTuplet];
    tuplet = [newTuplet tupletValue];
    inTimeOf = [newTuplet inTimeOf];
    [self recalcDuration];
}
/*******************************/ 
/* THIS IS NOT CALLED FOR tupletImage2  */
- (void)reinstateTuplet2:(NWTuplet *)newTuplet
{
    [self setTupletImage2:newTuplet];
    [newTuplet reinstateTuplet];
    tuplet2 = [newTuplet tupletValue];
    inTimeOf2 = [newTuplet inTimeOf];
    [self recalcDuration];
}	
/*******************************/
- (void)removeTuplet
{
    if (tupletImage) {
        [tupletImage removeTuplet];
    }
    tuplet = 1;
    inTimeOf = 1;
    if (tupletImage2) {
        [tupletImage2 removeTuplet];
    }
    tuplet2 = 1;
    inTimeOf2 = 1;
    [self recalcDuration];
}
/*******************************/
- (void)setRhythm:(int)newRhythm
{
    routineCode = newRhythm + WHOLENOTE;
    [self recalcDuration];
    if (chord) [chord setNADuration:noteDuration];
}
/*******************************/
- (void)halveDuration
{
	switch (routineCode) {
		case DOUBLEWHOLENOTE: routineCode = WHOLENOTE; break;
		case WHOLENOTE: routineCode = HALFNOTE; break;
		case HALFNOTE: routineCode = QUARTERNOTE; break;
		case QUARTERNOTE: routineCode = EIGHTHNOTE; break;
		case EIGHTHNOTE: routineCode = SIXTEENNOTE; break;
		case SIXTEENNOTE: routineCode = THIRTYNOTE; break;
		case THIRTYNOTE: routineCode = SIXTYNOTE; break;
		case SIXTYNOTE: routineCode = ONETWENTYNOTE; break;
	}
	[self recalcDuration];
	if (chord) [chord setNADuration:noteDuration];		
}
/*******************************/
- (void)doubleDuration
{
	switch (routineCode) {
		case WHOLENOTE: routineCode = DOUBLEWHOLENOTE; break;
		case HALFNOTE: routineCode = WHOLENOTE; break;
		case QUARTERNOTE: routineCode = HALFNOTE; break;
		case EIGHTHNOTE: routineCode = QUARTERNOTE; break;
		case SIXTEENNOTE: routineCode = EIGHTHNOTE; break;
		case THIRTYNOTE: routineCode = SIXTEENNOTE; break;
		case SIXTYNOTE: routineCode = THIRTYNOTE; break;
		case ONETWENTYNOTE: routineCode = SIXTYNOTE; break;
	}
	[self recalcDuration];
	if (chord) [chord setNADuration:noteDuration];		
}
	
/*******************************/
- (void)recalcDuration
{
    noteDuration = durRound(durTable[routineCode-DOUBLEWHOLENOTE] * 
		((float)inTimeOf / (float)tuplet) * ((float)inTimeOf2 / (float)tuplet2) * multForDots(dotted));
	if (drawsDuration) [self calculateDuration];
}
/*******************************/
- (void)addArticulationImage:(id)articImage
{
    if (hasArticulation && articulation) [self freeArticulation];
    if (chord) [chord addArticulationImage:articImage];
    else {
        articulation = articImage;
        hasArticulation = YES;
        [articulation setNoteAssoc:self];
#ifdef SMART_SLUR
		if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif
    }
}
/*******************************/
- (void)passArticulation:(id)articImage
{
    articulation = articImage;
}
/*******************************/
- (void)setArticulation:(id)articImage
{
    articulation = articImage;
    hasArticulation = YES;
    [articulation setNoteAssoc:self];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif
	
}
/*******************************/
/*** IN AN EXACT PASTE TWO IMAGES MAY HAVE THE SAME ARTICULATION ***/
- (void)addArticulationSoft:(id)articImage
{
    if (hasArticulation && articulation) [self removeArticulation];
    if (chord) [chord addArticulationSoft:articImage];
    else {
        articulation = articImage;
        hasArticulation = YES;
        [articulation setNoteAssoc:self];
    }
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif
}
/*******************************/
- (void)freeArticulation
{
    if (articulation) {
        hasArticulation = NO;
        articulation = nil;
        [self setNoteVelocity:[CONTROLLER currentVel]];
        [self setRelDuration:NEW_DEF_RELDUR];
    }
}
/*******************************/
- (void)removeArticulation
{
    if (hasArticulation && articulation) {
    }
    hasArticulation = NO;
    articulation = nil;
}
/*******************************/
- (void)setDrawsTuplet:(BOOL)yesOrNo
{
    drawsTuplet = yesOrNo;
}
/*******************************/
- (BOOL)drawsTuplet
{
    return drawsTuplet;
}
/*******************************/
- (BOOL)stemOn
{
    return stemOn;
}
/*******************************/
- (int)shiftFlag
{
    return shiftFlag;
}
/*******************************/
- (float)centreNote
{
    return x1;
}
/*******************************/
- (float)noteWidth
{
    return NOTEWIDTH;
}
/*******************************/
- (void)shiftTieHeight:(int)addHeight
{
    tieYOffset += addHeight;
    tieYOffset2 += addHeight;
}
/*******************************/
- (void)alterTieYOffset2:(int)addOffset
{
    tieYOffset2 += addOffset;
}
/*******************************/
- (void)alterTieHeight:(int)addHeight
{
    tieHeight += addHeight;
}
/*******************************/
- (void)alterTieYOffset:(int)addOffset
{
    tieYOffset += addOffset;
}
/*******************************/
- (void)alterTieStartX:(int)addOffset
{
    tieStartXOffset += addOffset;
}
/*******************************/
- (void)alterTieEndX:(int)addOffset
{
    tieEndXOffset += addOffset;
}
/*******************************/
- (int)tieHeight
{
    return tieHeight;
}
/*******************************/
- (int)tieYOffset
{
    return tieYOffset;
}
/*******************************/
- (int)tieYOffset2
{
    return tieYOffset2;
}
/*******************************/
- (int)tieStartXOffset
{
    return tieStartXOffset;
}
/*******************************/
- (int)tieEndXOffset
{
    return tieEndXOffset;
}
/*******************************/
- (void)addVelocity:(int)addValue
{
    int vel = (int)velocity + addValue;
    if (vel > VEL_MAX) velocity = VEL_MAX;
    else velocity = (char)vel;
	if (isExtendedNote && extendedData) [extendedData setExtendedVelocity:velocity];
}
/*******************************/
- (void)setNoteVelocity:(int)newVel
{
    velocity = (char)newVel;
	if (isExtendedNote && extendedData) [extendedData setExtendedVelocity:velocity];
}
/*******************************/
- (void)setRelDuration:(float)newRelDur
{
    relDur = newRelDur;
}
/*******************************/
- (void)setFullDuration:(float)newDur
{
	relDur = 1.0;
	noteDuration = newDur;
	if (isExtendedNote && extendedData) [extendedData setExtendedDuration:(int)(noteDuration * 1000.0)];
}
/*******************************/
- (int)velocity
{
    return (int)velocity;
}
/*******************************/
- (float)relDur
{
    return relDur;
}
/*******************************/
- (float)midiDuration
{
	if ([self hasPlayableOrnament]) return [self fullDuration];
	if ([self startsGliss] && glissTo && [CONTROLLER shouldPerformGlissando]) return [self fullDuration] - SIXTY_DUR;
    return ( [self fullDuration] - noteDuration + (noteDuration * relDur));
}
/*******************************/
- (void)setIsMuted:(BOOL)yesOrNo
{
    isMuted = yesOrNo;
}
/*******************************/
- (BOOL)isMuted
{
	if (isExtendedNote && extendedData) return NO;
    return isMuted;
}
/*******************************/
- (void)copyDataFrom:(id)theImage
{
    beatPos = [theImage beatPos];
    score = [theImage score];
    keyNote = [theImage keyNote];
    noteDuration = [theImage noteDuration];
    isBeamed = [theImage isBeamed];
    measureNum = [theImage measureNum];
    voiceNum = [theImage voiceNum];
    beam = [theImage beam];
    isFirstNote = [theImage isFirstNote];
    staffAssoc = [theImage staffAssoc];
    pointSize = [(NWNote *)theImage pointSize];
    clef = [theImage clef];
    direction = [theImage direction];
    tieDirection = [theImage tieDirection];
    tuplet = [theImage tuplet];
    inTimeOf = [theImage inTimeOf];
	
    tupletImage = [theImage tupletImage];
    drawsTuplet = [theImage drawsTuplet];

    tupletImage2 = [theImage tupletImage2];
    drawsTuplet2 = [theImage drawsTuplet2];
    tuplet2 = [theImage tuplet2];
    inTimeOf2 = [theImage inTimeOf2];
	
    chord = [theImage chord];
    y2 = [theImage y2];
    y1 = [theImage y1];
    x2 = [theImage x2];
    x1 = [theImage x1];
    steps = [theImage steps];
    xOffset = [theImage xOffset];
    shiftFlag = [theImage shiftFlag];
    dotted = [theImage dotted];
    forceDirection = [theImage forceDirection];
    pasteOffset = [theImage pasteOffset];
    headType = [theImage headType];
    startsTie = [theImage startsTie];
    endsTie = [theImage endsTie];
    tiedTo = [theImage tiedTo];
    tiedFrom = [theImage tiedFrom];
    if (tiedFrom) [tiedFrom setTiedTo:self];
    accidental = [theImage accidental];
    accPos = [theImage accPos];
    accOn = [theImage accOn];
    accBracket = [theImage accBracket];
    noteBracket = [theImage noteBracket];
    articulation = [theImage articulation];
    hasArticulation = [theImage hasArticulation];
    lastSteps = steps;
    tieHeight = [theImage tieHeight];
    tieYOffset = [theImage tieYOffset];
    tieYOffset2 = [theImage tieYOffset2];
    tieStartXOffset = [theImage tieStartXOffset];
    tieEndXOffset = [theImage tieEndXOffset];
    stemOn = [theImage stemOn];
    isMuted = [theImage isMuted];
    velocity = [(NWNote *)theImage velocity];
    relDur = [theImage relDur];
    isFicta = [theImage isFicta];
    transInterval = [theImage transInterval];
    dottedTie = [theImage dottedTie];
    if (beam) [beam replaceNote:theImage with:self];
    if (tupletImage) [tupletImage replaceNote:theImage with:self];
	if (tupletImage2) [tupletImage2 replaceNote:theImage with:self];
    [theImage setBeam:nil];
    [theImage setTupletImage:nil];
    [theImage setTupletImage2:nil];
	if (tremoloBeam) {			// not sure about this...
		[theImage setTremoloBeam:tremoloBeam]; 
		tremoloBeam = nil;
	}
#ifdef SMART_SLUR
	hasSlur = [theImage hasSlur];
	slurObject = [theImage slurObject];
	saveID = [theImage saveID];
#endif	
    [theImage removeArticulation];
	isExtendedNote = [theImage isExtendedNote];
	if (isExtendedNote) extendedData = [theImage getExtendedData];
	manualDot = [theImage manualDot];
	glissLineType = [theImage glissLineType];
	hasAntescofoData = [theImage hasAntescofoData];
	if (hasAntescofoData) [self setAntescofoData:[theImage antescofoData]];
	accAdjusted = [theImage accAdjusted];
	beamFlag = [theImage beamFlag];
	tremYOffset = [theImage tremYOffset];
	tremYOffset2 = [theImage tremYOffset2];
	tremStartXOffset = [theImage tremStartXOffset];
	tremEndXOffset = [theImage tremEndXOffset];
	
//	tuplet2 = [theImage tuplet2];
//    inTimeOf2 = [theImage inTimeOf2];
//    tupletImage2 = [theImage tupletImage2];
//    drawsTuplet2 = [theImage drawsTuplet2];	
}
/**************************************/
- (int)calcNAAcc:(int)acc
{
	switch (acc) {
		case NWDoubleSharp: return DBLSHARP;
		case NWSharp: return SHARP;
		case NWNatural: return NATURAL;
		case NWFlat: return FLAT;
		case NWDoubleFlat: return DBLFLAT;
	}
	return 0;
}
/**************************************/
- (int)calcNWAcc
{
    if (accOn) {
        switch (accidental) {
            case DBLSHARP: return NWDoubleSharp;
            case SHARP: return NWSharp;
            case NATURAL: return NWNatural;
            case FLAT: return NWFlat;
            case DBLFLAT: return NWDoubleFlat;
        }
    }
    return 0;
}
/**************************************/
-(int) calcNWAccPos
{
    if (accOn) {
        if (shiftFlag == RIGHT) return accPos + 2;
        else if (shiftFlag == LEFT) return accPos - 2;
        else return accPos;
    }
    else return 0;
}
/**************************************/
-(int) nWOrigNoteType
{
    switch (routineCode) {
        case EIGHTHNOTE: return WasEighth;
        case SIXTEENNOTE: return WasSixteenth;
        case THIRTYNOTE: return WasThirtySecond;
        case SIXTYNOTE: return WasSixtyFourth;
    }
    return WasQuarter;
}
/**************************************/
- (void)writeNWInChord:(NSMutableData *)outStream;	/* REMOVE THE STEM AND FLAG */
{
    short y1Pos = (short)(nWGrid([CONVERTER nWYCoord:(int)y1]));
    short x1Pos = (short)(nWGrid(nWXCoord((int)x1)));
    short aType = (short)[self calcNWAcc];
    short aPos = (short)[self calcNWAccPos];
    short sNum = [[score findPageOfMeasure:measureNum]
                countStavesTo:staffAssoc];
    short wasValue = (short)[self nWOrigNoteType];
    char dot;
    if (dotted) dot = NWTRUE; else dot = NWFALSE;
    switch (routineCode) {
        case DOUBLEWHOLENOTE:
            writeNWDWhole(x1Pos,y1Pos,y1Pos,dot, aType, aPos, sNum, outStream); break;
        case WHOLENOTE:
            writeNWWhole(x1Pos,y1Pos,y1Pos,dot, aType, aPos, sNum, outStream); break;
        case HALFNOTE:
            writeNWHalf(x1Pos,y1Pos,y1Pos,dot, aType, aPos, sNum, outStream); break;
        default:
            writeNWQuarter(x1Pos,y1Pos,y1Pos,dot, aType, aPos, sNum, wasValue, outStream);
    }
}
/**************************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short y1Pos = (short)(nWGrid([CONVERTER nWYCoord:(int)y1]));
    short x1Pos = (short)(nWGrid(nWXCoord((int)x1)));
    short y2Pos = (short)(nWGrid([CONVERTER nWYCoord:(int)y2]));
    short aType = (short)[self calcNWAcc];
    short aPos = (short)[self calcNWAccPos];
    short sNum = [[score findPageOfMeasure:measureNum]
                countStavesTo:staffAssoc];
    short wasValue = (short)[self nWOrigNoteType];
    char dot;
    if (dotted) dot = NWTRUE; else dot = NWFALSE;
    if (drawsTuplet && tupletImage) [tupletImage writeNWImage:outStream];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 writeNWImage:outStream];
    if (isBeamed) {
        if (y1Pos > y2Pos) y2Pos += NW_STEM_ADJUST;
        writeNWQuarter(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, wasValue, outStream);
        if (isFirstNote && beam) [beam writeNWImage:outStream];
    }
    else {
        switch (routineCode) {
            case DOUBLEWHOLENOTE:
                writeNWDWhole(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case WHOLENOTE:
                writeNWWhole(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case HALFNOTE:
                writeNWHalf(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case QUARTERNOTE:
                writeNWQuarter(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum,
                               WasQuarter, outStream); break;
            case EIGHTHNOTE:
                writeNWEighth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case SIXTEENNOTE:
                writeNWSixteenth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
            case THIRTYNOTE:
                writeNWThirtySecond(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
            case SIXTYNOTE:
                writeNWSixtyFourth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
        }
    }
    if (startsTie && (tiedTo != nil)) {
                    [self nWTie:outStream];
    }
    if (endsTie && (beatPos == 0.0) &&
        [[score page] firstInSystem:measureNum]) {
                    [self nWShortTie:outStream];
    }
    if (hasArticulation && articulation) [articulation writeNWImage:outStream];
}
/*******************************/
- (void)nWTie:(NSMutableData *)outStream
{
    int x1Pos,x2Pos,y1Pos;
    x1Pos = nWXCoord((int)(x1 - NOTEHALFWIDTH + TIESTART_X));
    y1Pos = [CONVERTER nWYCoord:(int)(y1 + TIESTART_Y)];
    if ([[score page] systemFromMeasure:measureNum] !=
        [[score page] systemFromMeasure:[tiedTo measureNum]]) {
        x2Pos = nWXCoord((int)([[[score spineFromMeasure:measureNum]
            barline] x1]));
    }
    else x2Pos = nWXCoord((int)([tiedTo x1] - NOTEHALFWIDTH - TIEEND_X));
    writeNWTie((short)x1Pos,(short)y1Pos,(short)x2Pos,
               tieDirection, outStream);
}
/*******************************/
- (void)nWShortTie:(NSMutableData *)outStream
{
    int x1Pos = nWXCoord((int)([[score spineFromMeasure:measureNum]
        startMeasure]));
    int y1Pos = [CONVERTER nWYCoord:(int)(y1 + TIESTART_Y)];
    int x2Pos = nWXCoord((int)(x1 - NOTEHALFWIDTH - TIEEND_X));
    writeNWTie((short)x1Pos,(short)y1Pos,(short)x2Pos,
               tieDirection, outStream);
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
    [self setNAScore:theScore];	/* in case this is a chord */
    if (beam && isFirstNote) {
        [beam setNAScore:theScore];
    }
    if (tupletImage && drawsTuplet) {
        [tupletImage setNAScore:theScore];
    }
    if (tupletImage2 && drawsTuplet2) {
        [tupletImage2 setNAScore:theScore];
   }
    if (articulation && hasArticulation) {
        [articulation setNAScore:theScore];
        [articulation setNoteAssocNoEffect:self];
    }
    if (fermata && hasFermata) {
        [fermata setNAScore:theScore];
        [fermata setNoteAssoc:self];
    }
//	[self getExtendedEraseRect]; // added APR 7/02
}
/*******************************/
- (void)findTies
{
    id foundImage;
    if (tiedToID != NO_IMAGE) {
        foundImage = [score findNoteImageWithID:tiedToID beginningAt:measureNum];
        if (foundImage) {
            [self setTiedTo:foundImage];
            [foundImage setTiedFrom:self];
			[self getExtendedEraseRect]; 
        }
    }
}
/*******************************/
- (void)saveXPos   /* I AM USING PASTEOFFSET BECAUSE IT IS NOT USED DURING A MOVE */
{
    pasteOffset = x1;
}
/*******************************/
- (void)restrainMove:(NSPoint *)newPos;
{
    float dif = newPos->x - pasteOffset;
    if (dif > MAX_OFFSET) newPos->x = pasteOffset + MAX_OFFSET;
    else if (dif < -MAX_OFFSET) newPos->x = pasteOffset - MAX_OFFSET;
}
/*******************************/
/* format is note pitch velocity channel duration in mSec or fSec */
- (BOOL)buildQList:(NSMutableString *)stream
{
    float sTempo = ([[score controller] useScoreTempo] ? [score scoreTempo] : SECONDS);
    float fSec = ([self fullDuration] * (SECONDS / sTempo));
    int mSec = (int)(fSec * MSEC);
    int vel = velocity;
    if (!endsTie) {
        if ([[CONTROLLER qlistTimeOutlet] selectedTag] == QTIME_MSEC) {
            [stream appendFormat:@"\"#X\", \"insert\", \"note\", %d, %d, %d, %d, \";\", \";\"",keyNote,vel,voiceNum + 1,mSec];
            return YES;
        }
        else {
            [stream appendFormat:@"\"#X\", \"insert\", \"note\", %d, %d, %d, %f, \";\", \";\"",keyNote,vel,voiceNum + 1,fSec];
            return YES;
        }
    }
    return NO;
}
/*******************************/
- (void)buildExplode:(NSMutableString *)stream
{
    float sTempo = ([[score controller] useScoreTempo] ? [score scoreTempo] : SECONDS);
    int mSec = (int)(([self fullDuration] * (SECONDS / sTempo)) * MSEC);
    int vel = velocity;
	if (!endsTie) {
 	   sprintf((char *)guidoString, "%d %d %d %d 1 0 0",keyNote,vel,mSec,voiceNum + 1);
 	   [stream appendFormat:@"%s", (char *)guidoString];
	}
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    int activity = [CONTROLLER activity];
    id saveArtic = articulation;
    id saveFermata = fermata;
    BOOL saveHasF = hasFermata;
    BOOL saveHas = hasArticulation;
	BOOL saveTBStart = startsTremoloBeam;
	BOOL saveTBEnd = endsTremoloBeam;
	id saveTBTo = tremoloBeamTo;
	id saveTBFrom = tremoloBeamFrom;
	id saveTB = tremoloBeam;
	
    [super encodeWithCoder:aCoder];
    if (activity == COPYING || activity == EXTRACTING) {
        if (chord) {
            if ([chord articulation] && [chord hasArticulation]) {
                articulation = [chord articulation];
                hasArticulation = YES;
            }
            if ([chord fermata] && [chord hasFermata]) {
                fermata = [chord fermata];
                hasFermata = YES;
            }
			if ([chord startsTremoloBeam] || [chord endsTremoloBeam]) {
				tremoloBeam = [chord tremoloBeam];
				tremoloBeamTo = [chord tremoloBeamTo];
				tremoloBeamFrom = [chord tremoloBeamFrom];
				startsTremoloBeam = [chord startsTremoloBeam];				
 				endsTremoloBeam = [chord endsTremoloBeam];
			}
			if ([chord drawsTuplet] && [chord tupletImage] && [[chord noteList] objectAtIndex:0] == self) {
				drawsTuplet = YES;
				tupletImage = [chord tupletImage];
			}
		}
    }

	if (startsTremoloBeam && tremoloBeamTo && isAChord([tremoloBeamTo routineCode])) tremoloBeamToID = [[tremoloBeamTo mainNote] imageID];
	else if (startsTremoloBeam && tremoloBeamTo) tremoloBeamToID = [tremoloBeamTo imageID];
	else tremoloBeamToID = NO_IMAGE;
    tiedToID = ((startsTie && tiedTo) ? [tiedTo imageID] : NO_IMAGE);
	
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeBool:accOn forKey:@"accOn"];
		[aCoder encodeBool:isBeamed forKey:@"isBeamed"];
		[aCoder encodeBool:isFirstNote forKey:@"isFirstNote"];
		[aCoder encodeBool:startsTie forKey:@"startsTie"];
		[aCoder encodeBool:endsTie forKey:@"endsTie"];
		[aCoder encodeBool:drawsTuplet forKey:@"drawsTuplet"];
		[aCoder encodeBool:hasArticulation forKey:@"hasArticulation"];
		[aCoder encodeBool:accForce forKey:@"accForce"];
		[aCoder encodeBool:hasSlash forKey:@"hasSlash"];
		
		[aCoder encodeInt:clef forKey:@"clef"];
		[aCoder encodeInt:direction forKey:@"direction"];
		[aCoder encodeInt:keyNote forKey:@"keyNote"];
		[aCoder encodeInt:accidental forKey:@"accidental"];
		[aCoder encodeInt:accPos forKey:@"accPos"];
		[aCoder encodeInt:tuplet forKey:@"tuplet"];
		[aCoder encodeInt:tiedToID forKey:@"tiedToID"];
		[aCoder encodeInt:tremolo forKey:@"tremolo"];
		[aCoder encodeInt:tremOffset forKey:@"tremOffset"];
		
		[aCoder encodeInt:inTimeOf forKey:@"inTimeOf"];
		[aCoder encodeInt:shiftFlag forKey:@"shiftFlag"];
		[aCoder encodeInt:dotted forKey:@"dotted"];
		[aCoder encodeInt:tieDirection forKey:@"tieDirection"];
		[aCoder encodeInt:forceDirection forKey:@"forceDirection"];
		[aCoder encodeInt:headType forKey:@"headType"];
		[aCoder encodeInt:dotHor forKey:@"dotHor"];
		[aCoder encodeInt:dotVert forKey:@"dotVert"];
		[aCoder encodeFloat:noteDuration forKey:@"noteDuration"];

		if (hasArticulation) [aCoder encodeObject:articulation forKey:@"articulation"];
		if (isBeamed && isFirstNote) [aCoder encodeObject:beam forKey:@"beam"];
		if (drawsTuplet) [aCoder encodeObject:tupletImage forKey:@"tupletImage"];
		
		[aCoder encodeBool:ledgersOn forKey:@"ledgersOn"];
		[aCoder encodeInt:tieHeight forKey:@"tieHeight"];
		[aCoder encodeInt:tieYOffset forKey:@"tieYOffset"];
		[aCoder encodeInt:tieStartXOffset forKey:@"tieStartXOffset"]; 
		[aCoder encodeInt:tieEndXOffset forKey:@"tieEndXOffset"];
		[aCoder encodeBool:stemOn forKey:@"stemOn"];
		[aCoder encodeBool:accBracket forKey:@"accBracket"];
		[aCoder encodeBool:isMuted forKey:@"isMuted"];
		[aCoder encodeInt:velocity forKey:@"velocity"];    // THIS WAS CHANGED FROM CHAR TO INT...
		[aCoder encodeFloat:relDur forKey:@"relDur"];

		[aCoder encodeBool:noteBracket forKey:@"noteBracket"];
		[aCoder encodeInt:tieYOffset2 forKey:@"tieYOffset2"];
		[aCoder encodeBool:isFicta forKey:@"isFicta"];
		[aCoder encodeInt:transInterval forKey:@"transInterval"];

		glissToID = ((startsGliss && glissTo) ? [glissTo imageID] : NO_IMAGE);
		[aCoder encodeBool:startsGliss forKey:@"startsGliss"];
		[aCoder encodeBool:endsGliss forKey:@"endsGliss"];
		[aCoder encodeInt:glissType forKey:@"glissType"];
		[aCoder encodeInt:glissToID forKey:@"glissToID"];
		[aCoder encodeInt:glissStartOffset forKey:@"glissStartOffset"];
		[aCoder encodeInt:glissEndOffset forKey:@"glissEndOffset"];
		[aCoder encodeBool:hasFermata forKey:@"hasFermata"];
		if (hasFermata) [aCoder encodeObject:fermata forKey:@"fermata"];
		[aCoder encodeBool:dottedTie forKey:@"dottedTie"];
		[aCoder encodeBool:isExtendedNote forKey:@"isExtendedNote"];
		if (isExtendedNote)	[aCoder encodeObject:extendedData forKey:@"extendedNote"];
		[aCoder encodeBool:manualDot forKey:@"manualDot"];
		[aCoder encodeInt:saveID forKey:@"saveID"];
		[aCoder encodeInt:glissLineType forKey:@"glissLineType"];
		[aCoder encodeBool:hasAntescofoData forKey:@"hasAntescofoData"];
		
		if (hasAntescofoData) [aCoder encodeObject:antescofoData forKey:@"antescofoData"];
		[aCoder encodeBool:drawsTuplet2 forKey:@"drawsTuplet2"];
		[aCoder encodeInt:tuplet2 forKey:@"tuplet2"];
		[aCoder encodeInt:inTimeOf2 forKey:@"inTimeOf2"];
		if (drawsTuplet2) [aCoder encodeObject:tupletImage2 forKey:@"tupletImage2"];
		[aCoder encodeInt:fivosID forKey:@"fivosID"];

		[aCoder encodeBool:drawsDuration forKey:@"drawsDuration"];
		[aCoder encodeInt:measureNum2 forKey:@"measureNum2"];
		[aCoder encodeFloat:xBarEnd forKey:@"xBarEnd"];
		[aCoder encodeFloat:yBarEnd forKey:@"yBarEnd"];
		if (isGFWDNote)	[aCoder encodeObject:gfwdData forKey:@"gfwdData"];	
		[aCoder encodeObject:tremoloBeam forKey:@"tremoloBeam"];
		
		[aCoder encodeBool:startsTremoloBeam forKey:@"startsTremoloBeam"];
		[aCoder encodeBool:endsTremoloBeam forKey:@"endsTremoloBeam"];
		[aCoder encodeInt:tremoloBeamToID forKey:@"tremoloBeamToID"];
		[aCoder encodeBool:accAdjusted forKey:@"accAdjusted"];
		[aCoder encodeInt:beamFlag forKey:@"beamFlag"];
		[aCoder encodeInt:tremYOffset forKey:@"tremYOffset"];
		[aCoder encodeInt:tremYOffset2 forKey:@"tremYOffset2"];
		[aCoder encodeInt:tremStartXOffset forKey:@"tremStartXOffset"];
		[aCoder encodeInt:tremEndXOffset forKey:@"tremEndXOffset"];
		[aCoder encodeInt:conTimbreID forKey:@"conTimbreID"];
        [aCoder encodeInt:tuningValue forKey:@"tuning"];
	}
	else {

		[aCoder encodeValuesOfObjCTypes:"ccccccccc",&accOn,&isBeamed,&isFirstNote,&startsTie,
			&endsTie,&drawsTuplet,&hasArticulation,&accForce,&hasSlash];
		[aCoder encodeValuesOfObjCTypes:"iiiiiiiii",&clef,&direction,&keyNote,&accidental,
			&accPos,&tuplet,&tiedToID,&tremolo,&tremOffset];
		[aCoder encodeValuesOfObjCTypes:"iiiiiiiif",&inTimeOf,&shiftFlag,&dotted,&tieDirection,
			&forceDirection,&headType,&dotHor,&dotVert,&noteDuration];
		if (hasArticulation) [aCoder encodeObject:articulation];
		if (isBeamed && isFirstNote) [aCoder encodeObject:beam];
		if (drawsTuplet) [aCoder encodeObject:tupletImage];

		[aCoder encodeValueOfObjCType:"c" at:&ledgersOn];
		[aCoder encodeValuesOfObjCTypes:"iiii", &tieHeight,&tieYOffset,&tieStartXOffset,
			&tieEndXOffset];
		[aCoder encodeValueOfObjCType:"c" at:&stemOn];
		[aCoder encodeValueOfObjCType:"c" at:&accBracket];
		[aCoder encodeValuesOfObjCTypes:"ccf",&isMuted, &velocity, &relDur];
		[aCoder encodeValueOfObjCType:"c" at:&noteBracket];
		[aCoder encodeValueOfObjCType:"i" at:&tieYOffset2];
		[aCoder encodeValueOfObjCType:"c" at:&isFicta];
		[aCoder encodeValueOfObjCType:"i" at:&transInterval];
		glissToID = ((startsGliss && glissTo) ? [glissTo imageID] : NO_IMAGE);
		[aCoder encodeValuesOfObjCTypes:"ccii", &startsGliss, &endsGliss, &glissType, &glissToID];
		[aCoder encodeValuesOfObjCTypes:"ii",&glissStartOffset, &glissEndOffset];    
		[aCoder encodeValueOfObjCType:"c" at:&hasFermata];
		if (hasFermata) [aCoder encodeObject:fermata];
		[aCoder encodeValueOfObjCType:"c" at:&dottedTie];
		[aCoder encodeValueOfObjCType:"c" at:&isExtendedNote];
		if (isExtendedNote)	[aCoder encodeObject:extendedData];
		[aCoder encodeValueOfObjCType:"c" at:&manualDot];
		[aCoder encodeValueOfObjCType:"i" at:&saveID];
		[aCoder encodeValueOfObjCType:"i" at:&glissLineType];
		[aCoder encodeValueOfObjCType:"c" at:&hasAntescofoData];
		if (hasAntescofoData) [aCoder encodeObject:antescofoData];
		[aCoder encodeValuesOfObjCTypes:"cii", &drawsTuplet2, &tuplet2, &inTimeOf2];
		if (drawsTuplet2) [aCoder encodeObject:tupletImage2];
		[aCoder encodeValueOfObjCType:"i" at:&fivosID];
		[aCoder encodeValuesOfObjCTypes:"ciff",&drawsDuration, &measureNum2, &xBarEnd, &yBarEnd];	
		[aCoder encodeValuesOfObjCTypes:"cc", &isGFWDNote, &isMainGFWDNote];	
		if (isGFWDNote)	[aCoder encodeObject:gfwdData];	
		[aCoder encodeObject:tremoloBeam];
		[aCoder encodeValuesOfObjCTypes:"cci", &startsTremoloBeam, &endsTremoloBeam, &tremoloBeamToID];
		[aCoder encodeValueOfObjCType:"c" at:&accAdjusted];
		[aCoder encodeValuesOfObjCTypes:"i", &beamFlag];
		[aCoder encodeValuesOfObjCTypes:"iiii", &tremYOffset, &tremYOffset2, &tremStartXOffset, &tremEndXOffset];
		[aCoder encodeValuesOfObjCTypes:"i", &conTimbreID];
        [aCoder encodeValuesOfObjCTypes:"i", &tuningValue];
	}
    articulation = saveArtic;
    hasArticulation = saveHas;
    fermata = saveFermata;
    hasFermata = saveHasF;
	startsTremoloBeam = saveTBStart;
	endsTremoloBeam =  saveTBEnd;
	tremoloBeamTo = saveTBTo;
	tremoloBeamFrom = saveTBFrom;
	tremoloBeam =  saveTB;
	
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		accOn = [aDecoder decodeBoolForKey:@"accOn"];
		isBeamed = [aDecoder decodeBoolForKey:@"isBeamed"];
		isFirstNote = [aDecoder decodeBoolForKey:@"isFirstNote"];
		startsTie = [aDecoder decodeBoolForKey:@"startsTie"];
		endsTie = [aDecoder decodeBoolForKey:@"endsTie"];
		drawsTuplet = [aDecoder decodeBoolForKey:@"drawsTuplet"];
		hasArticulation = [aDecoder decodeBoolForKey:@"hasArticulation"];
		accForce = [aDecoder decodeBoolForKey:@"accForce"];
		hasSlash = [aDecoder decodeBoolForKey:@"hasSlash"];
	 
		clef = [aDecoder decodeIntForKey:@"clef"];
		direction = [aDecoder decodeIntForKey:@"direction"];
		keyNote = [aDecoder decodeIntForKey:@"keyNote"];
		accidental = [aDecoder decodeIntForKey:@"accidental"];
		accPos = [aDecoder decodeIntForKey:@"accPos"];
		tuplet = [aDecoder decodeIntForKey:@"tuplet"];
		tiedToID = [aDecoder decodeIntForKey:@"tiedToID"];
		tremolo = [aDecoder decodeIntForKey:@"tremolo"];
		tremOffset = [aDecoder decodeIntForKey:@"tremOffset"];
	  
		inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];
		shiftFlag = [aDecoder decodeIntForKey:@"shiftFlag"];
		dotted = [aDecoder decodeIntForKey:@"dotted"];
		tieDirection = [aDecoder decodeIntForKey:@"tieDirection"];
		forceDirection = [aDecoder decodeIntForKey:@"forceDirection"];
		headType = [aDecoder decodeIntForKey:@"headType"];
		dotHor = [aDecoder decodeIntForKey:@"dotHor"];
		dotVert = [aDecoder decodeIntForKey:@"dotVert"];
		noteDuration = [aDecoder decodeFloatForKey:@"noteDuration"];

        if (hasArticulation) articulation = [aDecoder decodeObjectForKey:@"articulation"];
		if (isBeamed && isFirstNote) beam = [aDecoder decodeObjectForKey:@"beam"];
		if (drawsTuplet) tupletImage = [aDecoder decodeObjectForKey:@"tupletImage"];
		if (activity == OPENING_FILE && rVersion < 60) ledgersOn = YES;
		else ledgersOn = [aDecoder decodeBoolForKey:@"ledgersOn"];
		if (activity == OPENING_FILE && rVersion < 66) {
			tieHeight = tieYOffset = tieStartXOffset = tieEndXOffset = 0;
		}
		else {
			tieHeight = [aDecoder decodeIntForKey:@"tieHeight"];
			tieYOffset = [aDecoder decodeIntForKey:@"tieYOffset"];
			tieStartXOffset = [aDecoder decodeIntForKey:@"tieStartXOffset"];
			tieEndXOffset = [aDecoder decodeIntForKey:@"tieEndXOffset"];
			
		}
		if (activity == OPENING_FILE && rVersion < 68) stemOn = YES;
		else  stemOn = [aDecoder decodeBoolForKey:@"stemOn"];
		if (activity == OPENING_FILE && rVersion < 77) accBracket = NO;
		else   accBracket = [aDecoder decodeBoolForKey:@"accBracket"];
		if (activity == OPENING_FILE && rVersion < 80) {
			isMuted = NO; velocity = DEF_VEL; relDur = NEW_DEF_RELDUR;
		}
		else  {
			isMuted = [aDecoder decodeBoolForKey:@"isMuted"];
			velocity = [aDecoder decodeIntForKey:@"velocity"];
			relDur = [aDecoder decodeFloatForKey:@"relDur"];
		}
		if (activity == OPENING_FILE && rVersion < 111) noteBracket = NO;
		else noteBracket = [aDecoder decodeBoolForKey:@"noteBracket"];
		if (activity == OPENING_FILE && rVersion < 117) tieYOffset2 = 0;
		else tieYOffset2 = [aDecoder decodeIntForKey:@"tieYOffset2"];
		if (activity == OPENING_FILE && rVersion < 120) isFicta = NO;
		else isFicta = [aDecoder decodeBoolForKey:@"isFicta"];
		if (activity == OPENING_FILE && rVersion < 190) transInterval = 0;
		else transInterval = [aDecoder decodeIntForKey:@"transInterval"];
		if (activity == OPENING_FILE && rVersion < 191) {
			startsGliss = NO;
			endsGliss = NO;
			glissTo = nil;
			glissFrom = nil;
			glissToID = NO_IMAGE;
			glissType = NO_GLISS_TYPE;
		}
		else {
			startsGliss = [aDecoder decodeBoolForKey:@"startsGliss"];
			endsGliss = [aDecoder decodeBoolForKey:@"endsGliss"];
			glissType = [aDecoder decodeIntForKey:@"glissType"];
			glissToID = [aDecoder decodeIntForKey:@"glissToID"];
		}
		if (activity == OPENING_FILE && rVersion < 192) {
			glissStartOffset = 0;
			glissEndOffset = 0;
		}
		else {
			glissStartOffset = [aDecoder decodeIntForKey:@"glissStartOffset"];
			glissEndOffset = [aDecoder decodeIntForKey:@"glissEndOffset"];
		}
		if (activity == OPENING_FILE && rVersion < 195) {
			fermata = nil;
			hasFermata = NO;
		}
		else { 
			hasFermata = [aDecoder decodeBoolForKey:@"hasFermata"];
			if (hasFermata) {
				fermata = [aDecoder decodeObjectForKey:@"fermata"];
			}
		}    
		if (activity == OPENING_FILE && rVersion < 200) {
			dottedTie = NO;
		}
		else { 
			dottedTie = [aDecoder decodeBoolForKey:@"dottedTie"];
		}
		if (activity == OPENING_FILE && rVersion < 215) {
			isExtendedNote = NO;
			extendedData = nil;
		}
		else {
			isExtendedNote = [aDecoder decodeBoolForKey:@"isExtendedNote"];
			if (isExtendedNote) {
				extendedData = [aDecoder decodeObjectForKey:@"extendedNote"];
			 }
		}
		if (activity == OPENING_FILE && rVersion < 216) manualDot = NO;
		else manualDot = [aDecoder decodeBoolForKey:@"manualDot"];
		if (activity == OPENING_FILE && rVersion < 238) saveID = 0;	
		else saveID = [aDecoder decodeIntForKey:@"saveID"];
		if (activity == OPENING_FILE && rVersion < 249) glissLineType = 0;	
		else glissLineType = [aDecoder decodeIntForKey:@"glissLineType"];
		if (activity == OPENING_FILE && rVersion < 250) {
			hasAntescofoData = NO;
			antescofoData = nil;
		}
		else {
			hasAntescofoData = [aDecoder decodeBoolForKey:@"hasAntescofoData"];
			if (hasAntescofoData) antescofoData = [aDecoder decodeObjectForKey:@"antescofoData"];
		}
		if (activity == OPENING_FILE && rVersion < 251) {
			drawsTuplet2 = NO;
			tuplet2 = 1;
			inTimeOf2 = 1;
			tupletImage2 = nil;
		}
		else {
			drawsTuplet2 = [aDecoder decodeBoolForKey:@"drawsTuplet2"];
			tuplet2 = [aDecoder decodeIntForKey:@"tuplet2"];
			inTimeOf2 = [aDecoder decodeIntForKey:@"inTimeOf2"];
			if (drawsTuplet2) tupletImage2 = [aDecoder decodeObjectForKey:@"tupletImage2"];
		}
		
		if (activity == OPENING_FILE && rVersion < 273) fivosID = 0;
		else fivosID = [aDecoder decodeIntForKey:@"fivosID"];
		if (activity == OPENING_FILE && rVersion < 276) {
			drawsDuration = NO;
			xBarEnd = 0.0;
			yBarEnd = 0.0;
			measureNum2 = measureNum;
		}
		else {
			drawsDuration = [aDecoder decodeBoolForKey:@"drawsDuration"];
			measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
			xBarEnd = [aDecoder decodeFloatForKey:@"xBarEnd"];
			yBarEnd = [aDecoder decodeFloatForKey:@"yBarEnd"];		
		}
		if (activity == OPENING_FILE && rVersion < 279) {
			isGFWDNote = NO;
			isMainGFWDNote = NO;
		}
		else {
			isGFWDNote = [aDecoder decodeBoolForKey:@"isGFWDNote"];
			isMainGFWDNote = [aDecoder decodeBoolForKey:@"isMainGFWDNote"];
		}
		if (isGFWDNote) gfwdData = [aDecoder decodeObjectForKey:@"gfwdData"];
		else gfwdData = nil;
		if (activity != OPENING_FILE) {
			isGFWDNote = NO;
			isMainGFWDNote = NO;
			gfwdData = nil;
		}
		if (activity == OPENING_FILE && rVersion < 284) {
			tremoloBeam = nil;
			startsTremoloBeam = NO;
			endsTremoloBeam = NO;
			tremoloBeamTo = nil;
			tremoloBeamFrom = nil;
			tremoloBeamToID = NO_IMAGE;
			
		}
		else {
			tremoloBeam = [aDecoder decodeObjectForKey:@"tremoloBeam"];
			startsTremoloBeam = [aDecoder decodeBoolForKey:@"startsTremoloBeam"];
			endsTremoloBeam = [aDecoder decodeBoolForKey:@"endsTremoloBeam"];
			tremoloBeamToID = [aDecoder decodeIntForKey:@"tremoloBeamToID"];
		}
		if (activity == OPENING_FILE && rVersion < 292) accAdjusted = NO;
		else accAdjusted = [aDecoder decodeBoolForKey:@"accAdjusted"];
		
		if (activity == OPENING_FILE && rVersion < 300) beamFlag = 0;
		else beamFlag = [aDecoder decodeIntForKey:@"beamFlag"];
		if (activity == OPENING_FILE && rVersion < 301) {
			tremYOffset = 0;
			tremYOffset2 = 0;
			tremStartXOffset = 0;
			tremEndXOffset = 0;
		}
		else {
			tremStartXOffset = [aDecoder decodeIntForKey:@"tremStartXOffset"];
			tremStartXOffset = [aDecoder decodeIntForKey:@"tremStartXOffset"];
			tremStartXOffset = [aDecoder decodeIntForKey:@"tremStartXOffset"];
			tremEndXOffset = [aDecoder decodeIntForKey:@"tremEndXOffset"];
		}
		if (activity == OPENING_FILE && rVersion < 318) [self fixVelocity];
        if (activity == OPENING_FILE && rVersion < 326) conTimbreID = 0;
        else conTimbreID = [aDecoder decodeIntForKey:@"conTimbreID"];
        if (activity == OPENING_FILE && rVersion < 352) tuningValue = 0;
        else tuningValue = [aDecoder decodeIntForKey:@"tuning"];

	}
	else {

		[aDecoder decodeValuesOfObjCTypes:"ccccccccc",&accOn,&isBeamed,&isFirstNote,&startsTie,
			&endsTie,&drawsTuplet,&hasArticulation,&accForce,&hasSlash];
		[aDecoder decodeValuesOfObjCTypes:"iiiiiiiii",&clef,&direction,&keyNote,&accidental,
			&accPos,&tuplet,&tiedToID,&tremolo,&tremOffset];
		[aDecoder decodeValuesOfObjCTypes:"iiiiiiiif",&inTimeOf,&shiftFlag,&dotted,&tieDirection,
			&forceDirection,&headType,&dotHor,&dotVert,&noteDuration];
		if (hasArticulation) articulation = [aDecoder decodeObject];
		if (isBeamed && isFirstNote) beam = [aDecoder decodeObject];
		if (drawsTuplet) tupletImage = [aDecoder decodeObject];
		if (activity == OPENING_FILE && rVersion < 60) ledgersOn = YES;
		else [aDecoder decodeValueOfObjCType:"c" at:&ledgersOn];
		if (activity == OPENING_FILE && rVersion < 66) {
			tieHeight = tieYOffset = tieStartXOffset = tieEndXOffset = 0;
		}
		else [aDecoder decodeValuesOfObjCTypes:"iiii", &tieHeight,&tieYOffset,&tieStartXOffset,
			&tieEndXOffset];
		if (activity == OPENING_FILE && rVersion < 68) stemOn = YES;
		else  [aDecoder decodeValueOfObjCType:"c" at:&stemOn];
		if (activity == OPENING_FILE && rVersion < 77) accBracket = NO;
		else  [aDecoder decodeValueOfObjCType:"c" at:&accBracket];
		if (activity == OPENING_FILE && rVersion < 80) {
			isMuted = NO; velocity = DEF_VEL; relDur = NEW_DEF_RELDUR;
		}
		else  [aDecoder decodeValuesOfObjCTypes:"ccf",&isMuted, &velocity, &relDur];
		if (activity == OPENING_FILE && rVersion < 111) noteBracket = NO;
		else  [aDecoder decodeValuesOfObjCTypes:"c",&noteBracket];
		if (activity == OPENING_FILE && rVersion < 117) tieYOffset2 = 0;
		else  [aDecoder decodeValuesOfObjCTypes:"i",&tieYOffset2];
		if (activity == OPENING_FILE && rVersion < 120) isFicta = NO;
		else  [aDecoder decodeValuesOfObjCTypes:"c",&isFicta];
		if (activity == OPENING_FILE && rVersion < 190) transInterval = 0;
		else  [aDecoder decodeValuesOfObjCTypes:"i",&transInterval];
		if (activity == OPENING_FILE && rVersion < 191) {
			startsGliss = NO;
			endsGliss = NO;
			glissTo = nil;
			glissFrom = nil;
			glissToID = NO_IMAGE;
			glissType = NO_GLISS_TYPE;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"ccii",&startsGliss, &endsGliss, &glissType, &glissToID];
		}
		if (activity == OPENING_FILE && rVersion < 192) {
			glissStartOffset = 0;
			glissEndOffset = 0;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"ii",&glissStartOffset, &glissEndOffset];    
		}
		if (activity == OPENING_FILE && rVersion < 195) {
			fermata = nil;
			hasFermata = NO;
		}
		else { 
		[aDecoder decodeValueOfObjCType:"c" at:&hasFermata];
			if (hasFermata) {
				fermata = [aDecoder decodeObject];
			}
		}    
		if (activity == OPENING_FILE && rVersion < 200) {
			dottedTie = NO;
		}
		else { 
			[aDecoder decodeValueOfObjCType:"c" at:&dottedTie];
		}
		if (activity == OPENING_FILE && rVersion < 215) {
			isExtendedNote = NO;
			extendedData = nil;
		}
		else {
			[aDecoder decodeValueOfObjCType:"c" at:&isExtendedNote];
			if (isExtendedNote) extendedData = [aDecoder decodeObject];
		}
		if (activity == OPENING_FILE && rVersion < 216) manualDot = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&manualDot];
		if (activity == OPENING_FILE && rVersion < 238) saveID = 0;	
		else [aDecoder decodeValueOfObjCType:"i" at:&saveID];
		if (activity == OPENING_FILE && rVersion < 249) glissLineType = 0;	
		else [aDecoder decodeValueOfObjCType:"i" at:&glissLineType];
		if (activity == OPENING_FILE && rVersion < 250) {
			hasAntescofoData = NO;
			antescofoData = nil;
		}
		else {
			[aDecoder decodeValueOfObjCType:"c" at:&hasAntescofoData];
			if (hasAntescofoData) antescofoData = [aDecoder decodeObject];
		}
		if (activity == OPENING_FILE && rVersion < 251) {
			drawsTuplet2 = NO;
			tuplet2 = 1;
			inTimeOf2 = 1;
			tupletImage2 = nil;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"cii",&drawsTuplet2, &tuplet2, &inTimeOf2];
			if (drawsTuplet2) tupletImage2 = [aDecoder decodeObject];
	   }
		
		if (activity == OPENING_FILE && rVersion < 273) fivosID = 0;
		else [aDecoder decodeValueOfObjCType:"i" at:&fivosID];
		if (activity == OPENING_FILE && rVersion < 276) {
			drawsDuration = NO;
			xBarEnd = 0.0;
			yBarEnd = 0.0;
			measureNum2 = measureNum;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"ciff",&drawsDuration,&measureNum2, &xBarEnd, &yBarEnd];	
		}
		if (activity == OPENING_FILE && rVersion < 279) {
			isGFWDNote = NO;
			isMainGFWDNote = NO;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"cc",&isGFWDNote,&isMainGFWDNote];	
		}
		if (isGFWDNote) gfwdData = [aDecoder decodeObject];
		else gfwdData = nil;
		if (activity != OPENING_FILE) {
			isGFWDNote = NO;
			isMainGFWDNote = NO;
			gfwdData = nil;
		}
		if (activity == OPENING_FILE && rVersion < 284) {
			tremoloBeam = nil;
			startsTremoloBeam = NO;
			endsTremoloBeam = NO;
			tremoloBeamTo = nil;
			tremoloBeamFrom = nil;
			tremoloBeamToID = NO_IMAGE;

		}
		else {
			tremoloBeam = [aDecoder decodeObject];
			[aDecoder decodeValuesOfObjCTypes:"cci", &startsTremoloBeam, &endsTremoloBeam, &tremoloBeamToID];
		}
		if (activity == OPENING_FILE && rVersion < 292) accAdjusted = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&accAdjusted];

		if (activity == OPENING_FILE && rVersion < 300) beamFlag = 0;
		else [aDecoder decodeValuesOfObjCTypes:"i", &beamFlag];
		if (activity == OPENING_FILE && rVersion < 301) {
			tremYOffset = 0;
			tremYOffset2 = 0;
			tremStartXOffset = 0;
			tremEndXOffset = 0;
		}
		else [aDecoder decodeValuesOfObjCTypes:"iiii", &tremYOffset, &tremYOffset2, &tremStartXOffset, &tremEndXOffset];
        if (activity == OPENING_FILE && rVersion < 318) [self fixVelocity];
        if (activity == OPENING_FILE && rVersion < 326)
            conTimbreID = 0;
        else
            [aDecoder decodeValuesOfObjCTypes:"i", &conTimbreID];
        if (activity == OPENING_FILE && rVersion < 352) tuningValue = 0;
        else [aDecoder decodeValuesOfObjCTypes:"i", &tuningValue];

	}
	if (activity != OPENING_FILE && activity != EXACT_PASTING) {
        beam = nil;
        tupletImage = nil;
        isBeamed = NO;
        isFirstNote = NO;
        drawsTuplet = NO;
        startsTie = NO;
        endsTie = NO;
        startsGliss = NO;
        endsGliss = NO;
        fermata = nil;
        hasFermata = NO;
		isExtendedNote = NO;
		extendedData = nil;
		drawsTuplet2 = NO;
		tupletImage2 = nil;
		startsTremoloBeam = NO;
        endsTremoloBeam = NO;
		tremoloBeam = nil;
    }
    lastSteps = steps;
    return self;
}
/*******************************/
- (void)addBeamFlagLeft { beamFlag -= 1; }
- (void)addBeamFlagRight { beamFlag += 1; }
- (int)beamFlag { return beamFlag; }
- (void)setBeamFlag:(int)val { beamFlag = val; }
- (void)clearBeamFlag { beamFlag = 0; }
/*******************************/
- (void)setTransInterval:(int)tVal { transInterval = tVal; }
- (void)addTransInterval:(int)tVal { transInterval += tVal; }
- (int)transInterval { return transInterval; }
- (void)setHasArticulation:(BOOL)yesOrNo { hasArticulation = yesOrNo; }
- (void)setTiedToID:(int)newID { tiedToID = newID; }
- (void)setLedgersOn:(BOOL)yesOrNo { ledgersOn = yesOrNo; }
- (void)setLastSteps:(int)lSteps { lastSteps = lSteps; }
- (void)setTieHeight:(int)tH { tieHeight = tH; }
- (void)setTieYOffset:(int)tY { tieYOffset = tY; }
- (void)setTieStartXOffset:(int)tX { tieStartXOffset = tX; }
- (void)setTieEndXOffset:(int)tX { tieEndXOffset = tX; }
- (void)setAccBracket:(BOOL)yesOrNo  { accBracket = yesOrNo; }
- (void)setNoteBracket:(BOOL)yesOrNo { noteBracket = yesOrNo; }
- (void)setTieYOffset2:(int)tY  { tieYOffset2 = tY; }
- (void)setManualDot:(BOOL)yesOrNo  { manualDot = yesOrNo; }
- (BOOL)manualDot { return manualDot; }
/*******************************/
/*******************************/
- (void)forceExtendedNote:(id)matrix
{
	extendedDataStruct *data;
	if (!isExtendedNote) {
		extendedData = [[ExtendedData alloc] init];
		isExtendedNote = YES;
	}
	data = [extendedData extendedNoteData];
	data->pitch = [[matrix cellAtRow:ED_PITCH column:0] intValue];
	data->velocity = [[matrix cellAtRow:ED_VELOCITY column:0] intValue];
	data->channel = [[matrix cellAtRow:ED_CHANNEL column:0] intValue];
	data->duration = [[matrix cellAtRow:ED_DURATION column:0] intValue];
	data->pitchFraction = [[matrix cellAtRow:ED_PITCH_FRAC column:0] floatValue];
	data->panLR = [[matrix cellAtRow:ED_PAN_LR column:0] floatValue];
	data->panFB = [[matrix cellAtRow:ED_PAN_FB column:0] floatValue];
	data->panBT = [[matrix cellAtRow:ED_PAN_BT column:0] floatValue];
	data->panBT = [[matrix cellAtRow:ED_PAN_BT column:0] floatValue];
	data->c2M = [[matrix cellAtRow:ED_C2M column:0] floatValue];
	data->c2M2 = [[matrix cellAtRow:ED_C2M2 column:0] floatValue];
	data->stretchFactor = [[matrix cellAtRow:ED_STRETCH_FACTOR column:0] floatValue];
	data->grainSize = [[matrix cellAtRow:ED_GRAIN_SIZE column:0] intValue];
	data->extra1 = [[matrix cellAtRow:ED_EXTRA1 column:0] intValue];
	data->extra2 = [[matrix cellAtRow:ED_EXTRA2 column:0] intValue];
	data->extraF1 = [[matrix cellAtRow:ED_EXTRAF1 column:0] floatValue];
	data->extraF2 = [[matrix cellAtRow:ED_EXTRAF2 column:0] floatValue];
}
/*******************************/
- (void)makeExtendedNote:(id)matrix
{
	extendedDataStruct *data;
	if (!isExtendedNote) {
		extendedData = [[ExtendedData alloc] init];
		isExtendedNote = YES;
	}
	data = [extendedData extendedNoteData];
	data->pitch = keyNote;
	data->velocity = velocity;
//	data->channel = ((voiceNum / [score voicesPerStaff]) % 16) + 1;
	data->channel = [score channelOnStaff:voiceNum / [score voicesPerStaff]];
	
	data->duration = (int)(noteDuration * 1000.0);
	data->pitchFraction = [[matrix cellAtRow:ED_PITCH_FRAC column:0] floatValue];
	data->panLR = [[matrix cellAtRow:ED_PAN_LR column:0] floatValue];
	data->panFB = [[matrix cellAtRow:ED_PAN_FB column:0] floatValue];
	data->panBT = [[matrix cellAtRow:ED_PAN_BT column:0] floatValue];
	data->panBT = [[matrix cellAtRow:ED_PAN_BT column:0] floatValue];
	data->c2M = [[matrix cellAtRow:ED_C2M column:0] floatValue];
	data->c2M2 = [[matrix cellAtRow:ED_C2M2 column:0] floatValue];
	data->stretchFactor = [[matrix cellAtRow:ED_STRETCH_FACTOR column:0] floatValue];
	data->grainSize = [[matrix cellAtRow:ED_GRAIN_SIZE column:0] intValue];
	data->extra1 = [[matrix cellAtRow:ED_EXTRA1 column:0] intValue];
	data->extra2 = [[matrix cellAtRow:ED_EXTRA2 column:0] intValue];
	data->extraF1 = [[matrix cellAtRow:ED_EXTRAF1 column:0] floatValue];
	data->extraF2 = [[matrix cellAtRow:ED_EXTRAF2 column:0] floatValue];
}
/*******************************/
- (void)removeExtendedNote
{
	if (isExtendedNote && extendedData) {
		isExtendedNote = NO;
		extendedData = nil;
	}
}
/*******************************/
- (void)softRemoveExtendedNote
{
	if (isExtendedNote && extendedData) {
		isExtendedNote = NO;
		extendedData = nil;
	}	
}
/*******************************/
- (ExtendedData *)getExtendedData { return extendedData; }
- (BOOL)isExtendedNote { return isExtendedNote; }
- (void)setIsExtendedNote:(BOOL)yesOrNo { isExtendedNote = yesOrNo; }
- (void)setExtendedData:(ExtendedData *)data { extendedData = data; }
- (void)setFivosID:(int)newID { fivosID = newID; }
- (int)fivosID { return fivosID; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setAccOn:accOn];
    [newObj setIsBeamed:isBeamed];
    [newObj setIsFirstNote:isFirstNote];
    [newObj setStartsTie:startsTie];
    [newObj setEndsTie:endsTie];
    [newObj setDrawsTuplet:drawsTuplet];
    [newObj setHasArticulation:hasArticulation];
    [newObj setAccForce:accForce];
    [newObj setHasSlash:hasSlash];
    [newObj setStemDirection:direction];
    [newObj setKeyNote:keyNote];
    [newObj setAccidental:accidental];
    [newObj setAccPos:accPos];
    [newObj setTupletValue:tuplet];
    [newObj setInTimeOf:inTimeOf];
    [newObj setShiftFlag:shiftFlag];
    [newObj setDotted:dotted];
    [newObj setTieDirection:tieDirection];
    [newObj setForceDirection:forceDirection];
    [newObj setTiedToID:tiedToID];
    [newObj setHeadType:headType];
    [newObj setDotHor:dotHor];
    [newObj setDotVert:dotVert];
    [newObj setTremolo:tremolo];
    [newObj setTremOffset:tremOffset];
    [newObj setNADuration:noteDuration];
    [newObj setBeam:beam];	// might be better as NULL
    [newObj setChord:chord];
    [newObj setTiedTo:tiedTo];
    [newObj setTiedFrom:tiedFrom];
    [newObj setTupletImage:tupletImage]; // might be better as NULL
//  if (articulation) [newObj setArticulation:[articulation copy]];  // make this a copy ?????
    [newObj passArticulation:articulation];
    [newObj setLedgersOn:ledgersOn];
    [newObj setLastSteps:lastSteps];
    [newObj setTieHeight:tieHeight];
    [newObj setTieYOffset:tieYOffset];
    [newObj setTieStartXOffset:tieStartXOffset];
    [newObj setTieEndXOffset:tieEndXOffset];
    [newObj setWasInBeam:wasInBeam];
    [newObj setAccBracket:accBracket];
    [newObj setIsMuted:isMuted];
    [(NWNote *)newObj setNoteVelocity:velocity];
    [newObj setRelDuration:relDur];
    [newObj setNoteBracket:noteBracket];
    [newObj setTieYOffset2:tieYOffset2];
    [newObj setFicta:isFicta];
    [newObj setTransInterval:transInterval];
    [newObj setGlissTo:glissTo];
    [newObj setGlissFrom:glissFrom];
    [newObj setStartsGliss:startsGliss];
    [newObj setEndsGliss:endsGliss];
    [newObj setGlissToID:glissToID];
    [newObj setGlissType:glissType];
    [newObj setGlissStartOffset:glissStartOffset];
    [newObj setGlissEndOffset:glissEndOffset];
    [newObj passFermata:fermata];
    [newObj setDottedTie:dottedTie];

	[newObj setIsExtendedNote:isExtendedNote];
	if (isExtendedNote && extendedData) {
//		[newObj setExtendedData:[extendedData copy]];
		[newObj setExtendedData:extendedData];   // NOT SURE ABOUT THIS --- WE HAVE DUPLICATED POINTERS
	}
	else extendedData = nil;
	[newObj setManualDot:manualDot];
#ifdef SMART_SLUR
	[newObj setHasSlur:hasSlur];
	[newObj passSlur:slurObject];  // NOT SURE ABOUT THIS.....
    [newObj setWasInSlur:wasInSlur];
#endif	
	[newObj setGlissLineType:glissLineType];
	[newObj setHasAntescofoData:hasAntescofoData];
	if (hasAntescofoData) [newObj setAntescofoData:antescofoData];
	[newObj setDrawsTuplet2:drawsTuplet2];
	[newObj setTuplet2:tuplet2];
	[newObj setInTimeOf2:inTimeOf2];
	[newObj setTupletImage2:tupletImage2];
	[newObj setFivosID:fivosID];
	[newObj setDrawsDuration:drawsDuration];
	[newObj setMeasureNum2:measureNum2];
	[newObj setXBarEnd:xBarEnd];
	[newObj setYBarEnd:yBarEnd];
	[newObj setTremoloBeam:tremoloBeam];
	[newObj setTremoloBeamTo:tremoloBeamTo];
    [newObj setTremoloBeamFrom:tremoloBeamFrom];
    [newObj setStartsTremoloBeam:startsTremoloBeam];
    [newObj setEndsTremoloBeam:endsTremoloBeam];
	[newObj setAccAdjusted:accAdjusted];
	[newObj setTremYOffset:tremYOffset];
	[newObj setTremYOffset2: tremYOffset2];
	[newObj setTremStartXOffset:tremStartXOffset];
	[newObj	setTremEndXOffset:tremEndXOffset];
    [newObj setConTimbreID:conTimbreID];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNote *newObj = [[NWNote allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (BOOL)accAdjusted { return accAdjusted; }
- (void)setAccAdjusted:(BOOL)yesOrNo { accAdjusted = yesOrNo; }
/*******************************/
- (int)getDenominator:(float)dur
{
    if (dur == .125) return 32;
    else if (dur == .25) return 16;
    else if (dur == .5) return 8;
    else if (dur == 1.0) return 4;
    else if (dur == 2.0) return 2;
    else if (dur == 4.0) return 1;
    else return 4;
}
/*******************************/
- (int)getNumerator:(float)dur
{
    if (dur <= 1.0) return 1;
    if (dur == 2.0) return 1;
    if (dur == 4.0) return 1;
    else return (int)dur;
}
/*******************************/
- (void)buildGuidoTrem:(NSMutableString *)stream
{
    guidoString[0] = 0;
    switch (tremolo) {
        case SINGLE_TREM: sprintf((char *)guidoString,"\\trem<8>\("); break;
        case DOUBLE_TREM: sprintf((char *)guidoString,"\\trem<16>\("); break;
        case TRIPLE_TREM: sprintf((char *)guidoString,"\\trem<32>\("); break;
        case QUAD_TREM: sprintf((char *)guidoString,"\\trem<64>\("); break;
        default: sprintf((char *)guidoString,"\\trem<8>\("); break;
    }
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)buildOM:(NSMutableString *)stream
{
	if ([self startsTie] && ![self endsTie]) 
		[stream appendFormat:@"<N> %d TS </N> \n", [self antescofoPitch]];
	else if ([self endsTie] && ![self startsTie])
		[stream appendFormat:@"<N> %d TE </N> \n", [self antescofoPitch]];
	else [stream appendFormat:@"<N> %d </N>\n", [self antescofoPitch]];
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
    float startDist, endDist;
    register int i;
	int oBeams;
    id lastNote;
    int gLevel = [[score controller] guidoLevel];
	if ((hasSlur && slurObject) && !chord && gLevel >= GUIDO_BASIC) {
		if ([slurObject firstImage] == self) {
			[stream appendString:@"\\slurBegin "];
		}
	}
    if (isBeamed && !chord && gLevel >= GUIDO_BASIC) {
        if (isFirstNote) {
            startDist = (y2 - y1) / [staffAssoc staffSpace];
            lastNote = [beam endNote];
            endDist = ([lastNote y2] - [lastNote y1]) / [staffAssoc staffSpace];
            if ([[score controller] includeGuidoBeamData]) {
                sprintf((char *)guidoString,"\\beam<dy1=%.2fhs, dy2=%.2fhs>( ", startDist, endDist);
                [stream appendFormat:@"%s", (char *)guidoString];
            }
            else {
                sprintf((char *)guidoString,"\\beam( ");
                [stream appendFormat:@"%s", (char *)guidoString];            
            }
        }
        if ([beam checkStartsBeamGroup:self]) {
            sprintf((char *)guidoString,"\\beam( ");
            [stream appendFormat:@"%s", (char *)guidoString];
        }
    }
    if (hasArticulation && articulation && gLevel >= GUIDO_BASIC) [articulation buildGuido:stream];
    if (tremolo && !chord && gLevel >= GUIDO_BASIC) [self buildGuidoTrem:stream];
    if (tiedTo && !tiedFrom) {
        for (i = 0; i < TIE_ARRAY_SIZE; i++) {
            if (tieArray[i] == 0) {
                tieCounter = i;
                break;
            }
        }
        tieArray[tieCounter] = keyNote;
        sprintf((char *)guidoString, "\\tieBegin:%d ", tieCounter);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    [self buildSal:stream];
    if (tiedFrom && !tiedTo) {
        for (i = 0; i < TIE_ARRAY_SIZE; i++) {
            if (tieArray[i] == keyNote) {
                sprintf((char *)guidoString, "\\tieEnd:%d ", i);
                [stream appendFormat:@"%s", (char *)guidoString];
                tieArray[i] = 0;
                break;
            }
        }
    }
    if (tremolo && !chord && gLevel >= GUIDO_BASIC) {
        sprintf((char *)guidoString, ") ");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    if (hasArticulation && articulation && gLevel >= GUIDO_BASIC) {
        sprintf((char *)guidoString, ") ");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    if (!chord && isBeamed && gLevel >= GUIDO_BASIC) {
		oBeams = [beam countEndsBeamGroup:self];
        if (oBeams) {
			for (i = 0; i < oBeams; i++) {
				sprintf((char *)guidoString,") ");
				[stream appendFormat:@"%s", (char *)guidoString];
			}
        }
        if ([self isLastNote]) {
            sprintf((char *)guidoString, ")\n");
            [stream appendFormat:@"%s", (char *)guidoString];
        }
    }
	if ((hasSlur && slurObject) && !chord && gLevel >= GUIDO_BASIC) {
		if ([slurObject lastImage] == self) {
			[stream appendString:@"\\slurEnd "];
		}
	}	
}
/*******************************/
- (void)calcGuidoDuration:(int *)num :(int *)denom :(int)dots
{
    *num = (routineCode == DOUBLEWHOLENOTE ? 2 : 1);
    if (routineCode < CHORD) {
        *denom = guidoFromCode[routineCode - DOUBLEWHOLENOTE];
		if (dots == 1) {
			*num *= 3;
			*denom *= 2;
		}
		else if (dots == 2) {
			*num *= 7;
			*denom *= 4;
		}
		else if (dots == 3) {
			*num *= 15;
			*denom *= 8;
		}		
        if (tuplet != 1 || inTimeOf != 1) {
            *num *= inTimeOf;
            *denom *= tuplet;
			if (tuplet2 != 1 || inTimeOf2 != 1) {
	            *num *= inTimeOf2;
				*denom *= tuplet2;			
			}
            reduceGuidoDur(num, denom);
        }
    }
}
char *stringForAcc(int acc)
{
	switch (acc) {
		case THREEQ_FLAT: return "-0.5";
		case ONEQ_FLAT: return "+0.5";
		case ONEQ_SHARP: return "-0.5";
		case THREEQ_SHARP: return "+0.5";
		case TQFLATD: return "-0.75";
		case TQFLATU: return "-0.25";
		case FLATD: return "-0.25";
		case FLATU: return "+0.25";
		case QFLATD: return "+0.25";
		case QFLATU: return "-0.25";
		case NATD: return "-0.25";
		case NATU: return "+0.25";
        case NATARROWD: return "-0.25";
        case NATARROWU: return "+0.25";
		case QSHARPD: return "-0.75";
		case QSHARPU: return "-0.25";
		case SHARPD: return "-0.25";
		case SHARPU: return "+0.25";
		case TQSHARPD: return "+0.25";
		case TQSHARPU: return "+0.75";
	}
	return "";
}
/*******************************/
- (void)buildSal:(NSMutableString *)stream
{
    char pChar;
//    char dotChar[4] = {0,0,0,0};
//    char combinedPitch[12];
    int num, denom;
    int index = steps;
    int oct;
    int acc = [self accFromKeyNum] + SAL_ACC_OFF;
    if (acc >= NUM_SAL_ACCS) acc = SAL_ACC_OFF;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    oct = index / STEPS_PER_OCTAVE;
//    for (i = 0; i < dotted; i++) dotChar[i] = '.';
    [self calcGuidoDuration:&num :&denom :dotted];
    pChar = salPitches[index % STEPS_PER_OCTAVE];
	
	if (accidental >= THREEQ_FLAT) 
		[stream appendFormat:@"\\alter<%s>( ", stringForAcc(accidental)];
    if ([CONTROLLER gdShouldUseCR]) {
        sprintf((char *)guidoString,"%c%s%d\t*\t%d\t/\t%d\n", pChar, salAccs[acc], oct-4,num,denom);
//        sprintf((char *)combinedPitch, "%c%s", pChar, salAccs[acc]);
//        [[CONTROLLER guidoProcessor] addGuidoData:(char *)combinedPitch :(int)oct-4 :(int)num :(int)denom :(char *)dotChar];
    }
    else {
        sprintf((char *)guidoString,"%c%s%d*%d/%d ", pChar, salAccs[acc],
            oct-4,num,denom);
    }
    [stream appendFormat:@"%s", (char *)guidoString];
	if (accidental >= THREEQ_FLAT)  [stream appendString:@") "];

}
/*******************************/
- (void)preRelease
{
    NSLog(@"Note preRelease");
    if (hasArticulation && articulation) [articulation preRelease];
    if (hasArticulation && fermata) [fermata preRelease];
    if (beam && isFirstNote) [beam preRelease];
    if (drawsTuplet && tupletImage) [tupletImage preRelease];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 preRelease];
    if (startsTie && tiedTo) {
		if ([tiedTo isKindOfClass:[NWNote class]]) {
			[tiedTo setTiedFrom:nil];
			[tiedTo setEndsTie:NO];
		}
		startsTie = NO;
		tiedTo = nil;
    }
    if (endsTie && tiedFrom) {
		if ([tiedFrom isKindOfClass:[NWNote class]]) {
			[tiedFrom setTiedTo:nil];
			[tiedFrom setStartsTie:NO];
		}
		endsTie = NO;
		tiedFrom = nil;
    }
    if (endsGliss && glissFrom) {
		if ([glissFrom isKindOfClass:[NWNote class]]) {
			[glissFrom setGlissTo:nil];
			[glissFrom setStartsGliss:NO];
		}
		startsGliss = NO;
		glissFrom = nil;
    }
    if (startsGliss && glissTo) {
		if ([glissFrom isKindOfClass:[NWNote class]]) {
			[glissTo setGlissFrom:nil];
			[glissTo setEndsGliss:NO];
		}
		endsGliss = NO;
		glissTo = nil;
    }
    if (endsTremoloBeam && tremoloBeamFrom) {
		if ([tremoloBeamFrom isKindOfClass:[NWNote class]]) {
			[tremoloBeamFrom setTremoloBeamTo:nil];
			[tremoloBeamFrom setStartsTremoloBeam:NO];
		}
		startsTremoloBeam = NO;
		tremoloBeamFrom = nil;
    }
    if (startsTremoloBeam && tremoloBeamTo) {
		if ([tremoloBeamFrom isKindOfClass:[NWNote class]]) {
			[tremoloBeamTo setTremoloBeamFrom:nil];
			[tremoloBeamTo setEndsTremoloBeam:NO];
		}
		endsTremoloBeam = NO;
		tremoloBeamTo = nil;
    }
	[score checkUnderscoreFrom:self];
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNote\n");
#endif
}
/*********************************************/
/*********************************************/
/*********************************************/
/*********************************************/
/*******************************/
- (void)findGlisses
{
    id foundImage;
    if (glissToID != NO_IMAGE) {
        foundImage = [score findNoteImageWithID:glissToID beginningAt:measureNum];
        if (foundImage) {
            [self setGlissTo:foundImage];
            [self setStartsGliss:YES];
            [foundImage setGlissFrom:self];
            [foundImage setEndsGliss:YES];
        }
    }
}
	
/*********************************************/
/*********************************************/
/*********************************************/
- (void)setGlissTo:(id)image { glissTo = image; }
- (void)setGlissFrom:(id)image { glissFrom = image; }
- (void)setStartsGliss:(BOOL)yesOrNo { startsGliss = yesOrNo; }
- (void)setEndsGliss:(BOOL)yesOrNo { endsGliss = yesOrNo; }
- (void)setGlissStartOffset:(int)newOff { glissStartOffset = newOff; }
- (void)setGlissEndOffset:(int)newOff { glissEndOffset = newOff; }
- (void)incrementGlissStart:(int)plusOrMinus {glissStartOffset += plusOrMinus; }
- (void)incrementGlissEnd:(int)plusOrMinus {glissEndOffset += plusOrMinus; }
- (int)glissToID { return glissToID; }
- (void)setGlissToID:(int)newID { glissToID = newID; }
- (void)setGlissType:(int)gType { glissType = gType; }
- (int)glissType { return glissType; }
- (id)glissTo { return glissTo; }
- (id)glissFrom { return glissFrom; }
- (BOOL)startsGliss { return startsGliss; }
- (BOOL)endsGliss { return endsGliss; }
- (int)glissEndOffset { return glissEndOffset; }
- (int)glissStartOffset { return glissStartOffset; }

/*********************************************/
- (void)drawGliss
{
    float xStart, yStart, xEnd, yEnd, totalDur, partialDur, endSteps, ratio;
    int stepDif;
    System *system;
    MSpine *mSpine;
    Editor *editor = [[score controller] editor];
    if (glissTo && startsGliss) {
		system = [score findSystemFromMeasure:measureNum];			
          if (system  != [score findSystemFromMeasure:[glissTo measureNum]]) {
            mSpine = [[system systemSpine] lastObject];
            xEnd = [[mSpine barline] x1];
            stepDif = [glissTo steps] - steps;
            totalDur = [editor calcDurFrom:measureNum :beatPos 
                to:[glissTo measureNum] :[glissTo beatPos]  inScore:score];
            partialDur = [editor calcDurFrom:measureNum :beatPos 
                to:[mSpine measureNum] :(float)[mSpine numBeats] inScore:score];
            if (totalDur == partialDur) {
                if (stepDif > 1 ) endSteps = [glissTo steps] - 1;
                else if (stepDif < -1) endSteps = [glissTo steps] + 1;
                else endSteps = [glissTo steps];
            }
            else  {
                endSteps = steps + (stepDif * (partialDur/totalDur));
            }
			xStart = x1 + [self hHeadWidth] + GLISSOFFSET_X + (ACC_MULT * glissStartOffset);
            yEnd = [staffAssoc y1] + (endSteps * [staffAssoc staffSpace]);
			ratio = (yEnd - y1) / (xEnd - x1);		
			yStart = y1 + ((xStart - x1) * ratio);
             [DRAWER PSGlissNote:glissType :xStart :yStart :xEnd :yEnd :pointSize :glissLineType];
            if ([score findPageOfMeasure:[glissTo measureNum]] ==
                [score findPageOfMeasure:measureNum]) {
                [glissTo drawShortGliss:endSteps];
            }
        }
        else {
			xStart = x1 + [self hHeadWidth] + GLISSOFFSET_X + (ACC_MULT * glissStartOffset);
			if (dotted)  xStart += (DOT_ADD_X * dotted);
			xEnd = [glissTo accStartX] - (ACC_MULT * [glissTo glissEndOffset]);			
			ratio = ([glissTo y1] - y1) / ([glissTo x1] - x1);		
			yStart = y1 + ((xStart - x1) * ratio);
			yEnd = [glissTo y1] - (([glissTo x1] - xEnd) * ratio);
            [DRAWER PSGlissNote:glissType :xStart :yStart :xEnd :yEnd :pointSize :glissLineType];
        }
    }
}
/*******************************/
- (void)checkCrossPageGliss
{
    float xEnd, totalDur, partialDur, endSteps;
    int stepDif;
    System *system;
    MSpine *mSpine;
    Editor *editor = [[score controller] editor];
	if ([score findPageOfMeasure:measureNum] != [score findPageOfMeasure:[glissFrom measureNum]]) {
		system = [score findSystemFromMeasure:[glissFrom measureNum]];
		mSpine = [[system systemSpine] lastObject];
		xEnd = [[mSpine barline] x1];
		stepDif = steps - [glissFrom steps];
		totalDur = [editor calcDurFrom:[glissFrom measureNum] :[glissFrom beatPos] 
			to:measureNum :beatPos  inScore:score];
		partialDur = [editor calcDurFrom:[glissFrom measureNum] :[glissFrom beatPos] 
			to:[mSpine measureNum] :(float)[mSpine numBeats] inScore:score];
		if (totalDur == partialDur) {
			if (stepDif > 1 ) endSteps = steps - 1;
			else if (stepDif < -1) endSteps = steps + 1;
			else endSteps = steps;
		}
		else  {
			endSteps = [glissFrom steps] + (stepDif * (partialDur/totalDur));
		}
		[self drawShortGliss:endSteps];
	}
}
/*******************************/
- (void)drawShortGliss:(float)startSteps
{
    System *system = [score findSystemFromMeasure:measureNum];
    float xStart = [[[system systemSpine] objectAtIndex:0] startMeasure];
    float xEnd = [self accStartX] - (ACC_MULT * glissEndOffset);
    float yEnd = y1;
    float yStart = [staffAssoc y1] + (startSteps * [staffAssoc staffSpace]);
    if (yStart > y1) yStart += GLISS_ANGLE_ADJUST;
    else if (yStart < y1) yStart -= GLISS_ANGLE_ADJUST;
    [DRAWER PSGlissNote:[glissFrom glissType] :xStart :yStart :xEnd :yEnd :pointSize :[glissFrom glissLineType]];
}
/*********************************************/
/*********************************************/
- (float)accStartX
{
    if (accOn) return x1 - [self hHeadWidth] - ((accPos*ACC_MULT) + NACC_OFF) + GLISSOFFSET_X;
    else return x1 - ([self hHeadWidth] + GLISSOFFSET_X);
}
/*********************************************/
// doesn't go across systems properly...
- (NSRect)getGlissToEraseRect
{
    float nextPos;
    NSRect theRect;
    float hps = (pointSize / 2);
    nextPos = [glissTo x1];
    theRect = NSMakeRect([glissTo x1] - hps, [glissTo y1] - hps, pointSize, pointSize);
    return theRect;
}
/*********************************************/
// doesn't go across systems properly...
- (NSRect)getGlissFromEraseRect
{
    float nextPos;
    NSRect theRect;
    float hps = (pointSize / 2);
    nextPos = [glissFrom x1];
    theRect = NSMakeRect([glissFrom x1] - hps, [glissFrom y1] - hps, pointSize, pointSize);
    return theRect;
}
/*********************************************/
- (void)addFermata:(id)ferm
{
    if (chord) [chord addFermata:ferm];
	else {
		if (hasFermata && fermata) {
			[fermata addNextSymbol:ferm :self];
	//		[self freeFermata];  // we no longer free the fermata since we can have multiples...
		}
		else {
			fermata = ferm;
			hasFermata = YES;
			[fermata setNoteAssoc:self];
		}
	}
}
/*********************************************/
- (void)addFermataSoft:(id)ferm
{
	if (chord) [chord addFermata:ferm];
	else {
		if (hasFermata && fermata) {
			[fermata addNextSymbol:ferm :self];
		//	[self removeFermata];
		}
		else {
			fermata = ferm;
			hasFermata = YES;
			[fermata setNoteAssoc:self];
		}
	}
}
/*********************************************/
- (id)fermata
{
    return fermata;
}
/*********************************************/
- (void)removeFermata
{
	[fermata removeTextFromView];
    hasFermata = NO;
    fermata = nil;
}
/*********************************************/
- (BOOL)hasFermata
{
    return hasFermata;
}
/*********************************************/
- (void)freeFermata
{
    if (fermata) {
        [fermata removeTextFromView];
        hasFermata = NO;
        fermata = nil;
    }
}
/*********************************************/
- (void)setFermata:(id)ferm
{
    fermata = ferm;
    hasFermata = YES;
    [fermata setNoteAssoc:self];
}
/*********************************************/
- (void)setHasFermata:(BOOL)yesOrNo
{
    hasFermata = yesOrNo;
}
/*********************************************/
- (void)passFermata:(id)ferm
{
   fermata = ferm;
}
/*********************************************/
- (void)setDottedTie:(BOOL)yesOrNo
{
    dottedTie = yesOrNo;
}
/*********************************************/
- (BOOL)dottedTie
{
    return dottedTie;
}
/*********************************************/
- (id)convertToGraphicNote
{
	NWGraceNote *newNote = [[NWGraceNote alloc] init];
	int rCode = convertRoutineCodeToGraphic(routineCode);
	[newNote setRoutineCode:rCode];
	[newNote setImageID:[score nextID]];
	[newNote copyDataFrom:self];
	
// NEED TO FIX FOR SLUR.....
	return newNote;
}
/*********************************************/
- (id)convertToRegularNote
{
	NWNote *newNote = [[NWNote alloc] init];
	int rCode = convertRoutineCodeToRegular(routineCode);
	[newNote setRoutineCode:rCode];
	[newNote setImageID:[score nextID]];
	[newNote copyDataFrom:self];

// NEED TO FIX FOR SLUR.....
	return newNote;
}
/*********************************************/
#ifdef SMART_SLUR
- (void)setHasSlur:(BOOL)yesOrNo { hasSlur = YES; }
/*********************************************/
- (BOOL)hasSlur 
{
	return hasSlur;
}
/*********************************************/
- (void)setSlur:(NWSmartSlur *)theSlur 
{ 
	hasSlur = YES;
	slurObject = theSlur; 
}
/*********************************************/
- (void)passSlur:(NWSmartSlur *)theSlur 
{ 
	slurObject = theSlur; 
}
/*********************************************/
- (void)clearSlur
{ 
	if (chord) [chord clearSlur];
	hasSlur = NO;
	slurObject = nil; 
}
/*********************************************/
- (NWSmartSlur *)slurObject { return slurObject; }
- (int)saveID { return saveID; }
- (void)setSaveID:(int)sID { saveID = sID; }
/*********************************************/
- (void)saveIDDuringCopy 
{
	saveID = imageID;
}
/*********************************************/
- (int)antescofoPitch
{
	int p = (keyNote + transInterval) * 100;
	switch (accidental) {
		case THREEQ_SHARP:
			return p + 50;
		case ONEQ_SHARP:
			return p-50;
		case ONEQ_FLAT:
			return p+50;
		case THREEQ_FLAT:
			return p-50;
		case TQFLATD:
			return p-75;
		case TQFLATU:
			return p-25;
		case FLATD:
			return p-25;
		case FLATU:
			return p+25;
		case QFLATD:
			return p+25;
		case QFLATU:
			return p+75;
		case NATD:
        case NATARROWD:
			return p-25;
		case NATU:
        case NATARROWU:
			return p-25;
		case QSHARPD:
			return p-75;
		case QSHARPU:
			return p-25;
		case SHARPD:
			return p-25;
		case SHARPU:
			return p+25;
		case TQSHARPD:
			return p+25;
		case TQSHARPU:
			return p+75;
	}
	return p;
}		
/*********************************************/
- (void)adjustToStaffWithoutSlurs
{
    float imageHeight = [self height];
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self sety2:y1 + imageHeight];
    [self getExtendedEraseRect];
}
/*********************************************/
- (void)setWasInSlur:(NWSmartSlur *)oldSlur
{
	wasInSlur = oldSlur;
}
/*********************************************/
- (NWSmartSlur *)wasInSlur
{
	return wasInSlur;
}
/*********************************************/
#endif
- (void)setGlissLineType:(int)gType { glissLineType = gType; }
- (int)glissLineType { return glissLineType; }

/*********************************************/
- (void)setHasAntescofoData:(BOOL)yesOrNo { hasAntescofoData = yesOrNo; }
- (BOOL)hasAntescofoData { return hasAntescofoData; }
- (void)setAntescofoData:(NSString *)newString
{	
	if (!newString) antescofoData = nil;
	else antescofoData = [NSString stringWithString:newString];
}
/*********************************************/
// NB -- THE ONES MARKED AS "NOT CORRECT" SHOULD PROBABLY NEVER BE CALLED....
- (void)adjustEightTone:(float)alterInterval
{
	if (alterInterval == 0.25) {
		switch (accidental) {
			case DBLFLAT:
				accidental = TQFLATD; break;
			case FLAT:
				accidental = FLATU; break;
			case NOACC:
			case NATURAL:
				accidental = NATU; break;
			case SHARP:
				accidental = SHARPU; break;
			case DBLSHARP:
				accidental = DBLSHARP; break;  // NOT CORRECT
		}
	}
	else if (alterInterval == 0.50) {
		switch (accidental) {
			case DBLFLAT:
				accidental = THREEQ_FLAT; break;
			case FLAT:
				accidental = ONEQ_FLAT; break;
			case NOACC:
			case NATURAL:
				accidental = ONEQ_SHARP; break;  
			case SHARP:
				accidental = THREEQ_SHARP; break;
			case DBLSHARP:
				accidental = DBLSHARP; break;  // NOT CORRECT
		}		
	}
	else if (alterInterval == 0.75) {
		switch (accidental) {
			case DBLFLAT:
				accidental = FLATD; break;
			case FLAT:
				accidental = QFLATU; break;
			case NOACC:
			case NATURAL:
				accidental = SHARPD; break; //NOT CORRECT  
			case SHARP:
				accidental = TQSHARPU; break;
			case DBLSHARP:
				accidental = DBLSHARP; break;  // NOT CORRECT
		}		
	}
	else if (alterInterval == -0.25) {
		switch (accidental) {
			case DBLFLAT:
				accidental = DBLFLAT; break; //NOT CORRECT
			case FLAT:
				accidental = FLATD; break;
			case NOACC:
			case NATURAL:
				accidental = NATD; break;
			case SHARP:
				accidental = SHARPD; break;
			case DBLSHARP:
				accidental = TQSHARPU; break; 
		}		
	}
	else if (alterInterval == -0.50) {
		switch (accidental) {
			case DBLFLAT:
				accidental = DBLFLAT; break; //NOT CORRECT
			case FLAT:
				accidental = THREEQ_FLAT; break;
			case NOACC:
			case NATURAL:
				accidental = ONEQ_FLAT; break; //NOT CORRECT  
			case SHARP:
				accidental = ONEQ_SHARP; break;
			case DBLSHARP:
				accidental = THREEQ_SHARP; break;  
		}		
	}
	else if (alterInterval == -0.75) {
		switch (accidental) {
			case DBLFLAT:
				accidental = DBLFLAT; break; //NOT CORRECT
			case FLAT:
				accidental = TQFLATD; break;
			case NOACC:
			case NATURAL:
				accidental = QFLATD; break;  // NOT CORRECT
			case SHARP:
				accidental = QSHARPD; break;
			case DBLSHARP:
				accidental = TQSHARPD; break;  
		}		
	}
	else if (alterInterval == -1.50) {
		switch (accidental) {
			case NOACC:
			case NATURAL:
				accidental = THREEQ_FLAT; break; //NOT CORRECT  
			case SHARP:
				accidental = ONEQ_FLAT; break;
			case DBLSHARP:
				accidental = ONEQ_SHARP; break;  
		}		
	}
	else if (alterInterval == 1.50) {
		switch (accidental) {
			case DBLFLAT:
				accidental = ONEQ_FLAT; break;
			case FLAT:
				accidental = ONEQ_SHARP; break;
			case NOACC:
			case NATURAL:
				accidental = THREEQ_SHARP; break;
		}		
	}
	if (accidental != NOACC && accidental != NATURAL) accOn = YES;
}
/*********************************************/
- (NSString *)antescofoData { return antescofoData; }
/*********************************************/
- (NWTuplet *)tupletImage2 { return tupletImage2; }
- (void)setTupletImage2:(NWTuplet *)t { tupletImage2 = t; }
- (BOOL)drawsTuplet2 { return drawsTuplet2; }
- (void)setDrawsTuplet2:(BOOL)dt { drawsTuplet2 = dt; }
- (int)tuplet2 { return tuplet2; }
- (void)setTuplet2:(int)t2 { tuplet2 = t2; }
- (int)inTimeOf2 { return inTimeOf2; }
- (void)setInTimeOf2:(int)it2 { inTimeOf2 = it2; }
- (void)setXBarEnd:(float)xPos { xBarEnd = xPos; }
- (void)setYBarEnd:(float)yPos { yBarEnd = yPos; }
- (void)setMeasureNum2:(int)mNum2 { measureNum2 = mNum2; }
- (int)measureNum2 { return measureNum2; }
- (float)xBarEnd { return xBarEnd; }
- (float)yBarEnd { return yBarEnd; }
- (void)setDrawsDuration:(BOOL)yesOrNo { drawsDuration = yesOrNo; }
- (BOOL)drawsDuration { return drawsDuration; }
/*********************************************/
static BOOL isBlack(NSColor *color)
{
    CGFloat red, green, blue, alpha;
    CGFloat white;
    if ([[color colorSpace] colorSpaceModel] == NSColorSpaceModelGray) {
        [color getWhite:&white alpha:&alpha];
        if (white == 0.0 && alpha == 1.0) return YES;
        else return NO;
    }
    else if ([[color colorSpace] colorSpaceModel] == NSColorSpaceModelRGB) {
        [color getRed:&red green:&green blue:&blue alpha:&alpha];// NSColor
        if (red == 1.0 && blue == 1.0 && green == 1.0 && alpha == 1.0) return YES;
        else return NO;
    }
    return YES;
}
/*******************************/
#define DURATION_BAR_START (pointSize * .23  )
#define DURATION_BAR_MIN 4.0
- (void)drawDuration
{
	System *system1, *system2;
	NSRect drawRect;
	Page *thisPage;
	float yPos;
	float durationBarWidth = [PREFERENCES durationThickness];
	float xPos = x1 + DURATION_BAR_START;
	float xPos2 = (xBarEnd - DURATION_BAR_START);
	float r, g, b;
    if (isSelected) [[CONTROLLER selectionColour] set];

    else {
            if (isBlack([self imageColor])) {
            r = g = b = 0.0;
        }
        else {
            r = [[self imageColor] redComponent];
            g = [[self imageColor] greenComponent];
            b = [[self imageColor] blueComponent];
        }
        if ([[CONTROLLER getPreferences] transparentDuration]) {
            [[NSColor colorWithCalibratedRed:r green:g blue:b alpha:0.35] set];
        }
        else {
            [[NSColor colorWithCalibratedRed:r green:g blue:b alpha:1.0] set];
        }
    }
	if (noteDuration >= 0.125 && measureNum2 >= measureNum) {
		if (dotted) xPos += ([CONTROLLER dotPosition:pointSize] - NOTEHALFWIDTH)+ ((dotted - 1) * DOT_ADD_X);
        
        if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE ||
            routineCode == GRACEWHOLENOTE || routineCode == GRACEDOUBLEWHOLENOTE) {
            xPos += pointSize * 0.15;
        }
		system1 = [score findSystemFromMeasure:measureNum];
		system2 = [score findSystemFromMeasure:measureNum2];
        
        if (system1 == nil || system2 == nil) {
//            NSLog(@"ERROR %ld %ld", system1, system2);
        }
        else {
            if (system1 == system2) {
                if (xPos2 - xPos > DURATION_BAR_MIN) {
                    drawRect = NSMakeRect(xPos, y1 - (durationBarWidth * .5), xPos2 - xPos, durationBarWidth);
                    NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
                }
            }
            else {
                thisPage = [score findPageOfSystem:system1];
                drawRect = NSMakeRect(xPos, y1 - (durationBarWidth * .5), [system1 rightEdge] - xPos, durationBarWidth);
                
                NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
                
                do {
                    system1 = [score nextSystem:system1];
                    if ([score findPageOfSystem:system1] == thisPage) {
                        yPos = [[system1 findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) - (durationBarWidth * .5) ;
                        if (system1 != system2) {
                            drawRect = NSMakeRect([system1 leftEdgeAfterClef], yPos, [system1 rightEdge] - [system1 leftEdgeAfterClef], durationBarWidth);
                        }
                        else {
                            drawRect = NSMakeRect([system1 leftEdgeAfterClef], yPos, xPos2 - [system1 leftEdgeAfterClef], durationBarWidth);
                        }
                        NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
                    }
                }
                while (system1 != system2);
            }
        }
    }
	[[NSColor blackColor] set];
}
/*************************************/
- (void)drawPartialDurationBarFrom:(int)mNum
{
	NSRect drawRect;
	float yPos;
	System *system1 = [score findSystemFromMeasure:mNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	Page *thisPage = [score findPageOfSystem:system1];
	float durationBarWidth = [PREFERENCES durationThickness];
	float xPos2 = (xBarEnd - DURATION_BAR_START);
    float r, g,b;
	yPos = [[system1 findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) - (durationBarWidth * .5);
	if (isBlack([self imageColor])) {
		r = g = b = 0.0;
	}
	else {
		r = [[self imageColor] redComponent];
		g = [[self imageColor] greenComponent];
		b = [[self imageColor] blueComponent];
	}
    if ([[CONTROLLER getPreferences] transparentDuration]) {
        [[NSColor colorWithCalibratedRed:r green:g blue:b alpha:0.35] set];
    }
    else {
        [[NSColor colorWithCalibratedRed:r green:g blue:b alpha:1.0] set];
    }
    
	if (system1 == system2 && [score findPageOfSystem:system1] == thisPage) {
		drawRect = NSMakeRect([system1 leftEdgeAfterClef], yPos, xPos2 - [system1 leftEdgeAfterClef], durationBarWidth);
		NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
	}
	else {
		drawRect = NSMakeRect([system1 leftEdgeAfterClef], yPos, [system1 rightEdge] - [system1 leftEdgeAfterClef], durationBarWidth);
		NSRectFill(drawRect);
		do {
			system1 = [score nextSystem:system1];
			yPos = [[system1 findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) - (durationBarWidth * .5) ;
			if (system1 != system2) {
				drawRect = NSMakeRect([system1 leftEdgeAfterClef], yPos, [system1 rightEdge] - [system1 leftEdgeAfterClef], durationBarWidth);
			}
			NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
		}
		while (system1 != system2 && [score findPageOfSystem:system1] == thisPage);
		if ([score findPageOfSystem:system2] == thisPage) {
			drawRect = NSMakeRect([system2 leftEdgeAfterClef], yPos, xPos2 - [system2 leftEdgeAfterClef], durationBarWidth);
			NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
		}
	}
	[[NSColor blackColor] set];
}
/*******************************/
- (void)calculateDuration
{
	float xPos2;
	int mNum2 = measureNum;
	NWStaff *staffAssoc2;
	System *system1, *system2;
	system1 = [score findSystemFromMeasure:measureNum];
	xPos2 = [[score editor] calcXPositionStartingAt:&mNum2 :beatPos with:noteDuration inScore:score];
	measureNum2 = mNum2;
	system2 = [score findSystemFromMeasure:measureNum2];
	if (system1 != system2) {
		staffAssoc2 = [system2 findGlobalStaff:[staffAssoc gStaffNum]];
		yBarEnd = [staffAssoc2 y1] + (steps * [staffAssoc2 staffSpace]);
		xBarEnd = xPos2 + [staffAssoc2 x1];		
	}
	else xBarEnd = xPos2 + [staffAssoc x1];

}
/*********************************************/
- (GFWDData *)getGFWDData { return gfwdData; }
- (BOOL)isGFWDNote { return isGFWDNote; }
- (void)setIsGFWDNote:(BOOL)yesOrNo { isGFWDNote = yesOrNo; }
- (BOOL)isMainGFWDNote { return isMainGFWDNote; }
- (void)setIsMainGFWDNote:(BOOL)yesOrNo { isMainGFWDNote = yesOrNo; }
- (void)setGFWDData:(GFWDData *)data { gfwdData = [data copy]; }  // probably need to copy this since it is released...
- (int)lastSteps { return lastSteps; }
/*********************************************/
- (void)setTremoloBeam:(NWTremoloBeam *)tb { tremoloBeam = tb; }
/*********************************************/
- (NWTremoloBeam *) tremoloBeam { return tremoloBeam; }
/*********************************************/
- (void)findTremoloBeam
{
	id foundImage;
	if (tremoloBeamToID != NO_IMAGE) {
		foundImage = [score findNoteImageWithID:tremoloBeamToID beginningAt:measureNum];
		if (foundImage && tremoloBeam) {
			[self setTremoloBeamTo:foundImage];
			[self setStartsTremoloBeam:YES];
			[foundImage setTremoloBeamFrom:self];
			[foundImage setEndsTremoloBeam:YES];
			[tremoloBeam setStartNote:self];
			[tremoloBeam setEndNote:foundImage];			
		}
	}
}
/*******************************/
- (BOOL)isAccAdjusted
{ 
	if (accAdjusted) return YES;
	if (chord) return [chord isAccAdjusted];
	return NO;
}
/*******************************/
- (void)setTremoloBeamTo:(id)image { tremoloBeamTo = image; }
- (void)setTremoloBeamFrom:(id)image { tremoloBeamFrom = image; }
- (void)setStartsTremoloBeam:(BOOL)yesOrNo { startsTremoloBeam = yesOrNo; }
- (void)setEndsTremoloBeam:(BOOL)yesOrNo { endsTremoloBeam = yesOrNo; }
- (id)tremoloBeamTo { return tremoloBeamTo; }
- (id)tremoloBeamFrom { return tremoloBeamFrom; }
- (BOOL)startsTremoloBeam { return startsTremoloBeam; }
- (BOOL)endsTremoloBeam { return endsTremoloBeam; }
- (int)tremoloBeamToID { return tremoloBeamToID; }
- (void)setTremoloBeamToID:(int)newID { tremoloBeamToID = newID; }
- (void)alterTremStartX:(int)addOffset { tremStartXOffset += addOffset; }
- (void)alterTremEndX:(int)addOffset  { tremEndXOffset += addOffset; }
- (void)alterTremYOffset:(int)addOffset  { tremYOffset += addOffset; }
- (void)alterTremYOffset2:(int)addOffset { tremYOffset2 += addOffset; }
- (int)tremYOffset { return tremYOffset; }
- (int)tremYOffset2 { return tremYOffset2; }
- (int)tremStartXOffset { return tremStartXOffset; }
- (int)tremEndXOffset  { return tremEndXOffset; }
- (void)setTremYOffset:(int)tY {tremYOffset = tY; }
- (void)setTremYOffset2:(int)tY { tremYOffset2 = tY; }
- (void)setTremStartXOffset:(int)tX { tremStartXOffset = tX; }
- (void)setTremEndXOffset:(int)tX { tremEndXOffset = tX; }
/*******************************/
extern int tabCount;
/*******************************/

/*******************************/
- (char)getXMLPitchName
{
    int index = steps;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
	return xmlPitches[index % STEPS_PER_OCTAVE];
}
/*******************************/
- (float)getXMLAlter
{
	float acc = (float)[self accFromKeyNum];
	if (accidental == THREEQ_FLAT) acc = -1.5;
	else if (accidental == ONEQ_FLAT) acc = -.5;
	else if (accidental == ONEQ_SHARP) acc = .5;
	else if (accidental == THREEQ_SHARP) acc = 1.5;
	else if (accidental == TQFLATD) acc = -1.75;
	else if (accidental == TQFLATU) acc = -1.25;
	else if (accidental == FLATD) acc = -1.25;
	else if (accidental == FLATU) acc = -0.75;
	else if (accidental == QFLATD) acc = -0.75;
	else if (accidental == QFLATU) acc = -.25;
	else if (accidental == NATD || accidental == NATARROWD) acc = -.25;
	else if (accidental == NATU || accidental == NATARROWU) acc = .25;
	else if (accidental == QSHARPD) acc = .25;
	else if (accidental == QSHARPU) acc = .75;
	else if (accidental == SHARPD) acc = .75;
	else if (accidental == SHARPU) acc = 1.25;
	else if (accidental == TQSHARPD) acc = 1.25;
	else if (accidental == TQSHARPU) acc = 1.75;
	return acc;
}
/*******************************/
- (int)getXMLOctave
{
	int index = steps;
	if (clef == 0) clef = TREBLECLEF;
	index += getBaseValue(clef);
	return (index / STEPS_PER_OCTAVE) - 1;
}
/*******************************/
- (void)writeAccidentalTo:(NSMutableString *)stream
{
	if (accOn) {
		switch (accidental) {
			case NOACC: return;
			case DBLFLAT: [score append:@"<accidental>double-flat</accidental>\n" to:stream]; break;
			case FLAT: [score append:@"<accidental>flat</accidental>\n" to:stream]; break;
			case NATURAL: [score append:@"<accidental>natural</accidental>\n" to:stream]; break;
			case SHARP: [score append:@"<accidental>sharp</accidental>\n" to:stream]; break;
			case DBLSHARP: [score append:@"<accidental>double-sharp</accidental>\n" to:stream]; break;
			case THREEQ_FLAT: [score append:@"<accidental>three-quarters-flat</accidental>\n" to:stream]; break;
			case ONEQ_FLAT: [score append:@"<accidental>quarter-flat</accidental>\n" to:stream]; break;
			case THREEQ_SHARP: [score append:@"<accidental>three-quarters-sharp</accidental>\n" to:stream]; break;
			case ONEQ_SHARP: [score append:@"<accidental>quarter-sharp</accidental>\n" to:stream]; break;
		}
	}
}
/*******************************/
- (void)writeNoteTypeTo:(NSMutableString *)stream
{
	switch (routineCode) {
		case DOUBLEWHOLENOTE: [score append:@"<type>breve</type>\n" to:stream]; break;
        case WHOLENOTE:  [score append:@"<type>whole</type>\n" to:stream]; break;
        case HALFNOTE: [score append:@"<type>half</type>\n" to:stream]; break;
        case QUARTERNOTE: [score append:@"<type>quarter</type>\n" to:stream]; break;
        case EIGHTHNOTE: [score append:@"<type>eighth</type>\n" to:stream]; break;
        case SIXTEENNOTE: [score append:@"<type>16th</type>\n" to:stream]; break;
        case THIRTYNOTE: [score append:@"<type>32nd</type>\n" to:stream]; break;
        case SIXTYNOTE: [score append:@"<type>64th</type>\n" to:stream]; break;
        case ONETWENTYNOTE:  [score append:@"<type>128th</type>\n" to:stream]; break;
		default:[score append:@"<type>quarter</type>\n" to:stream];
	}
}
/*******************************/
- (void)writeNestedNoteTypeTo:(NSMutableString *)stream
{
	float span = [[CONTROLLER editor] countDurFrom:measureNum :beatPos to:[tupletImage endNote] inScore:score];
	span = durRound([[tupletImage endNote] noteDuration] + span);
	span /= (float)[tupletImage inTimeOf];
	if (span >= 8.0) [score append:@"<tuplet-type>breve</tuplet-type>\n" to:stream];
	else if (span >= 4.0) [score append:@"<tuplet-type>whole</tuplet-type>\n" to:stream];
	else if (span >= 2.0) [score append:@"<tuplet-type>half</tuplet-type>\n" to:stream];
	else if (span >= 1.0) [score append:@"<tuplet-type>quarter</tuplet-type>\n" to:stream];
	else if (span >= 0.5) [score append:@"<tuplet-type>eighth</tuplet-type>\n" to:stream];
	else if (span >= 0.25) [score append:@"<tuplet-type>16th</tuplet-type>\n" to:stream];
	else if (span >= 0.125) [score append:@"<tuplet-type>32nd</tuplet-type>\n" to:stream];
	else if (span >= 0.0625) [score append:@"<tuplet-type>64th</tuplet-type>\n" to:stream];
	else [score append:@"<tuplet-type>128th</tuplet-type>\n" to:stream];
}
/*******************************/
- (void)writeTimeModTo:(NSMutableString *)stream
{
	int t1 = tuplet;
	int t2 = inTimeOf;
	if (tupletImage2) {
		t1 *= [tupletImage2 tupletValue];
		t2 *= [tupletImage2 inTimeOf];
	}
	if (t1 <= 1 && t2 <= 1) return;
	[score append:@"<time-modification>\n" to:stream];
	[score append:[NSString stringWithFormat:@"\t<actual-notes>%d</actual-notes>\n", t1] to:stream];
	[score append:[NSString stringWithFormat:@"\t<normal-notes>%d</normal-notes>\n", t2] to:stream];
	[score append:@"</time-modification>\n" to:stream];
}
/*******************************/
- (void)writeTupletNoteTypeTo:(NSMutableString *)stream
{
	switch (routineCode) {
		case DOUBLEWHOLENOTE: [score append:@"<tuplet-type>breve</tuplet-type>\n" to:stream]; break;
        case WHOLENOTE:  [score append:@"<tuplet-type>whole</tuplet-type>\n" to:stream]; break;
        case HALFNOTE: [score append:@"<tuplet-type>half</tuplet-type>\n" to:stream]; break;
        case QUARTERNOTE: [score append:@"<tuplet-type>quarter</tuplet-type>\n" to:stream]; break;
        case EIGHTHNOTE: [score append:@"<tuplet-type>eighth</tuplet-type>\n" to:stream]; break;
        case SIXTEENNOTE: [score append:@"<tuplet-type>16th</tuplet-type>\n" to:stream]; break;
        case THIRTYNOTE: [score append:@"<tuplet-type>32nd</tuplet-type>\n" to:stream]; break;
        case SIXTYNOTE: [score append:@"<tuplet-type>64th</tuplet-type>\n" to:stream]; break;
        case ONETWENTYNOTE:  [score append:@"<tuplet-type>128th</tuplet-type>\n" to:stream]; break;
		default:[score append:@"<tuplet-type>quarter</tuplet-type>\n" to:stream];
	}
}
/*******************************/
/* 
all notes are included in the slur but we must make sure the first note of a chord is the one which includes the slur start info 
otherwise the XML->guido conversion will be corrupt.  If the note is the first note of the chord and one of the note in the chord 
is the first note of the slur then create the slur --- this is not necessary for the slur end..
*/
- (void)writeSlurTo:(NSMutableString *)stream
{
	id firstNote, lastNote;
	int bezierx, beziery, xPos, yPos;
	NSString *placement;
	if (chord) {
		if ([[chord noteList] objectAtIndex:0] == self) {
			if ([slurObject isFirstNoteOrChord:self]) {
				xPos = iRound(([slurObject x1] - x1) * TENTHS);
				yPos = iRound(([slurObject y1] - [staffAssoc top]) * TENTHS);
				bezierx = iRound(([slurObject bezierX1] - x1) * TENTHS);
				beziery = iRound(([slurObject bezierY1] - [staffAssoc top]) * TENTHS);
				if ([slurObject direction] == UP) placement = @"above";
				else placement = @"below";
				[score append:[NSString stringWithFormat:@"<slur bezier-x=\"%d\" bezier-y=\"%d\" default-x=\"%d\" default-y=\"%d\" number=\"1\" placement=\"%@\" type=\"start\"/>\n", 
					bezierx, beziery, xPos, yPos, placement] to:stream];
			}
			else if ([slurObject isLastNoteOrChord:self]) {
				xPos = iRound(([slurObject x3] - x1) * TENTHS);
				yPos = iRound(([slurObject y3] - [staffAssoc top]) * TENTHS);
				bezierx = iRound(([ slurObject bezierX2] - x1) * TENTHS);
				beziery = iRound(([ slurObject bezierY2] - [staffAssoc top]) * TENTHS);
				[score append:[NSString stringWithFormat:@"<slur bezier-x=\"%d\" bezier-y=\"%d\" default-x=\"%d\" default-y=\"%d\" number=\"1\" type=\"stop\"/>\n", 
							   bezierx, beziery, xPos, yPos] to:stream];
			}
		}
	}
	else {
		firstNote = [slurObject firstImage];
		lastNote = [slurObject lastImage];		
		if (firstNote == self) {
			xPos = iRound(([slurObject x1] - x1) * TENTHS);
			yPos = iRound(([slurObject y1] - [staffAssoc top]) * TENTHS);
			bezierx = iRound(([slurObject bezierX1] - x1) * TENTHS);
			beziery = iRound(([slurObject bezierY1] - [staffAssoc top]) * TENTHS);
			if ([slurObject direction] == UP) placement = @"above";
			else placement = @"below";
			[score append:[NSString stringWithFormat:@"<slur bezier-x=\"%d\" bezier-y=\"%d\" default-x=\"%d\" default-y=\"%d\" number=\"1\" placement=\"%@\" type=\"start\"/>\n", 
				bezierx, beziery, xPos, yPos, placement] to:stream];
		}
		else if (lastNote == self) {
			xPos = iRound(([slurObject x3] - x1) * TENTHS);
			yPos = iRound(([slurObject y3] - [staffAssoc top]) * TENTHS);
			bezierx = iRound(([ slurObject bezierX2] - x1) * TENTHS);
			beziery = iRound(([ slurObject bezierY2] - [staffAssoc top]) * TENTHS);
			[score append:[NSString stringWithFormat:@"<slur bezier-x=\"%d\" bezier-y=\"%d\" default-x=\"%d\" default-y=\"%d\" number=\"1\" type=\"stop\"/>\n", 
				bezierx, beziery, xPos, yPos] to:stream];
		}
	}
}
/*******************************/
- (void)writeTechnicalsTo:(NSMutableString *)stream
{
	int whichSymbol;
	NSString *placement, *fermType;
	float xPos, yPos;
	int xOff, yOff;
	BOOL drawFerm = hasFermata;
	id fermObject = fermata;
	if (chord && [[chord noteList] objectAtIndex:0] == self) {
		fermObject = [chord fermata];
		drawFerm = [chord hasFermata];
	}
	if (drawFerm) {
		whichSymbol = [fermObject routineCode];
		if (whichSymbol == SYMBOLUB || whichSymbol == SYMBOLDB || whichSymbol == FERMHARM || whichSymbol == FERMPLUS || whichSymbol == SYMBOLBARTOK || whichSymbol == SYMBOLNAIL) {
			xPos = [fermObject x1];
			yPos = [fermObject calcY1];
			xOff = iRound((xPos - x1) * TENTHS);
			yOff = iRound((yPos - [staffAssoc top]) * TENTHS);
			[score append:@"<technical>\n" to:stream];
			if ([fermObject relativePos] == FERMATA_ABOVE) placement = @"above";
			else placement = @"below";
			switch (whichSymbol) {
				case SYMBOLUB:[score append:[NSString stringWithFormat:@"<up-bow default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", xOff, yOff, placement] to:stream]; break;
				case SYMBOLDB:[score append:[NSString stringWithFormat:@"<down-bow default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", xOff, yOff, placement] to:stream]; break;
				case FERMHARM:[score append:[NSString stringWithFormat:@"<open-string default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", xOff, yOff, placement]  to:stream]; break;
				case FERMPLUS:[score append:[NSString stringWithFormat:@"<stopped default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", xOff, yOff, placement]  to:stream]; break;
				case SYMBOLBARTOK:[score append:[NSString stringWithFormat:@"<snap-pizzicato default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", xOff, yOff, placement]  to:stream]; break;
				case SYMBOLNAIL:[score append:[NSString stringWithFormat:@"<fingernails default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", xOff, yOff, placement]  to:stream]; break;
			}
			[score append:@"</technical>\n" to:stream];
		}
		else if (whichSymbol >= FERMSLASH && whichSymbol <= FERMLARGE) {			
			xPos = [fermObject x1];
			yPos = [fermObject calcY1];
			xOff = iRound((xPos - x1) * TENTHS);
			yOff = iRound((yPos - y1) * TENTHS);
			if ([fermObject relativePos] == FERMATA_ABOVE) placement = @"upright";
			else placement = @"inverted";
			switch (whichSymbol) {
				case FERMSLASH: fermType = @"angled"; break;
				case FERMNORM: 
				case FERMNORMTEXT:
					fermType = @"normal"; break;
				case FERMSMALL:
				case FERMSMALLTEXT:
				case FERMLARGE:
				case FERMLARGETEXT:
					fermType = @"square"; break;
				default: 
					fermType = @"normal"; break;
			}
			[score append:[NSString stringWithFormat:@"<fermata default-x= \"%d\" relative-y=\"%d\" type=\"%@\">%@</fermata>\n", xOff, yOff, placement, fermType] to:stream];
		}
	}
}
/*******************************/
- (void)writeOrnamentsTo:(NSMutableString *)stream
{
	// ornaments include tremolo accidental-marks etc.
	float xPos, yPos;
	int offX, offY;
	int whichSymbol;
	NSString *placement;
	BOOL drawFerm = hasFermata;
	id fermObject = fermata;
	if (chord && [[chord noteList] objectAtIndex:0] == self) {
		fermObject = [chord fermata];
		drawFerm = [chord hasFermata];
	}	
	if ((drawFerm && ([fermObject routineCode] == SYMBOLTURN || [fermObject routineCode] == SYMBOLMORD || 
			[fermObject routineCode] == SYMBOLMORDR || [fermObject routineCode] == SYMBOLTRILL)) || tremolo) {
		[score append:@"<ornaments>\n" to:stream];
		if (drawFerm) {
			if ([fermObject relativePos] == FERMATA_ABOVE) placement = @"above";
			else placement = @"below";
			whichSymbol = [fermObject routineCode];			
			xPos = [fermObject x1];
			yPos = [fermObject calcY1];
			offX = iRound((xPos - x1) * TENTHS);
			offY = iRound((yPos - [staffAssoc top]) * TENTHS);
			switch (whichSymbol) {
				case SYMBOLTURN:[score append:[NSString stringWithFormat:@"<turn default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", offX, offY, placement] to:stream]; break;
				case SYMBOLMORD:[score append:[NSString stringWithFormat:@"<mordent default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", offX, offY, placement] to:stream]; break;
				case SYMBOLMORDR:[score append:[NSString stringWithFormat:@"<inverted-mordent default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", offX, offY, placement]  to:stream]; break;
				case SYMBOLTRILL:[score append:[NSString stringWithFormat:@"<trill-mark default-x=\"%d\" default-y=\"%d\" placement=\"%@\"/>\n", offX-5, offY, placement]  to:stream]; break;
			}
			if (whichSymbol == SYMBOLTRILL && [fermObject accidental]) {
				switch ([fermObject accidental]) {
			 		case 1: [score append:@"<accidental-mark>double-sharp</accidental-mark>\n" to:stream]; break;
			 		case 2: [score append:@"<accidental-mark>sharp</accidental-mark>\n" to:stream]; break;
			 		case 3: [score append:@"<accidental-mark>natural</accidental-mark>\n" to:stream]; break;
			 		case 4: [score append:@"<accidental-mark>flat</accidental-mark>\n" to:stream]; break;
			 		case 5: [score append:@"<accidental-mark>double-flat</accidental-mark>\n" to:stream]; break;
			 	}
			}
		}
		if (tremolo) {
			xPos = [self stemPos];
			if (tremolo < 5) {
				if (direction == UP) yPos = y2 - (TREM_STEP * (tremOffset + 1));
				else yPos = y2 + (TREM_STEP * (tremolo + tremOffset));
			}
			else {
				if (direction == UP) {
					yPos = y2 - (TREM_STEP * (1 + tremOffset));
					xPos -= (pointSize / 48.0);
				}
				else {
					yPos = y2 + (TREM_STEP * (1 + tremOffset));
					xPos += (pointSize / 48.0);
				}
			}
			if (routineCode == WHOLENOTE || routineCode == GRACEWHOLENOTE ||
				routineCode == DOUBLEWHOLENOTE || routineCode == GRACEDOUBLEWHOLENOTE) {
				xPos = x1;
			}
			if (!stemOn) xPos = x1;
			offX = iRound((xPos - x1) * TENTHS);
			offY = (iRound(yPos - [staffAssoc top]) * TENTHS);
			[score append:[NSString stringWithFormat:@"\t<tremolo default-x= \"%d\" default-y=\"%d\" type=\"single\">%d</tremolo>\n", offX, offY, tremolo] to:stream];
		}
		[score append:@"</ornaments>\n" to:stream];	
	}
}
/*******************************/
//FOR NOW THESE ARE GLOBAL -- STORE THE NOTE ID TO WHICH WE ARE SLURRED FROM

#define TIE_ARRAY 32
int gTieArray[TIE_ARRAY] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
int gSlideArray[TIE_ARRAY] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
/*******************************/
- (void)writeSlideTo:(NSMutableString *)stream
{
	int num = 1;
	int i;
	if (endsGliss && glissFrom) {
		for (i = 0; i < TIE_ARRAY; ++i) {
			if (gSlideArray[i] == [glissFrom imageID]) {
				num = ( i % 6 ) + 1;
				gSlideArray[i] = 0;
				break;
			}
		}
		[score append:[NSString stringWithFormat:@"<slide type=\"stop\" number=\"%d\"/>\n", num] to:stream];
	}
	if (startsGliss && glissTo) {
		for (i = 0; i < TIE_ARRAY; ++i) {
			if (gSlideArray[i] == 0) {
				num = ( i % 6 ) + 1;
				gSlideArray[i] = imageID;
				break;
			}
		}
		[score append:[NSString stringWithFormat:@"<slide type=\"start\" number=\"%d\"/>\n", num] to:stream];
	}
}

/*******************************/
- (void)writeTiedTo:(NSMutableString *)stream
{
	int num = 1;
	int i;
	if (endsTie && tiedFrom) {
		for (i = 0; i < TIE_ARRAY; ++i) {
			if (gTieArray[i] == [tiedFrom imageID]) {
				num = ( i % 6 ) + 1;
				gTieArray[i] = 0;
				break;
			}
		}
		[score append:[NSString stringWithFormat:@"<tied type=\"stop\" number=\"%d\"/>\n", num] to:stream];
	}
	if (startsTie && tiedTo) {
		for (i = 0; i < TIE_ARRAY; ++i) {
			if (gTieArray[i] == 0) {
				num = ( i % 6 ) + 1;
				gTieArray[i] = imageID;
				break;
			}
		}
		[score append:[NSString stringWithFormat:@"<tied type=\"start\" number=\"%d\"/>\n", num] to:stream];
	}
}
/*******************************/
- (void)writeNotationsTo:(NSMutableString *)stream
{	
	NSString *hasBracket, *showNumber, *placement;
	int tValue, tInTime;
	[score append:@"<notations>\n" to:stream];
	tabCount++;
	[self writeTiedTo:stream];		
	if (hasSlur && slurObject) {
		[self writeSlurTo:stream];
	}
	if (tupletImage) {
		if (!chord  || (chord && [[chord noteList] objectAtIndex:0] == self)) {
			if (drawsTuplet || (chord && [chord drawsTuplet])) {
				hasBracket = ([tupletImage hasBracket] ? @"yes" : @"no");
				showNumber = ([tupletImage showRatio] ? @"both" : @"actual");
				placement = ([tupletImage direction] == UP ? @"above" : @"below");
				if ([tupletImage isHidden]) showNumber = @"none";
				[score append:[NSString stringWithFormat:@"<tuplet bracket=\"%@\" number=\"1\" show-number=\"%@\" placement=\"%@\" type=\"start\">\n", hasBracket, showNumber, placement] to:stream];
				tValue = [tupletImage tupletValue];
				tInTime = [tupletImage inTimeOf];
				tabCount++;
				[score append:@"<tuplet-actual>\n" to:stream];
				tabCount++;
				[score append:[NSString stringWithFormat:@"<tuplet-number>%d</tuplet-number>\n", tValue] to:stream];
				if (tupletImage2) [self writeNestedNoteTypeTo:stream];
				else [self writeTupletNoteTypeTo:stream];
				tabCount--;
				[score append:@"</tuplet-actual>\n" to:stream];
				[score append:@"<tuplet-normal>\n" to:stream];
				tabCount++;
				[score append:[NSString stringWithFormat:@"<tuplet-number>%d</tuplet-number>\n", tInTime] to:stream];
				if (tupletImage2) [self writeNestedNoteTypeTo:stream];
				else [self writeTupletNoteTypeTo:stream];
				tabCount--;
				[score append:@"</tuplet-normal>\n" to:stream];
				tabCount--;
				[score append:@"</tuplet>\n" to:stream];
			}
			else if ([tupletImage endNote] == self || [tupletImage endNote] == chord) {
				[score append:@"<tuplet number=\"1\" type=\"stop\"/>\n" to:stream];
			}
		}
	}
	if (tupletImage2) {
		if (!chord  || (chord && [[chord noteList] objectAtIndex:0] == self)) {
			if (drawsTuplet2) {
				hasBracket = ([tupletImage2 hasBracket] ? @"yes" : @"no");
				showNumber = ([tupletImage2 showRatio] ? @"both" : @"actual");
				placement = ([tupletImage direction] == UP ? @"above" : @"below");
				if ([tupletImage2 isHidden]) showNumber = @"none";
				[score append:[NSString stringWithFormat:@"<tuplet bracket=\"%@\" number=\"2\" show-number=\"%@\" placement=\"%@\" type=\"start\">\n", hasBracket, showNumber, placement] to:stream];
				tValue = [tupletImage2 tupletValue];
				tInTime = [tupletImage2 inTimeOf];
				tabCount++;
				[score append:@"<tuplet-actual>\n" to:stream];
				tabCount++;
				[score append:[NSString stringWithFormat:@"<tuplet-number>%d</tuplet-number>\n", tValue] to:stream];
				[self writeTupletNoteTypeTo:stream];
				tabCount--;
				[score append:@"</tuplet-actual>\n" to:stream];
				[score append:@"<tuplet-normal>\n" to:stream];
				tabCount++;
				[score append:[NSString stringWithFormat:@"<tuplet-number>%d</tuplet-number>\n", tInTime] to:stream];
				[self writeTupletNoteTypeTo:stream];
				tabCount--;
				[score append:@"</tuplet-normal>\n" to:stream];
				tabCount--;
				[score append:@"</tuplet>\n" to:stream];
			}
			else if ([tupletImage2 endNote] == self || [tupletImage2 endNote] == chord) {
				[score append:@"<tuplet number=\"2\" type=\"stop\"/>\n" to:stream];
			}
		}
	}
	[self writeSlideTo:stream];
	[self writeOrnamentsTo:stream];
	[self writeTechnicalsTo:stream];
	if (chord && [chord articulation] && [[chord noteList] objectAtIndex:0] == self) {
		[[chord articulation] writeArticulationTo:stream];
	}
	else if (hasArticulation && articulation) {
		[articulation writeArticulationTo:stream];
	}	
	tabCount--;
	[score append:@"</notations>\n" to:stream];
}
/*******************************/
- (void)writeTieTo:(NSMutableString *)stream
{
	if (endsTie && tiedFrom) [score append:@"<tie type=\"stop\"/>\n" to:stream];
	if (startsTie && tiedTo) [score append:@"<tie type=\"start\"/>\n" to:stream];
}
/*******************************/
- (void)writeNoteHeadTo:(NSMutableString *)stream
{
	switch (headType) {
		case NORMAL_HEAD: return;
		case NO_HEAD:
			if (noteBracket)[score append:@"<notehead parentheses=\"yes\">none</notehead>\n" to:stream];
			else [score append:@"<notehead>none</notehead>\n" to:stream];
			break;
        case DIAMOND_HEAD:
			if (noteBracket)[score append:@"<notehead filled=\"no\" parentheses=\"yes\">diamond</notehead>\n" to:stream];
			else [score append:@"<notehead filled=\"no\">diamond</notehead>\n" to:stream];
            break;
        case X_HEAD:
			if (noteBracket)[score append:@"<notehead parentheses=\"yes\">x</notehead>\n" to:stream];
			else [score append:@"<notehead>x</notehead>\n" to:stream];
             break;
        case SDIAMOND_HEAD:
			if (noteBracket) [score append:@"<notehead filled=\"yes\" parentheses=\"yes\">diamond</notehead>\n" to:stream];
			else [score append:@"<notehead filled=\"yes\">diamond</notehead>\n" to:stream];
           break;
        case ODIAMOND_HEAD:
			if (noteBracket) [score append:@"<notehead filled=\"no\" parentheses=\"yes\">diamond</notehead>\n" to:stream];
			else [score append:@"<notehead filled=\"no\">diamond</notehead>\n" to:stream];
            break;
        case CIRCLE_HEAD:
			if (noteBracket) [score append:@"<notehead filled=\"no\" parentheses=\"yes\">circle-x</notehead>\n" to:stream];
			else [score append:@"<notehead filled=\"no\">circle-x</notehead>\n" to:stream];
           break;
        case TRIANGLE_HEAD:
			if (direction == UP)
				if (noteBracket) [score append:@"<notehead filled=\"no\" parentheses=\"yes\">inverted triangle</notehead>\n" to:stream];
				else [score append:@"<notehead filled=\"no\">inverted triangle</notehead>\n" to:stream];
			else 
				if (noteBracket) [score append:@"<notehead filled=\"no\" parentheses=\"yes\">triangle</notehead>\n" to:stream];
				else [score append:@"<notehead filled=\"no\">triangle</notehead>\n" to:stream];
          break;
        case ARROW_HEAD:
			if (direction == UP)
				if (noteBracket) [score append:@"<notehead parentheses=\"yes\">arrow down</notehead>\n" to:stream];
					else [score append:@"<notehead >arrow down</notehead>\n" to:stream];
			else 
				if (noteBracket) [score append:@"<notehead parentheses=\"yes\">arrow up</notehead>\n" to:stream];
					else [score append:@"<notehead>arrow up</notehead>\n" to:stream];
            break;
        case CSDIAMOND_HEAD:
			if (noteBracket) [score append:@"<notehead filled=\"yes\" parentheses=\"yes\">diamond</notehead>\n" to:stream];
				else [score append:@"<notehead filled=\"yes\">diamond</notehead>\n" to:stream];
           break;
        case CDIAMOND_HEAD:
			if (noteBracket) [score append:@"<notehead filled=\"no\" parentheses=\"yes\">diamond</notehead>\n" to:stream];
				else [score append:@"<notehead filled=\"no\">diamond</notehead>\n" to:stream];
            break;
        case CX_HEAD:
			if (noteBracket) [score append:@"<notehead parentheses=\"yes\">x</notehead>\n" to:stream];
				else [score append:@"<notehead>x</notehead>\n" to:stream];
             break;
        case INHALE_HEAD:
			if (noteBracket) [score append:@"<notehead parentheses=\"yes\">square</notehead>\n" to:stream];
				else [score append:@"<notehead>square</notehead>\n" to:stream];
            break;
        case EXHALE_HEAD:
			if (noteBracket) [score append:@"<notehead parentheses=\"yes\">square</notehead>\n" to:stream];
				else [score append:@"<notehead>square</notehead>\n" to:stream];
            break;
		case STRUM_HEAD:
			if (noteBracket) [score append:@"<notehead filled=\"yes\" parentheses=\"yes\">slash</notehead>\n" to:stream];
				else [score append:@"<notehead filled=\"yes\">slash</notehead>\n" to:stream];
           	break;
		case OSTRUM_HEAD:
			if (noteBracket) [score append:@"<notehead filled=\"no\" parentheses=\"yes\">square</notehead>\n" to:stream];
				else [score append:@"<notehead filled=\"no\">slash</notehead>\n" to:stream];
			break;
	}			
}
/*******************************/
- (float)getXMLNoteDuration
{
	if (chord) return [chord getXMLNoteDuration];
	else return [self calcDur];
}
/*******************************/
- (float)calcDur
{
	return durRound(durTable[routineCode-DOUBLEWHOLENOTE] * 
					((float)inTimeOf / (float)tuplet) * ((float)inTimeOf2 / (float)tuplet2) * multForDots(dotted));
}
/*******************************/
- (void)buildXMLNote:(float)mStart :(int)voice :(int)staff :(BOOL)inChord  to:(NSMutableString *)stream
{
	int i;
	int posOff = iRound((x1 - mStart) * TENTHS);
	int dur = iRound([self getXMLNoteDuration] * QUARTER_DIVISION);
//	int voice = (voiceNum % [score voicesPerStaff]) + 1;
	char step = [self getXMLPitchName];
	int octave = [self getXMLOctave];
	float alter = [self getXMLAlter];
	float stemPos = (y2 - [staffAssoc topLine]) * TENTHS;
	int staffInPart = ([staffAssoc gStaffNum] - staff) + 1;
	if (hasFermata && ([fermata routineCode] == SYMBOLCODA || [fermata routineCode] == SYMBOLSIGNA)) {
		NSLog(@"add a coda or segno");
	}
	// or a chord with a fermata...
	[score append:[NSString stringWithFormat:@"<note default-x=\"%d\">\n", posOff] to:stream];
	tabCount++;
	if (inChord) [score append:@"<chord/>\n" to:stream];
	[score append:@"<pitch>\n" to:stream];
	tabCount++;
	[score append:[NSString stringWithFormat:@"<step>%c</step>\n", step] to:stream];
	if (alter != 0.0) {
		if (fmod(alter, 1.0) == 0.0) [score append:[NSString stringWithFormat:@"<alter>%d</alter>\n", (int)alter] to:stream];
		else [score append:[NSString stringWithFormat:@"<alter>%f</alter>\n", alter] to:stream];
	}
	[score append:[NSString stringWithFormat:@"<octave>%d</octave>\n", octave] to:stream];
	tabCount--;
	[score append:@"</pitch>\n" to:stream];
	[score append:[NSString stringWithFormat:@"<duration>%d</duration>\n", dur] to:stream];
	[self writeTieTo:stream];
	[score append:[NSString stringWithFormat:@"<voice>%d</voice>\n", voice] to:stream];
	[self writeNoteTypeTo:stream];
	for (i = 0; i < dotted; ++i) [score append:@"<dot/>\n" to:stream];
	[self writeAccidentalTo:stream];
	[self writeTimeModTo:stream];
	if (direction == UP) [score append:[NSString stringWithFormat:@"<stem default-y=\"\%.1f\">up</stem>\n", stemPos] to:stream];
	else [score append:[NSString stringWithFormat:@"<stem default-y=\"\%.1f\">down</stem>\n", stemPos] to:stream];
	[self writeNoteHeadTo:stream];
	[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];	
	if (beam) [beam writeBeamAt:self to:stream];
	[self writeNotationsTo:stream];
	tabCount--;
	[score append:@"</note>\n" to:stream];
}
/*******************************/
- (void)writeXML:(float)mStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
	[self buildXMLNote:mStart :voice :staff :NO to:stream];
}
/*******************************/
- (float)furthestLeftPosition
{
    float xPos = x1 - NOTEHALFWIDTH;
    if (accOn && accidental != NOACC) {
        xPos -= ((accPos * ACC_MULT) + NACC_OFF);
        if (shiftFlag == RIGHT) xPos -= (NOTEWIDTH - STEMWIDTH);
        else if (shiftFlag == LEFT) xPos += (NOTEWIDTH - STEMWIDTH);
        if (routineCode == WHOLENOTE || routineCode == GRACEWHOLENOTE ||
            routineCode == DOUBLEWHOLENOTE ||
            routineCode == GRACEDOUBLEWHOLENOTE)
            xPos += WHOLEACC_OFF;
    }
    return xPos;
}
/*******************************/
#define ACCENT_SUB 30
#define HAT_SUB 35
#define FIX_VEL_MIN 5
#define FIX_VEL_MAX 125

- (void)fixVelocity
{
	int whichArt = 0;
	if (chord) {
		if ([chord hasArticulation]) {
			whichArt = [[chord articulation] routineCode];
		}
	}
	else if (hasArticulation) {
		whichArt = [articulation routineCode];
	}
	if (whichArt) {
		if (whichArt == ART_ACCENT || whichArt == ART_ACCENTDOT || whichArt == ART_ACCENTTENUTO || whichArt == ART_ACCLV) {
			velocity -= ACCENT_SUB;
		}
		else if (whichArt == ART_HAT || whichArt == ART_SPIKE || whichArt == ART_HATLV) {
			velocity -= HAT_SUB;
		}
		if (velocity < FIX_VEL_MIN) velocity = FIX_VEL_MIN;
		if (velocity > FIX_VEL_MAX) velocity = FIX_VEL_MAX;
	}
}
/*******************************/
- (void)setConTimbreID:(int)ct { conTimbreID = ct; }
- (int)conTimbreID
{
    return conTimbreID;
}

/*******************************/
- (NWFermata *)getPlayableOrnament
{
    NWFermata *ferm;
    if (chord) {
        if (![chord hasFermata]) return 0;
    }
    else {
        if (!hasFermata) return 0;
    }
    if (chord) ferm = [chord fermata];
    else ferm = fermata;
    int rCode = [ferm routineCode];
    if (rCode == SYMBOLMORD || rCode == SYMBOLMORDR || rCode == SYMBOLTURN || rCode == SYMBOLTRILL) {
        return ferm;
    }
    while ((ferm = [ferm nextSymbol])) {
        rCode = [ferm routineCode];
        if (rCode == SYMBOLMORD || rCode == SYMBOLMORDR || rCode == SYMBOLTURN || rCode == SYMBOLTRILL) {
            return ferm;
        }
    }
    return nil;
    
}
/*******************************/
- (BOOL)hasPlayableOrnament
{
    NWFermata *ferm;
	if (tremolo > 0 && tremolo <= 4 && [CONTROLLER shouldPerformTremolo]) return YES;
    if (chord) {
        if (![chord hasFermata]) return 0;
    }
    else {
        if (!hasFermata) return 0;
    }
    if (chord) ferm = [chord fermata];
    else ferm = fermata;
    int rCode = [ferm routineCode];
    if ((rCode == SYMBOLMORD || rCode == SYMBOLMORDR || rCode == SYMBOLTURN || rCode == SYMBOLTRILL) && [CONTROLLER shouldPerformTrill]) {
        return YES;
    }
    while ((ferm = [ferm nextSymbol])) {
        rCode = [ferm routineCode];
        if ((rCode == SYMBOLMORD || rCode == SYMBOLMORDR || rCode == SYMBOLTURN || rCode == SYMBOLTRILL) && [CONTROLLER shouldPerformTrill]) {
            return YES;
        }
    }
    return NO;
}
/*******************************/
- (void)calculateOrnament:(OrnamentStruct)orn
{
    int adjustedPitch = keyNote;
    if (accidental >= THREEQ_FLAT) {
        adjustedPitch = [self calcAdjustedPitch:adjustedPitch];
    }
    orn[0] = adjustedPitch;
    orn[1] = 0;
    NWFermata *theFermata = [self getPlayableOrnament];
    if (theFermata) {
        int rCode = [theFermata routineCode];
        switch (rCode) {
            case SYMBOLTRILL:
                orn[1] = [self calculateOrnIntervalAbove:rCode with:theFermata];
                orn[2] = -1;
                break;
            case SYMBOLMORD:
                orn[1] = [self calculateOrnIntervalAbove:rCode with:theFermata];
                orn[2] = adjustedPitch;
                break;
            case SYMBOLMORDR:
                orn[1] = [self calculateOrnIntervalBelow:rCode with:theFermata];
                orn[2] = adjustedPitch;
                break;
            case SYMBOLTURN:
                orn[1] = [self calculateOrnIntervalAbove:rCode with:theFermata];
                orn[2] = adjustedPitch;
                orn[3] = [self calculateOrnIntervalBelow:rCode with:theFermata];
                orn[4] = adjustedPitch;
                break;
            default: break;
        }
    }
	else {
		if (tremolo > 0 && tremolo <= 4 && [CONTROLLER shouldPerformTremolo]) {
			orn[0] = adjustedPitch;
			orn[1] = adjustedPitch;
			orn[2] = -1;
		}
	}
}
/*******************************/
- (int)calculateOrnIntervalAbove:(int)ornType with:(NWFermata *)theFermata
{
	int kAbove = 0;
	int index = steps + 1;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    if (index > KEYTABLE_SIZE) index = KEYTABLE_SIZE;
    if (index < 0) index = 0;
    kAbove = keyNoteTable[index];
    kAbove += [theFermata trillInterval];
	return kAbove;
}
/*******************************/
- (int)calculateOrnIntervalBelow:(int)ornType with:(NWFermata *)theFermata
{
	int kAbove = 0;
	int index = steps - 1;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    if (index > KEYTABLE_SIZE) index = KEYTABLE_SIZE;
    if (index < 0) index = 0;
    kAbove = keyNoteTable[index];
    kAbove += [theFermata trillInterval];
	return kAbove;
}
/*******************************/
- (BOOL)isPlayableTremoloBeam
{
	if (tremoloBeam && startsTremoloBeam && [CONTROLLER shouldPerformTremoloBeam]) {
		return YES;
	}
	if (endsTremoloBeam && [CONTROLLER shouldPerformTremoloBeam]) {
		return YES;
	}
	return NO;
}
/*******************************/
- (int)omDuration
{
	int omDur = 1024;
	int dots = dotted;
    switch (routineCode) {
        case DOUBLEWHOLENOTE:
            omDur = 8192; break;
        case WHOLENOTE:
            omDur = 4096; break;
        case HALFNOTE:
            omDur = 2048; break;
        case QUARTERNOTE:
            omDur = 1024; break;
        case EIGHTHNOTE:
            omDur = 512; break;
        case SIXTEENNOTE:
            omDur = 256; break;
        case THIRTYNOTE:
            omDur = 128; break;
        case SIXTYNOTE:
            omDur = 64; break;
        case ONETWENTYNOTE:
            omDur = 32; break;
    }
    if (dots == 1) omDur *= 1.5;
    if (dots == 2) omDur *= 1.75;
    return omDur;
}
- (BOOL)hasCustomHead
{
    if (headType >= CUSTOM_HEAD1 && headType <= CUSTOM_HEAD1 + NEW_NUM_CUSTOM_HEADS) return YES;
    return NO;
}

- (void)drawNeumeLedger:(float)xPos :(float)yPos :(float)lineHeight :(float)yBot :(float)yTop
{
    xPos = x1 - (pointSize * 0.1);
    if (yPos <= yBot) {
         [DRAWER PSDrawLedgersDown:xPos : yBot : lineHeight : y1 : pointSize *.667 : [staffAssoc pointSize] : [DRAWER musicFont]];
    }
    else if (yPos >= yTop) {
        [DRAWER PSDrawLedgersUp:xPos : yTop : lineHeight : y1 : pointSize *.667: [staffAssoc pointSize] : [DRAWER musicFont]];
    }
}

- (void)drawNeumeAcc
{
    float xPos = x1 - ((.12 * pointSize) + (accPos*(pointSize / 12)) + NACC_OFF);
    float yPos = y1;
    float pSize = pointSize * .667;
    [DRAWER setMusicFont:pSize];
    if (accBracket) {
        switch (accidental) {
            case DBLSHARP:
                [DRAWER PSBrackDSharp:xPos : yPos : pSize]; break;
            case SHARP:
                 [DRAWER PSBrackSharp:xPos : yPos : pSize]; break;
            case NATURAL:
                 [DRAWER PSBrackNat:xPos : yPos : pSize]; break;
            case FLAT:
                 [DRAWER PSBrackFlat:xPos : yPos : pSize]; break;
            case DBLFLAT:
                 [DRAWER PSBrackDFlat:xPos : yPos : pSize]; break;
             default: ;
        }
    }
    else {
        switch (accidental) {
            case DBLSHARP:
                [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 :xPos + DSHARP_IN : yPos : pSize]; break;
            case SHARP:
                [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPos + SHARP_IN : yPos : pSize]; break;
            case NATURAL:
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : xPos + NAT_FLAT_IN : yPos : pSize]; break;
            case FLAT:
                [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : xPos + NAT_FLAT_IN : yPos : pSize]; break;
            case DBLFLAT:
                [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPos + DFLAT_OFFSET : yPos : pSize]; break;
            default: ;
        }
    }
}

- (void)setTuningValue:(int)v {
    tuningValue = v;
}
- (int)tuningValue { return tuningValue; }

- (int)calcAdjustedPitch:(int)originalKeyNote
{
    if (accidental >= THREEQ_FLAT && accidental <= THREEQ_SHARP) {
        if (accidental == ONEQ_SHARP || accidental == THREEQ_FLAT) originalKeyNote--;
        return (originalKeyNote << 8) + 100;
    }
    else if ((accidental >= TQFLATD || accidental <= TQSHARPU) && [CONTROLLER activity] != SAVING_FILE) {
        if (accidental == TQFLATD) {
            originalKeyNote--;
            return (originalKeyNote << 8) + 50;
        }
        else if (accidental == TQFLATU) {
            originalKeyNote--;
            return (originalKeyNote << 8) + 150;
        }
        else if (accidental == FLATD) {
            originalKeyNote--;
            return (originalKeyNote << 8) + 150;
        }
        else if (accidental == FLATU) {
            return (originalKeyNote << 8) + 50;
        }
        else if (accidental == QFLATD) {
            return (originalKeyNote << 8) + 50;
        }
        else if (accidental == QFLATU) {
            return (originalKeyNote << 8) + 150;
        }
        else if (accidental == NATD) {
            originalKeyNote--;
            return (originalKeyNote << 8) + 150;
        }
        else if (accidental == NATU) {
            return (originalKeyNote << 8) + 50;
        }
        else if (accidental == QSHARPD) {
            originalKeyNote--;
            return (originalKeyNote << 8) + 50;
        }
        else if (accidental == QSHARPU) {
            originalKeyNote--;
            return (originalKeyNote << 8) + 150;
        }
        else if (accidental == SHARPD)
            originalKeyNote--;
            return (originalKeyNote << 8) + 150;
        }
        else if (accidental == SHARPU) {
            return (originalKeyNote << 8) + 50;
        }
        else if (accidental == TQSHARPD) {
            return (originalKeyNote << 8) + 50;
        }
        else if (accidental == TQSHARPU) {
            return (originalKeyNote << 8) + 150;
        }

    else return originalKeyNote;
}
// this is called when we want to highlight notes during playback
/***************************/
- (void)checkTiedSelection:(BOOL)state
{
    if (tiedTo && startsTie) {
        NWNote *next = [self tiedTo];
        while ((next != nil)) {
            [next setIsSelected:state];
            next = next.tiedTo;
        }
    }
}
/***************************/
@end
