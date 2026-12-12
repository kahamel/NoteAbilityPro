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
#import "NWAncient.h"
#import "CypherSymbolsDefs.h"
#include "AncientDefs.h"

#define TIE_INCREMENT (pointSize * .125)
#define TIESTART_X (pointSize / 3)
#define TIESTART_X2 (pointSize / 8)
#define TIEEND_X (pointSize / 15)
#define TIEEND_X2 (pointSize / -6)
#define TIESTART_Y ((pointSize / 6) * tieDirection)
#define SHORTTIE_X (pointSize / 4)

/*******************************/
static int tieYOffset = 0;
static int tieYOffset2 = 0;
static int tieHeight = 0;
static int tieStartXOffset = 0;
static int tieEndXOffset = 0;
static int tieDirection = UP;
/*******************************/
#define KEY_OFFSET 7
#define DIATONIC_SCALE 7
static int scaleDiatonic[DIATONIC_SCALE] = {0, 2, 4, 5, 7, 9, 11};
#define STEPS_PER_OCTAVE 7
/*******************************/

/*
 BEAMING OPTIONS
 
 1) just do the beaming during drawing by collecting cyphers that are in the same quarter beat and
 2) create a cyber beam group and add the cypher objects to an array
 - this would mean that copying and pasting and cutting would have to be handled... 
 - however, flexible beaming would be possible
*/
/*******************************/

/*******************************/
/*******************************/

@implementation NWAncient : NWTab

/*******************************/
- (id)init
{
    if (!(self = [super init])) return nil;
    xOffset = 0.0;
    relDur = DEF_RELDUR;
    inTimeOf = 1;
    tupletValue = 1;
    startsTie = NO;
    endsTie = NO;
    tiedTo = nil;
    tiedFrom = nil;
    tiedToID = NO_IMAGE;
    dottedTie = NO;
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {
        [self setColor];
        if (ancient) {
            [self drawMainAncient:ancient :x1 :y1];
            if (tupletValue == 3) [self drawAncientTriplet];
            else if (tupletValue == 5) [self drawAncientQuintuplet];
            if (startsTie && tiedTo) {
                [self drawTie];
            }
            if (endsTie && (beatPos == 0.0)) {
                if ([score shouldDrawShortTie:measureNum]) {
                    if (dottedTie) [self drawShortDottedTie];
                    else [self drawShortTie];
                }
            }

        }
        [self drawCP];
    }
}
/*******************************/

- (void)drawAncientTriplet
{
/*    NSMutableArray *array = [NSMutableArray arrayWithCapacity:3];
    [score findTuplets:3 :array including:self];
    if ([array count]) {
        int value = 3;
        if ([array count] >= 12) value = 12;
        else if ([array count] >= 6) value = 6;
        if ([array objectAtIndex:0] == self) {
            float x1Pos = [[array objectAtIndex:0] x1];
            float x2Pos = [[array lastObject] x1];
            float y1Pos = [staffAssoc y1] + ((steps + 7) * [staffAssoc staffSpace]);
            float numberWidth = ([array count] < DOUBLE_DIGITS ? SINGLE_NUM * CYPHER_TUPLET_SIZE : DOUBLE_NUM * CYPHER_TUPLET_SIZE);
            PSTupletBracketCypher(x1Pos, y1Pos, x2Pos, y1Pos, pointSize * CYPHER_TUPLET_SIZE, numberWidth, UP);
            PSDrawTuplet((x1Pos + x2Pos) / 2.0, y1Pos, pointSize * CYPHER_TUPLET_SIZE, value);
        }

    }
    [array removeAllObjects];
*/
}
/*******************************/
- (void)drawAncientQuintuplet
{
/*
    NSMutableArray *array = [NSMutableArray arrayWithCapacity:5];
    [score findTuplets:5 :array including:self];
    if ([array count]) {
        int value = 5;
        if ([array count] >= 20) value = 20;
        else if ([array count] >= 10) value = 10;
        if ([array objectAtIndex:0] == self) {
            float x1Pos = [[array objectAtIndex:0] x1];
            float x2Pos = [[array lastObject] x1];
            float y1Pos = [staffAssoc y1] + ((steps + 7) * [staffAssoc staffSpace]);
            
            
            float numberWidth = ([array count] < DOUBLE_DIGITS ? SINGLE_NUM : DOUBLE_NUM);
            PSTupletBracketCypher(x1Pos, y1Pos, x2Pos, y1Pos, pointSize * CYPHER_TUPLET_SIZE, numberWidth, UP);
            
            PSDrawTuplet((x1Pos + x2Pos) / 2.0, y1Pos, pointSize * CYPHER_TUPLET_SIZE, value);
        }
        
    }
    [array removeAllObjects];
   */
}
/*********************************************************************/
- (void)drawMainAncient:(AncientStruct *)ancientStruct :(float)xPos :(float)yPos
{
	
    int scaleDegree = [ancientStruct scaleDegree];
    if (scaleDegree != ANCIENT_REST) {
        NSPoint drawPoint = NSMakePoint(xPos, yPos);
        CGGlyph lString[2] = {0,0};
        float offX = pointSize * ancientXOffsets[scaleDegree + 2];
        float offY = pointSize * ancientYOffsets[scaleDegree + 2];
        NSFont *erhuFont = [NSFont fontWithName:@"Cypher" size:pointSize * CYPHER_SYMBOL_MULT];
        lString[0] = [erhuFont glyphWithName:ancientNames[scaleDegree + 2]];
        [DRAWER placeCypherCharAt:lString :1 :drawPoint.x + offX :drawPoint.y + offY :erhuFont];
        if ([ancientStruct hasTie]) {
            float xPos = [score findBarlineXAfter:self];
            offX = pointSize * -.13;
            offY = pointSize * -.9;
            lString[0] = [erhuFont glyphWithName:ancientNames[19]];
            [DRAWER placeCypherCharAt:lString :1 :xPos + offX :drawPoint.y + offY :erhuFont];
        }
        [self drawAncientAcc:xPos :yPos :[ancient ancientAccidental] :pointSize];
        drawPoint.x += (pointSize * 0.9);
        drawPoint.y -= (pointSize * .5);
        switch ([ancientStruct addition]) {
            case 1:
                offX = pointSize * ancientXOffsets[18];
                offY = pointSize * ancientYOffsets[18];
                lString[0] = [erhuFont glyphWithName:ancientNames[18]];
                [DRAWER placeCypherCharAt:lString :1 :drawPoint.x + offX :drawPoint.y + offY :erhuFont];
                break;
            case 2:
                offX = pointSize * ancientXOffsets[20];
                offY = pointSize * ancientYOffsets[20];
                lString[0] = [erhuFont glyphWithName:ancientNames[20]];
                 [DRAWER placeCypherCharAt:lString :1 :drawPoint.x + offX :drawPoint.y + offY :erhuFont];
                break;
            case 3:
                offX = pointSize * ancientXOffsets[21];
                offY = pointSize * ancientYOffsets[21];
                lString[0] = [erhuFont glyphWithName:ancientNames[21]];
                 [DRAWER placeCypherCharAt:lString :1 :drawPoint.x + offX :drawPoint.y + offY :erhuFont];
                break;
         }
        drawPoint.x -= (pointSize * 0.9);
        drawPoint.y += (pointSize * .5);
        drawPoint.y += pointSize * CIRCLE_ABOVE;
        switch ([ancient circleType]) {
            case 0:
                offX = pointSize * ancientXOffsets[0];
                offY = pointSize * ancientYOffsets[0];
                lString[0] = [erhuFont glyphWithName:ancientNames[0]];
                [DRAWER placeCypherCharAt:lString :1 :drawPoint.x + offX : drawPoint.y + offY :erhuFont];
                break;
            case 1:
                offX = pointSize * ancientXOffsets[1];
                offY = pointSize * ancientYOffsets[1];
                lString[0] = [erhuFont glyphWithName:ancientNames[1]];
                 [DRAWER placeCypherCharAt:lString :1 :drawPoint.x + offX :drawPoint.y + offY :erhuFont];
                break;
            case 2:
                break;
        }
    }
}
/******************************************************************/
- (void)drawAncientAcc:(float) xPosition :(float)yPosition :(int)accType  :(float)pSize
{
    xPosition -= (pSize * ACC_XPOS_ANCIENT);
    yPosition += (pSize * ACC_YPOS_ANCIENT);
    float actualFontSize = pSize;
    float doubleFlatExtra = pSize * ACC_DFL_EXTRA;
    
    float dsExtra = pSize * ACC_DS_EXTRA;
    float shExtra = pSize * ACC_SH_EXTRA;
    float natExtra = pSize * ACC_NAT_EXTRA;
    [DRAWER setMusicFont:actualFontSize];
    
    switch (accType) {
        case DBLSHARP:
            [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 : xPosition-dsExtra : yPosition : actualFontSize];
            break;
        case SHARP:
            [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPosition-shExtra : yPosition : actualFontSize];
            break;
        case NATURAL:
            [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 :xPosition-natExtra : yPosition : actualFontSize];
            break;
        case FLAT:
            [DRAWER placeMusicCharCodeAt:CG_FLAT :  1 : xPosition : yPosition : actualFontSize];
            break;
        case DBLFLAT:
            [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPosition-doubleFlatExtra : yPosition : actualFontSize];
            break;
        default: break;
    }
}

/******************************************************************/
- (void)addNotes:(Player *)player :(int)trans :(float)startTime :(float)bMult :(int) vNum :(ScoreView *)theScore
{
    float theDur = [self midiDuration] * .95;
    int addAcc =  ([ancient ancientAccidental] == NOACC ? 0 : [ancient ancientAccidental]);
    if (pitch > 0 && theDur > 0.0 && tiedFrom == nil) {
        float playAt = startTime + (beatPos * bMult);
        [player addANote:self :pitch + addAcc + trans :theDur :DEF_VEL at:playAt inVoice: vNum inScore:theScore];
    }
}
/*******************************/
- (float)midiDuration
{
    float theDur = [self fullDuration];
    
    if ([ancient hasTie]) theDur += 1.0;
    return theDur;
//    float addDur = [score checkForExtensionsPast:self];
//    return theDur + addDur;
}
/*******************************/
- (float)fullDuration
{
    if (endsTie) return 0.0;
    else if (startsTie) return (noteDuration + [tiedTo addDuration]);
    else return noteDuration;
}
/*******************************/
- (float)addDuration
{
    if (startsTie) return noteDuration + [tiedTo addDuration];
    else if (endsTie) return noteDuration;
    else return 0.0;
}
/*******************************/
- (float)accidentalWidth
{
    float noteLeft = (x1 + xOffset) - (pointSize * CYPHER_ACC_WIDTH);
    float l = [self getLeftEdge];
    return (noteLeft - l);
    
}
/*************************************************/

- (AncientStruct *)ancient { return ancient; }
- (void)setAncient:(AncientStruct *)cy { ancient = cy; }
- (void)setPitch:(int)p { pitch = p; }
- (int)pitch { return pitch; }
- (void)setTupletValue:(int)t { tupletValue = t; }
- (void)setInTimeOf:(int)t { inTimeOf = t; }
- (int)tupletValue { return tupletValue; }
- (int)inTimeOf { return inTimeOf; }
- (BOOL)startsTie { return startsTie; }
- (BOOL)endsTie { return endsTie; }
- (BOOL)dottedTie { return dottedTie; }
- (NWAncient *)tiedTo { return tiedTo; }
- (NWAncient *)tiedFrom { return tiedFrom; }
- (void)setStartsTie:(BOOL)yesOrNo { startsTie = yesOrNo; }
- (void)setEndsTie:(BOOL)yesOrNo { endsTie = yesOrNo; }
- (void)setDottedTie:(BOOL)yesOrNo { dottedTie = yesOrNo; }
- (void)setTiedFrom:(NWAncient *)t { tiedFrom = t; }
- (void)setTiedTo:(NWAncient *)t { tiedTo = t; }
- (int)tiedTieID { return tiedToID; }
- (void)setTiedToID:(int)t { tiedToID = t; }

/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = y2 = pos.y;
    
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1] + xOffset];
}

/*******************************/
- (void)calcOffsets
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    xOffset = x1 - ([spine getBeatPos:beatPos] + [staffAssoc x1]);
    [self countSteps];
    [self adjustToStaff];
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
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self getExtendedEraseRect];
}
/*******************************/
- (float)getLeftEdge
{
    float leftEdge = (x1 + xOffset) - (pointSize * CYPHER_LEFT_OFF);
    return leftEdge;
}
// this is called by the formatter - treat the ornament as if it is an accidental since it is offset to the left
// of the main image - and it should work the same way as an accidental...
/*******************************/
- (float)getRightEdge
{
    float rightEdge = (x1 + xOffset) + (pointSize * CYPHER_ACC_WIDTH);
    return rightEdge;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1 - pointSize * CYPHER_ERASE_LEFT, y1 - pointSize * CYPHER_ERASE_BOTTOM, pointSize * CYPHER_ERASE_WIDTH, pointSize * CYPHER_ERASE_HEIGHT);
    return theRect;
}

/*******************************/
- (NSRect)getImageRect
{
    float l = [self getLeftEdge];
    float r = [self getRightEdge];
    NSRect theRect = NSMakeRect(l, y1 - pointSize * CYPHER_IMAGE_OFFX, r - l, pointSize);
    return theRect;
}

/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    tiedToID = ((startsTie && tiedTo) ? [tiedTo imageID] : NO_IMAGE);

    [super encodeWithCoder:aCoder];
 	if ([CONTROLLER activity] == EXPORTING_IPAD) {
        [aCoder encodeObject:ancient forKey:@"ancient"];
        [aCoder encodeInt:tupletValue forKey:@"tupletValue"];
        [aCoder encodeInt:inTimeOf forKey:@"inTimeOf"];
        [aCoder encodeBool:startsTie forKey:@"startsTie"];
        [aCoder encodeBool:endsTie forKey:@"endsTie"];
        [aCoder encodeInt:tiedToID forKey:@"tiedToID"];
	}
	else {
        [aCoder encodeObject:ancient];
        [aCoder encodeValuesOfObjCTypes:"ii", &tupletValue, &inTimeOf];
        [aCoder encodeValuesOfObjCTypes:"ccci", &startsTie, &endsTie, &dottedTie, &tiedToID];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
     if (!(self = [super initWithCoder:aDecoder])) return nil;
	if ([CONTROLLER importFromIPad] == YES) {
        ancient = [aDecoder decodeObjectForKey:@"ancient"];
        tupletValue = [aDecoder decodeIntForKey:@"tupletValue"];
        inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];
        startsTie = [aDecoder decodeBoolForKey:@"startsTie"];
        endsTie = [aDecoder decodeBoolForKey:@"endsTie"];
        dottedTie = [aDecoder decodeBoolForKey:@"dottedTie"];
        tiedToID = [aDecoder decodeIntForKey:@"tiedToID"];

    }
    else {
        ancient = [aDecoder decodeObject];
		[aDecoder decodeValuesOfObjCTypes:"ii", &tupletValue, &inTimeOf];
        [aDecoder decodeValuesOfObjCTypes:"ccci", &startsTie, &endsTie, &dottedTie, &tiedToID];
    }
    return self;
}

/*******************************/
- (int)direction { return DOWN; }  // this is needed for slurs...
/*******************************/
- (float)slurTop
{
    float pos = y1 + (pointSize * CYPHER_SLUR_TOP);
    return pos;
}
/*******************************/
- (float)tieTop
{
    float pos = y1 + (pointSize * CYPHER_TIE_TOP);
    return pos;
}

/*******************************/
- (float)slurBottom
{
    return y1 - (pointSize * CYPHER_SLUR_BOTTOM);
}

/*******************************/
- (void)copyDataTo:(NWAncient *)newObj
{
    [super copyDataTo:newObj];
    [newObj setAncient:[ancient copy]];
    [newObj setTupletValue:tupletValue];
    [newObj setInTimeOf:inTimeOf];
    [newObj setStartsTie:startsTie];
    [newObj setEndsTie:endsTie];
    [newObj setDottedTie:dottedTie];
    [newObj setTiedFrom:tiedFrom];
    [newObj setTiedTo:tiedTo];
  
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWAncient *newObj = [[NWAncient allocWithZone:zone] init];
    [self copyDataTo:newObj];

    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWAncient");
#endif	
    {  return; };
}

static int pitchFromScale[16] = { 59, 60, 62, 64, 65, 66, 67, 69, 71, 72, 74, 76, 77, 78, 79, 81};
/*******************************/
- (void)createAncientFrom:(id)note
{
    int p = 0;
    if (isANote([note routineCode])) {
        p = [note keyNote];
    }
    float dur = [note noteDuration];
    int noteSteps = [note steps];
    ancient = [[AncientStruct allocWithZone:nil] init];
    float realDur = dur;
    if ([note tuplet] == 3) realDur = durRound(dur * 3.0 / 2.0);
    else if ([note tuplet] == 5) realDur = durRound(dur * 5.0 / 4.0);
    if (realDur >= 2.0) [ancient setAddition:ANCIENT_EXTENDER];
    if (realDur == 1.5) [ancient setNoteType:3];
    else if (realDur == 1.0) [ancient setNoteType:4];
    else if (realDur == 0.75) [ancient setNoteType:5];
    else if (realDur == 0.5) [ancient setNoteType:6];
    else if (realDur == 0.375) [ancient setNoteType:7];
    else if (realDur == 0.25) [ancient setNoteType:8];
    else if (realDur == 0.125) [ancient setNoteType:9];
    if (isARest([note routineCode])) {
        [ancient setPitch:0];
        [self setPitch:0];
        [ancient setScaleDegree:ANCIENT_REST];
    }
    else {
        int acc = ([note accidental] == FLAT || [note accidental] == SHARP ? [note accidental] : NOACC);
        int scaleDegree = noteSteps + 3;
        if (scaleDegree >= 5) scaleDegree++;
        if (scaleDegree >= 13) scaleDegree++;
        if ((scaleDegree == 4 || scaleDegree == 12) && acc == SHARP) {
            scaleDegree++;
            acc = NOACC;
        }
        if (scaleDegree > 15) scaleDegree = 15;
        if (scaleDegree < 0) scaleDegree = 0;
        [ancient setPitch:pitchFromScale[scaleDegree]];
        [self setPitch:[ancient pitch]];
        [ancient setAncientAccidental:acc];
        [ancient setScaleDegree:scaleDegree];
        [self setAncientBeatFrom:note];
        if ([note startsTie] && [note tiedTo] != nil) [ancient setHasTie:YES];
        
    }
}
/*******************************/
- (void)setAncientBeatFrom:(NWNote *)note
{
    if ([note beatPos] == 0.0) {
        [ancient setCircleType:CIRCLE_OPEN];
        return;
    }
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:[note measureNum]];
    if ([mInfo isAncientMiddle:[note beatPos]]) {
        [ancient setCircleType:CIRCLE_FILLED];
    }
    
}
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

/**********************************************/
- (void)drawTie
{
	System *nextSystem;
	System *thisSystem;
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
	x1Pos = x1;
    float y1Pos = [self tieTop];
	nextSystem = [score findSystemFromMeasure:[tiedTo measureNum]];
	thisSystem = [score findSystemFromMeasure: measureNum];
	if (thisSystem != nextSystem) {
		x2Pos = [thisSystem lastBarlineOnSystem];
        if (dottedTie) [DRAWER PSDrawDottedTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
									   y1Pos + TIESTART_Y + addY : x2Pos : y1Pos + TIESTART_Y + addY :
									   pointSize : (float)tieDirection : addHeight : thick : fixed];
        else [DRAWER PSDrawTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
					   y1Pos + TIESTART_Y + addY : x2Pos : y1Pos + TIESTART_Y + addY :
					   pointSize : (float)tieDirection : addHeight : thick : fixed];
        if ([score findPageOfMeasure:[tiedTo measureNum]] == [score findPageOfMeasure:measureNum]) {
            if (dottedTie) [tiedTo drawShortDottedTie];
            else [tiedTo drawShortTie];
        }
    }
    else {
        x2Pos = [tiedTo x1];
        float y2Pos = [tiedTo tieTop];
        if (dottedTie) [DRAWER PSDrawDottedTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                                       y1Pos + TIESTART_Y + addY :
                                       x2Pos - NOTEHALFWIDTH - tieEndX + addEnd :
                                       y2Pos + TIESTART_Y + addY2 :
                                       pointSize : (float)tieDirection : addHeight : thick : fixed];
         else [DRAWER PSDrawTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                       y1Pos + TIESTART_Y + addY :
                       x2Pos - NOTEHALFWIDTH - tieEndX + addEnd :
                       y2Pos + TIESTART_Y + addY2 :
                       pointSize : (float)tieDirection : addHeight : thick : fixed];
		}
}
/*******************************/
- (void)drawShortTie
{
	float x1Pos = x1;
	float tieEndX = ([PREFERENCES tieLocation] ? TIEEND_X2 : TIEEND_X);
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    [DRAWER PSDrawTie:[[score spineFromMeasure:measureNum] startMeasure] :
			  [self tieTop] + TIESTART_Y : x1Pos - NOTEHALFWIDTH - tieEndX : [self tieTop] + TIESTART_Y :
			  pointSize : (float)tieDirection : addHeight : thick : [PREFERENCES uniformTieHeight]];
}
/*******************************/
- (void)drawShortDottedTie
{
	float x1Pos = x1;
	float tieEndX = ([PREFERENCES tieLocation] ? TIEEND_X2 : TIEEND_X);
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    [DRAWER PSDrawDottedTie:[[score spineFromMeasure:measureNum] startMeasure] :
					[self tieTop] + TIESTART_Y : x1Pos - NOTEHALFWIDTH - tieEndX : [self tieTop] + TIESTART_Y :
					pointSize : (float)tieDirection : addHeight : thick : [PREFERENCES uniformTieHeight]];
}
/*******************************/
- (void)findTies
{
    NWAncient *foundImage;
    if (tiedToID != NO_IMAGE) {
        foundImage = [score findNoteImageWithID:tiedToID beginningAt:measureNum];
        if (foundImage) {
            [self setTiedTo:foundImage];
            [foundImage setTiedFrom:self];
			[self getExtendedEraseRect];
        }
    }
}
- (BOOL)isExtendedNote { return NO; }
- (int)tuningValue { return 0; }
/******************************************************************/

@end
