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
/*******************************/
/*******************************/

/*******************************/
@implementation NWTuplet : NWImage
/*******************************/
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        hasBracket = YES;
        isHidden = NO;
        showRatio = NO;
        showNoteRatio = NO;
        direction = UP;
        noteList = [[NSMutableArray alloc] initWithCapacity:2];
        saveNotes = [[NSMutableArray alloc] initWithCapacity:2];
        yOffset1 = 0.0;
        yOffset2 = 0.0;
        xOffset1 = 0.0;
        xOffset2 = 0.0;
        forceDirection = BOTH;
        numCP = 2;
        isNested = NO;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    float centreX,centreY,numberWidth;
	int noteType;
    if (!isHidden) {
        if (startNote && endNote) {			
            [DRAWER setMusicFont:pointSize];
            y1 = [self calcY1] + yOffset1;
            y2 = [self calcY2] + yOffset2;
            x1 = [self calcX1] + xOffset1;
            x2 = [self calcX2] + xOffset2;
			if (yOffset1 == 0.0 && yOffset2 == 0.0) [self checkNoteOverlaps];
            centreX = x1 + ((x2 - x1) / 2);
            centreY = y1 + ((y2 - y1) / 2);
            if (hasBracket) {
                numberWidth = (tupletValue < DOUBLE_DIGITS ? SINGLE_NUM : DOUBLE_NUM);
 				if (showNoteRatio) numberWidth += (inTimeOf < DOUBLE_DIGITS ? RATIO_ADD2 : D_RATIO_ADD2);
				else if (showRatio) numberWidth +=(inTimeOf < DOUBLE_DIGITS ? RATIO_ADD : D_RATIO_ADD);
                if (x2 - x1 > numberWidth) [DRAWER PSTupletBracket:x1 : y1 : x2 : y2 : pointSize : numberWidth : direction];
                if (showNoteRatio) {
                        noteType = [self calcNoteTypeTuplet];
                        [DRAWER PSDrawNoteTuplet:centreX :centreY :pointSize :tupletValue :inTimeOf : noteType : noteType];
                    }
                    else if (showRatio)  [DRAWER PSDrawRatio:centreX :centreY :pointSize :tupletValue :inTimeOf];
                    else  [DRAWER PSDrawTuplet:centreX : centreY : pointSize : tupletValue];
            }
            else {
                if (showNoteRatio) {
                    noteType = [self calcNoteTypeTuplet];
                    [DRAWER PSDrawNoteTuplet:centreX :centreY :pointSize :tupletValue :inTimeOf : noteType : noteType];
                }
                     else if (showRatio) [DRAWER PSDrawRatio:centreX :centreY :pointSize :tupletValue :inTimeOf];
                else [DRAWER PSDrawTuplet:centreX : centreY : pointSize : tupletValue];
            }
            [self drawCP];
        }
    }
}
/*******************************/
- (int)calcNoteTypeTuplet
{
	float totalDuration;
	if ([startNote measureNum] != [endNote measureNum]) {
		totalDuration = durRound([[[score controller] editor] calcDurFrom:[startNote measureNum] :[startNote beatPos] 
			to:[endNote measureNum] :[endNote beatPos] inScore:score] + [endNote noteDuration]);
	}
	else totalDuration = durRound([endNote beatPos] + [endNote noteDuration] - [startNote beatPos]);
	totalDuration = durRound(totalDuration / inTimeOf);
	if (totalDuration >= 4.0) return WHOLENOTE;
	else if (totalDuration >= 2.0) return HALFNOTE;
	else if (totalDuration >= 1.0) return QUARTERNOTE;
	else if (totalDuration >= 0.5) return EIGHTHNOTE;
	else if (totalDuration >= 0.25) return SIXTEENNOTE;
	else if (totalDuration >= 0.125) return THIRTYNOTE;
	else if (totalDuration >= 0.0625) return SIXTYNOTE;
	else return EIGHTHNOTE;
}
/*******************************/
- (int)calcNoteTypeInTimeOf
{
	return EIGHTHNOTE;	
}
/*******************************/
- (float)calcX1
{
    float xPos;
    if ([startNote direction] != direction || ![startNote beam])
        xPos = [startNote leftEdge];
    else xPos = [startNote stemPos];
    return xPos;
}
/*******************************/
- (float)calcX2
{
    float xPos;
    if (![endNote beam] || direction != [endNote direction])
        xPos = [endNote rightEdge];
    else xPos = [endNote stemPos];
    xPos += ((![endNote beam] && [startNote noteDuration] < [endNote noteDuration]) ? EXTENSION :0.0);
    return xPos;
}
/*******************************/
- (float)calcY1
{
    float yPos;
	int prevDirection = direction;
    if (forceDirection == BOTH) {
        if ([startNote direction] != [endNote direction])
            direction = UP;
        else direction = [startNote direction];
    }
    if (direction == UP) yPos = max([startNote y2], [startNote y1]);
    else yPos = min([startNote y2], [startNote y1]);
	if (isAnyNote([startNote routineCode])) {
		yPos += (yPos == [startNote y1] ? (HEAD_OFFSET * direction) +
             (direction * BRACK_OFFSET): (direction * BRACK_OFFSET));
	}
   	else yPos = [startNote y1] + (REST_OFFSET * direction);   // always use the middle position...
			 
    if ([startNote isBeamed] && ([startNote beam] == [endNote beam]) && forceDirection == BOTH) {
        direction = [startNote direction];
        yPos = [startNote y2] + (direction * BRACK_OFFSET);
	}
	if (isAnyRest([startNote routineCode]) && !isAnyRest([endNote routineCode])) {
		y1 = yPos; // make sure we have a current value for y1....
		y2 = [self calcY2];  // make sure we have a value for y2....//
		if (direction == UP) {
			yPos = max(yPos, y2);
			y2 = yPos;
		}
		else {
			yPos =  min(yPos, y2);
			y2 = yPos;			
		}
	}
	if (direction != prevDirection) [self adjustForNestedTuplets];
    return yPos;
}
/*******************************/
- (float)calcY2
{
    float yPos;
    if (direction == UP) yPos = max([endNote y2], [endNote y1]);
    else yPos = min([endNote y2], [endNote y1]);
	if (isAnyNote([endNote routineCode])) {
    	yPos += (yPos == [endNote y1] ? (HEAD_OFFSET * direction) +
             (direction * BRACK_OFFSET):(direction * BRACK_OFFSET));
	}
   	else yPos =  [endNote y1] + (REST_OFFSET * direction);   // always use the middle position...

    if ([startNote isBeamed] && ([startNote beam] == [endNote beam]) && forceDirection == BOTH) {
        direction = [startNote direction];
        yPos = [endNote y2] + (direction * BRACK_OFFSET);
    }
	if (isAnyRest([endNote routineCode]) && !isAnyRest([startNote routineCode])) {
		if (direction == UP) {
			yPos = max(yPos, y1);
			y2 = yPos;
		}
		else {
			yPos =  min(yPos, y1);
			y2 = yPos;			
		}
	}
    return yPos;
}

/*******************************/
- (void)checkNoteOverlaps
{	
	NSEnumerator *enum1 = [noteList objectEnumerator];
	id note;
	float y1Pos = y1;
	float y2Pos = y2;
	float cPos, inter;
	float width = x2 - x1;
	note = [enum1 nextObject];
	if ([note isBeamed]) {
		if ([note beam] == [[noteList lastObject] beam]) return;
	}
	while ((note = [enum1 nextObject])) {
		if (isAnyNote([note routineCode]) && note != endNote) {
			if (direction == UP) {
				cPos = ([note direction] == UP ? [note y2] :[note y1]);
			}
			else {
				cPos = ([note direction] == DOWN ? [note y2] :[note y1]);
			}
			cPos += (direction * BRACK_OFFSET);
			inter = ((([note x1] - x1) / width)  * (y2Pos - y1Pos)) + y1Pos;
			if (direction == UP && cPos > inter) {
				y1Pos += cPos - inter;
				y2Pos += cPos - inter;
				y1 = y1Pos;
				y2 = y2Pos;
			}
			else if (direction == DOWN && cPos < inter) {
				y1Pos += cPos - inter;
				y2Pos += cPos - inter;
				y1 = y1Pos;
				y2 = y2Pos;
			}				
		}
	}
}	
/*******************************/
- (void)flipTuplet
{
    if (direction == UP) {
        forceDirection = DOWN;
        direction = DOWN;
    }
    else {
        forceDirection = UP;
        direction = UP;
    }
	yOffset1 = -yOffset1;
	yOffset2 = -yOffset2;
}
/*******************************/
- (void)buildTupletFromNoteList
{
    if ([noteList count]) {
        startNote = [noteList objectAtIndex:0];
        endNote = [noteList lastObject];
        [self calcTupletValue];
    }
    else {
        startNote = nil;
        endNote = nil;
    }
    measureNum = [startNote measureNum];
}
/*******************************/
//KAH -- we should do some work here....
/*******************************/
- (void)calcTupletValue
{
    float increment = TUPLET_START;
	float tVal, iVal;
    NWBeam *beam = [startNote beam];
    tupletValue = [startNote tuplet];
    inTimeOf = [startNote inTimeOf];
    hasBracket = NO;
    if (beam) {
        if ([beam startNote] != startNote || [beam endNote] != endNote)
            hasBracket = YES;
    }
    else hasBracket = YES;
    while ([noteList count] >= increment * tupletValue) {
        increment = increment + TUPLET_INCR;
    }
    tupletValue = tupletValue * (int)(increment - TUPLET_ROUND);
    inTimeOf = inTimeOf * (int)(increment - TUPLET_ROUND);
	if ([PREFS reduceTuplets]) {
		if (tupletValue > [noteList count] && tupletValue > 3) {
			if ([self allSameDuration]) {
				if (fmod((float)tupletValue, 2.0) == 0.0) {
					tVal = (float)tupletValue;
					iVal = (float)inTimeOf;
					tVal = tVal / 2.0;
					iVal = iVal / 2.0;
					while (fmod(tVal, 1.0) == 0.0 && fmod(iVal, 1.0) == 0.0 && tupletValue > [noteList count] && tupletValue > 3) {
						tupletValue = (int)tVal;
						inTimeOf = (int)iVal;
						tVal = tVal / 2.0;
						iVal = iVal / 2.0;
					}
				}
			}
		}
	}
}
/*******************************/
- (BOOL)allSameDuration
{
	register int i;
	float dur;
	if ([noteList count] < 2) return NO;
	dur = [[noteList objectAtIndex:0] noteDuration];
	for (i = 1; i < [noteList count]; ++i) {
		if ([[noteList objectAtIndex:i] noteDuration] != dur) return NO;
	}
	return YES;
}
/*******************************/
- (void)straightenTuplet
{
	if ([startNote beam] && [startNote direction] == direction) {
		yOffset1 = 0.0;
		yOffset2 = 0.0;
		y1 = [self calcY1];
		y2 = [self calcY2];
		
	}
	else {
		yOffset2 = 0.0;
		y1 = [self calcY1];
		y2 = [self calcY2];
		yOffset2 = (y1-y2) + yOffset1;
	}
	[self adjustForNestedTuplets];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    y1 = pos.y;
    x1 = pos.x;
    yOffset1 = y1 - [self calcY1];
    xOffset1 = x1 - [self calcX1];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    y2 = pos.y;
    x2 = pos.x;
    yOffset2 = y2 - [self calcY2];
    xOffset2 = x2 - [self calcX2];
}
/*******************************/
- (NSRect)getExtendedEraseRect
{
	NSRect eRect;	
	y1 = [self calcY1] + yOffset1;
	y2 = [self calcY2] + yOffset2;
	x1 = [self calcX1] + xOffset1;
	x2 = [self calcX2] + xOffset2;
	if (yOffset1 == 0.0 && yOffset2 == 0.0) [self checkNoteOverlaps];
	eRect = [self getEraseRect];
    if ([noteList count]) {
        eRect = NSUnionRect(eRect, [[noteList objectAtIndex:0] getExtendedEraseRect]);
    }
    return eRect;
}
/*******************************/

- (NSRect)getEraseRect
{
    NSRect theRect;
    float maxY = (y2 > y1 ? y2 : y1);
    float minY = (y2 > y1 ? y1 : y2);
    theRect = NSMakeRect(x1 - TUPLET_XOFFSET, minY - TUPLET_YOFFSET, (x2 - x1) +
                         TUPLET_WIDTH_ADD, (maxY - minY) + TUPLET_HEIGHT_ADD);
    return theRect;
}
/*******************************/
- (NWStaff *)staffAssoc
{
    if (noteList && [noteList count])
        return [[noteList objectAtIndex:0] staffAssoc];
    else return 0;
}
/*******************************/
- (void)insertNoteInList:(id)note
{
    int i;
    float pos;
	if ([noteList indexOfObject:note] == NSNotFound) {
		for (i = 0; i < [noteList count]; i++) {
			pos = ([note measureNum] * MEASURE_MULT) + [note beatPos];
			if (pos < ([[noteList objectAtIndex:i] measureNum] * MEASURE_MULT) +
				[[noteList objectAtIndex:i] beatPos]) {
				[noteList insertObject:note atIndex:i];
				return;
			}
		}
		[noteList addObject:note];
	}
}
/*******************************/
- (void)replaceNote:(id)prevImage with:(id)newImage
{
    NSInteger index = [noteList indexOfObject:prevImage];
    if (startNote == prevImage) startNote = newImage;
    if (endNote == prevImage) endNote = newImage;
    if (index != NSNotFound) {
        [noteList replaceObjectAtIndex:index withObject:newImage];
    }
}
/*******************************/
- (void)reinstateTuplet
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id note;
    while ((note = [enum1 nextObject])) {
        [note setTupletImage:self];
        [note setDrawsTuplet:NO];
    }
    [[noteList objectAtIndex:0] setDrawsTuplet:YES];
}
/*******************************/
- (void)removeTuplet
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id note;
    while ((note = [enum1 nextObject])) {
        [note setTupletImage:nil];
        [note setDrawsTuplet:NO];
    }
}
/*******************************/
- (void)removeImageFromTuplet:(id)theImage
{
    NSInteger nCount = [noteList count];
    [noteList removeObject:theImage];
    if ([noteList count] < nCount) {
        if ([noteList count] < 2) [self removeTuplet];
        else [self buildTupletFromNoteList];
    }
}
/*******************************/
- (void)setOffsetsFrom:(id)image
{
    xOffset1 = [image xOffset1];
    xOffset2 = [image xOffset2];
    yOffset1 = [image yOffset1];
    yOffset2 = [image yOffset2];
}
/*******************************/
- (float)xOffset1
{
    return xOffset1;
}
/*******************************/
- (float)xOffset2
{
    return xOffset2;
}
/*******************************/
- (float)yOffset1
{
    return yOffset1;
}
/*******************************/
- (float)yOffset2
{
    return yOffset2;
}
/*******************************/
- (void)setStartNote:(id)sNote
{
    startNote = sNote;
}
/*******************************/
- (void)setEndNote:(id)eNote
{
    endNote = eNote;
}
/*******************************/
- (id)startNote
{
    return startNote;
}
/*******************************/
- (id)endNote
{
    return endNote;
}
/*******************************/
- (void)toggleIsHidden
{
    isHidden = !isHidden;
}
/*******************************/
- (void)toggleHasBracket
{
    hasBracket = !hasBracket;
}
/*******************************/
- (void)toggleShowRatio
{
    showRatio = !showRatio;
}
/*******************************/
- (void)toggleShowNoteRatio
{
    showNoteRatio = !showNoteRatio;
}
/*******************************/
- (void)calcValuesInMove
{
}
/*******************************/
- (void)calcOffsets
{
}
/*******************************/
- (void)adjustToStaff
{
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToSpine
{
    [self getExtendedEraseRect];
}
/*******************************/
#define NW_TUPLET_DOWN 6
- (void)writeNWImage:(NSMutableData *)outStream
{
    int centreX, centreY;
    short x1Pos = (short)(nWXCoord((int)x1));
    short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
    short x2Pos = (short)(nWXCoord((int)x2));
    short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
    if (!isHidden) {
        if (hasBracket) {
            if (direction == UP)
                writeNWBracketAbove(x1Pos, y1Pos, x2Pos, y2Pos,
                                    (short)tupletValue, outStream);
            else writeNWBracketBelow(x1Pos, y1Pos, x2Pos, y2Pos,
                                     (short)tupletValue, outStream);
        }
        else {
            centreX = (int)(x1Pos + ((x2Pos - x1Pos) / 2));
            centreY = (int)(y2Pos + ((y1Pos - y2Pos) / 2)) + NW_TUPLET_DOWN;
            writeNWOldText((short)centreX, (short)centreY,
                           NW_TUPLET_SIZE, tupletValue, outStream);
        }
    }
}
/*******************************/
- (NSMutableArray *)noteList
{
    return noteList;
}
/*******************************/
- (void)createSaveNotes   // altered to only save when there is at least 2 notes....
{
    int theID;
    int what = [CONTROLLER activity];
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id note;
    if ([noteList count] > 1) {
        while ((note = [enum1 nextObject])) {
            theID = [note imageID];
            if ((what == COPYING || what == EXTRACTING) && isAChord([note routineCode])) {
                theID = [[[note noteList] objectAtIndex:0] imageID];
            }
            [saveNotes addObject:[NSNumber numberWithInt:theID]];
        }
    }
}
/*******************************/
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID
{
    id image, cImage;
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    while ((image = [enum1 nextObject])) {
        if ([image imageID] == lostID) return image;
        if (isAChord([image routineCode])) {
            enum2 = [[image noteList] objectEnumerator];
            while ((cImage = [enum2 nextObject])) {
                if ([cImage imageID] == lostID) {
                    return image;
                }
            }
        }

    }
    return nil;
}
/*******************************/
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID andScore:(ScoreView *)theScore
{
    id image, cImage;
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    while ((image = [enum1 nextObject])) {
        if ([image imageID] == lostID && [image score] == theScore) {
            return image;
        }
        if (isAChord([image routineCode])) {
            enum2 = [[image noteList] objectEnumerator];
            while ((cImage = [enum2 nextObject])) {
                if ([cImage imageID] == lostID && [cImage score] == theScore) {
                    return image;
                }
            }
        }
    }
    return nil;
}
/*******************************/
#define NESTED_DIST (pointSize / 3.5)
/*******************************/
- (void)setOuterTupletLocation
{ 
	[self calcY1];
	if (direction == UP) {
		yOffset1 = NESTED_DIST;
		yOffset2 = NESTED_DIST;
	}
	else {
		yOffset1 = -NESTED_DIST;
		yOffset2 = -NESTED_DIST;
	}
}
/*******************************/
- (void)setInnerTupletLocation
{ 
	[self calcY1];
	if (direction == UP) {
		yOffset1 = 0.0;
		yOffset2 = 0.0;
	}
	else {
		yOffset1 = 0.0;
		yOffset2 = 0.0;
	}
}
/*******************************/
- (void)adjustForNestedTuplets
{
	NSEnumerator *enum1 = [noteList objectEnumerator];
	id note;
	if (isNested) return;
     while ((note = [enum1 nextObject])) {
		 if ([note drawsTuplet2] && [note tupletImage2]) {	
//			 pos = [self calcY1];
			 if (direction == UP) {
				 yOffset1 = NESTED_DIST;
				 yOffset2 = NESTED_DIST;
			 }
			 else {
				 yOffset1 = -NESTED_DIST;
				 yOffset2 = -NESTED_DIST;
			 }
			 return;
		 }
    }
}
/*******************************/
- (BOOL)checkBadTuplet
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id note = [enum1 nextObject]; // move to second.
    id system = [score findSystemFromMeasure:[[noteList objectAtIndex:0]
        measureNum]];

    while ((note = [enum1 nextObject])) {
        if ([score findSystemFromMeasure:[note measureNum]] != system) return YES;
    }
//	[self adjustForNestedTuplets];
    return NO;
}
/*******************************/
#define MAX_TUPLET 32
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList
{
    int saveID;
    id foundNote = nil;
    int count = 0;
    NSEnumerator *enum1 = [saveNotes objectEnumerator];
    id note;
        while ((note = [enum1 nextObject]) && count < MAX_TUPLET) {
        if ([note isKindOfClass:[NSNumber class]]) {
            saveID = [note intValue];
            foundNote = [self findNoteInList:pasteList withID:saveID];
            if (foundNote) {
                [noteList addObject:foundNote];
				if (isNested) [foundNote setTupletImage2:self];
                else [foundNote setTupletImage:self];
            }
            count++;
        }
    }
    if ([noteList count] < 2) {
        return nil;
    }
    startNote = [noteList objectAtIndex:0];
    endNote = [noteList lastObject];
	[self getExtendedEraseRect];
    return self;
}
/*******************************/
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList inScore:(ScoreView *)theScore
{
    int saveID;
    id foundNote = nil;
    int count = 0;
    NSEnumerator *enum1 = [saveNotes objectEnumerator];
    id note;
    
    while ((note = [enum1 nextObject]) && count < MAX_TUPLET) {
        if ([note isKindOfClass:[NSNumber class]]) {
            saveID = [note intValue];
            foundNote = [self findNoteInList:pasteList withID:saveID andScore:theScore];
            if (foundNote) {
                [noteList addObject:foundNote];
				if (isNested) [foundNote setTupletImage2:self];
				else [foundNote setTupletImage:self];
            }
            count++;
        }
    }
    if ([noteList count] < 2) return nil;
    startNote = [noteList objectAtIndex:0];
    endNote = [noteList lastObject];
	[self getExtendedEraseRect];

    return self;
}
/*******************************/

/*******************************/
- (void)copyTupletToAll
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
		if (isNested) {
			[image setTupletImage2:self];
			if (isAChord ([image routineCode])) {
				[image copyTuplet2ToNotes];
			}
		}
		else {
			[image setTupletImage:self];
			if (isAChord ([image routineCode])) {
				[image copyTupletToNotes];
			}
		}
    }
}
/*******************************/
- (int)direction
{
    return direction;
}
/*******************************/
- (int)tupletValue
{
    return tupletValue;
}
/*******************************/
- (int)inTimeOf
{
    return inTimeOf;
}
/*******************************/
- (void)rebuildNoteList
{
    int saveID;
    id foundNote = nil;
    int count = 0;
    NSEnumerator *enum1 = [saveNotes objectEnumerator];
    id note;
    while ((note = [enum1 nextObject]) && count < MAX_TUPLET) {
        if ([note isKindOfClass:[NSNumber class]]) {
            saveID = [note intValue];
            foundNote = [score findNoteImageWithID:saveID beginningAt:measureNum :voiceNum];
            if (foundNote) {
                if (![noteList containsObject:foundNote]) {
                    [noteList addObject:foundNote];
					if (isNested) [foundNote setTupletImage2:self];
					else [foundNote setTupletImage:self];
                }
            }
            else fprintf(stderr, "NO TUPLET FOUND\n");
            count++;
        }
        else {
            [CONTROLLER flashError];
            fprintf(stderr, "CORRUPTED TUPLET IN MEASURE %d\n", measureNum+1);
        }
    }
    if ([noteList count] > 0) {
        startNote = [noteList objectAtIndex:0];
        endNote = [noteList lastObject];
    }
	[self getExtendedEraseRect];

}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [saveNotes removeAllObjects];
    [self createSaveNotes];
    if ([noteList count] > 0) {
        measureNum = [[noteList objectAtIndex:0] measureNum];
        voiceNum = [[noteList objectAtIndex:0] voiceNum];
    }
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeBool:hasBracket forKey:@"hasBracket"];
		[aCoder encodeBool:isHidden forKey:@"isHidden"];
		[aCoder encodeBool:showRatio forKey:@"showRatio"];
		[aCoder encodeInt:tupletValue forKey:@"tupletValue"];
		[aCoder encodeInt:inTimeOf forKey:@"inTimeOf"];
		[aCoder encodeInt:direction forKey:@"direction"];
		[aCoder encodeFloat:yOffset1 forKey:@"yOffset1"];
		[aCoder encodeFloat:yOffset2 forKey:@"yOffset2"];
		[aCoder encodeFloat:xOffset1 forKey:@"xOffset1"];
		[aCoder encodeFloat:xOffset2 forKey:@"xOffset2"];
		[aCoder encodeInt:forceDirection forKey:@"forceDirection"];
		[aCoder encodeObject:saveNotes forKey:@"saveNotes"];
		[aCoder encodeBool:isNested forKey:@"isNested"];
		[aCoder encodeBool:showNoteRatio forKey:@"showNoteRatio"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ccciii",&hasBracket,&isHidden,&showRatio,
			&tupletValue,&inTimeOf,&direction];
		[aCoder encodeValuesOfObjCTypes:"ffff",&yOffset1,&yOffset2,&xOffset1,&xOffset2];
		[aCoder encodeValueOfObjCType:"i" at:&forceDirection];
		[aCoder encodeObject:saveNotes];
		[aCoder encodeValueOfObjCType:"c" at:&isNested];
		[aCoder encodeValueOfObjCType:"c" at:&showNoteRatio];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
    hasBracket = [aDecoder decodeBoolForKey:@"hasBracket"];
		isHidden = [aDecoder decodeBoolForKey:@"isHidden"];
		showRatio = [aDecoder decodeBoolForKey:@"showRatio"];
		tupletValue = [aDecoder decodeIntForKey:@"tupletValue"];
		inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];
		direction = [aDecoder decodeIntForKey:@"direction"];
		if (activity == OPENING_FILE && rVersion < 61) {
			yOffset1 = 0.0;
			yOffset2 = 0.0;
			xOffset1 = 0.0;
			xOffset2 = 0.0;
		}
		else {
			yOffset1 = [aDecoder decodeFloatForKey:@"yOffset1"];
			yOffset2 = [aDecoder decodeFloatForKey:@"yOffset2"];
			xOffset1 = [aDecoder decodeFloatForKey:@"xOffset1"];
			xOffset2 = [aDecoder decodeFloatForKey:@"xOffset2"];
		}  
		if (activity == OPENING_FILE && rVersion < 62) forceDirection = BOTH;
		else forceDirection = [aDecoder decodeIntForKey:@"forceDirection"];
		saveNotes = [aDecoder decodeObjectForKey:@"saveNotes"];
		noteList = [[NSMutableArray alloc] initWithCapacity:2];
		if (activity == OPENING_FILE && rVersion < 252) isNested = NO;
		else isNested = [aDecoder decodeBoolForKey:@"isNested"];
		if (activity == OPENING_FILE && rVersion < 271) showNoteRatio = NO;
		else showNoteRatio = [aDecoder decodeBoolForKey:@"showNoteRatio"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"ccciii",&hasBracket,&isHidden,&showRatio,
			&tupletValue,&inTimeOf,&direction];
		if (activity == OPENING_FILE && rVersion < 61) {
			yOffset1 = 0.0;
			yOffset2 = 0.0;
			xOffset1 = 0.0;
			xOffset2 = 0.0;
		}
		else [aDecoder decodeValuesOfObjCTypes:"ffff", &yOffset1,&yOffset2,&xOffset1,&xOffset2];
		if (activity == OPENING_FILE && rVersion < 62) forceDirection = BOTH;
		else [aDecoder decodeValuesOfObjCTypes:"i", &forceDirection];
		saveNotes = [aDecoder decodeObject];
		noteList =  [[NSMutableArray alloc] initWithCapacity:2];
		if (activity == OPENING_FILE && rVersion < 252) isNested = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&isNested];
		if (activity == OPENING_FILE && rVersion < 271) showNoteRatio = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&showNoteRatio];
	}
    return self;
}
/*******************************/
- (void)setOffsets:(float)xa :(float)xb :(float)ya :(float)yb
{
    xOffset1 = xa; xOffset2 = xb; yOffset1 = ya; yOffset2 = yb;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    register int i;
    [super copyDataTo:newObj];
    [newObj setTupletDirection:direction];
    [newObj setTupletValues:tupletValue :inTimeOf];
    if (isHidden) [newObj toggleIsHidden];
    if (hasBracket) [newObj toggleHasBracket];
    if (showRatio) [newObj toggleShowRatio];
    if (showNoteRatio) [newObj toggleShowNoteRatio];
    [newObj setForceDirection:forceDirection];
    [newObj setStartNote:startNote];
    [newObj setEndNote:endNote];
    [newObj setOffsets:xOffset1 :xOffset2 :yOffset1 :yOffset2];
	[newObj setIsNested:isNested];
    for (i = 0; i < [noteList count]; i++)
        [[newObj noteList] addObject:[noteList objectAtIndex:i]];  // FOR UNDO ADD THE IMAGES...
    //  [newObj setNoteList:noteList];
    //  [newObj setSaveNotes:saveNotes];	??? not needed
}
- (void)setNoteList:(NSMutableArray *)nl { noteList = nl; }
- (void)setTupletDirection:(int)d { direction = d; }
- (void)setForceDirection:(int)fd { forceDirection = fd; }
- (void)setTupletValues:(int)t :(int)it { tupletValue = t; inTimeOf = it; }
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWTuplet *newObj = [[NWTuplet allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)preRelease
{
    if (noteList && [[noteList class] isKindOfClass:[NSMutableArray class]]) { 
        NSEnumerator *enum1 = [noteList objectEnumerator];
        id note;
        while ((note = [enum1 nextObject])) {
            if (isNested) {
                [note setTupletImage2:nil];
                [note setDrawsTuplet2:NO];
                
            }
            else {
                [note setTupletImage:nil];
                [note setDrawsTuplet:NO];
            }
        }
        [noteList removeAllObjects];
    }
}
/*******************************/
- (void)setIsNested:(BOOL)yesOrNo { isNested = yesOrNo; }
- (BOOL)isNested { return isNested; }
- (void)setHasBracket:(BOOL)yesOrNo { hasBracket = yesOrNo; }
- (void)setShowRatio:(BOOL)yesOrNo { showRatio = yesOrNo; }
- (BOOL)hasBracket { return hasBracket; }
- (BOOL)showRatio { return showRatio; }
- (BOOL)isHidden { return isHidden; }
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWTuplet\n");
#endif	
    if (saveNotes && [[saveNotes class] isKindOfClass:[NSMutableArray class]]) {
        [saveNotes removeAllObjects];
    }

}
/*******************************/
- (id)freeExceptNotes
{
    return self;
}
/*******************************/
@end
