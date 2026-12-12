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
#import "NWTremoloBeam.h"
extern char guidoString[];

#define DEFAULT_STEM ([staffAssoc staffSpace] * STEPS_PER_OCTAVE)
#define DEF_NUM_ACC 4
#define ACC_MIN_INTERVAL 6
#define ACC_FLAT_INTERVAL 5
#define MAX_ACC_ARRAY 24
#define ACC_ADD 2
#define LEFT_SHIFT_MIN 4
#define LEFT_SHIFT_FLAT -2

/*******************************/
/* 	a chord should always have chord set to nil otherwise 
	it might point to itself	*/
/********************************/
@implementation NWChord

- (id)init
{
    self = [super init];
    if (self) {
        chord = nil;
        noteList = [[NSMutableArray alloc] initWithCapacity:2];
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    NSEnumerator *cEnumerator = [noteList objectEnumerator];
    id aNote;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [mainNote drawImage];
        while ((aNote = [cEnumerator nextObject])) {
            if (aNote != mainNote) [aNote drawInChord];
        }
//        if (drawsTuplet && tupletImage && [mainNote tupletImage] != tupletImage) [tupletImage drawImage];
//        if (drawsTuplet2 && tupletImage2 && [mainNote tupletImage2] != tupletImage2) [tupletImage2 drawImage];
        if (drawsTuplet && tupletImage) [tupletImage drawImage];
        if (drawsTuplet2 && tupletImage2) [tupletImage2 drawImage];
        if (hasArticulation && articulation) [articulation drawImage];
        if (hasFermata && fermata) [fermata drawImage];
		if (tremoloBeam && startsTremoloBeam) [tremoloBeam drawImage];
    }
}
/*********************************************/
- (BOOL)isAWholeNote
{
	int rCode = [mainNote routineCode];
	if (rCode == WHOLENOTE || rCode == DOUBLEWHOLENOTE) return YES;
	return NO;
}
/*******************************/
- (void)calcMainNote
{
    [self neutralizeShifts];
    [self calculateDirection];
    [self setMainNote];
}
/*******************************/
- (void)sortNotes
{
    register int i,j;
    int counter;
    NWImage *saveNote;
    float maxPos;
    float yPos;
    for (i = 0; i < [noteList count] - 1; i++) {
        maxPos = [[noteList objectAtIndex:i] y1];
        counter = i;
        for (j = i; j < [noteList count]; j++) {
            yPos = [[noteList objectAtIndex:j] y1];
            if (yPos > maxPos) {
                maxPos = yPos;
                counter = j;
            }
        }
        if (counter != i) {
            saveNote = [noteList objectAtIndex:i];
            [noteList replaceObjectAtIndex:i withObject:[noteList objectAtIndex:counter]];
            [noteList replaceObjectAtIndex:counter withObject:saveNote];
         }
    }
}
/*******************************/
- (void)setMainNote
{
	id oldMainNote = mainNote;
    if (direction == UP) {
		mainNote = [noteList lastObject];
	}
    else {
		mainNote = [noteList objectAtIndex:0];
	}
	if (mainNote != oldMainNote) {
		[oldMainNote setShiftFlag:NEUTRAL];
		[oldMainNote adjustToSpine];
		[mainNote setShiftFlag:NEUTRAL];
		[mainNote adjustToSpine];
	}
    x1 = [mainNote x1];
    y1 = [mainNote y1];
    x2 = [mainNote x2];
    y2 = [mainNote y2];
    [mainNote getExtendedEraseRect];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setMainNoteSimple
{
    if (direction == UP) mainNote = [noteList lastObject];
    else mainNote = [noteList objectAtIndex:0];
    x1 = [mainNote x1];
    y1 = [mainNote y1];
    x2 = [mainNote x2];
    y2 = [mainNote y2];
}
/*******************************/
- (void)recalcStem
{
    [self calculateDirection];
}
/*******************************/
/* when stems are adjusted - there is no need to recalculate everything unless the direction has changed.... */
- (void)checkDirectionNoAccAdjust
{
	if (y2 < y1  && direction == UP) [self setStemDirection:DOWN];
	else if (y2 > y1 && direction == DOWN) [self setStemDirection:UP];
	[self neutralizeShifts];
	[self setMainNote];
	[self calcShiftsNoAcc];
}
/*******************************/
- (void)checkDirection
{
//    if (y2 < y1) [self setStemDirection:DOWN];
//    else [self setStemDirection:UP];
	if (y2 < y1) [self forceStemDirection:DOWN];
	else [self forceStemDirection:UP];
	[self neutralizeShifts];
    [self setMainNote];
    [self calcShifts];
}
/*******************************/
- (void)whichDirection
{
    float midPos = [staffAssoc midLine];
    if ([[noteList objectAtIndex:0] y1] - midPos > midPos -
        [[noteList lastObject] y1])
        [self setStemDirection:DOWN];
    else [self setStemDirection:UP];
}
/*******************************/
- (void)calculateDirection 
{
    [self whichDirection];
    [self setDefaultStem];
}
/*******************************/
// THIS IS CALLED WHEN A NOTE IN THE CHORD IS ADJUSTED....
- (void)adjustFromNote
{
	if (!isBeamed) [self calculateDirection];
	[self resetChord];
}
/*******************************/
- (void)setChordStem:(id)lastNote
{
    float stem;
	if (staffAssoc) stem = [CONTROLLER defaultStemLength] * [staffAssoc staffSpace];
	else stem = [CONTROLLER defaultStemLength] * 6.0;	
    y2 = (direction == DOWN ? [lastNote y1] - stem : [lastNote y1] + stem);
	if (staffAssoc) {
		if ((direction == DOWN && y2 >= [staffAssoc midLine]) || (direction == UP && y2 < [staffAssoc midLine]))
			y2 = [staffAssoc midLine];
	}
}
/*******************************/
- (void)setDefaultStem
{
    NSEnumerator *cEnumerator = [noteList objectEnumerator];
    id aNote;
    if (noteList && [noteList count]) {
        (direction == UP ? [self setChordStem:[noteList objectAtIndex:0]] :
              [self setChordStem:[noteList lastObject]]);
        while ((aNote = [cEnumerator nextObject])) {
            [aNote sety2:y2];
            [aNote setDirectionFromChord:direction];
        }
        [self calcTieDirection];
    }
}
/*******************************/
- (void)calcTieDirection
{
    register int i;
    if (noteList && [noteList count]) {
        for (i = 0; i < [noteList count] / 2; i++) {
            [[noteList objectAtIndex:i] setTieDirection:UP];
            [[noteList objectAtIndex:[noteList count] - (1 + i)] setTieDirection:DOWN];
        }
        if ([noteList count] % 2)
            [[noteList objectAtIndex:[noteList count] / 2] setTieDirection:UP];
    }
}
/*******************************/
/*
	This has been altered so that either a Note or another chord can be
	added and merged into the chord
*/
/*******************************/
- (void)addNoteToChord:(id)theNote
{
    NSEnumerator *cEnumerator;
    id cNote;
    if (isAChord([theNote routineCode])) {
        cEnumerator = [[theNote noteList] objectEnumerator];
        while ((cNote = [cEnumerator nextObject])) {
            [self insertNoteInList:cNote];
        }
    }
    else [self insertNoteInList:theNote];
}
/*******************************/
- (void)insertNoteInList:(id)theNote
{
    register int i;
    float yPos = [theNote y1];
    for (i = 0; i < [noteList count]; i++) {
        if (yPos > [[noteList objectAtIndex:i] y1]) {
            [noteList insertObject:theNote atIndex:i];
            return;
        }
    }
    [noteList addObject:theNote];
}
/*******************************/
- (void)neutralizeShifts
{
    NSEnumerator *cEnumerator = [noteList objectEnumerator];
    id aNote;
    while ((aNote = [cEnumerator nextObject])) {
        [aNote setShiftFlag:NEUTRAL];
        [aNote setx1:[mainNote x1]];
    }
}
/*******************************/
- (void)checkShift
{
	[self neutralizeShifts];
}
/*******************************/
- (void)calcShiftsNoAcc
{
    NSInteger i;
	id note;
	[self neutralizeShifts];
	NSMutableArray *downList = [NSMutableArray arrayWithCapacity:4];
	NSMutableArray *upList = [NSMutableArray arrayWithCapacity:4];
    NSEnumerator *enum1 = [noteList objectEnumerator];
    if ([noteList count]) {
		while ((note = [enum1 nextObject])) {
			if ([mainNote y2] > [note y1]) [upList addObject:note];
			else [downList addObject:note];
		}
		if (direction == DOWN) {
			if ([downList count] > 1) {
				for (i = 0; i < [downList count]-1; i++) {
					if ([self spaces :[[downList objectAtIndex:i] y1] :[[downList objectAtIndex:i+1] y1]] <= 1) {
						[[downList objectAtIndex:i+1] setShiftFlag:LEFT];
						[[downList objectAtIndex:i+1] setx1:[mainNote x1]];
						i++;
					}
				}
			}
			if ([upList count]) {
				for (i = 0; i < [upList count]; i++) {
					[[upList objectAtIndex:i] setShiftFlag:LEFT];
					[[upList objectAtIndex:i] setx1:[mainNote x1]];
				}
				for (i = [upList count]-1; i > 0; i--) {
					if ([self spaces :[[upList objectAtIndex:i] y1] :[[upList objectAtIndex:i-1] y1]] >= -1) {
						[[upList objectAtIndex:i-1] setShiftFlag:NEUTRAL];
						[[upList objectAtIndex:i-1] setx1:[mainNote x1]];
						i--;
					}
				}
			}
		}
		else {
			if ([downList count]) {
				for (i = 0; i < [downList count]; i++) {
					[[downList objectAtIndex:i] setShiftFlag:RIGHT];
					[[downList objectAtIndex:i] setx1:[mainNote x1]];
				}
				for (i = 0; i < [downList count]-1; i++) {
					if ([self spaces :[[downList objectAtIndex:i] y1] :[[downList objectAtIndex:i+1] y1]] <= 1) {
						[[downList objectAtIndex:i] setShiftFlag:NEUTRAL];
						[[downList objectAtIndex:i] setx1:[mainNote x1]];
						i++;
					}
				}
			}
			if ([upList count] > 1) {
				for (i = [upList count]-1; i > 0; i--) {
					if ([self spaces :[[upList objectAtIndex:i] y1] :[[upList objectAtIndex:i-1] y1]] >= -1) {
						[[upList objectAtIndex:i-1] setShiftFlag:RIGHT];
						[[upList objectAtIndex:i-1] setx1:[mainNote x1]];
						i--;
					}
				}
			}
		}
		[upList removeAllObjects];
		[downList removeAllObjects];
	}
}
/*************************************/
- (void)calcShifts
{
    NSInteger i;
	id note;
	[self neutralizeShifts];
	NSMutableArray *downList = [NSMutableArray arrayWithCapacity:4];
	NSMutableArray *upList = [NSMutableArray arrayWithCapacity:4];
    NSEnumerator *enum1 = [noteList objectEnumerator];
    if ([noteList count]) {
		while ((note = [enum1 nextObject])) {
			if ([mainNote y2] > [note y1]) [upList addObject:note];
			else [downList addObject:note];
		}
		if (direction == DOWN) {
			if ([downList count] > 1) {
				for (i = 0; i < [downList count]-1; i++) {
					if ([self spaces :[[downList objectAtIndex:i] y1] :[[downList objectAtIndex:i+1] y1]] <= 1) {
						[[downList objectAtIndex:i+1] setShiftFlag:LEFT];
						[[downList objectAtIndex:i+1] setx1:[mainNote x1]];
						i++;
					}
				}
			}
			if ([upList count]) {
				for (i = 0; i < [upList count]; i++) {
					[[upList objectAtIndex:i] setShiftFlag:LEFT];
					[[upList objectAtIndex:i] setx1:[mainNote x1]];
				}
				for (i = [upList count]-1; i > 0; i--) {
					if ([self spaces :[[upList objectAtIndex:i] y1] :[[upList objectAtIndex:i-1] y1]] >= -1) {
						[[upList objectAtIndex:i-1] setShiftFlag:NEUTRAL];
						[[upList objectAtIndex:i-1] setx1:[mainNote x1]];
						i--;
					}
				}
			}
		}
		else {
			if ([downList count]) {
				for (i = 0; i < [downList count]; i++) {
					[[downList objectAtIndex:i] setShiftFlag:RIGHT];
					[[downList objectAtIndex:i] setx1:[mainNote x1]];
				}
				for (i = 0; i < [downList count]-1; i++) {
					if ([self spaces :[[downList objectAtIndex:i] y1] :[[downList objectAtIndex:i+1] y1]] <= 1) {
						[[downList objectAtIndex:i] setShiftFlag:NEUTRAL];
						[[downList objectAtIndex:i] setx1:[mainNote x1]];
						i++;
					}
				}
			}
			if ([upList count] > 1) {
				for (i = [upList count]-1; i > 0; i--) {
					if ([self spaces :[[upList objectAtIndex:i] y1] :[[upList objectAtIndex:i-1] y1]] >= -1) {
						[[upList objectAtIndex:i-1] setShiftFlag:RIGHT];
						[[upList objectAtIndex:i-1] setx1:[mainNote x1]];
						i--;
					}
				}
			}
		}
		[self calcAccidentalPos];
		[upList removeAllObjects];
		[downList removeAllObjects];
	}
}
/*******************************/
- (BOOL)isFirstOrLast:(NWNote *)check // YES only if first or last and not 
{
	if (check == mainNote) return NO;
	if (check == [noteList objectAtIndex:0]) return YES;
	if (check == [noteList lastObject]) return YES;	
	return NO;
}
/*******************************/
- (int)findVerticalDotPositionFor:(NWNote *)cNote
{
	int lastStepsFilled = -1;
	int cSteps = -1;
	id note;
	NSEnumerator *enum1;
    if ([noteList count]) {
		enum1 = [noteList objectEnumerator];
		while ((note = [enum1 nextObject])) {
			if (note == cNote) {
				if (lastStepsFilled == -1) return 0;
				if ([note onLine]) cSteps = [note steps] + 1;
				else cSteps = [note steps];
				if (lastStepsFilled <= cSteps) return (lastStepsFilled - cSteps) - 2;
			}
			if ([note onLine]) lastStepsFilled = [note steps] + 1 + [note dotVert];
			else lastStepsFilled = [note steps] + [note dotVert];
		}		
	}
	return 0;
}
/*******************************/
- (int)checkForSecondBelow:(NWNote *)cNote
{
	NSInteger index;
	if ([noteList count]) {
		index = [noteList indexOfObject:cNote];
		if (index == NSNotFound || index < 1) return 0;
		if ([[noteList objectAtIndex:index-1] shiftFlag] == RIGHT) return -2;
	}
	return 0;
}				
/*******************************/
- (int)getDotPos:(int)shiftPos
{
	NSEnumerator *enum1;
	BOOL isShiftedLeft = NO;
	BOOL isShiftedRight = NO;
	id note;
    if ([noteList count]) {
		enum1 = [noteList objectEnumerator];
        if (direction == DOWN) {
            while ((note = [enum1 nextObject])) {
				if ([note shiftFlag] == LEFT) {
					isShiftedLeft = YES;
					break;
				}
            }
        }
        else {
			while ((note = [enum1 nextObject])) {
				if ([note shiftFlag] == RIGHT) {
					isShiftedRight = YES;
					break;
				}
			}
		}	
		if (isShiftedRight) {
			if (shiftPos != RIGHT) return 2;
			else return 0;
		}
		else if (isShiftedLeft) {
			if (shiftPos == LEFT) return 2;
			else return 0;
		}		
	}
	return 0;
}
/*******************************/
- (void)calcAccidental:(int)keySig
{
    NSEnumerator *cEnumerator = [noteList objectEnumerator];
    id aNote;
    while ((aNote = [cEnumerator nextObject])) {
        [aNote calcAccidental:keySig];
    }
    [self calcAccidentalPos];
}
/*******************************/
- (void)calcAccidentalPos
{
    NSMutableArray *accList = [NSMutableArray arrayWithCapacity:DEF_NUM_ACC];
    NSEnumerator *cEnumerator = [noteList objectEnumerator];
    id aNote;
	if (![self isAccAdjusted]) {
		while ((aNote = [cEnumerator nextObject])){
			 if ([aNote accOn]) [accList addObject:aNote];
		}
		if ([accList count] == 1) [[accList objectAtIndex:0] setAccPos:[self setFirstAcc:[accList objectAtIndex:0]]];
		else if ([accList count] > 1) [self adjustAllAcc:accList];
		[accList removeAllObjects];
	}
	
}
/*******************************/
/***** 
	THIS NEEDS TO BE FIXED SINCE IT IS NOT TAKING INTO 
	CONSIDERATION THAT THE ACCIDENTALS MAY NOT BE ON THE SAME STAFF
*****/
- (void)orderAccidentalArray:(NSInteger *)accArray :(NSMutableArray *)accList
{
	NSInteger i;
    NSInteger countA = 0;
    NSInteger countB = [accList count] - 1;
	NSInteger originalCountB;
	NSInteger boolArray[MAX_ACC_ARRAY];
	
	if ([accList count] < 4) {
	    for (i = 0; i < [accList count] && i < MAX_ACC_ARRAY; i+=2) {
        	accArray[i] = countA++;
        	accArray[i+1] = countB--;
   		}
		return;
	}
	else {
		for (i = 0; i < [accList count]; ++i) boolArray[i] = YES;
		accArray[0] = countA;
		boolArray[countA] = NO;
		countB = [self findNextAlignedNote:accList startingAt:countA];
		countA++;
		if (countB == -1 ) {
			countB = [accList count] - 1;
			accArray[1] = countB;
			countB--;
			for(i = 2; i < [accList count] && i < MAX_ACC_ARRAY; i+=2) {
        		accArray[i] = countA++;
        		accArray[i+1] = countB--;			
			}
		}
		else {
			accArray[1] = countB;			
			originalCountB = countB;
			countB = [accList count] - 1;
			for (i = 2; i < [accList count] && i < MAX_ACC_ARRAY; i+=2) {
				if (originalCountB == countA) countA++;
				if (originalCountB == countB) countB--;
        		accArray[i] = countA++;
				accArray[i+1] = countB--;
			}
		}
	}
}
/*************************/
- (NSInteger)findNextAlignedNote:(NSMutableArray *)accList startingAt:(NSInteger)start
{
	NSInteger i;
	NSInteger foundNext = -1;
	NWNote *checkNote;
	NWNote *startNote = [accList objectAtIndex:start];
	for (i = start + 1; i < [accList count]; ++i) {
		checkNote = [accList objectAtIndex:i];
		if (![self checkDistance:startNote :checkNote]) {
			foundNext = i;
			return foundNext;
		}
	}
	return foundNext;
}
/*************************/
- (void)adjustAllAcc:(NSMutableArray *)accList
{
    NSInteger i,j;
    NSInteger accArray[MAX_ACC_ARRAY];
    int accDis = [self setFirstAcc:[accList objectAtIndex:0]];
	[self orderAccidentalArray:&accArray[0] :accList];
    [[accList objectAtIndex:0] setAccPos:accDis];
    for (i = 1; i < [accList count]; i++)
    {
        accDis = [self setFirstAcc:[accList objectAtIndex:accArray[i]]];
        for (j = 0 ; j < i; j++) {
            if (([[accList objectAtIndex:accArray[j]] accPos] == accDis) &&
                [self checkDistance:[accList objectAtIndex:accArray[j]]
                    :[accList objectAtIndex:accArray[i]]]) accDis += ACC_ADD;
        }
        [[accList objectAtIndex:accArray[i]] setAccPos:accDis];
    }
}
/*******************************/

- (int)setFirstAcc:(id)note
{
	id aNote;
    NSEnumerator *cEnumerator = [noteList objectEnumerator];
    if ([note shiftFlag] == LEFT) return ACC_LEFT1;
    else {
        if ([note accidental] == FLAT) {
            while ((aNote = [cEnumerator nextObject])) {
                if (([aNote shiftFlag] == LEFT) &&
                    (([aNote steps] - [note steps]) <= LEFT_SHIFT_MIN) &&
                    (([aNote steps] - [note steps]) > LEFT_SHIFT_FLAT))
                    return ACC_LEFT1;
            }
        }
        else {
            while ((aNote = [cEnumerator nextObject])) {
                if (([aNote shiftFlag] == LEFT) &&
                    (khAbs([aNote steps] - [note steps])
                     <= LEFT_SHIFT_MIN)) return ACC_LEFT1;
            }
        }
    }
    return ACC_DEF_POS;
}
/*******************************/
- (BOOL)checkDistance :(id)note1 :(id)note2
{
    int dist = [note1 steps] - [note2 steps];
    if ([note1 staffAssoc] != [note2 staffAssoc]) return NO;
    if (khAbs(dist) >= ACC_MIN_INTERVAL) return NO;
    else if (dist >= ACC_FLAT_INTERVAL && ([note1 accidental] == FLAT || [note1 accidental] == DBLFLAT
		|| [note1 accidental] == THREEQ_FLAT || [note1 accidental] == ONEQ_FLAT)) return NO;
    else if (-dist >= ACC_FLAT_INTERVAL && ([note1 accidental] == FLAT || [note1 accidental] == DBLFLAT
		|| [note1 accidental] == THREEQ_FLAT || [note1 accidental] == ONEQ_FLAT)) return NO;
    else return YES;
}
/*******************************/
- (int)spaces:(float)yPos1 :(float)yPos2
{
    return (int)((yPos1 - yPos2) / [staffAssoc staffSpace]);
}
/*******************************/
- (void)copyDataFromImage:(id)theImage
{
    beatPos = [theImage beatPos];
    score = [theImage score];
    nANoteType = [theImage routineCode];
    noteDuration = [theImage noteDuration];
    isBeamed = [theImage isBeamed];
    measureNum = [theImage measureNum];
    voiceNum = [theImage voiceNum];
    beam = [theImage beam];
    isFirstNote = [theImage isFirstNote];
    staffAssoc = [theImage staffAssoc];
    pointSize = [(NWImage *)theImage pointSize];
    clef = [theImage clef];
    direction = [theImage direction];
    tuplet = [theImage tuplet];
    inTimeOf = [theImage inTimeOf];
    tupletImage = [theImage tupletImage];
    drawsTuplet = [theImage drawsTuplet];
 
	tuplet2 = [theImage tuplet2];
    inTimeOf2 = [theImage inTimeOf2];
    tupletImage2 = [theImage tupletImage2];
    drawsTuplet2 = [theImage drawsTuplet2];
    forceDirection = [theImage forceDirection];
    pasteOffset = [theImage pasteOffset];
    headType = [theImage headType];
    accForce = [theImage accForce];
    accOn = [theImage accOn];
    accBracket = [theImage accBracket];
    stemOn = [theImage stemOn];
    hasSlash = [theImage hasSlash];
    saveStaffNum = [theImage saveStaffNum];
    dottedTie = [theImage dottedTie];
    y2 = [theImage y2];
    mainNote = theImage;
    if ([theImage hasArticulation] && [theImage articulation]) {
        [self addArticulationImage:[theImage articulation]];
        [theImage removeArticulation];
    }
    if ([theImage hasFermata] && [theImage fermata]) {
        [self addFermata:[theImage fermata]];
        [theImage removeFermata];
    }

	tremoloBeam = [theImage tremoloBeam];
	startsTremoloBeam = [theImage startsTremoloBeam];
	endsTremoloBeam = [theImage endsTremoloBeam];
	tremoloBeamTo = [theImage tremoloBeamTo];
	tremoloBeamFrom = [theImage tremoloBeamFrom];
	accAdjusted = [theImage accAdjusted];	
    relDur = [theImage relDur];
    velocity = [(NWNote *)theImage velocity];
	beamFlag = [theImage beamFlag];
#ifdef SMART_SLUR
	hasSlur = [theImage hasSlur];
	slurObject = [theImage slurObject];
#endif	
    [self addNoteToChord:theImage];
}
/*******************************/
- (void)addArticulationImage:(id)articImage
{
    if (hasArticulation && articulation) [self freeArticulation];
    articulation = articImage;
    hasArticulation = YES;
    [articulation setNoteAssoc:self];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoords];
#endif
}
/*******************************/
- (void)addArticulationSoft:(id)articImage
{
    if (hasArticulation && articulation) [self removeArticulation];
    articulation = articImage;
    hasArticulation = YES;
    [articulation setNoteAssoc:self];
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoords];
#endif
}

/*******************************/

- (void)setCoordsFromCopy:(NWChord *)copy
{
    NWImage *noteImage, *copyImage;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    NSEnumerator *cEnumerator = [[copy noteList] objectEnumerator];
    while ((noteImage = [enumerator nextObject])){
        if ((copyImage = [cEnumerator nextObject])) {
            [noteImage setx1:[copyImage x1]];
            [noteImage setx2:[copyImage x2]];
            [noteImage sety1:[copyImage y1]];
            [noteImage sety2:[copyImage y2]];
            [noteImage setSteps:[copyImage steps]];
        }
    }
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        [note setx1:x1Pos];
    }
    x1 = x1Pos;
}
/*******************************/
- (void)setx2:(float)x2Pos
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        [note setx2:x2Pos];
    }
    x2 = x2Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    [mainNote sety1:y1Pos];
    y1 = y1Pos;
}
/*******************************/
#define MIDLINE_STEPS 4
- (float)furthestY1
{
    if (noteList && [noteList count] > 0) {
        if (khAbs([[noteList objectAtIndex:0] steps] - MIDLINE_STEPS) >
            khAbs([[noteList lastObject] steps] - MIDLINE_STEPS))
            return [[noteList objectAtIndex:0] y1];
        else return [[noteList lastObject] y1];
    }
    return MIDLINE_STEPS;
}
/*******************************/
- (float)y1
{
    return [mainNote y1];
}
/*******************************/
- (void)adjusty1:(float)y1Pos
{
    float diff = y1 - y1Pos;
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    y1 = y1Pos;
    while ((note = [enumerator nextObject])) {
        [note sety1:[note y1] - diff];
    }
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    int oldDir = direction;
    int dir;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    y2 = y2Pos;
    dir = (y2 >= y1 ? UP : DOWN);
    if (dir != oldDir) [self setStemDirection:dir];
    while ((note = [enumerator nextObject])) {
        [note sety2:y2Pos];
    }
}
/*******************************/
- (void)setIsBeamed:(BOOL)val
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note setIsBeamed:val];
    }
    isBeamed = val;
}
/*******************************/
- (void)forceSelected:(BOOL)val  // no need to set the chord to being selected -- if all the notes are...
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note forceSelected:val];
    }
}
/*******************************/
- (void)copyBeamToNotes
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note setBeam:beam];
        [note setIsBeamed:YES];
    }
}
/*******************************/
- (void)copyTupletToNotes
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note setTupletImage:tupletImage];
    }
}
/*******************************/
- (void)copyTuplet2ToNotes
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note setTupletImage2:tupletImage2];
    }
}
/*******************************/
- (void)setTupletImage2:(NWTuplet *)newTuplet
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    tupletImage2 = newTuplet;
    while ((note = [enumerator nextObject])) {
        [note setTupletImage2:tupletImage2];
    }
}
/*******************************/
- (void)setTupletImage:(NWTuplet *)newTuplet
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    tupletImage = newTuplet;
    while ((note = [enumerator nextObject])) {
        [note setTupletImage:tupletImage];
    }
}
/*******************************/
- (void)setBeam:(NWBeam *)theBeam
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note setBeam:theBeam];
    }
    beam = theBeam;
}
/*******************************/
- (void)setForceDirection:(int)newDirection
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    forceDirection = newDirection;
    while ((note = [enumerator nextObject])) {
        [note setForceDirectionFromChord:newDirection];
    }
}
/*******************************/
- (NSMutableArray *)noteList
{
    return noteList;
}
/*******************************/
- (void)setIsFirstNote:(BOOL)val
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note setIsFirstNote:val];
    }
    isFirstNote = val;
}
/*******************************/
- (void)setStemDirection:(int)dir
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    if (forceDirection == BOTH) {
        direction = dir;
    }
    else direction = forceDirection;
    while ((note = [enumerator nextObject])) {
        [note setDirectionFromChord:dir];
    }
}
/*******************************/
- (void)forceStemDirection:(int)dir
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
	direction = dir;
    while ((note = [enumerator nextObject])) {
        [note setDirectionFromChord:dir];
    }
}
/*******************************/
- (void)adjustToStaff
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note adjustToStaff];
    }
    y1 = [mainNote y1];
    y2 = [mainNote y2];
}
/*******************************/
- (void)adjustToStaffWithoutSlurs
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note adjustToStaffWithoutSlurs];
    }
    y1 = [mainNote y1];
    y2 = [mainNote y2];
}
/*******************************/
- (void)setStaffAssoc:(NWStaff *)theStaff
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    staffAssoc = theStaff;
    while ((note = [enumerator nextObject])) {
         [note setStaffAssoc:theStaff];
    }
}
/*******************************/
- (void)setStaffAssocInChord:(NWStaff *)theStaff
{
    staffAssoc = theStaff;
}

/*******************************/
- (void)setBeatPos:(float)bPos
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    beatPos = bPos;
    while ((note = [enumerator nextObject])) {
        [note setBeatPos:bPos];
    }
}
// HERE HERE
/*******************************/
- (void)setClef:(int)cType
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    clef = cType;
    while ((note = [enumerator nextObject])) {
        [note setClef:cType];
    }
}
/*******************************/
- (void)setMeasureNum:(int)mNum
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    measureNum = mNum;
    while ((note = [enumerator nextObject])) {
        [note setMeasureNum:mNum];
    }
}
/*******************************/
- (void)setVoiceNum:(int)vNum
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    voiceNum = vNum;
    while ((note = [enumerator nextObject])) {
          [note setVoiceNum:vNum];
    }
}
/*******************************/
- (void)checkStemFlip:(int)newDir
{
/* this is a problem during undo since sometimes the direction value is not the
same as the actual y1 y2 values */
    if (y2 > y1) direction = UP;
    else direction = DOWN;
    if (newDir != direction) {
        direction = newDir;
        [self neutralizeShifts];
        [self setMainNote];
        [self setDefaultStem];
        [self calcShifts];
    }
}
/*******************************/
- (void)flipStem
{
    direction = direction * -1;
    [self neutralizeShifts];
    [self setMainNote];
    [self setDefaultStem];
    [self calcShifts];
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
        [self neutralizeShifts];
        [self setMainNote];
        [self setDefaultStem];
        [self calcShifts];
    }
}
/*******************************/
- (float)slurTop
{
    if (hasArticulation && [articulation isAbove]) {
		if ([PREFERENCES slurPosition] ==  SLUR_OUTSIDE) return [articulation y1];
		else return y1;
	}
    else if (direction == UP && stemOn) return y2;
    else return y1;
}
/*******************************/
- (float)slurBottom
{
	if (hasArticulation && ![articulation isAbove]) {
		if ([PREFERENCES slurPosition] ==  SLUR_OUTSIDE) return [articulation y1];
		else return y1;
	}
    else if (direction == UP || !stemOn) return y1;
    else return y2;
}
/*******************************/
- (float)graceNoteSlurBelow
{
// we could do a sort here... 
	if (direction == UP) return [[noteList lastObject] slurBottom];
	else return [[noteList lastObject] y1];
}
/*******************************/
- (float)graceNoteSlurAbove
{
	// we could do a sort here... 
	if (direction == DOWN) return [[noteList objectAtIndex:0] slurTop];
	else  return [[noteList objectAtIndex:0] y1];	
}
/*******************************/
- (id)lastNote
{
    if (noteList && [noteList count] > 0) {
        if (direction == UP) return [noteList objectAtIndex:0];
        else return [noteList lastObject];
    }
    else return nil;
}
/*******************************/
- (int)stemHeightInSteps
{
    return (int)((y2 - [[self lastNote] y1]) / [staffAssoc staffSpace]);
}
/*******************************/
- (void)alterY2:(int)addSteps
{
    [self sety2: y2 + (addSteps * [staffAssoc staffSpace])];
}
/*******************************/
- (float)stemPos
{
    return [mainNote stemPos];
}
/*******************************/
- (float)beamNotePos
{
    return (([mainNote y2] - [mainNote y1]) / 2) + [mainNote y1];
}
/*******************************/
- (void)setNADuration:(float)dur
{
    noteDuration = dur;
}
/*******************************/
- (void)setPointSize:(float)pSize
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note setPointSize:pSize];
    }
}
/*******************************/
- (void)setNANoteType:(int)rCode
{
    nANoteType = rCode;
}
/*******************************/
- (int)nANoteType
{
    return nANoteType;
}
/*******************************/
- (void)howardAdjustToNewPoint:(NSPoint)pos
{
    [self adjustToNewPoint:pos];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self setx2:pos.x];
    [self adjusty1:pos.y];
    if (isBeamed) {
        [beam clipStem:self];
    }
    else {
        [self calculateDirection];
    }
#ifdef SMART_SLUR
	if (hasSlur && slurObject) [slurObject calcCoords];
#endif
}
/*******************************/
- (void)offsetAllNotesTo:(float)xOff
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    xOffset = xOff;
    while ((note = [enumerator nextObject])) [note setXOffset:xOff];
	
//	[self resetChord];
}
/*******************************/
- (void)setXOffset:(float)xOff
{
    xOffset = xOff;
}
/*******************************/
- (void)resetChord
{
    [self sortNotes];
    [self neutralizeShifts];
    if (!isBeamed) [self whichDirection];
    [self setMainNote];
    [self calcShifts];
}
/*******************************/
// >>>>> NEW EXACT PASTE ROUTINE >>>>>
- (void)recalcChordInPaste
{
    if ([noteList count]) {
		[self setMainNoteSimple];
        [self setDefaultStem];
        [self calcShifts];
        if (isBeamed) [beam clipStem:self];
    }
}
/*******************************/
// >>>>> NEW EXTRACT PASTE ROUTINE >>>>>
- (void)recalcChordInExtract
{
    if ([noteList count]) {
	    if (y2 < y1) [self setStemDirection:DOWN];
		else [self setStemDirection:UP];
		[self setMainNoteSimple];
        [self calcShifts];
		[self calcTieDirection];
        if (isBeamed) [beam clipStem:self];
    }
}
/*******************************/
- (void)recalcChordInMove
{
    if ([noteList count]) {
	    if (y2 < y1) [self setStemDirection:DOWN];
		else [self setStemDirection:UP];
		[self setMainNoteSimple];
        [self calcShifts];
		[self calcTieDirection];
    }
}
/*******************************/
- (void)calcOffsets
{
}
/*******************************/
- (NSRect)getImageRect
{
    NSRect theRect;
    NSRect nextRect;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note = [enumerator nextObject];
    theRect = [note getImageRect];
    while ((note = [enumerator nextObject])) {
        nextRect = [note getImageRect];
        theRect  = NSUnionRect(nextRect, theRect);
    }
    return theRect;
}
/*******************************/
- (void)recalcChord
{
    if ([noteList count]) {
        [self calcMainNote];
        [self calcShifts];
    }
}
/*******************************/
- (void)repositionChord
{
    if ([noteList count]) {
        [self calcMainNote];
        [self calcShifts];
        if (isBeamed) [beam clipStem:self];
    }
}
/*******************************/
- (void)setNAScore:(ScoreView *)theScore
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    score = theScore;
    while ((note = [enumerator nextObject])) {
         [note setNAScore:theScore];
    }
}
/*******************************/
- (void)findTies
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note findTies];
    }
}
/*******************************/
- (void)findGlisses
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note findGlisses];
    }
}
/*******************************/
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
- (int)steps
{
    if (noteList && [noteList count] > 0) {
         return (([[noteList objectAtIndex:0] steps] - [[noteList lastObject] steps])
                 / 2)+ [[noteList lastObject] steps];
     }
     return 0;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note = [enumerator nextObject];
    NSRect theRect = [note getEraseRect];
    while ((note = [enumerator nextObject])) {
        theRect = NSUnionRect(theRect, [note getEraseRect]);
    }
    if (articulation && hasArticulation) theRect = NSUnionRect(theRect, [articulation getEraseRect]);
    if (fermata && hasFermata) theRect = NSUnionRect(theRect, [fermata getEraseRect]);
	if (startsTremoloBeam && tremoloBeam) theRect = NSUnionRect(theRect, [tremoloBeam getEraseRect]);
	if (endsTremoloBeam && tremoloBeamFrom) theRect = NSUnionRect(theRect, [[tremoloBeamFrom tremoloBeam] getEraseRect]);
    return theRect;
}
/*******************************/
- (NSRect)getExtendedEraseRect
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    if (beam) {
        imageBounds = [beam getGroupEraseRect];
        while ((note = [enumerator nextObject])) [note passImageBounds:imageBounds];
        return imageBounds;
    }
    note = [enumerator nextObject];
    if (note) {
        imageBounds = [note getEraseRect];
        while ((note = [enumerator nextObject])) {
            imageBounds = NSUnionRect(imageBounds, [note getEraseRect]);
        }
        if (fermata && hasFermata) imageBounds = NSUnionRect(imageBounds, [fermata getEraseRect]);
        enumerator = [noteList objectEnumerator];
        while ((note = [enumerator nextObject])) [note passImageBounds:imageBounds];
        if (startsTremoloBeam && tremoloBeam) imageBounds = NSUnionRect(imageBounds, [tremoloBeam getEraseRect]);
        if (endsTremoloBeam && tremoloBeamFrom) imageBounds = NSUnionRect(imageBounds, [[tremoloBeamFrom tremoloBeam] getEraseRect]);
    }
    return imageBounds;
}
#define TWO_OCTAVES 24
#define PARITAL3 19
#define PARITAL5 28
/*******************************/
- (void)setArtificialHarmonic
{
	int distance;
	NWNote *note1, *note2;
	if ([noteList count] == 2) {
		note1 = [noteList objectAtIndex:0];
		note2 = [noteList objectAtIndex:1];
		distance = [note1 steps] - [note2 steps];
		if (distance == 3 && [note2 transInterval] == 0) {
			[note1 setIsMuted:YES];
			[note1 setHeadType:DIAMOND_HEAD];
			[note2 setTransInterval:TWO_OCTAVES];
		}
		else if (distance == -3 && [note1 transInterval] == 0) {
			[note2 setIsMuted:YES];
			[note2 setHeadType:DIAMOND_HEAD];
			[note1 setTransInterval:TWO_OCTAVES];			
		}
		else if (distance == 4 && [note1 transInterval] == 0) {
			[note1 setIsMuted:YES];
			[note1 setHeadType:DIAMOND_HEAD];
			[note2 setTransInterval:PARITAL3];
		}
		else if (distance == -4 && [note1 transInterval] == 0) {
			[note2 setIsMuted:YES];
			[note2 setHeadType:DIAMOND_HEAD];
			[note1 setTransInterval:PARITAL3];			
		}
		else if (distance == 2 && [note1 transInterval] == 0) {
			[note1 setIsMuted:YES];
			[note1 setHeadType:DIAMOND_HEAD];
			[note2 setTransInterval:PARITAL5];
		}
		else if (distance == -2 && [note1 transInterval] == 0) {
			[note2 setIsMuted:YES];
			[note2 setHeadType:DIAMOND_HEAD];
			[note1 setTransInterval:PARITAL5];			
		}
	}
}
/*******************************/
- (void)removeArtificialHarmonic
{
	int distance;
	NWNote *note1, *note2;
	if ([noteList count] == 2) {
		note1 = [noteList objectAtIndex:0];
		note2 = [noteList objectAtIndex:1];
		distance = [note1 steps] - [note2 steps];
		if (distance > 2 && [note2 transInterval] != 0) {
			[note1 setIsMuted:YES];
			[note1 setHeadType:NORMAL_HEAD];
			[note2 setTransInterval:0];
		}
		else if (distance < -2 && [note1 transInterval] != 0) {
			[note2 setIsMuted:NO];
			[note2 setHeadType:NORMAL_HEAD];
			[note1 setTransInterval:0];			
		}
	}
}

/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    id note;
     int i;
     BOOL result = NO;
     BOOL chordResult = NO;
     NSUInteger noteCount = [noteList count];
     for (i = 0; i < [noteList count]; ++i) {
         note = [noteList objectAtIndex:i];
         result = [note buildQList:stream];
         if (result) chordResult = YES;
         if (i <= noteCount - 2 && result) {
             [stream appendString:@", "];
         }
     }
     return chordResult;
}
/*******************************/
- (void)buildExplode:(NSMutableString *)stream
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note buildExplode:stream];
    }
}
/*******************************/
- (void)buildGuidoTrem:(NSMutableString *)stream
{
    guidoString[0] = 0;
    switch (tremolo) {
        case SINGLE_TREM:sprintf((char *)guidoString, "\\trem<8>\("); break;
        case DOUBLE_TREM: sprintf((char *)guidoString, "\\trem<16>\("); break;
        case TRIPLE_TREM: sprintf((char *)guidoString, "\\trem<32>\("); break;
        case QUAD_TREM: sprintf((char *)guidoString, "\\trem<64>\("); break;
        default: sprintf((char *)guidoString, "\\trem<8>\("); break;
    }
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
    register int i;
    id lastNote;
    float startDist, endDist;
	int oBeams;
    int gLevel = [[score controller] guidoLevel];
	if ([mainNote hasSlur] && [mainNote slurObject] && gLevel >= GUIDO_BASIC) {
		if ([slurObject firstImage] == self || [noteList indexOfObject:[[mainNote slurObject] firstImage]] != NSNotFound) {
			[stream appendString:@"\\slurBegin "];
		}
	}
    if (isBeamed && gLevel >= GUIDO_BASIC) {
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
    if (tremolo && gLevel >= GUIDO_BASIC) [self buildGuidoTrem:stream];
    sprintf((char *)guidoString, "{");
    [stream appendFormat:@"%s", (char *)guidoString];
    for (i = 0; i < [noteList count]-1; i++) {
        [[noteList objectAtIndex:i] buildGuido:stream];
        sprintf((char *)guidoString, ",");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    [[noteList lastObject] buildGuido:stream];
    sprintf((char *)guidoString, "}\n");
    [stream appendFormat:@"%s", (char *)guidoString];
    if (tremolo && gLevel >= GUIDO_BASIC) {
        sprintf((char *)guidoString, ") ");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    if (hasArticulation && articulation && gLevel >= GUIDO_BASIC) {
        sprintf((char *)guidoString, ") ");
        [stream appendFormat:@"%s", (char *)guidoString];
   }
   if (isBeamed && gLevel >= GUIDO_BASIC) {
	   oBeams = [beam countEndsBeamGroup:self];
	   if (oBeams) {
		   for (i =0; i < oBeams; i++) {
			   sprintf((char *)guidoString,") ");
			   [stream appendFormat:@"%s", (char *)guidoString];
		   }
	   }
//	   if ([beam checkEndsBeamGroup:self]) {
//            sprintf((char *)guidoString,") ");
//            [stream appendFormat:@"%s", (char *)guidoString];
//        }
        if ([self isLastNote]) {
            sprintf((char *)guidoString, ")\n");
            [stream appendFormat:@"%s", (char *)guidoString];
        }
    }
	if ([mainNote hasSlur] && [mainNote slurObject] && gLevel >= GUIDO_BASIC) {
		if ([slurObject lastImage] == self || [noteList indexOfObject:[[mainNote slurObject] lastImage]] != NSNotFound) {
			[stream appendString:@"\\slurEnd "];
		}
	}
	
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
- (void)writeNWImage:(NSMutableData *)outStream
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    [mainNote writeNWImage:outStream];
    while ((note = [enumerator nextObject])) {
        if (note != mainNote) [note writeNWInChord:outStream];
    }
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:nANoteType forKey:@"nANoteType"];
	    [aCoder encodeObject:noteList forKey:@"noteList"];    
	}
	else {
		[aCoder encodeValueOfObjCType:"i" at:&nANoteType];
		[aCoder encodeObject:noteList];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    NSEnumerator *enumerator;
    id note;
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		nANoteType = [aDecoder decodeIntForKey:@"nANoteType"];
    	noteList = [aDecoder decodeObjectForKey:@"noteList"];
	}
	else {
		[aDecoder decodeValueOfObjCType:"i" at:&nANoteType];
		noteList = [aDecoder decodeObject];
	}
    enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        [note setChord:self];
    }
    if ([noteList count] > 0) {
        [self setMainNoteSimple];
        [self removeExcessTuplets];
    }
    //[self getExtendedEraseRect];
    return self;
}
/*******************************/
- (void)removeExcessTuplets
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
	NWTuplet *t1 = nil;
	NWTuplet *t2 = nil;
	t1 = tupletImage;
	t2 = tupletImage2;
     while ((note = [enumerator nextObject])) {
		if (t1 && [note tupletImage] != t1) {
			[note setTupletImage:t1];
		}
		if (t2 && [note tupletImage2] != t2) {
			[note setTupletImage2:t2];
		}
    }
}	

/*******************************/
- (void)setMainNote:(NWNote *)main { mainNote = main; }
- (void)setNoteList:(NSMutableArray *)nL { noteList = nL; }
/*******************************/
- (void) copyDataTo:newObj
{
    [super copyDataTo:newObj];
	
    [newObj setNANoteType:nANoteType];
    [newObj setMainNote:mainNote];
    [newObj setNoteList:noteList];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWChord *newObj = [[NWChord allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)preRelease
{
    NWNote *note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (hasArticulation && articulation) [articulation preRelease];
    if (beam && isFirstNote) [beam preRelease];
    if (drawsTuplet && tupletImage) [tupletImage preRelease];
    if (drawsTuplet2 && tupletImage2) [tupletImage2 preRelease];
    while ((note = [enumerator nextObject])) {
		if (isAnyNote([note routineCode])) {
            if ([note startsTie] && [note tiedTo]) {
                [[note tiedTo] setTiedFrom:nil];
                [[note tiedTo] setEndsTie:NO];
            }
            if ([note endsTie] && [note tiedFrom]) {
                [[note tiedFrom] setTiedTo:nil];
                [[note tiedFrom] setStartsTie:NO];
            }
            if ([note endsGliss] && [note glissFrom]) {
                [[note glissFrom] setGlissTo:nil];
                [[note glissFrom] setStartsGliss:NO];
                [note setGlissFrom:nil];
            }
            if ([note startsGliss] && [note glissTo]) {
                [[note glissTo] setGlissFrom:nil];
                [[note glissTo] setEndsGliss:NO];
                [note setGlissTo:nil];
            }
        }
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
	
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Chord\n");
#endif
//    [noteList removeAllObjects];
}
/*******************************/
- (void)addFermata:(id)ferm 
{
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
/*******************************/
- (void)addFermataSoft:(id)ferm
{
    if (hasFermata && fermata) [self removeFermata];
    fermata = ferm;
    hasFermata = YES;
    [fermata setNoteAssoc:self];
}
/*******************************/
- (int)velocity { return [(NWNote *)mainNote velocity]; }
- (float)relDur { return [mainNote relDur]; }
- (id)mainNote { return mainNote; }
/*******************************/
- (void)setRelDuration:(float)newRelDur
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note ;
    while ((note = [enumerator nextObject])) {
       [note setRelDuration:newRelDur];
    }
}
/*******************************/
- (void)setNoteVelocity:(int)vel
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note ;
    while ((note = [enumerator nextObject])) {
       [(NWNote *)note setNoteVelocity:vel];
    }
}
/*******************************/
- (float)getTieEndX
{
	float x1Pos = [mainNote x1];
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
		if ([note x1] < x1Pos) x1Pos = [note x1];
    }
	return x1Pos;
}
/*******************************/
- (float)getTieStartX
{
	float x1Pos = [mainNote x1];
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
		if ([note x1] > x1Pos) x1Pos = [note x1];
    }
	return x1Pos;
}
/*******************************/
- (float)accidentalWidth
{  
	float max = 0.0;
	float width;
	NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
		width = [note accidentalWidth];
		if (width > max) max = width;
	}
	return max;
}

/*******************************/
#ifdef SMART_SLUR
- (void)setSlur:(NWSmartSlur *)theSlur 
{ 
	hasSlur = YES;
	slurObject = theSlur; 
}
#endif
/*******************************/
- (void)buildOM:(NSMutableString *)stream
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
		[note buildOM:stream];
	}
}
/*******************************/
- (void)halveDuration
{
}
/*******************************/
- (void)doubleDuration
{
}
/*******************************/
- (BOOL)isAccAdjusted
{ 
	NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
		if ([note accAdjusted] == YES) return YES;
	}
	return NO;
}
/*******************************/
- (void)resetAccAdjust:(BOOL)yesOrNo
{
	NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
	accAdjusted = yesOrNo;
    while ((note = [enumerator nextObject])) {
		[note setAccAdjusted:yesOrNo];
	}
}
/*******************************/
- (void)writeXML:(float)mStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
	BOOL inChord = NO;
    while ((note = [enumerator nextObject])) {
		[note buildXMLNote:mStart :voice :staff :inChord to:stream];
		inChord = YES;
	}
}
/*******************************/
- (float)getXMLNoteDuration
{
	float min = 16.0;
	float dur;
	NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
		dur = [note calcDur];
		if (dur < min) min = dur;
	}
	return min;
}		
/*******************************/
- (float) furthestLeftPosition
{
    float furthest = [mainNote x1];
    for (id note in noteList) {
        float xPos = [note x1] - NOTEHALFWIDTH;
        if ([note accOn] && [note accidental] != NOACC) {
            xPos -= (([note accPos] * ACC_MULT) + NACC_OFF);
            if ([note shiftFlag] == RIGHT) xPos -= (NOTEWIDTH - STEMWIDTH);
            else if ([note shiftFlag] == LEFT) xPos += (NOTEWIDTH - STEMWIDTH);
            if ([note routineCode] == WHOLENOTE || [note routineCode] == GRACEWHOLENOTE ||
                [note routineCode] == DOUBLEWHOLENOTE ||
                [note routineCode] == GRACEDOUBLEWHOLENOTE)
                xPos += WHOLEACC_OFF;
        }
        if (xPos < furthest) furthest = xPos;
    }
    return furthest;
}
/*******************************/
- (void)calculateAllDurations
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id note;
    while ((note = [enum1 nextObject])) {
        if ([note drawsDuration]) [note calculateDuration];
    }

}
/*******************************/
- (int)omDuration
{
    return [mainNote omDuration];
}
/*******************************/
/*******************************/
- (void)setOnlyBeam:(NWBeam *)theBeam
{
    beam = theBeam;
}
/*******************************/
- (void)setOnlyIsFirstNote:(BOOL)yesOrNo
{
    isFirstNote = yesOrNo;
}
/*******************************/
- (void)setOnlyIsBeamed:(BOOL)yesOrNo
{
    isBeamed = yesOrNo;
}
/*******************************/
- (void)cleansePart:(NSMutableArray *)eList :(int)allBut
{
    if ([noteList count] > 1) {
        if (allBut == TOP_VOICE) {
            for (int i = 1; i < [noteList count]; ++i) {
                [eList addObject:[noteList objectAtIndex:i]];
            }
        }
        else if (allBut == BOTTOM_VOICE) {
            for (int i = 0; i < [noteList count] - 1; ++i) {
                [eList addObject:[noteList objectAtIndex:i]];
            }
        }
        else if (allBut == MIDDLE_VOICE) {
            if ([noteList count] > 2) {
                [eList addObject:[noteList objectAtIndex:0]];
                for (int i = 2; i < [noteList count]; ++i) {
                    [eList addObject:[noteList objectAtIndex:i]];
                }
            }
            else {
                [eList addObject:[noteList lastObject]]; // just keep the top voice
            }
        }
    }
    
}
@end

