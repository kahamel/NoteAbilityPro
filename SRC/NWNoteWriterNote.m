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

/*******************************/
#import "NWAll.h"
#import "NWNoteWriterNote.h"
#import "NWNoteWriterStaff.h"
/*******************************/
/*******************************/
#define SINGLE_SPACE (pointSize / 8)
#define NOTEWIDTH (.3 * pointSize)
#define NOTEHALFWIDTH (.15 * pointSize)
#define WHOLENOTEWIDTH (pointSize * .4)
#define WHOLENOTEHALFWIDTH (pointSize * .2)
#define DOUBLEWHOLENOTEWIDTH (pointSize * .6)
#define DOUBLEWHOLENOTEHALFWIDTH (pointSize * .3)
#define STEMWIDTH (.02  * pointSize)
#define STEM_ADD (pointSize / 8)
/*********************************************/
#define WIDENOTEHALFWIDTH (pointSize * .25)
#define WIDENOTEWIDTH (pointSize * .5)
#define MEDNOTEHALFWIDTH (pointSize * .2)
#define MEDNOTEWIDTH (pointSize * .4)

#define UP_EXT_FLAG333 (pointSize * 0.9)
#define DOWN_EXT_FLAG333 (pointSize * 0.9)
#define PET_OFFSET1 (pointSize * .75)
#define NW_FLAG_BACK (pointSize * .28)

/*******************************/
@implementation NWNoteWriterNote : NWNote

/*******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*********************************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        switch (routineCode) {
            case NW_DW: [self drawDoubleWhole]; break;
            case NW_W: [self drawWhole]; break;
            case NW_HALF: [self drawHalf]; break;
            case NW_Q: [self drawQuarter]; break;
            case NW_E: [self drawEighth]; break;
            case NW_SI: [self drawSixteenth]; break;
            case NW_TSEC: [self drawThirtySecond]; break;
            case NW_SFT: [self drawSixtyFourth]; break;
            case NW_STEM: [self drawStem]; break;
            case NW_QFLAG: [self drawFlags]; break;
            case NW_TFLAG: [self drawFlags]; break;
            case NW_DFLAG: [self drawFlags]; break;
            case NW_SFLAG: [self drawFlags]; break;
        }
    }
}
/*********************************************/
- (void)drawStem
{
    [DRAWER setMusicFont:pointSize];
    [DRAWER drawRLineWithWidth:x1 :y1 :0.0 :y2-y1  :STEMWIDTH];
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
    [self drawCP];
}
/*********************************************/
- (void)drawFlags
{
	float x1Pos = x1;
	int flagType = [NSApp flagType];
    int wFont = [DRAWER musicFont];
    float yOffset = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG11 : DOWN_EXT_FLAG11);
    float yOffset2 = (wFont == PETRUCCI_FONT ? PET_OFFSET1 +  DOWN_EXT_FLAG2 : DOWN_EXT_FLAG2); 
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0); 
	[DRAWER setMusicFont:pointSize];
    if (stemOn) {
        if (!isBeamed) {
            if (routineCode == NW_SFLAG) {
                if (y1 > y2) {
                    if (flagType == BERIO_FLAG)
                        [DRAWER PSBerioFlagBelow:x1Pos :y2 :pointSize :1];
                    else  [DRAWER placeMusicCharCodeAt:CG_EFLAGDOWN :1 :x1Pos :y2 + EFLAG_OFFSET : pointSize];
                }
                else {
                    if (flagType == BERIO_FLAG)
                        [DRAWER PSBerioFlagAbove:x1Pos :y2 :pointSize :1];
                    else [DRAWER placeMusicCharCodeAt:CG_EFLAGUP : 1 : x1Pos - NW_FLAG_BACK :y2 - EFLAG_OFFSET : pointSize];
                }
            }
            else if (routineCode == NW_DFLAG) {
                if (y1 > y2) {
                    if (flagType == BERIO_FLAG)
                        [DRAWER PSBerioFlagBelow:x1Pos :y2 :pointSize :2];
                    else [DRAWER placeMusicCharCodeAt:CG_SFLAGDOWN : 1 : x1Pos :y2 + EFLAG_OFFSET : pointSize];
                }
                else {
                    if (flagType == BERIO_FLAG)
                        [DRAWER PSBerioFlagAbove:x1Pos :y2 :pointSize :2];
                    else [DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1Pos - NW_FLAG_BACK :y2 - EFLAG_OFFSET : pointSize];
                }
            }
            else if (routineCode == NW_TFLAG) {
                if (y1 > y2) {
                    if (flagType == BERIO_FLAG)
                        [DRAWER PSBerioFlagBelow:x1Pos :y2 :pointSize :3];
                    else {
                        [DRAWER placeMusicCharCodeAt:CG_SFLAGDOWN : 1 : x1Pos : y2 + EFLAG_OFFSET : pointSize];
                        [DRAWER placeMusicCharCodeAt:CG_EXTFLAGDOWN : 1 : x1Pos : y2 + yOffset : pointSize];
                    }
                }
                else {
                    if (flagType == BERIO_FLAG)
                        [DRAWER PSBerioFlagAbove:x1Pos :y2 :pointSize :3];
                    else {
                        [DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 :  x1Pos - NW_FLAG_BACK :y2 - EFLAG_OFFSET : pointSize];
                        [DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1Pos - NW_FLAG_BACK :y2 - (UP_EXT_FLAG + yOffsetAbove) : pointSize];
                    }
                }
            }
            else if (routineCode == NW_QFLAG) {
                if (y1 > y2) {
                    if (flagType == BERIO_FLAG)
                        [DRAWER PSBerioFlagBelow:x1Pos :y2 :pointSize :4];
                    else {
                        [DRAWER placeMusicCharCodeAt:CG_SFLAGDOWN : 1 : x1Pos :y2 + EFLAG_OFFSET : pointSize];
                        [DRAWER placeMusicCharCodeAt:CG_EXTFLAGDOWN : 1 : x1Pos : y2 + yOffset : pointSize];
                        [DRAWER placeMusicCharCodeAt:CG_EXTFLAGDOWN : 1 : x1Pos : y2 + yOffset2 : pointSize];
                    }
                }
                else {
                    if (flagType == BERIO_FLAG)
                        [DRAWER PSBerioFlagAbove:x1Pos :y2 :pointSize :4];
                    else {
                        [DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1Pos - NW_FLAG_BACK : y2 - EFLAG_OFFSET : pointSize];
                        [DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1Pos - NW_FLAG_BACK : y2 - (UP_EXT_FLAG + yOffsetAbove) : pointSize];
                        [DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1Pos - NW_FLAG_BACK : y2 - (UP_EXT_FLAG2 + yOffsetAbove) : pointSize];
                    }
                }
            }
            [DRAWER drawRLineWithWidth:x1 : y1 : 0.0 : y2-y1  : STEMWIDTH];
        }
        else {
            if (isFirstNote && beam) {
                [beam drawImage];
            }
        }
    }
    [self drawCP];
}

/*******************************/
- (void)setNWData:(NoteWriterImage *)data
{
	nwData.RoutineCode = data->RoutineCode;
	nwData.DSSpecial = data->DSSpecial;
	nwData.Mouse1 = data->Mouse1;
	nwData.Mouse2 = data->Mouse2;
	nwData.Mouse3 = data->Mouse3;
}
/*********************************************/
- (void)setNWAcc:(int)accValue
{
	int dist = accValue / 10;
	int acc = accValue % 10;
	if (acc) {
		[self setAccidental: [self calcNAAcc:acc]];
		[self setAccOn:YES];
	}
	if (dist) [self setAccPos:dist];
}
/*******************************/
- (void)calcAcc
{
}
/*********************************************/
- (void)drawInChord
{
    float xPos;
     [DRAWER setMusicFont:pointSize];
    [self setColor];
    if (y2 > y1) {
        if (shiftFlag == RIGHT) xPos = [chord stemPos] + NOTEHALFWIDTH;
        else xPos = [chord stemPos] - NOTEHALFWIDTH;
    }
    else {
        if (shiftFlag == LEFT) xPos = [chord stemPos] - NOTEHALFWIDTH;
        else  xPos = [chord stemPos] + NOTEHALFWIDTH;
    }
    switch(routineCode) {
        case NW_DW:
            if ([CONTROLLER breveType] == KEITH_BREVE) {
                [DRAWER placeMusicCharCodeAt:CG_DOUBLEWHOLENOTE : 1 : xPos - DOUBLEWHOLENOTEHALFWIDTH : y1 : pointSize];
            }
                 else [DRAWER PSDrawBreve:x1 : y1 : pointSize];
            break;
        case NW_W:
            [DRAWER placeMusicCharCodeAt:CG_WHOLENOTE : 1 : xPos - WHOLENOTEHALFWIDTH : y1 : pointSize];break;
        case NW_HALF:
            [DRAWER placeMusicCharCodeAt:CG_HALFHEAD : 1 : xPos - NOTEHALFWIDTH : y1 : pointSize]; break;
        default: [self drawHead:xPos :y1];
    }
    [self addAccidental];
    [self drawLedgers];
    if (glissTo && startsGliss) [self drawGliss];
    if (glissFrom && endsGliss) [self checkCrossPageGliss];
	[self drawCP];
}
/*******************************/
- (void)afterMove
{
    [self countSteps];
}
/*******************************/
- (void)afterUndo
{
    [self countSteps];
}
/*******************************/
- (void)calcOffsets
{
    [score checkGraceInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self countSteps];
    if (chord) {
        [chord offsetAllNotesTo:xOffset];
        [chord setBeatPos:beatPos];
        if (selectedCP != SELECT_SECOND) {
            if (!isBeamed) [chord setDefaultStem];
            else [beam resetStems];
        }
    }
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:beatPos]];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif		
    [self getExtendedEraseRect];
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
	[self checkNWBeam];
}
/*******************************/
- (void)checkNWBeam
{
	Measure *measure = [[[score voices] objectAtIndex: voiceNum] objectAtIndex:measureNum];
	float newY2 = 0.0;
	newY2 = [measure checkNWBeamClip:self];
	if (newY2 != 0.0) y2 = newY2;
}
/*******************************/
- (void)howardAdjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = pos.y;
//    if (![score howardLock]) [self adjustStem];
	[self checkNWBeam];	
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoordsOfSlurSegment:self];
#endif
	
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = pos.y;
//    [self adjustStem];
	[self checkNWBeam];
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
	[self sety2: pos.y];
//	[self checkNWBeam];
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
    [self countSteps];
}
/*********************************************/
- (float)calcDefaultStem
{
    float length = pointSize;
    if (routineCode == NW_TSEC) length += STEM_ADD;
    if (routineCode == NW_SFT) length += (STEM_ADD * 2);
	return length;
}
/*******************************/
- (void)setDefaultStem
{
	if ([staffAssoc isKindOfClass:[NWNoteWriterStaff class]]) {		
		y2 = (direction == DOWN ? y1 - [self calcDefaultStem] :
			  y1 + [self calcDefaultStem]);
		if ((direction == DOWN && y2 >= [staffAssoc midLine]) ||
			(direction == UP && y2 < [staffAssoc midLine]))
			y2 = [staffAssoc midLine];
	}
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
/*********************************************/
- (int)minimumSteps
{
    int octSteps = (int)((pointSize / [staffAssoc pointSize]) * 7.0);
    if (routineCode == NW_DW || routineCode == NW_W || routineCode == NW_HALF ||  routineCode == NW_Q || 
		routineCode == NW_E || routineCode == NW_SI || routineCode == NW_STEM) return octSteps;
    else if (routineCode == NW_TSEC) return octSteps + 1;
    else if (routineCode == NW_SFT) return octSteps + 2;
    else return octSteps;
}
/*******************************/
- (void)setRhythm:(int)newRhythm
{
	switch (newRhythm) {
		case 0: routineCode = NW_W; break;
		case 1: routineCode = NW_HALF; break;
		case 2: routineCode = NW_Q; break;
		case 3: routineCode = NW_E; break;
		case 4: routineCode = NW_SI; break;
		case 5: routineCode = NW_TSEC; break;
		default: routineCode = NW_Q; break;
	}
    [self recalcDuration];
    if (chord) [chord setNADuration:noteDuration];
}
/*******************************/
- (void)recalcDuration
{
	float baseDur = 1.0;
	switch (routineCode) {
		case NW_DW: baseDur = 8.0; break;
		case NW_W: baseDur = 4.0; break;
		case NW_HALF: baseDur = 2.0; break;
		case NW_Q: baseDur = 1.0; break;
		case NW_E: baseDur = 0.5; break;
		case NW_SI: baseDur = 0.25; break;
		case NW_TSEC: baseDur = 0.125; break;
		case NW_SFT: baseDur = 0.0625; break;
		default: baseDur = 1.0; break;
	}
	noteDuration = durRound(baseDur * (float)tuplet / (float)inTimeOf);
	if (dotted) noteDuration *= multForDots(dotted);
}
/*******************************/
- (void)calcTremoloFrom:(int)maxTrem
{
    if (maxTrem > 4) {
        tremolo = maxTrem;
        if (routineCode == NW_Q || routineCode == NW_HALF || routineCode == NW_W || routineCode == NW_DW) {
            if (direction == UP) tremOffset = 2;
            else tremOffset = 2;
        }
        else tremOffset = 1;
        return;
    }
    switch (routineCode) {
        case NW_DW: tremolo = maxTrem; break;
        case NW_W: tremolo = maxTrem; break;
        case NW_HALF: tremolo = maxTrem; break;
        case NW_Q: tremolo = maxTrem; break;
        case NW_E: tremolo = maxTrem - 1; break;
        case NW_SI: 
			tremolo = maxTrem - 2;
            tremOffset = 1; break;
        case NW_TSEC: tremolo = maxTrem - 3;
            tremOffset = 2; break;
        case NW_SFT: tremolo = 0; 
			tremOffset = 0; 
			break;
     }
    if (tremolo < 0) tremolo = 0;
}
/*********************************************/
- (void)writeNWInChord:(NSMutableData *)outStream
{
    float saveY2 = y2;
    y2 = y1;
    [self writeNWImage:outStream];
    y2 = saveY2;
}
/**************************************/
- (int)nWOrigNoteType
{
    switch (routineCode) {
        case NW_E: return WasEighth;
        case NW_SI: return WasSixteenth;
        case NW_TSEC: return WasThirtySecond;
        case NW_SFT: return WasSixtyFourth;
    }
    return WasQuarter;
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
    char dot;
    if (dotted) dot = NWTRUE; else dot = NWFALSE;
    if (drawsTuplet && tupletImage) [tupletImage writeNWImage:outStream];
    if (isBeamed) {
        writeNWGBNote(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
        if (isFirstNote && beam) [beam writeNWGBeam:outStream];
        return;
    }
    else {
        switch (routineCode) {
            case NW_DW:
                writeNWDWhole(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case NW_W:
			case NW_HALF:
                writeNWHalf(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case NW_Q:
                writeNWQuarter(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum,
                               WasQuarter, outStream); break;
            case NW_E:
                writeNWEighth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream); break;
            case NW_SI:
                writeNWSixteenth(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
            case NW_TSEC:
                writeNWThirtySecond(x1Pos,y1Pos,y2Pos,dot, aType, aPos, sNum, outStream);
                break;
            case NW_SFT:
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
- (void)restrainMove:(NSPoint *)newPos
{
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    return self;
}
/*******************************/
- (void)copyDataTo:newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterNote *newObj = [[NWNoteWriterNote allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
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
	float baseLine, lineHeight, yBot, yTop, xPos;
	if ([staffAssoc isKindOfClass:[NWNoteWriterStaff class]]) {
        int font = [DRAWER musicFont];
		baseLine =  [staffAssoc bottom];
		lineHeight = [staffAssoc pointSize] / 4;
		yBot = baseLine - lineHeight;
		yTop = [staffAssoc top] + lineHeight;
		xPos = x1 - NOTEHALFWIDTH;
        if (ledgersOn) {
            if (y1 <= yBot) {
                if (shouldShiftLedgers(headType)) xPos += MEDNOTEHALFWIDTH;
                [DRAWER PSDrawMedLedgersDown:xPos : yBot : lineHeight : y1 : pointSize : [staffAssoc pointSize] : font];
            }
            else if (y1 >= yTop) {
                if (shouldShiftLedgers(headType)) xPos -= MEDNOTEHALFWIDTH;
                    [DRAWER PSDrawMedLedgersUp:xPos : yTop : lineHeight : y1 : pointSize : [staffAssoc pointSize] : font];
            }
        }
	}
	if (noteBracket) [self drawNoteBracket];
}

/*******************************/
- (void)drawMedLedgers
{
	float baseLine, lineHeight, yBot, yTop, xPos;
	if ([staffAssoc isKindOfClass:[NWNoteWriterStaff class]]) {	
        int font = [DRAWER musicFont];
		baseLine =  [staffAssoc bottom];
		lineHeight = [staffAssoc pointSize] / 4;
		yBot = baseLine - lineHeight;
		yTop = [staffAssoc top] + lineHeight;
		xPos = x1 - NOTEHALFWIDTH;
        if (ledgersOn) {
            if (y1 <= yBot) {
                if (shouldShiftLedgers(headType)) xPos += NOTEHALFWIDTH;
                if (routineCode == NW_W) [DRAWER PSDrawMedLedgersDown:xPos :yBot :lineHeight :y1 : pointSize :[staffAssoc pointSize] :font];
                else  [DRAWER PSDrawLedgersDown:xPos : yBot : lineHeight : y1 : pointSize : [staffAssoc pointSize] :  [DRAWER musicFont]];
            }
            else if (y1 >= yTop) {
                if (shouldShiftLedgers(headType)) xPos -= NOTEHALFWIDTH;
                    if (routineCode == NW_W)  [DRAWER PSDrawMedLedgersUp:xPos : yTop : lineHeight : y1 : pointSize : [staffAssoc pointSize] :  font];
                    else  [DRAWER PSDrawLedgersUp:xPos : yTop : lineHeight : y1 : pointSize : [staffAssoc pointSize] :  font];
            }
        }
	}
    if (noteBracket) [self drawNoteBracket];
}
/*******************************/
 - (void)drawWideLedgers
{
	float baseLine, lineHeight, yBot, yTop, xPos;
	if ([staffAssoc isKindOfClass:[NWNoteWriterStaff class]]) {	
		baseLine =  [staffAssoc bottom];
		lineHeight = [staffAssoc pointSize] / 4;
		yBot = baseLine - lineHeight;
		yTop = [staffAssoc top] + lineHeight;
		xPos = x1 - NOTEHALFWIDTH;
        if (ledgersOn) {
            if (y1 <= yBot) {
                if (shouldShiftLedgers(headType)) xPos += WIDENOTEHALFWIDTH;
                [DRAWER PSDrawWideLedgersDown:xPos : yBot : lineHeight : y1 : pointSize : [staffAssoc pointSize]];
            }
            else if (y1 >= yTop) {
                if (shouldShiftLedgers(headType)) xPos -= WIDENOTEHALFWIDTH;
                    [DRAWER PSDrawWideLedgersUp:xPos : yTop : lineHeight : y1 : pointSize : [staffAssoc pointSize]];
            }
        }
	}
    if (noteBracket) [self drawNoteBracket];
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNoteWriterNote\n");
#endif	

}
/*******************************/
@end
