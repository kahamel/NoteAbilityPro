/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2004  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
#import "ExtendedData.h"
extern char guidoString[];
extern int flagType;
extern NSArray *gColorArray;
extern int drawingPage;
/*******************************/
#define CONVERTER [[score controller] converter]
#define PREFERENCES [[NSApp delegate] getPreferences]
/*********************************************/
#define WIDENOTEHALFWIDTH (pointSize * .25)
#define WIDENOTEWIDTH (pointSize * .5)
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
/*********************************************/
#define NW_STEM_ADJUST 2
#define MAX_OFFSET (pointSize / 2)
#define NUM_SAL_ACCS 5
#define SAL_ACC_OFF 2
#define TIE_ARRAY_SIZE 16
/*******************************/
#define GLISSOFFSET_X (pointSize / 24 )
#define GLISS_ANGLE_ADJUST (pointSize / 24)
/*******************************/
static	char salPitches[STEPS_PER_OCTAVE] = {'c','d','e','f','g','a','b'};
static	const char* salAccs[NUM_SAL_ACCS] = {"&&","&","","#","##"};
static int guidoFromCode[9] = {1, 1, 2, 4, 8, 16, 32, 64, 128};
static int tieCounter = 0;
static int tieArray[TIE_ARRAY_SIZE] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
/*******************************/
/*******************************/

@implementation NWNote

- (id)init
{
    [super init];
    accidental = NATURAL;
    accPos = ACC_DEF_POS;
    shiftFlag = NEUTRAL;
    tieDirection = UP;
    direction = DOWN;
    forceDirection = BOTH;
    tiedToID = NO_IMAGE;
    glissToID = NO_IMAGE;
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
    relDur = DEF_RELDUR;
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
#ifdef SMART_SLUR
	hasSlur = NO;
	slurObject = nil;
	saveID = 0;
    wasInSlur = nil;
#endif
    return self;
}
/*********************************************/
extern NSRect updateRect;
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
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
    }
}
/*******************************/
- (void)setColor
{
	int chan;
    if (isSelected) [[[NSApp delegate] selectionColour] set];
    else if (isExtendedNote && extendedData) {
		chan = [extendedData getChannel];
		if (gColorArray) [[gColorArray objectAtIndex:((chan - 1) % 8)] set];
			else [[NSColor blueColor] set];
		if (chan == 1 || chan == 4) [self drawExtendedInfo];
	}
	else [imageColor set];
}
/*********************************************/
- (void)setIsSelected:(BOOL)yesOrNo
{
    isSelected = yesOrNo;
	if (!yesOrNo) {
		if (slurObject) [slurObject setIsSelected:yesOrNo];
	}
}
/*********************************************/
- (void)drawExtendedInfo
{
    char bStr[12];
	float xPos, yPos;
	if (isExtendedNote && extendedData) {
		sprintf((char *)bStr, "%d  %d", [extendedData getPitch], [extendedData getVelocity]);
		xPos = x1 - (pointSize * .5);
		yPos = [staffAssoc y1] - (pointSize * .4);
		placeCharAt((char *)bStr, xPos, yPos, [NSFont fontWithName:@"Helvetica" size:pointSize/3.0]);
	}
}
/*********************************************/
- (void)drawDoubleWhole
{
    int bType = [[NSApp delegate] breveType];
    [NSApp setMusicFont:pointSize];
    if (headType)[self drawHead:x1 :y1];
    else {
        if (bType == KEITH_BREVE) {
            placeMusicCharAt(CGDoubleWholeNote,1,  x1 - [self hHeadWidth],y1, pointSize);
         }
        else {
            PSDrawBreve(x1, y1, pointSize);
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self addAccidental];
//    [self drawLedgers];
    [self drawWideLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
    if ([score cPOn]) [self drawCP];
}
/*********************************************/
- (void)drawWhole
{
    [NSApp setMusicFont:pointSize];
    if (headType)[self drawHead:x1 :y1];
    else {
        placeMusicCharAt(CGWholeNote, 1, x1 - [self hHeadWidth],y1, pointSize);
     }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
    if ([score cPOn]) [self drawCP];
}
/*********************************************/
- (void)drawHalf
{
    CGContextRef  cgC = [[NSGraphicsContext currentContext] graphicsPort];
    [NSApp setMusicFont:pointSize];
    if (headType) [self drawHead:x1 :y1];
    else {
        placeMusicCharInContext(cgC, CGHalfHead, 1, x1 - [self hHeadWidth] ,y1, pointSize);
    }
    [self addAccidental];
    [self checkSlash];
    [self drawLedgers];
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
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
    if ([score cPOn]) [self drawCP];
 
}
/*********************************************/
- (void)drawNoteHeadAndStem
{
    float yAdd = (beam && !isFirstNote ? BEAM_ADJUST : 0.0);
    [self drawHead:x1 :y1];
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
}
/*********************************************/
- (void)drawStem:(float)x1Pos :(float)y1Pos :(float)height
{
    if (isBeamed && [beam endNote] == self) {
        if ([[beam startNote] direction] != [[beam endNote] direction]) {
            height += [[beam lastSubBeam] beamHeight] * [[beam lastSubBeam] direction];
        }
    }
    drawRLineWithWidth(x1Pos, y1Pos, 0.0, height, STEMWIDTH);
}
/*********************************************/
- (void)drawHead:(float)xPos :(float)yPos
{
    switch (headType) {
        case NORMAL_HEAD:
            placeMusicCharAt(CGQuarterHead, 1, xPos - [self hHeadWidth], yPos, pointSize);
            break;
        case DIAMOND_HEAD:
              placeMusicCharAt(CGDiamondHead, 1, xPos - DIA_OFF, yPos, pointSize); 
            break;
        case X_HEAD:
            PSXNoteHead(xPos, yPos, pointSize);
            break;
        case SDIAMOND_HEAD:
            if ([NSApp musicFont] == JAZZ_FONT || [NSApp musicFont] == SWING_FONT ) {
                PSCSDiamondHead(xPos - DIA_OFF, yPos, pointSize);
            }
            else placeMusicCharAt(CGSDiamondHead, 1, xPos - DIA_OFF, yPos, pointSize);
            break;
        case ODIAMOND_HEAD:
            placeMusicCharAt(CGODiamondHead, 1, xPos - DIA_OFF, yPos, pointSize);
            break;
        case CIRCLE_HEAD:
            PSFrameOval(xPos-OVAL_OFF, yPos-OVAL_OFF, OVAL_OFF*2, OVAL_OFF*2,CIRCLE_LINE);
            break;
        case TRIANGLE_HEAD:
            if (y1 > y2) PSUpTriangleHead(xPos - NOTEHALFWIDTH, yPos, pointSize);
            else PSDownTriangleHead(xPos + NOTEHALFWIDTH, yPos, pointSize);
            break;
        case ARROW_HEAD:
            if (y1 > y2) PSUpArrowHead(xPos - NOTEHALFWIDTH, yPos, pointSize);
            else PSDownArrowHead(xPos + NOTEHALFWIDTH, yPos, pointSize);
            break;
        case CSDIAMOND_HEAD:
             if (y1 > y2) PSCSDiamondHead(xPos - NOTEHALFWIDTH, yPos, pointSize);
            else PSCSDiamondHead(xPos + NOTEHALFWIDTH, yPos, pointSize);
            break;
        case CDIAMOND_HEAD:
            if (y1 > y2) PSCDiamondHead(xPos - NOTEHALFWIDTH, yPos, pointSize);
            else PSCDiamondHead(xPos + NOTEHALFWIDTH, yPos, pointSize);
            break;
        case CX_HEAD:
            if (y1 > y2) PSXNoteHead(x1 - NOTEHALFWIDTH, yPos, pointSize);
            else PSXNoteHead(x1 + NOTEHALFWIDTH, yPos, pointSize);
            break;
        case INHALE_HEAD:
            if (y1 > y2) PSInhaleHead(x1 - NOTEHALFWIDTH, yPos, pointSize);
            else PSInhaleHead(x1 + NOTEHALFWIDTH, yPos, pointSize);
            break;
        case EXHALE_HEAD:
            if (y1 > y2) PSExhaleHead(x1 - NOTEHALFWIDTH, yPos, pointSize);
            else PSExhaleHead(x1 + NOTEHALFWIDTH, yPos, pointSize);
            break;
       case STRUM_HEAD:
            if (y1 > y2) PSStrum(x1 - NOTEHALFWIDTH, yPos, pointSize);
            else PSStrumD(x1 + NOTEHALFWIDTH, yPos, pointSize);
            break;
       case OSTRUM_HEAD:
            if (y1 > y2) PSStrumOpen(x1 - NOTEHALFWIDTH, yPos, pointSize);
            else PSStrumOpenD(x1 + NOTEHALFWIDTH, yPos, pointSize);
            break;

    }
}
/*********************************************/
- (void)drawQuarter
{
    [NSApp setMusicFont:pointSize];
    [self drawNoteHeadAndStem];
    [self addAccidental];
    if (isFirstNote && beam && stemOn) {
        [beam drawImage];
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self checkSlash];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
    if ([score cPOn]) [self drawCP];
}
/*********************************************/
/*********************************************/
- (void)drawEighth
{
//    int flagType = [NSApp flagType];
    [NSApp setMusicFont:pointSize];
    [self drawNoteHeadAndStem];
    if (stemOn) {
        if (!isBeamed) {
            [NSApp setMusicFont:pointSize];
            if (y1 > y2) {
                if (flagType == BERIO_FLAG)
                    PSBerioFlagBelow(x1 - NOTEHALFWIDTH, y2, pointSize, 1);
               else  placeMusicCharAt(CGEFlagDown, 1, x1 - NOTEHALFWIDTH,y2 + EFLAG_OFFSET, pointSize);
            }
            else {
                if (flagType == BERIO_FLAG)
                    PSBerioFlagAbove(x1 + NOTEHALFWIDTH, y2, pointSize, 1);
                else placeMusicCharAt(CGEFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - EFLAG_OFFSET, pointSize);
             }
        }
        else {
            if (isFirstNote && beam && stemOn){
                [beam drawImage];
            }
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self checkSlash];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
    if ([score cPOn]) [self drawCP];

}
/*********************************************/
- (void)drawSixteenth
{
//    int flagType = [NSApp flagType];
    [NSApp setMusicFont:pointSize];
    [self drawNoteHeadAndStem];
    if (stemOn) {
        if (!isBeamed) {
            [NSApp setMusicFont:pointSize];
            if (y1 > y2) {
                if (flagType == BERIO_FLAG)
                    PSBerioFlagBelow(x1 - NOTEHALFWIDTH, y2, pointSize, 2);
                else placeMusicCharAt(CGSFlagDown, 1, x1 - NOTEHALFWIDTH,y2 + EFLAG_OFFSET, pointSize);
            }
            else {
            	if (flagType == BERIO_FLAG)
                    PSBerioFlagAbove(x1 + NOTEHALFWIDTH, y2, pointSize, 2);
                else placeMusicCharAt(CGSFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - EFLAG_OFFSET, pointSize);
            }
        }
        else {
            if (isFirstNote && beam) {
                [beam drawImage];
            }
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self checkSlash];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
    if ([score cPOn]) [self drawCP];
}
/*********************************************/

/*********************************************/
- (void)drawThirtySecond
{
//	int flagType = [NSApp flagType];
    int wFont = [NSApp getMusicFont:pointSize];
    float yOffset = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG11 : DOWN_EXT_FLAG11);
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0); 
    [self drawNoteHeadAndStem];
    if (stemOn) {
        if (!isBeamed) {
            [NSApp setMusicFont:pointSize];
            if (y1 > y2) {
				if (flagType == BERIO_FLAG)
                    PSBerioFlagBelow(x1 - NOTEHALFWIDTH, y2, pointSize, 3);
                else {
                    placeMusicCharAt(CGSFlagDown, 1, x1 - NOTEHALFWIDTH,y2 + EFLAG_OFFSET, pointSize);
                    placeMusicCharAt(CGExtFlagDown, 1, x1 - NOTEHALFWIDTH, y2 + yOffset, pointSize);
                }
            }
            else {
				if (flagType == BERIO_FLAG)
                    PSBerioFlagAbove(x1 + NOTEHALFWIDTH, y2, pointSize, 3);
                else {
                    placeMusicCharAt(CGSFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - EFLAG_OFFSET, pointSize);
                    placeMusicCharAt(CGExtFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - (UP_EXT_FLAG + yOffsetAbove), pointSize);
                }
            }
        }
        else {
            if (isFirstNote && beam) [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
	if (hasFermata && fermata) [fermata drawImage];
	[self checkSlash];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
    if ([score cPOn]) [self drawCP];
}
/*********************************************/

- (void)drawSixtyFourth
{
//	int flagType = [NSApp flagType];
    int wFont = [NSApp getMusicFont:pointSize];
    float yOffset = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG11 : DOWN_EXT_FLAG11);
    float yOffset2 = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG2 : DOWN_EXT_FLAG2);
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0); 
    [NSApp setMusicFont:pointSize];
    [self drawNoteHeadAndStem];
    [NSApp setMusicFont:pointSize];
    if (stemOn) {
        if (!isBeamed) {
            [NSApp setMusicFont:pointSize];
            if (y1 > y2) {
				if (flagType == BERIO_FLAG)
                    PSBerioFlagBelow(x1 - NOTEHALFWIDTH, y2, pointSize, 4);
                else {
                    placeMusicCharAt(CGSFlagDown, 1, x1 -  NOTEHALFWIDTH,y2 + EFLAG_OFFSET, pointSize);
                    placeMusicCharAt(CGExtFlagDown, 1, x1 - NOTEHALFWIDTH, y2 + yOffset, pointSize);
                    placeMusicCharAt(CGExtFlagDown, 1, x1 - NOTEHALFWIDTH, y2 + yOffset2, pointSize);
                }
            }
            else {
				if (flagType == BERIO_FLAG)
                    PSBerioFlagAbove(x1 + NOTEHALFWIDTH, y2, pointSize, 4);
                else {
                    placeMusicCharAt(CGSFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - EFLAG_OFFSET, pointSize);
                    placeMusicCharAt(CGExtFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - (UP_EXT_FLAG + yOffsetAbove), pointSize);
                    placeMusicCharAt(CGExtFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - (UP_EXT_FLAG2 + yOffsetAbove), pointSize);
                }
            }
        }
        else {
            if (isFirstNote && beam) [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self checkSlash];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
    if ([score cPOn]) [self drawCP];
}
/*********************************************/

- (void)drawOneTwentyEighth
{
//	int flagType = [NSApp flagType];
    int wFont = [NSApp getMusicFont:pointSize];
    float yOffset = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG11 : DOWN_EXT_FLAG11);
    float yOffset2 = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG2 : DOWN_EXT_FLAG2); 
    float yOffset3 = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG33 : DOWN_EXT_FLAG333);
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0); 
	//	float yOffsetBelow = (wFont == PETRUCCI_FONT ?  pointSize * -.45 : 0.0); 
    [self drawNoteHeadAndStem];
    if (stemOn) {
        if (!isBeamed) {
            [NSApp setMusicFont:pointSize];
            if (y1 > y2) {
				if (flagType == BERIO_FLAG)
                    PSBerioFlagBelow(x1 - NOTEHALFWIDTH, y2, pointSize, 5);
                else {
                    placeMusicCharAt(CGSFlagDown, 1, x1 -  NOTEHALFWIDTH,y2 + EFLAG_OFFSET, pointSize);
                    placeMusicCharAt(CGExtFlagDown, 1, x1 - NOTEHALFWIDTH, y2 + yOffset, pointSize);
                    placeMusicCharAt(CGExtFlagDown, 1, x1 - NOTEHALFWIDTH, y2 + yOffset2, pointSize);
                    placeMusicCharAt(CGExtFlagDown, 1, x1 - NOTEHALFWIDTH, y2 + yOffset3, pointSize);
                }
            }
            else {
				if (flagType == BERIO_FLAG)
                    PSBerioFlagAbove(x1 + NOTEHALFWIDTH, y2, pointSize, 5);
                else {
                    placeMusicCharAt(CGSFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - EFLAG_OFFSET, pointSize);
                    placeMusicCharAt(CGExtFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - (UP_EXT_FLAG + yOffsetAbove), pointSize);
                    placeMusicCharAt(CGExtFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - (UP_EXT_FLAG2 + yOffsetAbove), pointSize);
                    placeMusicCharAt(CGExtFlagUp, 1, x1 - NOTEHALFWIDTH,y2 - (UP_EXT_FLAG333 + yOffsetAbove), pointSize);
                }
            }
        }
        else {
            if (isFirstNote && beam) [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    [self checkSlash];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
    if ([score cPOn]) [self drawCP];
}
/*********************************************/
- (void)drawInChord
{
    float xPos;
    [self setColor];
    [NSApp setMusicFont:pointSize];
    if (y2 > y1) {
        if (shiftFlag == RIGHT) xPos = [chord stemPos] + NOTEHALFWIDTH;
        else xPos = [chord stemPos] - [self hHeadWidth];
    }
    else {
        if (shiftFlag == LEFT) xPos = [chord stemPos] - [self hHeadWidth];
        else  xPos = [chord stemPos] + [self hHeadWidth];
    }
    if (routineCode == DOUBLEWHOLENOTE) {
        if (headType) [self drawHead:xPos :y1];
        else {
            if ([[NSApp delegate] breveType] == KEITH_BREVE) {
                placeMusicCharAt(CGDoubleWholeNote, 1, xPos - [self hHeadWidth], y1, pointSize);
            }
            else PSDrawBreve(xPos, y1, pointSize);
        }
    }
    else if (routineCode == WHOLENOTE) {
        if (headType) [self drawHead:xPos :y1];
        else {
            placeMusicCharAt(CGWholeNote, 1, xPos - [self hHeadWidth], y1, pointSize);
         }
    }
    else if (routineCode == HALFNOTE) {
        if (headType) [self drawHead:xPos :y1];
        else {
            placeMusicCharAt(CGHalfHead, 1, xPos - [self hHeadWidth], y1, pointSize);
        }
    }
    else [self drawHead:xPos :y1];
    [self addAccidental];
    [self drawLedgers];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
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
        drawRLineWithWidth(xPos - SLASH_X, y2 - SLASH_Y, len, len, SLASH_LINE_WIDTH);
    }
    else {
        drawRLineWithWidth(xPos - SLASH_X, y2 + SLASH_Y, len, -len, SLASH_LINE_WIDTH);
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
    if (accBracket) [NSApp setMusicFont:pointSize];
    else [NSApp setMusicFont:sPointSize];
    if (accBracket) {
        xPos += FICTA_BRACK;
        switch (accidental) {
            case DBLSHARP:
                PSBrackDSharp(xPos, yPos, pointSize); break;
            case SHARP:
                PSBrackSharp(xPos, yPos, pointSize); break;
            case NATURAL:
                PSBrackNat(xPos, yPos, pointSize); break;
            case FLAT:
                PSBrackFlat(xPos, yPos, pointSize); break;
            case DBLFLAT:
                PSBrackDFlat(xPos, yPos, pointSize); break;
            case THREEQ_SHARP:
                PSBrackTQSharp(xPos, yPos,pointSize); break;
            case ONEQ_SHARP:
                PSBrackQSharp(xPos, yPos,pointSize); break;
            case ONEQ_FLAT:
                PSBrackQFlat(xPos, yPos,pointSize); break;
            case THREEQ_FLAT:
                PSBrackTQFlat(xPos, yPos,pointSize); break;
            default: ;
        }
    }
    else {
        switch (accidental) {
            case DBLSHARP:
                placeMusicCharAt(CGDSharp, 1, xPos + DSHARP_IN, yPos, pointSize); break;
            case SHARP:
                placeMusicCharAt(CGSharp, 1, xPos + SHARP_IN, yPos, pointSize); break;
            case NATURAL:
                placeMusicCharAt(CGNatural, 1, xPos + NAT_FLAT_IN, yPos, pointSize); break;
            case FLAT:
                placeMusicCharAt(CGFlat, 1, xPos + NAT_FLAT_IN, yPos, pointSize); break;
            case DBLFLAT:
                placeMusicCharAt(CGDFlat, 1, xPos + F_DFLAT_OFFSET, yPos, pointSize); break;
            case THREEQ_SHARP:
                PSThreeQuarterSharp(xPos + TQSHARP_IN, yPos, pointSize); break;
            case ONEQ_SHARP:
                PSQuarterSharp(xPos + QSHARP_IN, yPos, pointSize); break;
            case ONEQ_FLAT:
                PSQuarterFlat(xPos + QFLAT_IN, yPos, pointSize); break;
            case THREEQ_FLAT:
                PSThreeQuarterFlat(xPos + TQFLAT_IN, yPos, pointSize); break;
            default: ;
        }
    }
    [NSApp setMusicFont:pointSize];
}
/*******************************/
- (void)drawNormalAcc
{
    float xPos = x1 - NOTEHALFWIDTH - ((accPos*ACC_MULT) + NACC_OFF);
    float yPos = y1;
    [NSApp setMusicFont:pointSize];
    if (shiftFlag == RIGHT) xPos -= (NOTEWIDTH - STEMWIDTH);
    else if (shiftFlag == LEFT) xPos += (NOTEWIDTH - STEMWIDTH);
    if (routineCode == WHOLENOTE || routineCode == GRACEWHOLENOTE ||
        routineCode == DOUBLEWHOLENOTE ||
        routineCode == GRACEDOUBLEWHOLENOTE)
        xPos += WHOLEACC_OFF;
    if (accBracket) {
        switch (accidental) {
            case DBLSHARP:
                PSBrackDSharp(xPos, yPos, pointSize); break;
            case SHARP:
                PSBrackSharp(xPos, yPos, pointSize); break;
            case NATURAL:
                PSBrackNat(xPos, yPos, pointSize); break;
            case FLAT:
                PSBrackFlat(xPos, yPos, pointSize); break;
            case DBLFLAT:
                PSBrackDFlat(xPos, yPos, pointSize); break;
            case THREEQ_SHARP:
                PSBrackTQSharp(xPos, yPos, pointSize); break;
            case ONEQ_SHARP:
                PSBrackQSharp(xPos, yPos, pointSize); break;
            case ONEQ_FLAT:
                PSBrackQFlat(xPos, yPos, pointSize); break;
            case THREEQ_FLAT:
                PSBrackTQFlat(xPos, yPos, pointSize); break;
            default: ;
        }
    }
    else {
        switch (accidental) {
            case DBLSHARP:
                placeMusicCharAt(CGDSharp, 1,xPos + DSHARP_IN, yPos, pointSize); break;
            case SHARP:
                placeMusicCharAt(CGSharp, 1, xPos + SHARP_IN, yPos, pointSize); break;
            case NATURAL:
                placeMusicCharAt(CGNatural, 1, xPos + NAT_FLAT_IN, yPos, pointSize); break;
            case FLAT:
                placeMusicCharAt(CGFlat, 1, xPos + NAT_FLAT_IN, yPos, pointSize); break;
            case DBLFLAT:
                placeMusicCharAt(CGDFlat, 1, xPos + DFLAT_OFFSET, yPos, pointSize); break;
            case THREEQ_SHARP:
                PSThreeQuarterSharp(xPos + TQSHARP_IN, yPos, pointSize); break;
            case ONEQ_SHARP:
                PSQuarterSharp(xPos + QSHARP_IN, yPos, pointSize); break;
            case ONEQ_FLAT:
                PSQuarterFlat(xPos + QFLAT_IN, yPos, pointSize); break;
            case THREEQ_FLAT:
                PSThreeQuarterFlat(xPos + TQFLAT_IN, yPos, pointSize); break;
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
    float dotOffset = [[NSApp delegate] dotPosition:pointSize];
    [NSApp setMusicFont:pointSize];
#ifdef NA_VERSION_3
	if (chord && !manualDot) dotHor = [chord getDotPos:shiftFlag];
	if (chord && !manualDot) dotVert = [self calcDotVertPos];
#endif
    yDot = ([self onLine] ?  y1 + OFFLINE + DOT_CENTRE: y1 + DOT_CENTRE);
    yDot += dotVert * DOT_VERT_MULT;
    xDot = x1 - NOTEHALFWIDTH + dotOffset;
    xDot += dotHor * DOT_HOR_MULT;
    for (i = 0; i < dotted; i++) {
        placeMusicCharAt(CGDot, 1, xDot, yDot, pointSize);
        xDot += DOT_ADD_X;
    }
}
/*******************************/
- (void)drawTie
{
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
	if (chord) {
		x1Pos = [chord getTieStartX];
	}
	else x1Pos = x1;
	if ([score findSystemFromMeasure:measureNum] !=
        [score findSystemFromMeasure:[tiedTo measureNum]]) {
		x2Pos = [[[score spineFromMeasure:measureNum] barline] x1];
        if (dottedTie) PSDrawDottedTie(x1Pos - NOTEHALFWIDTH + tieStartX + addStart,
									   y1 + TIESTART_Y + addY, x2Pos, y1 + TIESTART_Y + addY,
									   pointSize, (float)tieDirection, addHeight, thick);
        else PSDrawTie(x1Pos - NOTEHALFWIDTH + tieStartX + addStart,
					   y1 + TIESTART_Y + addY, x2Pos, y1 + TIESTART_Y + addY,
					   pointSize, (float)tieDirection, addHeight, thick);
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
        if (dottedTie) PSDrawDottedTie(x1Pos - NOTEHALFWIDTH + tieStartX + addStart,
									   y1 + TIESTART_Y + addY,
									   x2Pos - NOTEHALFWIDTH - tieEndX + addEnd,
									   [tiedTo y1] + TIESTART_Y + addY2,
									   pointSize, (float)tieDirection, addHeight, thick);
        else PSDrawTie(x1Pos - NOTEHALFWIDTH + tieStartX + addStart,
					   y1 + TIESTART_Y + addY,
					   x2Pos - NOTEHALFWIDTH - tieEndX + addEnd,
					   [tiedTo y1] + TIESTART_Y + addY2,
					   pointSize, (float)tieDirection, addHeight, thick);
    }
}
/*******************************/
- (void)drawShortTie
{
	float x1Pos = (chord ? [chord getTieEndX] : x1);
	float tieEndX = ([PREFERENCES tieLocation] ? TIEEND_X2 : TIEEND_X);
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    PSDrawTie([[score spineFromMeasure:measureNum] startMeasure],
			  y1 + TIESTART_Y, x1Pos - NOTEHALFWIDTH - tieEndX, y1 + TIESTART_Y,
			  pointSize, (float)tieDirection, addHeight, thick);
}
/*******************************/
- (void)drawShortDottedTie
{
	float x1Pos = (chord ? [chord getTieEndX] : x1);
	float tieEndX = ([PREFERENCES tieLocation] ? TIEEND_X2 : TIEEND_X);
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    PSDrawDottedTie([[score spineFromMeasure:measureNum] startMeasure],
					y1 + TIESTART_Y, x1Pos - NOTEHALFWIDTH - tieEndX, y1 + TIESTART_Y,
					pointSize, (float)tieDirection, addHeight, thick);
}
/*******************************/
static BOOL shouldShiftLedgers(int hType)
{
    if (hType >= TRIANGLE_HEAD) return YES;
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
    if (ledgersOn) {
        if (y1 <= yBot) {
            if (shouldShiftLedgers(headType)) xPos += NOTEHALFWIDTH;
            PSDrawLedgersDown(xPos, yBot, lineHeight, y1, pointSize, [staffAssoc pointSize]);
        }
        else if (y1 >= yTop) {
            if (shouldShiftLedgers(headType)) xPos -= NOTEHALFWIDTH;
             PSDrawLedgersUp(xPos, yTop, lineHeight, y1, pointSize, [staffAssoc pointSize]);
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
        if (y1 <= yBot) {
            if (shouldShiftLedgers(headType)) xPos += WIDENOTEHALFWIDTH;
            PSDrawWideLedgersDown(xPos, yBot, lineHeight, y1, pointSize, [staffAssoc pointSize]);
        }
        else if (y1 >= yTop) {
            if (shouldShiftLedgers(headType)) xPos -= WIDENOTEHALFWIDTH;
			PSDrawWideLedgersUp(xPos, yTop, lineHeight, y1, pointSize, [staffAssoc pointSize]);
        }
    }
    if (noteBracket) [self drawNoteBracket];
}

/*******************************/
- (void)drawNoteBracket
{
    float xStart = x1 - (pointSize * .25);
    float xEnd = x1 + (pointSize * .25);
    float yStart = y1 - (pointSize * .25);
    xStart = xStart - ((accOn && !isFicta) ? ACC_ERASE : BRACKET_OFF);
    if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT)
	[[NSFont fontWithName:@"Scriabin6" size:pointSize] set];   
    placeMusicCharAt(CGBrackStart,1, xStart, yStart, pointSize);
    placeMusicCharAt(CGBrackEnd, 1, xEnd, yStart, pointSize);
 }
/*******************************/
- (void)addLedger:(float)xPos:(float)yPos
{
    placeMusicCharAt(CGLedger, 1, xPos - (pointSize / 10), yPos, pointSize); // no longer used...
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
        if (direction == UP) yPos = y2 - (TREM_STEP * (1 + tremOffset));
        else yPos = y2 + (TREM_STEP * (1 + tremOffset));
    }
    if (routineCode == WHOLENOTE || routineCode == GRACEWHOLENOTE ||
        routineCode == DOUBLEWHOLENOTE || routineCode == GRACEDOUBLEWHOLENOTE) {
        xPos = x1;
    }
	if (!stemOn) xPos = x1;
    PSDrawTrem(xPos, yPos, pointSize, tremolo);
}
/*******************************/
- (void)calcTremoloFrom:(int)maxTrem
{
    if (maxTrem > 4) {
        tremolo = maxTrem;
        if (routineCode < EIGHTHNOTE) {
            if (direction == UP) tremOffset = 1;
            else tremOffset = 1;
        }
        else tremOffset = 0;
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
    if (tiedTo) theRect = NSUnionRect(theRect, [self getTieEraseRect]);
    if (glissTo) theRect = NSUnionRect(theRect, [self getGlissToEraseRect]);
    if (glissFrom) theRect = NSUnionRect(theRect, [self getGlissFromEraseRect]);
    return NSInsetRect(theRect, -4.0, -4.0);
}
/*******************************/
- (NSRect)getTieEraseRect
{
    float nextPos;
    NSRect theRect;
    if (tiedTo) {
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
- (float)slurBottom
{
    if (chord) return [chord slurBottom];
    else {
        if (hasArticulation && ![articulation isAbove]) return [articulation y1];
		if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE) return y1;
        else if (direction == UP) return y1;
        else return y2;
    }
}
/*******************************/
- (float)slurTop
{
    if (chord) return [chord slurTop];
    else {
        if (hasArticulation && [articulation isAbove]) return [articulation y1];
		if (routineCode == WHOLENOTE || routineCode == DOUBLEWHOLENOTE) return y1;
        else if (direction == UP) return y2;
        else return y1;
    }
}
/*******************************/
- (float)hHeadWidth
{
    if (y2 > y1) {
        if (headType != NORMAL_HEAD) return NOTEHALFWIDTH;
        else {
            if (routineCode == DOUBLEWHOLENOTE) return WHOLENOTEHALFWIDTH;
            else if (routineCode == WHOLENOTE) return WHOLENOTEHALFWIDTH;
            else {
                if ([NSApp musicFont] == ENGRAVER_FONT) return ENG_NOTEHALFWIDTH;
                if ([NSApp musicFont] == OPUS_FONT || [NSApp musicFont] == INKPEN_FONT) return OPUS_NOTEHALFWIDTH;
            	else return NOTEHALFWIDTH;
            }
        }
    }
    else {
        if (headType != NORMAL_HEAD) return NOTEHALFWIDTH;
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
    int wFont = [NSApp musicFont];
    if (y2 > y1) {
        if (headType != NORMAL_HEAD) return x1 + NOTEHALFWIDTH;
        else {
            if (routineCode == DOUBLEWHOLENOTE) return x1 + WHOLENOTEHALFWIDTH;
            else if (routineCode == WHOLENOTE) return x1 + WHOLENOTEHALFWIDTH;
            else {
                if (wFont == ENGRAVER_FONT) return x1 + ENG_NOTEHALFWIDTH;
                else if (wFont == OPUS_FONT || wFont == INKPEN_FONT) return x1 + OPUS_NOTEHALFWIDTH;
            	else return x1 + NOTEHALFWIDTH;
            }
        }
    }
    else {
        if (headType != NORMAL_HEAD) return x1 - NOTEHALFWIDTH;
        else {
            if (routineCode == DOUBLEWHOLENOTE) return x1 - WHOLENOTEHALFWIDTH;
            else if (routineCode == WHOLENOTE) return x1 - WHOLENOTEHALFWIDTH;
            else return x1 - NOTEHALFWIDTH;
        }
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
- (int)pitchFromAccidental
{
    if (accidental < 3) return accidental;
    else if (accidental == 4 || accidental == 5) return -1;
    else if (accidental == 6 || accidental == 7) return 1;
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
- (int)applyKeySig:(int)index:(int)keySig
{
    return keySigTable[((keySig+FLAT_KEYS)*STEPS_PER_OCTAVE)+
        (index % STEPS_PER_OCTAVE)];
}
/*******************************/
- (void)calcAcc
{
    [self calcAccidental:[[[score mInfoList] objectAtIndex:measureNum]
                keySigOn:[staffAssoc gStaffNum]]];
}
/*******************************/
- (int)getKeySigAccidental
{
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
//        fprintf(stderr, "returned with %d\n", checkAccForce);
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
    float length = [[NSApp delegate] defaultStemLength] * [staffAssoc staffSpace]; //was DEFAULT_STEM;
    if (routineCode == THIRTYNOTE) length += [staffAssoc staffSpace];
    if (routineCode == SIXTYNOTE) length += ([staffAssoc staffSpace] * 2);
    if (routineCode == ONETWENTYNOTE) length += ([staffAssoc staffSpace] * 3);
    return length;
}
/*******************************/
- (int)minimumSteps
{	
    int mSteps = (int)[[NSApp delegate] defaultStemLength];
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
#ifdef NA_VERSION_2
    if (![[NSApp delegate] howardLock]) [self adjustStem];
#else
    if (![score howardLock]) [self adjustStem];
#endif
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
    if (chord) [chord sety2:pos.y];
    else [self sety2: pos.y];
    if (beam) [beam adjustBeam:self :prevY];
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
        lastSteps = steps;
    }
}
/*******************************/
- (void)checkOtherAccidentals
{
    NSEnumerator *enum1;
    id image;
    if ([[NSApp delegate] accidentalRule] == CLASSIC_ACC_RULE) {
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
    [self getExtendedEraseRect];
}
/*******************************/
/*
	This is called after the Note has been moved - recount the step, and
	if it really has been moved recalc the accidental.  Also, if the note
	is part of a chord, then adjust all the notes in the chord to the
	Xoffset position of this note
 */
/*******************************/
- (void)calcOffsets
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    float xPos = (chord ? [chord x1] : x1);
    xOffset = xPos - ([spine getBeatPos:beatPos] + [staffAssoc x1]);
    if (chord) {
        [chord offsetAllNotesTo:xOffset];
        if (selectedCP != SELECT_SECOND) {
#ifdef NA_VERSION_2
			if (![[NSApp delegate] howardLock]) {
#else
            if (![score howardLock]) {
#endif
                if (!isBeamed) [chord setDefaultStem];
                else [beam resetStems];
            }
        }
    }
}
/*******************************/
- (void)afterMove
{
    [self countSteps];
	if ([self gotFirstCP] && steps != lastSteps) {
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
    if ([[theChord noteList] count]) {
        velocity = [[theChord mainNote] velocity];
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
- (void)removeTuplet
{
    if (tupletImage) {
        [tupletImage removeTuplet];
    }
    tuplet = 1;
    inTimeOf = 1;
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
- (void)recalcDuration
{
    noteDuration = durRound(durTable[routineCode-DOUBLEWHOLENOTE]
                        * tuplet / inTimeOf) * multForDots(dotted);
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
        [self setNoteVelocity:[[NSApp delegate] currentVel]];
        [self setRelDuration:DEF_RELDUR];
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
    return [self fullDuration] * relDur;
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
    pointSize = [theImage pointSize];
    clef = [theImage clef];
    direction = [theImage direction];
    tieDirection = [theImage tieDirection];
    tuplet = [theImage tuplet];
    inTimeOf = [theImage inTimeOf];
    tupletImage = [theImage tupletImage];
    drawsTuplet = [theImage drawsTuplet];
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
    tieYOffset = [theImage tieYOffset2];
    tieStartXOffset = [theImage tieStartXOffset];
    tieEndXOffset = [theImage tieEndXOffset];
    stemOn = [theImage stemOn];
    isMuted = [theImage isMuted];
    velocity = [theImage velocity];
    relDur = [theImage relDur];
    isFicta = [theImage isFicta];
    transInterval = [theImage transInterval];
    dottedTie = [theImage dottedTie];
    if (beam) [beam replaceNote:theImage with:self];
    if (tupletImage) [tupletImage replaceNote:theImage with:self];
    [theImage setBeam:nil];
    [theImage setTupletImage:nil];
#ifdef SMART_SLUR
	hasSlur = [theImage hasSlur];
	slurObject = [theImage slurObject];
	saveID = [theImage saveID];
#endif	
    [theImage removeArticulation];
	isExtendedNote = [theImage isExtendedNote];
	if (isExtendedNote) extendedData = [theImage getExtendedData];
	manualDot = [theImage manualDot];
}
/**************************************/
-(int) calcNWAcc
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
- (void)writeNWInChord	/* REMOVE THE STEM AND FLAG */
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
            writeNWDWhole(x1Pos,y1Pos,y1Pos,dot, aType, aPos, sNum); break;
        case WHOLENOTE:
            writeNWWhole(x1Pos,y1Pos,y1Pos,dot, aType, aPos, sNum); break;
        case HALFNOTE:
            writeNWHalf(x1Pos,y1Pos,y1Pos,dot, aType, aPos, sNum); break;
        default:
            writeNWQuarter(x1Pos,y1Pos,y1Pos,dot, aType, aPos, sNum, wasValue);
    }
}
/**************************************/
- (void)writeNWImage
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
    if (drawsTuplet && tupletImage) [tupletImage writeNWImage];
    if (isBeamed) {
        if (y1Pos > y2Pos) y2Pos += NW_STEM_ADJUST;
        writeNWQuarter(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, wasValue);
        if (isFirstNote && beam) [beam writeNWImage];
    }
    else {
        switch (routineCode) {
            case DOUBLEWHOLENOTE:
                writeNWDWhole(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum); break;
            case WHOLENOTE:
                writeNWWhole(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum); break;
            case HALFNOTE:
                writeNWHalf(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum); break;
            case QUARTERNOTE:
                writeNWQuarter(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum,
                               WasQuarter); break;
            case EIGHTHNOTE:
                writeNWEighth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum); break;
            case SIXTEENNOTE:
                writeNWSixteenth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum);
                break;
            case THIRTYNOTE:
                writeNWThirtySecond(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum);
                break;
            case SIXTYNOTE:
                writeNWSixtyFourth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum);
                break;
        }
    }
    if (startsTie && (tiedTo != nil)) {
        [self nWTie];
    }
    if (endsTie && (beatPos == 0.0) &&
        [[score page] firstInSystem:measureNum]) {
        [self nWShortTie];
    }
    if (hasArticulation && articulation) [articulation writeNWImage];
}
/*******************************/
- (void)nWTie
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
               tieDirection);
}
/*******************************/
- (void)nWShortTie
{
    int x1Pos = nWXCoord((int)([[score spineFromMeasure:measureNum]
        startMeasure]));
    int y1Pos = [CONVERTER nWYCoord:(int)(y1 + TIESTART_Y)];
    int x2Pos = nWXCoord((int)(x1 - NOTEHALFWIDTH - TIEEND_X));
    writeNWTie((short)x1Pos,(short)y1Pos,(short)x2Pos,
               tieDirection);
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
    if (articulation && hasArticulation) {
        [articulation setNAScore:theScore];
        [articulation setNoteAssocNoEffect:self];
    }
    if (fermata && hasFermata) {
        [fermata setNAScore:theScore];
        [fermata setNoteAssoc:self];
    }
//    [self getExtendedEraseRect]; // added APR 7/02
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
- (void)buildQList:(NSMutableString *)stream
{
    float sTempo = ([[score controller] useScoreTempo] ?
                    [score scoreTempo] : SECONDS);
    float fSec = (noteDuration * (SECONDS / sTempo));
    int mSec = (int)(fSec * MSEC);
    int vel = DEFAULT_VELOCITY;
    if ([[[score controller] qlistTimeOutlet] selectedTag] == QTIME_MSEC) {
        sprintf((char *)guidoString, "note %d %d %d %d",keyNote,vel,voiceNum + 1,mSec);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    else {
        sprintf((char *)guidoString, "note %d %d %d %f",keyNote,vel,voiceNum + 1,fSec);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (void)buildExplode:(NSMutableString *)stream
{
    float sTempo = ([[score controller] useScoreTempo] ? [score scoreTempo] : SECONDS);
    int mSec = (int)((noteDuration * (SECONDS / sTempo)) * MSEC);
    int vel = DEFAULT_VELOCITY;
    sprintf((char *)guidoString, "%d %d %d %d 1 0 0",keyNote,vel,mSec,voiceNum + 1);
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    int activity = [[NSApp delegate] activity];
    id saveArtic = articulation;
    id saveFermata = fermata;
    BOOL saveHasF = hasFermata;
    BOOL saveHas = hasArticulation;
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
        }
    }
    tiedToID = ((startsTie && tiedTo) ? [tiedTo imageID] : NO_IMAGE);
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

    articulation = saveArtic;
    hasArticulation = saveHas;
    fermata = saveFermata;
    hasFermata = saveHasF;
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [[NSApp delegate] activity];
    int rVersion = [[NSApp delegate] readVersion];
    [super initWithCoder:aDecoder];
    [aDecoder decodeValuesOfObjCTypes:"ccccccccc",&accOn,&isBeamed,&isFirstNote,&startsTie,
        &endsTie,&drawsTuplet,&hasArticulation,&accForce,&hasSlash];
    [aDecoder decodeValuesOfObjCTypes:"iiiiiiiii",&clef,&direction,&keyNote,&accidental,
        &accPos,&tuplet,&tiedToID,&tremolo,&tremOffset];
    [aDecoder decodeValuesOfObjCTypes:"iiiiiiiif",&inTimeOf,&shiftFlag,&dotted,&tieDirection,
        &forceDirection,&headType,&dotHor,&dotVert,&noteDuration];
    if (hasArticulation) articulation = [[aDecoder decodeObject] retain];
    if (isBeamed && isFirstNote) beam = [[aDecoder decodeObject] retain];
    if (drawsTuplet) tupletImage = [[aDecoder decodeObject] retain];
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
        isMuted = NO; velocity = DEF_VEL; relDur = DEF_RELDUR;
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
            fermata = [[aDecoder decodeObject] retain];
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
		if (isExtendedNote) extendedData = [[aDecoder decodeObject] retain];
	}
	if (activity == OPENING_FILE && rVersion < 216) manualDot = NO;
	else [aDecoder decodeValueOfObjCType:"c" at:&manualDot];
	if (activity == OPENING_FILE && rVersion < 238) saveID = 0;	
	else [aDecoder decodeValueOfObjCType:"i" at:&saveID];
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
    }
    lastSteps = steps;
    return self;
}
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
		extendedData = [[ExtendedData allocWithZone:[self zone]] init];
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
		extendedData = [[ExtendedData allocWithZone:[self zone]] init];
		isExtendedNote = YES;
	}
	data = [extendedData extendedNoteData];
	data->pitch = keyNote;
	data->velocity = velocity;
	data->channel = ((voiceNum / [score voicesPerStaff]) % 16) + 1;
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
		[extendedData release];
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
    [newObj setNoteVelocity:velocity];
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
//		[newObj setExtendedData:[extendedData copyWithZone:[self zone]]];
		[newObj setExtendedData:extendedData];   // NOT SURE ABOUT THIS --- WE HAVE DUPLICATED POINTERS
	}
	else extendedData = nil;
	[newObj setManualDot:manualDot];
#ifdef SMART_SLUR
	[newObj setHasSlur:hasSlur];
	[newObj passSlur:slurObject];  // NOT SURE ABOUT THIS.....
    [newObj setWasInSlur:wasInSlur];

#endif	
	
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNote *newObj = [[NWNote allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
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
- (void)buildGuido:(NSMutableString *)stream
{
    float startDist, endDist;
    register int i;
    id lastNote;
    int gLevel = [[score controller] guidoLevel];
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
        if ([beam checkEndsBeamGroup:self]) {
            sprintf((char *)guidoString,") ");
            [stream appendFormat:@"%s", (char *)guidoString];
        }
        if ([self isLastNote]) {
            sprintf((char *)guidoString, ")\n");
            [stream appendFormat:@"%s", (char *)guidoString];
        }
    }
}
/*******************************/
- (void)calcGuidoDuration:(int *)num :(int *)denom
{
    *num = (routineCode == DOUBLEWHOLENOTE ? 2 : 1);
    if (routineCode < CHORD) {
        *denom = guidoFromCode[routineCode - DOUBLEWHOLENOTE];
        if (tuplet != 1 || inTimeOf != 1) {
            *num *= inTimeOf;
            *denom *= tuplet;
            reduceGuidoDur(num, denom);
        }
    }
}
/*******************************/
- (void)buildSal:(NSMutableString *)stream
{
    char pChar;
    char dotChar[4] = {0,0,0,0};
//    char combinedPitch[12];
    int i, num, denom;
    int index = steps;
    int oct;
    int acc = [self accFromKeyNum] + SAL_ACC_OFF;
    if (acc >= NUM_SAL_ACCS) acc = SAL_ACC_OFF;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    oct = index / STEPS_PER_OCTAVE;
    for (i = 0; i < dotted; i++) dotChar[i] = '.';
    [self calcGuidoDuration:&num :&denom];
    pChar = salPitches[index % STEPS_PER_OCTAVE];
    if ([[NSApp delegate] gdShouldUseCR]) {
        sprintf((char *)guidoString,"%c%s%d\t*\t%d\t/\t%d%s\n", pChar, salAccs[acc], oct-4,num,denom,(char *)dotChar);
//        sprintf((char *)combinedPitch, "%c%s", pChar, salAccs[acc]);
//        [[[NSApp delegate] guidoProcessor] addGuidoData:(char *)combinedPitch :(int)oct-4 :(int)num :(int)denom :(char *)dotChar];
    }
    else {
        sprintf((char *)guidoString,"%c%s%d*%d/%d%s ", pChar, salAccs[acc],
            oct-4,num,denom,(char *)dotChar);
    }
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)preRelease
{
#ifdef DEBUG_NA
	NSLog(@"PreRelease NWNote\n");
#endif
    if (hasArticulation && articulation) [articulation preRelease];
    if (hasArticulation && fermata) [fermata preRelease];
    if (beam && isFirstNote) [beam preRelease];
    if (drawsTuplet && tupletImage) [tupletImage preRelease];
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
		endsTie = NO;
		glissTo = nil;
    }
	[score checkUnderscoreFrom:self];
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNote\n");
#endif
    { 
		[super dealloc]; 
		return; 
	};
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
    float xStart, yStart, xEnd, yEnd, totalDur, partialDur, endSteps;
    int stepDif;
    System *system;
    MSpine *mSpine;
    Editor *editor = [[score controller] editor];
    if (glissTo && startsGliss) {
        xStart = x1 + NOTEHALFWIDTH + GLISSOFFSET_X + (ACC_MULT * glissStartOffset);
        yStart = y1;
        xEnd = [glissTo accStartX] - (ACC_MULT * [glissTo glissEndOffset]);
        yEnd = [glissTo y1];
        if (dotted)  xStart += (DOT_ADD_X * dotted);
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
            yEnd = [staffAssoc y1] + (endSteps * [staffAssoc staffSpace]);
            if (yStart > yEnd) yStart -= GLISS_ANGLE_ADJUST;
            else if (yStart < yEnd) yStart += GLISS_ANGLE_ADJUST;
            PSGlissNote(glissType, xStart, yStart, xEnd, yEnd, pointSize);
            if ([score findPageOfMeasure:[glissTo measureNum]] ==
                [score findPageOfMeasure:measureNum]) {
                [glissTo drawShortGliss:endSteps];
            }
        }
        else {
            if (yStart > yEnd) {
                yStart -= GLISS_ANGLE_ADJUST;
                yEnd += GLISS_ANGLE_ADJUST;
            }
            else if (yStart < yEnd) {
                yStart += GLISS_ANGLE_ADJUST;
                yEnd -= GLISS_ANGLE_ADJUST;
            }
            PSGlissNote(glissType, xStart, yStart, xEnd, yEnd, pointSize);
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
    PSGlissNote([glissFrom glissType], xStart, yStart, xEnd, yEnd, pointSize);
}
/*********************************************/
/*********************************************/
- (float)accStartX
{
    if (accOn) return x1 - NOTEHALFWIDTH - ((accPos*ACC_MULT) + NACC_OFF);
    else return x1 - (NOTEHALFWIDTH + GLISSOFFSET_X);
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
    if (hasFermata && fermata) [self freeFermata];
    if (chord) [chord addFermata:ferm];
    else {
        fermata = ferm;
        hasFermata = YES;
        [fermata setNoteAssoc:self];
    }
}
/*********************************************/
- (void)addFermataSoft:(id)ferm
{
    if (hasFermata && fermata) [self removeFermata];
    if (chord) [chord addFermata:ferm];
    else {
        fermata = ferm;
        hasFermata = YES;
        [fermata setNoteAssoc:self];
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
	NWGraceNote *newNote = [[NWGraceNote allocWithZone:[self zone]] init];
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
	NWNote *newNote = [[NWNote allocWithZone:[self zone]] init];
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

@end
