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
#import "NWNoteWriterRest.h"


extern char guidoString[];

/*******************************/
/*******************************/

@implementation NWNoteWriterRest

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
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        switch (routineCode) {
            case NW_RW: 
			case NW_RWD: [self drawWhole]; break;
            case NW_RH: 
			case NW_RHD: [self drawHalf]; break;
            case NW_RQ: [self drawQuarter]; break;
            case NW_RE: [self drawEighth]; break;
            case NW_RSI: [self drawSixteenth]; break;
            case NW_RTS: [self drawThirtySecond]; break;
            case NW_RSF: [self drawSixtyFourth]; break;
        }
    }
}
/*******************************/
- (void)drawDoubleWhole
{
	if (!isHidden) {
         [DRAWER setMusicFont:pointSize];
        if ([DRAWER musicFont] == OPUS_FONT ||  [DRAWER musicFont] == INKPEN_FONT)
            [DRAWER setScriabin:pointSize];
        else [DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_DOUBLEWHOLEREST : 2  :x1 - WR_SHIFTX :y1 : pointSize];    // needs slight adjustment for Petrucci
		[self drawDot];
		[self addWLine];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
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
    if (isBeamed && stemOn) [self drawStem];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawWhole
{
	if (!isHidden) {
        [DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_WHOLEREST : 1 : x1 - WR_SHIFTX :y1-(pointSize * .25) : pointSize];
		[self drawDot];
		[self addWLine];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (isBeamed && stemOn) [self drawStem];
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
- (void)drawHalf
{
	if (!isHidden) {
        [DRAWER setMusicFont:pointSize];
        [DRAWER placeMusicCharCodeAt:CG_WHOLEREST : 1 : x1- HR_SHIFTX :y1 + HR_YOFFSET : pointSize];
		[self drawDot];
		[self addLine];
	}
    if (isFirstNote && beam) [beam drawImage];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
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
    if (hasFermata && fermata) [fermata drawImage];
    [self drawCP];
}
/*******************************/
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
}
/*******************************/
- (void)setRhythm:(int)newRhythm
{
}
/*******************************/
- (void)drawDot
{
    int i;
    float xDot,yDot;
    if (dotted) {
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
/* if there is a beam and the notes are set to have stems draw stems to the beam.
*/
#define ALL_STEMS (.6 * pointSize)
#define ER_STEM (.4 * pointSize)
#define QR_STEM (.5 * pointSize)
#define HR_STEM (.25 * pointSize)
#define SR_STEM (.5 * pointSize)
#define TR_STEM (.625 * pointSize)
#define XR_STEM (.75 * pointSize)
- (void)drawStem
{
    int dir = (y2 > y1 ? 1 : -1);
    float dist = ALL_STEMS * dir;
    [DRAWER drawLineWithWidth:x1 : y1+dist : x1 : y2 : STEMWIDTH];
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
        [DRAWER drawLineWithWidth:xPos : y1 : xPos + HR_LINELENGTH : y1 : HR_LINEWIDTH];
     }
}
/*******************************/
- (NSRect)getExtendedEraseRect
{
    if (isBeamed && beam) imageBounds = [beam getGroupEraseRect];
    else imageBounds = [self getEraseRect];
    return imageBounds;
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
- (void)adjust
{
    [self adjustStem];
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
         [stream appendFormat:@"\"#X\", \"insert\", \"rest\", %d, %f, \";\", \";\"", voiceNum + 1, fSec];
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
    if (fermata && hasFermata) {
        [fermata setNAScore:theScore];
        [fermata setNoteAssoc:self];
    }
}
/*******************************/
- (NSRect)getImageRect
{
    NSRect theRect;
    switch (routineCode) {
        case NW_RW:
            theRect = NSMakeRect(x1 - WR_XOFFSET, y1 -
                                 WR_YOFFSET, WR_WIDTH, WR_HEIGHT);
            break;
        case NW_RH:
            theRect = NSMakeRect(x1 - HR_XOFFSET, y1 -
                                 HR_YOFFSET, HR_WIDTH, HR_HEIGHT);
            break;
        case NW_RQ:
            theRect = NSMakeRect(x1 - QR_XOFFSET, y1 -
                                 QR_YOFFSET, QR_WIDTH, QR_HEIGHT);
            break;
        case NW_RE:
            theRect = NSMakeRect(x1 - ER_XOFFSET, y1 -
                                 ER_YOFFSET, ER_WIDTH, ER_HEIGHT);
            break;
        case NW_RSI:
            theRect = NSMakeRect(x1 - SR_XOFFSET, y1 -
                                 SR_YOFFSET, SR_WIDTH, SR_HEIGHT);
            break;
        case NW_RTS:
            theRect = NSMakeRect(x1 - TR_XOFFSET, y1 -
                                 pointSize, TR_WIDTH, pointSize * 2.0);
            break;
        case NW_RSF:
            theRect = NSMakeRect(x1 - SFR_XOFFSET, y1 -
                                  pointSize, SFR_WIDTH, pointSize * 2.0);
            break;
        default: theRect = NSMakeRect(0,0,0,0);
    }
	theRect = NSInsetRect(theRect, pointSize * -.25, pointSize * -.75);
    return theRect;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    switch (routineCode) {
        case NW_RW:
            theRect = NSMakeRect(x1 - WR_XOFFSET, y1 -
                                 WR_YOFFSET, WR_WIDTH, WR_HEIGHT);
            break;
        case NW_RH:
            theRect = NSMakeRect(x1 - HR_XOFFSET, y1 -
                                 HR_YOFFSET, HR_WIDTH, HR_HEIGHT);
            break;
        case NW_RQ:
            theRect = NSMakeRect(x1 - QR_XOFFSET, y1 -
                                 QR_YOFFSET, QR_WIDTH, QR_HEIGHT);
            break;
        case NW_RE:
            theRect = NSMakeRect(x1 - ER_XOFFSET, y1 -
                                 ER_YOFFSET, ER_WIDTH, ER_HEIGHT);
            break;
        case NW_RSI:
            theRect = NSMakeRect(x1 - SR_XOFFSET, y1 -
                                 SR_YOFFSET, SR_WIDTH, SR_HEIGHT);
            break;
        case NW_RTS:
            theRect = NSMakeRect(x1 - TR_XOFFSET, y1 -
                                 TR_YOFFSET, TR_WIDTH, TR_HEIGHT);
            break;
        case NW_RSF:
            theRect = NSMakeRect(x1 - SFR_XOFFSET, y1 -
                                 SFR_YOFFSET, SFR_WIDTH, SFR_HEIGHT);
            break;
        default: theRect = NSMakeRect(0,0,0,0);
    }
	theRect = NSInsetRect(theRect, pointSize * -.25, pointSize * -.75);
    return theRect;
}
/*******************************/
- (float)noteWidth
{
    switch (routineCode) {
        case NW_RW: return WR_WIDTH;
        case NW_RH: return HR_WIDTH;
        case NW_RQ: return QR_WIDTH;
        case NW_RE: return ER_WIDTH;
        case NW_RSI: return SR_WIDTH;
        case NW_RTS: return TR_WIDTH;
        case NW_RSF: return SFR_WIDTH;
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
    [self sety2:pos.y];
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
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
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
    id spine = [score spineFromMeasure:measureNum];
//    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1]];
    [self setx1:[spine getBeatPos:beatPos]];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)saveXPos
{
}
/*******************************/
- (void)restrainMove:(NSPoint *)newPos;
{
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
- (void)writeNWImage:(NSMutableData *)outStream
{
    short y1Pos = (short)(nWGrid([CONVERTER nWYCoord:(int)y1]));
    short x1Pos = (short)(nWGrid(nWXCoord((int)x1)));
    char dot = (dotted ? NWTRUE : NWFALSE);
    if (drawsTuplet && tupletImage) [tupletImage writeNWImage:outStream];
    if (isBeamed) {
        if (isFirstNote && beam) [beam writeNWImage:outStream];
    }
    switch (routineCode) {
        case NW_RW:
            if (steps > 6 || steps < -2)
                writeNWWholeDashRest(x1Pos,y1Pos,dot, outStream);
            else writeNWWholeRest(x1Pos,y1Pos,dot, outStream);
            break;
        case NW_RH:
            if (steps > 8 || steps < 0)
                writeNWHalfDashRest(x1Pos,y1Pos,dot, outStream);
            else writeNWHalfRest(x1Pos,y1Pos,dot, outStream);
            break;
        case NW_RQ:
            writeNWQuarterRest(x1Pos,y1Pos,dot, outStream); break;
        case NW_RE:
            writeNWEighthRest(x1Pos,y1Pos,dot, outStream); break;
        case NW_RSI:
            writeNWSixteenthRest(x1Pos,y1Pos,dot, outStream); break;
        case NW_RTS:
            writeNWThirtySecondRest(x1Pos,y1Pos,dot, outStream); break;
        case NW_RSF:
            writeNWSixtyFourthRest(x1Pos,y1Pos,dot, outStream); break;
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
//static int guidoRestFromCode[10] = {1, 1, 2, 4, 8, 16, 32, 64, 128, 1};
/*******************************/
- (void)calcGuidoDuration:(int *)num :(int *)denom
{
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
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
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		drawsTuplet = [aDecoder decodeBoolForKey:@"drawsTuplet"];
		isBeamed = [aDecoder decodeBoolForKey:@"isBeamed"];
		isFirstNote = [aDecoder decodeBoolForKey:@"isFirstNote"];
		dotted = [aDecoder decodeIntForKey:@"dotted"];
		direction = [aDecoder decodeIntForKey:@"direction"];
		tuplet = [aDecoder decodeIntForKey:@"tuplet"];
		inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];
		noteDuration = [aDecoder decodeFloatForKey:@"noteDuration"];
		stemOn = [aDecoder decodeBoolForKey:@"stemOn"];
		forceDirection = [aDecoder decodeIntForKey:@"forceDirection"];
		if (isBeamed && isFirstNote) beam = [aDecoder decodeObjectForKey:@"beam"];
		if (drawsTuplet) tupletImage = [aDecoder decodeObjectForKey:@"tupletImage"];
		hasFermata = [aDecoder decodeBoolForKey:@"hasFermata"];
		if (hasFermata) fermata = [aDecoder decodeObjectForKey:@"fermata"] ;
		isHidden = [aDecoder decodeBoolForKey:@"isHidden"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"ccciiiif",&drawsTuplet,&isBeamed,&isFirstNote,
			&dotted,&direction,&tuplet,&inTimeOf,&noteDuration];
		[aDecoder decodeValueOfObjCType:"c" at:&stemOn];
		[aDecoder decodeValueOfObjCType:"i" at:&forceDirection];
		if (isBeamed && isFirstNote) beam = [aDecoder decodeObject];
		if (drawsTuplet) tupletImage = [aDecoder decodeObject];
		[aDecoder decodeValueOfObjCType:"c" at:&hasFermata];
		if (hasFermata) fermata = [aDecoder decodeObject];
		[aDecoder decodeValueOfObjCType:"c" at:&isHidden];	
	}
    if (activity != OPENING_FILE && activity != EXACT_PASTING) {
        beam = nil;
        tupletImage = nil;
        isBeamed = NO;
        isFirstNote = NO;
        drawsTuplet = NO;
        fermata = nil;
        hasFermata = NO;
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
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterRest *newObj = [[NWNoteWriterRest allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNoteWriterRest\n");
#endif	

}
/*********************************************/
- (void)addFermata:(id)ferm
{
    if (hasFermata && fermata) [self freeFermata];
    fermata = ferm;
    hasFermata = YES;
    [fermata setNoteAssoc:self];
}
/*********************************************/
- (void)addFermataSoft:(id)ferm
{
    if (hasFermata && fermata) [self removeFermata];
    fermata = ferm;
    hasFermata = YES;
    [fermata setNoteAssoc:self];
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
    [self setBeam:nil];
    [self setTupletImage:nil];	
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
    [self setBeam:nil];
    [self setTupletImage:nil];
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
@end
