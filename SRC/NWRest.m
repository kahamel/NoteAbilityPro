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
#import "restDefs.h"
extern char guidoString[];
//static char qRest[2] = {180,0};	// DP2 was 165
//static char xRest[2] = {108,0};
//static char oRest[2] = {47,0};
//static char sRest[2] = {64,0};
//static char tRest[2] = {168,0}; //DP2 was 174
//static char eRest[2] = {'a',0};
/*******************************/

#define STEMWIDTH (.02  * pointSize)
/*******************************/

@implementation NWRest

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        dotted = 0;
        isBeamed = NO;
        isFirstNote = NO;
        direction = DOWN;
        numCP = 2;
        wasInBeam = nil;
        stemOn = NO;
        forceDirection = BOTH;
        hasFermata = NO;
        fermata = nil;
        isHidden = NO;
        hasAntescofoData = NO;
        antescofoData = nil;
        drawsTuplet2 = NO;
        tupletImage2 = nil;
        tuplet2 = 1;
        inTimeOf2 = 1;
        fivosID = 0;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        switch (routineCode) {
            case DOUBLEWHOLEREST: [self drawDoubleWhole]; break;
            case WHOLEREST: [self drawWhole]; break;
            case HALFREST: [self drawHalf]; break;
            case QUARTERREST: [self drawQuarter]; break;
            case EIGHTHREST: [self drawEighth]; break;
            case SIXTEENREST: [self drawSixteenth]; break;
            case THIRTYREST: [self drawThirtySecond]; break;
            case SIXTYREST: [self drawSixtyFourth]; break;
            case ONETWENTYREST: [self drawOneTwentyEighth]; break;
            case FOURBEATREST: [self drawFourBeat]; break;
        }
    }
}
/*******************************/
- (void)drawDoubleWhole
{
	if (!isHidden) {
        int wFont = [DRAWER musicFont];
        [DRAWER setMusicFont:pointSize];
        if (wFont == OPUS_FONT || wFont == INKPEN_FONT) [DRAWER setScriabin:pointSize];
        else  [DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_DOUBLEWHOLEREST : 2  :x1 - WR_SHIFTX :y1 : pointSize];    // needs slight adjustment for Petrucci
        [self drawDot];
        [self addWLine];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawFourBeat
{
	if (!isHidden) {
		[DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_WHOLEREST : 1 : x1 - WR_SHIFTX :y1 : pointSize];
		[self drawDot];
		[self addWLine];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawWhole
{
	if (!isHidden) {
		[DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_WHOLEREST : 1 : x1 - WR_SHIFTX :y1 : pointSize];
		[self drawDot];
		[self addWLine];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawHalf
{
	if (!isHidden) {
		[DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_WHOLEREST : 1 : x1- HR_SHIFTX : y1 + HR_YOFFSET : pointSize];
		[self drawDot];
		[self addLine];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawQuarter
{
	if (!isHidden) {
		[DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_QUARTERREST : 1 : x1 - QR_SHIFTX : y1 : pointSize];
		[self drawDot];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawEighth
{
	if (!isHidden) {
		[DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_EIGHTHREST : 1 : x1 - ER_SHIFTX :y1 + ER_YOFFSET : pointSize];
		[self drawDot];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
//char charPetrucciRS[2] = {'Å', 0};
- (void)drawSixteenth
{
	if (!isHidden) {
		[DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_SIXTEENREST : 1 :  x1 - SR_SHIFTX :y1 + SR_YOFFSET : pointSize];
		[self drawDot];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawThirtySecond
{
	if (!isHidden) {
		[DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_THIRTYREST : 1 : x1 - TR_SHIFTX : y1 + TR_YOFFSET : pointSize];
		[self drawDot];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawSixtyFourth
{
	if (!isHidden) {
		[DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_SIXTYREST : 1 : x1 - SFR_SHIFTX : y1 + SFR_YOFFSET : pointSize];
		[self drawDot];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawOneTwentyEighth
{
	if (!isHidden) {
		[DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_128REST : 1 :  x1 - OTR_SHIFTX : y1 + OTR_YOFFSET : pointSize];
		[self drawDot];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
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
- (void)recalcDuration
{
    noteDuration = durRound(durTable[routineCode-DOUBLEWHOLEREST]
		* ((float)inTimeOf / (float)tuplet) * ((float)inTimeOf2 / (float)tuplet2) * multForDots(dotted));
}
/*******************************/
- (void)setRhythm:(int)newRhythm
{
    routineCode = newRhythm + WHOLEREST;
    [self recalcDuration];
}
/*******************************/
- (void)drawDot
{
    int i;
    float xDot,yDot;
    if (dotted) {
//        yDot = (routineCode == FOURBEATREST || routineCode == WHOLEREST  ?
//                y1 + OFFLINE2 + DOT_CENTRE: y1 + OFFLINE2 + DOT_CENTRE);
        yDot = y1 + OFFLINE2 + DOT_CENTRE;
        xDot = x1 + (routineCode == HALFREST ||
                     routineCode == FOURBEATREST ? HRDOT_OFFSET : QRDOT_OFFSET);
        for (i = 0; i < dotted; i++) {
            [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : xDot : yDot : pointSize];
            xDot += RDOT_ADD_X;
        }
    }
}
/*******************************/
- (void)toggleStems
{
    stemOn = (stemOn == NO ? YES : NO);
}
/*******************************/
- (void)setStemOn:(BOOL)yesOrNo
{
	stemOn = yesOrNo;
}
/*******************************/
/* if there is a beam and the notes are set to have stems draw stems to the beam.
*/
//THESE ARE HEIGHT, SO USE pointSize... should probably be [staffAssoc pointSize]

#define ALL_STEMS (.6 * pointSize)
#define ER_STEM (.4 * pointSize)
#define QR_STEM (.5 * pointSize)
#define HR_STEM (.25 * pointSize)
#define SR_STEM (.5 * pointSize)
#define TR_STEM (.5 * pointSize)
#define XR_STEM (.75 * pointSize)
#define BEAM_DISTANCE (pointSize * .25)

enum { FIXED_TO_BEAM, FIXED_TO_REST };


static float restStemAdjust[5] = {-0.1, 0.0, 0.1, 0.2, 0.3};
- (void)drawStem
{
	int restStemType = 0;
	int restStemLength = 1;
    int dir = (y2 > y1 ? 1 : -1);
    float bDistance = ER_STEM * dir;
	int numBeams = 1;
	float yOff = ALL_STEMS;
	if (isBeamed) {
		restStemType = [PREFS restStemType];
		restStemLength = [PREFS restStemLength];
		if (restStemType == FIXED_TO_BEAM) {
			numBeams = [beam findMaxBeamsAround:self];
			bDistance = ([NSApp beamSpacing] * [beam pointSize]  * numBeams) + (restStemAdjust[restStemLength % 5] * pointSize);
            [DRAWER drawLineWithWidth:x1 : y2 : x1 : y2-(bDistance * dir) : STEMWIDTH];
		}
		else {
			switch(routineCode) {
				case DOUBLEWHOLEREST:
				case WHOLEREST:
				case FOURBEATREST:
				case HALFREST:  yOff = HR_STEM; break;
				case QUARTERREST:  yOff = QR_STEM; break;
				case EIGHTHREST:  yOff = ER_STEM; break;
				case SIXTEENREST:  yOff = SR_STEM; break;
				case THIRTYREST:  yOff =TR_STEM; break;
				case ONETWENTYREST:
				case SIXTYREST:  yOff =TR_STEM; break;
				default: yOff = ALL_STEMS; break;		
			}
            [DRAWER drawLineWithWidth:x1 : y2 : x1 : y1+(yOff * dir) : STEMWIDTH];
		}
	}
    else [DRAWER drawLineWithWidth:x1 : y1+bDistance : x1 : y2 : STEMWIDTH];
}

/*******************************/
- (void)addLine
{
    float xPos;
    if (steps > 8 || steps < 0) {
        xPos = x1 - HR_SHIFTX + HR_LINEOFFSET;
        [DRAWER drawLineWithWidth:xPos : y1 : xPos + HR_LINELENGTH : y1 : HR_LINEWIDTH];
    }
}
/*******************************/
- (void)addWLine
{
    float xPos;
    if (steps > 6 || steps < -2) {
        xPos = x1 - WR_SHIFTX + HR_LINEOFFSET;
        [DRAWER drawLineWithWidth:xPos : y1 + SPACE_OFFSET : xPos + HR_LINELENGTH : y1 + SPACE_OFFSET : HR_LINEWIDTH];
    }
}
/*******************************/
- (NSRect)getImageRect
{
    NSRect theRect;
    switch (routineCode) {
        case DOUBLEWHOLEREST:
            theRect = NSMakeRect(x1 - WR_XOFFSET, y1 -
                                 WR_YOFFSET, WR_WIDTH, WR_HEIGHT);
            break;
        case WHOLEREST:
            theRect = NSMakeRect(x1 - WR_XOFFSET, y1 -
                                 WR_YOFFSET, WR_WIDTH, WR_HEIGHT);
            break;
        case HALFREST:
            theRect = NSMakeRect(x1 - HR_XOFFSET, y1 -
                                 HR_YOFFSET, HR_WIDTH, HR_HEIGHT);
            break;
        case QUARTERREST:
            theRect = NSMakeRect(x1 - QR_XOFFSET, y1 -
                                 QR_YOFFSET, QR_WIDTH, QR_HEIGHT);
            break;
        case EIGHTHREST:
            theRect = NSMakeRect(x1 - ER_XOFFSET, y1 -
                                 ER_YOFFSET, ER_WIDTH, ER_HEIGHT);
            break;
        case SIXTEENREST:
            theRect = NSMakeRect(x1 - SR_XOFFSET, y1 -
                                 SR_YOFFSET, SR_WIDTH, SR_HEIGHT);
            break;
        case THIRTYREST:
            theRect = NSMakeRect(x1 - TR_XOFFSET, y1 -
                                 TR_YOFFSET, TR_WIDTH, TR_HEIGHT);
            break;
        case SIXTYREST:
            theRect = NSMakeRect(x1 - SFR_XOFFSET, y1 -
                                 SFR_YOFFSET, SFR_WIDTH, SFR_HEIGHT);
            break;
        case ONETWENTYREST:
            theRect = NSMakeRect(x1 - OTR_XOFFSET, y1 -
                                 OTR_YOFFSET, OTR_WIDTH, OTR_HEIGHT);
            break;
        case FOURBEATREST:
            theRect = NSMakeRect(x1 - WR_XOFFSET, y1 -
                                 WR_YOFFSET, WR_WIDTH, WR_HEIGHT);
            break;
        default:
            theRect = NSMakeRect(0,0,0,0);
    }
    return theRect;
}
/*******************************/
- (NSRect)getExtendedEraseRect
{
    if (isBeamed && beam) imageBounds = [beam getGroupEraseRect];
    else imageBounds = [self getEraseRect];
    return imageBounds;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1 - (pointSize * .25), y1 - (pointSize * .5),
                                pointSize * .75, pointSize);
    if (tupletImage) theRect = NSUnionRect(theRect, [tupletImage getEraseRect]);
    if (tupletImage2) theRect = NSUnionRect(theRect, [tupletImage2 getEraseRect]);
    if (fermata && hasFermata) theRect = NSUnionRect(theRect, [fermata getEraseRect]);
	
    return theRect;
}
/*******************************/
- (float)accidentalWidth
{    
	return 0.0;
}

/*******************************/
- (float)noteWidth
{
    switch (routineCode) {
        case DOUBLEWHOLEREST: return WR_WIDTH;
        case WHOLEREST: return WR_WIDTH;
        case HALFREST: return HR_WIDTH;
        case QUARTERREST: return QR_WIDTH;
        case EIGHTHREST: return ER_WIDTH;
        case SIXTEENREST: return SR_WIDTH;
        case THIRTYREST: return TR_WIDTH;
        case SIXTYREST: return SFR_WIDTH;
        case ONETWENTYREST: return OTR_WIDTH;
        case FOURBEATREST: return WR_WIDTH;
    }
    return DEF_WIDTH;
}
/*******************************/
- (BOOL)onLine
{
    if (steps % 2 == 0) return YES;
    else return NO;
}
/*******************************/
- (float)endBeatPos
{
    return beatPos + noteDuration;
}
/*******************************/
- (void)setNADuration:(float)dur
{
    noteDuration = dur;
}
/*******************************/
- (float)noteDuration
{
    return noteDuration;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    float height = y2 - y1;
    x1 = x2 = pos.x;
    y1 = pos.y;
    y2 = y1 + height;
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    float prevY = y2;
    [self sety2:pos.y];
    if (beam) [beam adjustBeam:self :prevY];
}
/*******************************/
- (void)adjust
{
    [self adjustStem];
}
/*******************************/
- (void)calcOffsets
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    xOffset = x1 - ([spine getBeatPos:beatPos] + [staffAssoc x1]);
    [self setStaffAssoc:[score closestStaff:y1]];
    [self countSteps];
}
/*******************************/
- (int)stemHeightInSteps
{
    return (int)((y2 - y1) / [staffAssoc staffSpace]);
}
/*******************************/
- (void)setDotted:(int)numDots
{
    dotted = numDots;
}
/*******************************/
- (int)dotted
{
    return dotted;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    id spine = [score spineFromMeasure:measureNum];
    if (routineCode == WHOLEREST || (routineCode == DOUBLEWHOLEREST &&
                                     [spine checkDoubleWholeRest]))
        x1 = x2 = [[score spineFromMeasure:measureNum] midMeasure];
    else	x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y1Pos;
}
/*******************************/
- (void)adjustToStaff
{
    float height = y2 - y1;
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self sety2:y1 + height];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1] + xOffset];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)calcValuesInMove
{
    [self countSteps];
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
- (BOOL)drawsTuplet
{
    return drawsTuplet;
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
- (void)setDrawsTuplet:(BOOL)yesOrNo
{
    drawsTuplet = yesOrNo;
}
/*******************************/
- (float)stemPos
{
    return x1;
}
/*******************************/
- (float) leftEdge
{
    return x1 - RESTHALFWIDTH;
}
/*******************************/
- (float) rightEdge
{
    return x1 + RESTHALFWIDTH;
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
- (BOOL)isBeamed
{
    return isBeamed;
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
- (void)checkStemFlip:(int)newDir
{
    if (newDir != direction) {
        direction = newDir;
        [self setDefaultStem];
    }
}
/*******************************/
- (void)flipStem
{
    direction = direction * -1;
    [self setDefaultStem];
}
/*******************************/
- (void)calcFlipStem
{
    if (isFirstNote) {
        [beam flipBeam];
    }
    else if (isBeamed) return;
    else {
        direction = direction * -1;
        forceDirection = forceDirection * -1;
        [self setDefaultStem];
    }
}
/*******************************/
- (void)changeDirection
{
    direction = direction * -1;
}
/*******************************/
- (void)setDefaultStem
{
    y2 = (direction == DOWN ? y1 - (pointSize * .75) :
          y1 + (pointSize * .75));
}
/*******************************/
- (void)recalcStem
{
    if (!forceDirection) {
        direction = (y2 >= [staffAssoc midLine] ? UP : DOWN);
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
- (void)setPointSize:(float)pSize
{
    pointSize = pSize;
    if (isBeamed && isFirstNote) [beam setPointSize:pSize];
    if (drawsTuplet && tupletImage) [tupletImage setPointSize:pSize];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 setPointSize:pSize];
}
/*******************************/
- (void)setForceDirection:(int)newDirection
{
    forceDirection = newDirection;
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
    if (forceDirection == BOTH) {
        direction = dir;
    }
}
/*******************************/
- (void)setDirectionFromChord:(int)dir
{
    if (forceDirection == BOTH) {
        direction = dir;
    }
}
/*******************************/
- (void)chooseStemDirection
{
    switch (forceDirection) {
        case UP:
            direction = UP; break;
        case DOWN:
            direction = DOWN; break;
        default:
            direction = (y1 >= [staffAssoc midLine] ? DOWN : UP); break;
    }
}
/*******************************/
- (int)direction
{
    return direction;
}
/*******************************/
- (NWBeam *)beam
{
    return beam;
}
/*******************************/
- (id)chord
{
    return nil;
}
/*******************************/
- (float)beamNotePos
{
    return y1;
}
/*******************************/
- (float)furthestY1
{
    return y1;
}
/*******************************/
- (int)minimumSteps
{
    return STEPS_PER_OCTAVE;
}
/*******************************/
- (void)alterY2:(int)addSteps
{
    [self sety2:y2 + (addSteps * [staffAssoc staffSpace])];
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    y2 = y2Pos;
    direction = (y2 >= y1 ? UP : DOWN);
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    float sTempo = ([[score controller] useScoreTempo] ?
                    [score scoreTempo] : SECONDS);
    float fSec = (noteDuration * (SECONDS / sTempo));
    int mSec = (int)(fSec * MSEC);
    if ([[CONTROLLER qlistTimeOutlet] selectedTag] == QTIME_MSEC) {
        [stream appendFormat:@"\"#X\", \"insert\", \"rest\", %d, %d, \";\", \";\"", voiceNum + 1,mSec];
    }
    else {
        [stream appendFormat:@"\"#X\", \"insert\", \"rest\", %d, %f, \";\", \";\"", voiceNum + 1,fSec];
    }
    return YES;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
    [self setNAScore:theScore];
    if (beam && isFirstNote) {
        [beam setNAScore:theScore];
    }
    if (tupletImage && drawsTuplet) {
        [tupletImage setNAScore:theScore];
    }
    if (tupletImage2 && drawsTuplet2) {
        [tupletImage2 setNAScore:theScore];
    }
    if (fermata && hasFermata) {
        [fermata setNAScore:theScore];
        [fermata setNoteAssoc:self];
    }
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
- (void)saveXPos   /* I AM USING PASTEOFFSET BECAUSE IT IS NOT USED DURING A MOVE */
{
    pasteOffset = x1;
}
/*******************************/
#define MAX_OFFSET (pointSize / 2)

- (void)restrainMove:(NSPoint *)newPos;
{
    float dif = newPos->x - pasteOffset;
    if (dif > MAX_OFFSET) newPos->x = pasteOffset + MAX_OFFSET;
    else if (dif < -MAX_OFFSET) newPos->x = pasteOffset - MAX_OFFSET;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short y1Pos = (short)(nWGrid([CONVERTER nWYCoord:(int)y1]));
    short x1Pos = (short)(nWGrid(nWXCoord((int)x1)));
    char dot = (dotted ? NWTRUE : NWFALSE);
    if (drawsTuplet && tupletImage) [tupletImage writeNWImage:outStream];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 writeNWImage:outStream];
    if (isBeamed) {
        if (isFirstNote && beam) [beam writeNWImage:outStream];
    }
    switch (routineCode) {
        case DOUBLEWHOLEREST:
            if (steps > 6 || steps < -2)
                writeNWWholeDashRest(x1Pos,y1Pos,dot, outStream);
            else writeNWWholeRest(x1Pos,y1Pos,dot, outStream);
            break;
        case WHOLEREST:
            if (steps > 6 || steps < -2)
                writeNWWholeDashRest(x1Pos,y1Pos,dot, outStream);
            else writeNWWholeRest(x1Pos,y1Pos,dot, outStream);
            break;
        case HALFREST:
            if (steps > 8 || steps < 0)
                writeNWHalfDashRest(x1Pos,y1Pos,dot, outStream);
            else writeNWHalfRest(x1Pos,y1Pos,dot, outStream);
            break;
        case QUARTERREST:
            writeNWQuarterRest(x1Pos,y1Pos,dot, outStream); break;
        case EIGHTHREST:
            writeNWEighthRest(x1Pos,y1Pos,dot, outStream); break;
        case SIXTEENREST:
            writeNWSixteenthRest(x1Pos,y1Pos,dot, outStream); break;
        case THIRTYREST:
            writeNWThirtySecondRest(x1Pos,y1Pos,dot, outStream); break;
        case SIXTYREST:
            writeNWSixtyFourthRest(x1Pos,y1Pos,dot, outStream); break;
        case FOURBEATREST:
            if (steps > 6 || steps < -2)
                writeNWWholeDashRest(x1Pos,y1Pos,dot, outStream);
            else writeNWWholeRest(x1Pos,y1Pos,dot, outStream);
            break;
    }
}
/*******************************/
/*
 static int getDenominator(float dur)
 {
     if (dur == .125) return 32;
     else if (dur == .25) return 16;
     else if (dur == .5) return 8;
     else if (dur == 1.0) return 4;
     else if (dur == 2.0) return 2;
     else if (dur == 4.0) return 1;
     else return 4;
 }
 */
/*******************************/
/*
 static int getNumerator(float dur)
 {
     if (dur <= 1.0) return 1;
     if (dur == 2.0) return 1;
     if (dur == 4.0) return 1;
     else return (int)dur;
 }
 */
static int guidoRestFromCode[10] = {1, 1, 2, 4, 8, 16, 32, 64, 128, 1};
/*******************************/
- (void)calcGuidoDuration:(int *)num :(int *)denom :(int)dots
{
	float fullM;
    *num = (routineCode == DOUBLEWHOLEREST ? 2 : 1);
    if (routineCode <= FOURBEATREST) {
        *denom = guidoRestFromCode[routineCode - DOUBLEWHOLEREST];
		if (routineCode == WHOLEREST) {
			*denom = 4;
			fullM = [[[score mInfoList] objectAtIndex:measureNum] fullMeasureDur];
			if (fmod(fullM, 1.0) == 0.0) *num = (int)fullM;
			else if (fmod(fullM, 0.5) == 0.0) {
				*num = (int)(fullM * 2.0);
				*denom = *denom * 2;
			}
			else if (fmod(fullM, 0.25) == 0.0) {
				*num = (int)(fullM * 4.0);
				*denom = *denom * 4;
			}
			NSLog(@"num %d denom %d\n", *num, *denom);
		}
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
/*******************************/
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
    int num, denom;
    [self calcGuidoDuration:&num :&denom :dotted];
    if ([CONTROLLER gdShouldUseCR]) {
        sprintf((char *)guidoString, "_\t*\t%d\t/%d\n",num, denom);
    }
    else sprintf((char *)guidoString, "_*%d/%d ", num, denom);
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeBool:drawsTuplet forKey:@"drawsTuplet"];
		[aCoder encodeBool:isBeamed forKey:@"isBeamed"];
		[aCoder encodeBool:isFirstNote forKey:@"isFirstNote"];
		[aCoder encodeInt:dotted forKey:@"dotted"];
		[aCoder encodeInt:direction forKey:@"direction"];
		[aCoder encodeInt:tuplet forKey:@"tuplet"];
		[aCoder encodeInt:inTimeOf forKey:@"inTimeOf"];
		[aCoder encodeFloat:noteDuration forKey:@"noteDuration"];
		[aCoder encodeBool:stemOn forKey:@"stemOn"];
		[aCoder encodeInt:forceDirection forKey:@"forceDirection"];
	   
		if (isBeamed && isFirstNote) [aCoder encodeObject:beam forKey:@"beam"];
		if (drawsTuplet && tupletImage) [aCoder encodeObject:tupletImage forKey:@"tupletImage"];

		[aCoder encodeBool:hasFermata forKey:@"hasFermata"];
		if (hasFermata) [aCoder encodeObject:fermata forKey:@"fermata"];
		[aCoder encodeBool:isHidden forKey:@"isHidden"];
		[aCoder encodeBool:hasAntescofoData forKey:@"hasAntescofoData"];
		if (hasAntescofoData) [aCoder encodeObject:antescofoData forKey:@"antescofoData"];
		[aCoder encodeBool:drawsTuplet2 forKey:@"drawsTuplet2"];
		[aCoder encodeInt:tuplet2 forKey:@"tuplet2"];
		[aCoder encodeInt:inTimeOf2 forKey:@"inTimeOf2"];
		if (drawsTuplet2) [aCoder encodeObject:tupletImage2 forKey:@"tupletImage2"];
		[aCoder encodeInt:fivosID forKey:@"fivosID"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ccciiiif",&drawsTuplet,&isBeamed,&isFirstNote,
			&dotted,&direction,&tuplet,&inTimeOf,&noteDuration];
		[aCoder encodeValueOfObjCType:"c" at:&stemOn];
		[aCoder encodeValueOfObjCType:"i" at:&forceDirection];
		if (isBeamed && isFirstNote) [aCoder encodeObject:beam];
		if (drawsTuplet && tupletImage) [aCoder encodeObject:tupletImage];
		[aCoder encodeValueOfObjCType:"c" at:&hasFermata];
		if (hasFermata) [aCoder encodeObject:fermata];
		[aCoder encodeValueOfObjCType:"c" at:&isHidden];
		[aCoder encodeValueOfObjCType:"c" at:&hasAntescofoData];
		if (hasAntescofoData) [aCoder encodeObject:antescofoData];
		[aCoder encodeValuesOfObjCTypes:"cii", &drawsTuplet2, &tuplet2, &inTimeOf2];
		if (drawsTuplet2) [aCoder encodeObject:tupletImage2];
		[aCoder encodeValueOfObjCType:"i" at:&fivosID];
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
			drawsTuplet = [aDecoder decodeBoolForKey:@"drawsTuplet"];
			isBeamed = [aDecoder decodeBoolForKey:@"isBeamed"];
			isFirstNote = [aDecoder decodeBoolForKey:@"isFirstNote"];
			dotted = [aDecoder decodeIntForKey:@"dotted"];
			direction = [aDecoder decodeIntForKey:@"direction"];
			tuplet = [aDecoder decodeIntForKey:@"tuplet"];
			inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];
			noteDuration = [aDecoder decodeFloatForKey:@"noteDuration"];
			dummy = [aDecoder decodeFloatForKey:@"dummy"];
		}
		else { 
			drawsTuplet = [aDecoder decodeBoolForKey:@"drawsTuplet"];
			isBeamed = [aDecoder decodeBoolForKey:@"isBeamed"];
			isFirstNote = [aDecoder decodeBoolForKey:@"isFirstNote"];
			dotted = [aDecoder decodeIntForKey:@"dotted"];
			direction = [aDecoder decodeIntForKey:@"direction"];
			tuplet = [aDecoder decodeIntForKey:@"tuplet"];
			inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];
			noteDuration = [aDecoder decodeFloatForKey:@"noteDuration"];
		}
		if (activity == OPENING_FILE && rVersion < 108) stemOn = NO;
		else stemOn = [aDecoder decodeBoolForKey:@"stemOn"];
		if (activity == OPENING_FILE && rVersion < 109) forceDirection = BOTH;
		else forceDirection = [aDecoder decodeIntForKey:@"forceDirection"];
		if (isBeamed && isFirstNote) beam = [aDecoder decodeObjectForKey:@"beam"];
		if (drawsTuplet) tupletImage = [aDecoder decodeObjectForKey:@"tupletImage"];
		if (activity == OPENING_FILE && rVersion < 195) {
			fermata = nil;
			hasFermata = NO;
		}
		else { 
			hasFermata = [aDecoder decodeBoolForKey:@"hasFermata"];
			if (hasFermata) fermata = [aDecoder decodeObjectForKey:@"fermata"];
		}  
		if (activity == OPENING_FILE && rVersion < 246) isHidden = NO;
		else isHidden = [aDecoder decodeBoolForKey:@"isHidden"];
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
		if (activity == OPENING_FILE && rVersion < 277) fivosID = 0;
		else fivosID = [aDecoder decodeIntForKey:@"fivosID"];
	}
	else {

		if (activity == OPENING_FILE && [CONTROLLER readVersion] <= 51) {
			[aDecoder decodeValuesOfObjCTypes:"ccciiiiff",&drawsTuplet,&isBeamed,&isFirstNote,
				&dotted,&direction,&tuplet,&inTimeOf,&noteDuration,&dummy];
		}
		else { [aDecoder decodeValuesOfObjCTypes:"ccciiiif",&drawsTuplet,&isBeamed,&isFirstNote,
			&dotted,&direction,&tuplet,&inTimeOf,&noteDuration];
		}
		if (activity == OPENING_FILE && rVersion < 108) stemOn = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&stemOn];
		if (activity == OPENING_FILE && rVersion < 109) forceDirection = BOTH;
		else [aDecoder decodeValueOfObjCType:"i" at:&forceDirection];
		if (isBeamed && isFirstNote) beam = [aDecoder decodeObject];
		if (drawsTuplet) tupletImage = [aDecoder decodeObject];
		if (activity == OPENING_FILE && rVersion < 195) {
			fermata = nil;
			hasFermata = NO;
		}
		else { 
			[aDecoder decodeValueOfObjCType:"c" at:&hasFermata];
			if (hasFermata) fermata = [aDecoder decodeObject];
		}  
		if (activity == OPENING_FILE && rVersion < 246) isHidden = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&isHidden];	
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
		if (activity == OPENING_FILE && rVersion < 277) fivosID = 0;
		else [aDecoder decodeValueOfObjCType:"i" at:&fivosID];
	}
    if (activity != OPENING_FILE && activity != EXACT_PASTING) {
        beam = nil;
        tupletImage = nil;
        isBeamed = NO;
        isFirstNote = NO;
        drawsTuplet = NO;
        fermata = nil;
        hasFermata = NO;
		tupletImage2 = nil;
    }
    return self;
}
/*******************************/
- (void)copyDataTo:newObj
{
    [super copyDataTo:newObj];
    [newObj setIsBeamed:isBeamed];
    [newObj setIsFirstNote:isFirstNote];
    [newObj setDotted:dotted];
    [newObj setStemDirection:direction];
    [newObj setTupletValue:tuplet];
    [newObj setInTimeOf:inTimeOf];
    [newObj setNADuration:noteDuration];
    [newObj setTupletImage:tupletImage];
    [newObj setBeam:beam];
    [newObj setWasInBeam:wasInBeam];
    [newObj passFermata:fermata];
    if (stemOn) [newObj toggleStems];
    [newObj setForceDirection:forceDirection];
	[newObj setIsHidden:isHidden];
	[newObj setHasAntescofoData:hasAntescofoData];
	if (hasAntescofoData) [newObj setAntescofoData:antescofoData];
	[newObj setDrawsTuplet2:drawsTuplet2];
	[newObj setTuplet2:tuplet2];
	[newObj setInTimeOf2:inTimeOf2];
	[newObj setTupletImage2:tupletImage2];	
	[newObj setFivosID:fivosID];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWRest *newObj = [[NWRest allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWRest\n");
#endif	

}
/*********************************************/
- (void)addFermata:(id)ferm
{
	if (hasFermata && fermata) {
		[fermata addNextSymbol:ferm :(NWNote *)self];
        //		[self freeFermata];  // we no longer free the fermata since we can have multiples...
	}
	else {
		fermata = ferm;
		hasFermata = YES;
		[fermata setNoteAssoc:self];
	}
}
/*********************************************/
- (void)addFermataSoft:(id)ferm
{
	if (hasFermata && fermata) {
		[fermata addNextSymbol:ferm :(NWNote *)self];
        //	[self removeFermata];
	}
	else {
		fermata = ferm;
		hasFermata = YES;
		[fermata setNoteAssoc:self];
	}
}
/*********************************************/
/*********************************************/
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
- (void)passImageBounds:(NSRect)ib
{
    imageBounds = ib;
}
/*********************************************/
- (id)convertToGraphicRest
{
	NWGraceRest *newRest = [[NWGraceRest alloc] init];
	int rCode = convertRoutineCodeToGraphic(routineCode);
	[self copyDataTo:newRest];	
	[newRest setRoutineCode:rCode];
	[newRest setImageID:[score nextID]];
	if ([newRest beam]) [[newRest beam] replaceNote:self with:newRest];
    if ([newRest tupletImage]) [[newRest tupletImage] replaceNote:self with:newRest];
    if ([newRest tupletImage2]) [[newRest tupletImage2] replaceNote:self with:newRest];
    [self setBeam:nil];
    [self setTupletImage:nil];	
	[self setTupletImage2:nil];	
	return newRest;
}
/*********************************************/
- (id)convertToRegularRest
{
	NWRest *newRest = [[NWRest alloc] init];
	int rCode = convertRoutineCodeToRegular(routineCode);
	[self copyDataTo:newRest];
	[newRest setRoutineCode:rCode];
	[newRest setImageID:[score nextID]];
	if ([newRest beam]) [[newRest beam] replaceNote:self with:newRest];
    if ([newRest tupletImage]) [[newRest tupletImage] replaceNote:self with:newRest];
    if ([newRest tupletImage2]) [[newRest tupletImage2] replaceNote:self with:newRest];
    [self setBeam:nil];
    [self setTupletImage:nil];
    [self setTupletImage2:nil];
	return newRest;
}
/*********************************************/
- (void)toggleRest
{
	isHidden = (isHidden ? NO : YES);
}
/*********************************************/
- (void)setIsHidden:(BOOL)yesOrNo
{
	isHidden = yesOrNo;
}
/*********************************************/
- (BOOL)isHidden { return isHidden; }
/*********************************************/
/*********************************************/
- (void)setHasAntescofoData:(BOOL)yesOrNo { hasAntescofoData = yesOrNo; }
- (BOOL)hasAntescofoData { return hasAntescofoData; }
- (void)setAntescofoData:(NSString *)newString
{	
	if (!newString) antescofoData = nil;
	else antescofoData = [NSString stringWithString:newString];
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
- (void)setFivosID:(int)newID { fivosID = newID; }
- (int)fivosID { return fivosID; }
/*********************************************/
- (void)buildOM:(NSMutableString *)stream
{
}
/*********************************************/
- (void)halveDuration
{
	switch (routineCode) {
		case DOUBLEWHOLEREST: routineCode = WHOLEREST; break;
		case WHOLEREST: routineCode = HALFREST; break;
		case HALFREST: routineCode = QUARTERREST; break;
		case QUARTERREST: routineCode = EIGHTHREST; break;
		case EIGHTHREST: routineCode = SIXTEENREST; break;
		case SIXTEENREST: routineCode = THIRTYREST; break;
		case THIRTYREST: routineCode = SIXTYREST; break;
		case SIXTYREST: routineCode = ONETWENTYREST; break;
	}
	[self recalcDuration];
//	if (chord) [chord setNADuration:noteDuration];		
}
/*******************************/
- (void)doubleDuration
{
	switch (routineCode) {
		case WHOLEREST: routineCode = DOUBLEWHOLEREST; break;
		case HALFREST: routineCode = WHOLEREST; break;
		case QUARTERREST: routineCode = HALFREST; break;
		case EIGHTHREST: routineCode = QUARTERREST; break;
		case SIXTEENREST: routineCode = EIGHTHREST; break;
		case THIRTYREST: routineCode = SIXTEENREST; break;
		case SIXTYREST: routineCode = THIRTYREST; break;
		case ONETWENTYREST: routineCode = SIXTYREST; break;
	}
	[self recalcDuration];
//	if (chord) [chord setNADuration:noteDuration];		
}
/*******************************/
static	char xmlPitches[STEPS_PER_OCTAVE] = {'C','D','E','F','G','A','B'};
extern int tabCount;
/*******************************/
- (void)writeXMLDisplayLocTo:(NSMutableString *)stream
{
	int index = steps;
	int octave, clef;
	char displayStep;
	if (index == 4 ) return;
	else {
		clef = [[[score mInfoList] objectAtIndex:measureNum] clefOn:voiceNum / [score voicesPerStaff] at:beatPos];
		if (clef == 0) clef = TREBLECLEF;
		index += getBaseValue(clef);
		displayStep = xmlPitches[index % STEPS_PER_OCTAVE];
		octave = (index / STEPS_PER_OCTAVE) - 1;
		[score append:[NSString stringWithFormat:@"<display-step>%c</display-step>\n", displayStep] to:stream];
		[score append:[NSString stringWithFormat:@"<display-octave>%d</display-octave>\n", octave] to:stream];
	}
}
/*******************************/
- (void)writeRestTypeTo:(NSMutableString *)stream
{
	switch (routineCode) {
		case DOUBLEWHOLEREST: [score append:@"<type>breve</type>\n" to:stream]; break;
        case WHOLEREST:  [score append:@"<type>whole</type>\n" to:stream]; break;
        case HALFREST: [score append:@"<type>half</type>\n" to:stream]; break;
        case QUARTERREST: [score append:@"<type>quarter</type>\n" to:stream]; break;
        case EIGHTHREST: [score append:@"<type>eighth</type>\n" to:stream]; break;
        case SIXTEENREST: [score append:@"<type>16th</type>\n" to:stream]; break;
        case THIRTYREST: [score append:@"<type>32nd</type>\n" to:stream]; break;
        case SIXTYREST: [score append:@"<type>64th</type>\n" to:stream]; break;
        case ONETWENTYREST:  [score append:@"<type>128th</type>\n" to:stream]; break;
		default:[score append:@"<type>quarter</type>\n" to:stream];
	}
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
- (void)writeNestedNoteTypeTo:(NSMutableString *)stream
{
	float span = [[CONTROLLER editor] countDurFrom:measureNum :beatPos to:[tupletImage endNote] inScore:score];
	span = durRound([[tupletImage endNote] noteDuration] + span);
	NSLog(@"duration span is %f", span);
	NSLog(@"inTimeOf is %d", [tupletImage inTimeOf]);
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
- (void)writeTupletRestTypeTo:(NSMutableString *)stream
{
	switch (routineCode) {
		case DOUBLEWHOLEREST: [score append:@"<tuplet-type>breve</tuplet-type>\n" to:stream]; break;
        case WHOLEREST:  [score append:@"<tuplet-type>whole</tuplet-type>\n" to:stream]; break;
        case HALFREST: [score append:@"<tuplet-type>half</tuplet-type>\n" to:stream]; break;
        case QUARTERREST: [score append:@"<tuplet-type>quarter</tuplet-type>\n" to:stream]; break;
        case EIGHTHREST: [score append:@"<tuplet-type>eighth</tuplet-type>\n" to:stream]; break;
        case SIXTEENREST: [score append:@"<tuplet-type>16th</tuplet-type>\n" to:stream]; break;
        case THIRTYREST: [score append:@"<tuplet-type>32nd</tuplet-type>\n" to:stream]; break;
        case SIXTYREST: [score append:@"<tuplet-type>64th</tuplet-type>\n" to:stream]; break;
        case ONETWENTYREST:  [score append:@"<tuplet-type>128th</tuplet-type>\n" to:stream]; break;
		default:[score append:@"<tuplet-type>quarter</tuplet-type>\n" to:stream];
	}
}
/*******************************/
- (void)writeNotationsTo:(NSMutableString *)stream
{	
	NSString *hasBracket, *showNumber;
	int tValue, tInTime;
	[score append:@"<notations>\n" to:stream];
	if (tupletImage) {
		if (drawsTuplet) {
			hasBracket = ([tupletImage hasBracket] ? @"yes" : @"no");
			showNumber = ([tupletImage showRatio] ? @"both" : @"actual");
			tabCount++;
			if ([tupletImage isHidden]) showNumber = @"none";
			[score append:[NSString stringWithFormat:@"<tuplet bracket=\"%@\" number=\"1\" show-number=\"%@\" type=\"start\">\n", hasBracket, showNumber] to:stream];
			tValue = [tupletImage tupletValue];
			tInTime = [tupletImage inTimeOf];
			tabCount++;
			[score append:@"<tuplet-actual>\n" to:stream];
			tabCount++;
			[score append:[NSString stringWithFormat:@"<tuplet-number>%d</tuplet-number>\n", tValue] to:stream];

			if (tupletImage2) [self writeNestedNoteTypeTo:stream];
			else [self writeTupletRestTypeTo:stream];

			tabCount--;
			[score append:@"</tuplet-actual>\n" to:stream];
			[score append:@"<tuplet-normal>\n" to:stream];
			tabCount++;
			[score append:[NSString stringWithFormat:@"<tuplet-number>%d</tuplet-number>\n", tInTime] to:stream];

			if (tupletImage2) [self writeNestedNoteTypeTo:stream];
			else [self writeTupletRestTypeTo:stream];

			tabCount--;
			[score append:@"</tuplet-normal>\n" to:stream];
			tabCount--;
			[score append:@"</tuplet>\n" to:stream];
			tabCount--;
		}
		else if ([tupletImage endNote] == self) {
			tabCount++;
			[score append:@"<tuplet number=\"1\" type=\"stop\"/>\n" to:stream];
			tabCount--;
		}
	}
	if (tupletImage2) {
			if (drawsTuplet2) {
			hasBracket = ([tupletImage2 hasBracket] ? @"yes" : @"no");
			showNumber = ([tupletImage2 showRatio] ? @"both" : @"actual");
			tabCount++;
			if ([tupletImage2 isHidden]) showNumber = @"none";
			[score append:[NSString stringWithFormat:@"<tuplet bracket=\"%@\" number=\"2\" show-number=\"%@\" type=\"start\">\n", hasBracket, showNumber] to:stream];
			tValue = [tupletImage2 tupletValue];
			tInTime = [tupletImage2 inTimeOf];
			tabCount++;
			[score append:@"<tuplet-actual>\n" to:stream];
			tabCount++;
			[score append:[NSString stringWithFormat:@"<tuplet-number>%d</tuplet-number>\n", tValue] to:stream];
			[self writeTupletRestTypeTo:stream];
			tabCount--;
			[score append:@"</tuplet-actual>\n" to:stream];
			[score append:@"<tuplet-normal>\n" to:stream];
			tabCount++;
			[score append:[NSString stringWithFormat:@"<tuplet-number>%d</tuplet-number>\n", tInTime] to:stream];
			[self writeTupletRestTypeTo:stream];
			tabCount--;
			[score append:@"</tuplet-normal>\n" to:stream];
			tabCount--;
			[score append:@"</tuplet>\n" to:stream];
			tabCount--;
		}
		else if ([tupletImage2 endNote] == self) {
			tabCount++;
			[score append:@"<tuplet number=\"2\" type=\"stop\"/>\n" to:stream];
			tabCount--;
		}
	}
	[score append:@"</notations>\n" to:stream];	
}
/*******************************/
- (float)getXMLNoteDuration
{
	return [self calcDur];
}
/*******************************/
// SHOULD THIS INCLUDE THE MEASURE DURATION.....

- (float)calcDur
{
	if (routineCode == WHOLEREST) return [[[score mInfoList] objectAtIndex:measureNum] fullMeasureDur];
    else return durRound(durTable[routineCode-DOUBLEWHOLEREST]
		* ((float)inTimeOf / (float)tuplet) * ((float)inTimeOf2 / (float)tuplet2) * multForDots(dotted));
}

/*******************************/
- (void)writeXML:(float)mStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
	int i;
	int posOff = iRound((x1 - mStart) * TENTHS);
	int dur = iRound([self getXMLNoteDuration] * QUARTER_DIVISION);
	int staffInPart = ([staffAssoc gStaffNum] - staff) + 1;
//	int voice = (voiceNum % [score voicesPerStaff]) + 1;
	[score append:[NSString stringWithFormat:@"<note default-x=\"%d\">\n", posOff] to:stream];
	tabCount++;
	[score append:(NSMutableString *)@"<rest>\n" to:stream];
	tabCount++;
	[self writeXMLDisplayLocTo:stream];
	tabCount--;
	[score append:@"</rest>\n" to:stream];
	[score append:[NSString stringWithFormat:@"<duration>%d</duration>\n", dur] to:stream];
	[score append:[NSString stringWithFormat:@"<voice>%d</voice>\n", voice] to:stream];
	[self writeRestTypeTo:stream];
	for (i = 0; i < dotted; ++i) [score append:@"<dot/>\n" to:stream];
	[self writeTimeModTo:stream];
	[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];	
	if (beam) [beam writeBeamAt:self to:stream];
	[self writeNotationsTo:stream];
	tabCount--;
	[score append:@"</note>\n" to:stream];
}
- (id)tremoloBeam { return nil; } // never has one
/*******************************/

- (int)omDuration
{
    int omDur = 1024;
    int dots = dotted;
    if (routineCode == WHOLEREST) {
        MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:measureNum];
        omDur = [mInfo omDurOfMeasure];
        return omDur;
    }
    switch (routineCode) {
        case DOUBLEWHOLEREST:
            omDur = 8192; break;
         case HALFREST:
            omDur = 2048; break;
        case QUARTERREST:
            omDur = 1024; break;
        case EIGHTHREST:
            omDur = 512; break;
        case SIXTEENREST:
            omDur = 256; break;
        case THIRTYREST:
            omDur = 128; break;
        case SIXTYREST:
            omDur = 64; break;
        case ONETWENTYREST:
            omDur = 32; break;
    }
    if (dots == 1) omDur *= 1.5;
    if (dots == 2) omDur *= 1.75;
    return omDur;
}
- (int)tuningValue { return 0; } // just for safety


@end
