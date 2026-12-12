/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2004  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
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
    [super init];
    chord = nil;
    noteList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:2];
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
        if (drawsTuplet && tupletImage) [tupletImage drawImage];
        if (hasArticulation && articulation) [articulation drawImage];
        if (hasFermata && fermata) [fermata drawImage];
    }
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
            [saveNote retain];
            [noteList replaceObjectAtIndex:i withObject:[noteList objectAtIndex:counter]];
            [noteList replaceObjectAtIndex:counter withObject:saveNote];
            [saveNote release];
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
		[mainNote adjustToSpine];
	}
    x1 = [mainNote x1];
    y1 = [mainNote y1];
    x2 = [mainNote x2];
    y2 = [mainNote y2];
    [mainNote getExtendedEraseRect];
	NSLog(@"setMainNote %d\n", [mainNote keyNote]);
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
- (void)checkDirection
{
    if (y2 < y1)
        [self setStemDirection:DOWN];
    else [self setStemDirection:UP];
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
- (void)setChordStem:(id)lastNote
{
    float stem = [[NSApp delegate] defaultStemLength] * [staffAssoc staffSpace];
    y2 = (direction == DOWN ? [lastNote y1] - stem :
          [lastNote y1] + stem);
    if ((direction == DOWN && y2 >= [staffAssoc midLine]) ||
        (direction == UP && y2 < [staffAssoc midLine]))
        y2 = [staffAssoc midLine];
}
/*******************************/
- (void)setDefaultStem
{
    NSEnumerator *cEnumerator = [noteList objectEnumerator];
    id aNote;
    (direction == UP ? [self setChordStem:[noteList objectAtIndex:0]] :
          [self setChordStem:[noteList lastObject]]);
    while ((aNote = [cEnumerator nextObject])) {
        [aNote sety2:y2];
        [aNote setDirectionFromChord:direction];
    }
    [self calcTieDirection];
}
/*******************************/
- (void)calcTieDirection
{
    register int i;
    for (i = 0; i < [noteList count] / 2; i++) {
        [[noteList objectAtIndex:i] setTieDirection:UP];
        [[noteList objectAtIndex:[noteList count] - (1 + i)] setTieDirection:DOWN];
    }
    if ([noteList count] % 2)
        [[noteList objectAtIndex:[noteList count] / 2] setTieDirection:UP];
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
	[self calcShifts];
}
/*******************************/
- (void)calcShifts
{
    register int i;
    if ([noteList count]) {
        if (direction == DOWN) {
			NSLog(@"DOWN...\n");
            for (i = 0; i < [noteList count]-1; i++) {
                if ([self spaces :[[noteList objectAtIndex:i] y1] :[[noteList objectAtIndex:i+1] y1]] <= 1) {
                    [[noteList objectAtIndex:i+1] setShiftFlag:LEFT];
                    [[noteList objectAtIndex:i+1] setx1:[mainNote x1]];
                    i++;
                }
            }
        }
        else {
			NSLog(@"UP...\n");
            for (i = [noteList count]-1; i > 0; i--) {
                if ([self spaces :[[noteList objectAtIndex:i] y1] :[[noteList objectAtIndex:i-1] y1]] >= -1) {
                    [[noteList objectAtIndex:i-1] setShiftFlag:RIGHT];
                    [[noteList objectAtIndex:i-1] setx1:[mainNote x1]];
                    i--;
                }
            }
        }
        [self calcAccidentalPos];
    }
}
/*******************************/
- (void)calcCrossStaffShifts
{
    register int i;
	id aNote;
    if ([noteList count]) {
		for (i = 0; i < [noteList count]; i++) {
			aNote = [noteList objectAtIndex:i];
			if (aNote != mainNote) {
				if ([mainNote direction] == DOWN) {
					if ([aNote y2] > [aNote y1]) {
						[aNote setShiftFlag:LEFT];
					}
				}
				else { 
					if ([aNote y2] < [aNote y1]) {
						[aNote setShiftFlag:RIGHT];
					}
				}
				[aNote setx1:[mainNote x1]];
			}
        }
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
	int index;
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
    while ((aNote = [cEnumerator nextObject])){
         if ([aNote accOn]) [accList addObject:aNote];
    }
    if ([accList count] == 1) [[accList objectAtIndex:0] setAccPos:[self setFirstAcc:[accList objectAtIndex:0]]];
    else if ([accList count] > 1) [self adjustAllAcc:accList];
    [accList removeAllObjects];
}
/*******************************/
/***** 
	THIS NEEDS TO BE FIXED SINCE IT IS NOT TAKING INTO 
	CONSIDERATION THAT THE ACCIDENTALS MAY NOT BE ON THE SAME STAFF
*****/
- (void)adjustAllAcc:(NSMutableArray *)accList
{
    register int i,j;
    int countA = 0;
    int countB = [accList count] - 1;
    int accArray[MAX_ACC_ARRAY];
    int accDis = [self setFirstAcc:[accList objectAtIndex:0]];
    for (i = 0; i < [accList count] && i < MAX_ACC_ARRAY; i+=2) {
        accArray[i] = countA++;
        accArray[i+1] = countB--;
    }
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
    NSEnumerator *cEnumerator = [noteList objectEnumerator];
    id aNote;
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
    else if (dist >= ACC_FLAT_INTERVAL && [note1 accidental] == FLAT) return NO;
    else if (-dist >= ACC_FLAT_INTERVAL && [note2 accidental] == FLAT) return NO;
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
    pointSize = [theImage pointSize];
    clef = [theImage clef];
    direction = [theImage direction];
    tuplet = [theImage tuplet];
    inTimeOf = [theImage inTimeOf];
    tupletImage = [theImage tupletImage];
    drawsTuplet = [theImage drawsTuplet];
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
    relDur = [theImage relDur];
    velocity = [theImage velocity];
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
    if (khAbs([[noteList objectAtIndex:0] steps] - MIDLINE_STEPS) >
        khAbs([[noteList lastObject] steps] - MIDLINE_STEPS))
        return [[noteList objectAtIndex:0] y1];
    else return [[noteList lastObject] y1];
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
    if (hasArticulation && [articulation isAbove]) return [articulation y1];
    else if (direction == UP) return y2;
    else return y1;
}
/*******************************/
- (float)slurBottom
{
    if (hasArticulation && ![articulation isAbove]) return [articulation y1];
    else if (direction == UP) return y1;
    else return y2;
}
/*******************************/
- (id)lastNote
{
    if (direction == UP) return [noteList objectAtIndex:0];
    else return [noteList lastObject];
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
    [self resetChord];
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
- (int)steps
{
    return (([[noteList objectAtIndex:0] steps] - [[noteList lastObject] steps])
            / 2)+ [[noteList lastObject] steps];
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
    if (fermata && hasFermata) theRect = NSUnionRect(theRect, [fermata getEraseRect]);
    return theRect;
}
/*******************************/
- (NSRect)getExtendedEraseRect
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
//    id note = [enumerator nextObject];
//    fprintf(stderr, "getER Chord\n");
//    if (isBeamed && beam) {
    if (beam) {            
//        [mainNote getEraseRect];
        imageBounds = [beam getGroupEraseRect];
        while ((note = [enumerator nextObject])) [note passImageBounds:imageBounds];
        return imageBounds;
    }
    note = [enumerator nextObject];
    imageBounds = [note getEraseRect];
    while ((note = [enumerator nextObject])) {
        imageBounds = NSUnionRect(imageBounds, [note getEraseRect]);
    }
    if (fermata && hasFermata) imageBounds = NSUnionRect(imageBounds, [fermata getEraseRect]);
    enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) [note passImageBounds:imageBounds];
    return imageBounds;
}
/*******************************/
- (void)buildQList:(NSMutableString *)stream
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note buildQList:stream];
        sprintf((char *)guidoString, " \\;;\n");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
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
    int gLevel = [[score controller] guidoLevel];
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
- (BOOL)isLastNote
{
    if (beam && isBeamed) {
        if (self == [[beam noteList] lastObject]) return YES;
    }
    return NO;
}
/*******************************/
- (void)writeNWImage
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    [mainNote writeNWImage];
    while ((note = [enumerator nextObject])) {
        if (note != mainNote) [note writeNWInChord];
    }
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	[aCoder encodeValueOfObjCType:"i" at:&nANoteType];
	[aCoder encodeObject:noteList];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    NSEnumerator *enumerator;
    id note;
    [super initWithCoder:aDecoder];
    [aDecoder decodeValueOfObjCType:"i" at:&nANoteType];
    noteList = [[aDecoder decodeObject] retain];
    enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        [note setChord:self];
    }
    [self setMainNoteSimple];
    //[self getExtendedEraseRect];
    return self;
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
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Chord\n");
#endif
    [noteList removeAllObjects];
    [super dealloc];
    return;
}
/*******************************/
- (void)addFermata:(id)ferm 
{
    if (hasFermata && fermata) [self freeFermata];
    fermata = ferm;
    hasFermata = YES;
    [fermata setNoteAssoc:self];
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
- (int)velocity { return [mainNote velocity]; }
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
       [note setNoteVelocity:vel];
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
#ifdef SMART_SLUR
- (void)setSlur:(NWSmartSlur *)theSlur 
{ 
	hasSlur = YES;
	slurObject = theSlur; 
}
#endif
/*******************************/
@end

