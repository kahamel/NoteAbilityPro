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
/*******************************/

/*******************************/
@implementation NWBeam : NWImage
/*******************************/

#define BEAMHEIGHT (pointSize/8)
#define BEAMDISTANCE (pointSize/5)
#define MIN_ANGLE .1
#define BEAM_ADJUSTOR 5
#define NOTES_IN_BEAM 8
#define MIN_ANGLED 1
#define MAX_DIST_STEPS 3
#define BEAM_EXTENSION_WIDTH (pointSize * .5)
#define BEAMSADD (pointSize / 48)
#define BEAMADD (pointSize / 48)


/*******************************/
/* MIN_ANGLE WAS .145   then 1.8 */
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        subBeams = [[NSMutableArray alloc] initWithCapacity:1];
        noteList = [[NSMutableArray alloc] initWithCapacity:2];
        saveNotes = [[NSMutableArray alloc] initWithCapacity:2];
        beamExtensionLeft = 0;
        beamExtensionRight = 0;
    }
    return self;
}
/*******************************/
- (void)setBeamExtensionLeft:(int)bLeft
{
	beamExtensionLeft = bLeft;
	[self getEraseRect];
}
/*******************************/
- (void)setBeamExtensionRight:(int)bRight
{
	beamExtensionRight = bRight;
	[self getEraseRect];
}
/*******************************/
- (int)beamExtensionLeft { return beamExtensionLeft; }
- (int)beamExtensionRight { return beamExtensionRight; }

/*******************************/
- (void)savePositions
{
    y1 = [startNote y2];
    y2 = [endNote y2];
}
/*******************************/
- (void)setStartY:(float)newStart endY:(float)newEnd
{
    y1 = newStart;
    y2 = newEnd;
}
/*******************************/
- (void)adjustToPoints
{
    [startNote sety2:y1];
    [self adjust:endNote to:y2];
}
/*******************************/
- (void)drawImage
{
    NSEnumerator *bEnum = [subBeams objectEnumerator];
    id sBeam;
    while ((sBeam = [bEnum nextObject])) {
        [sBeam drawImage];
    }
	if (beamExtensionLeft > 0) [self drawBeamExtensionLeft];
	if (beamExtensionRight > 0) [self drawBeamExtensionRight];
}
/*******************************/
- (void)drawBeamExtensionLeft
{
	int i;
	int direction = [[subBeams objectAtIndex:0] direction];
	int numBeams = [[subBeams objectAtIndex:0] numBeams];
	float bHeight = [NSApp beamThickness] * pointSize;
	float bDistance = [NSApp beamSpacing] * pointSize;
	float startX = [startNote stemPos];
	float startY = [startNote y2];
	float width = ([endNote stemPos] - [startNote stemPos]);
	float height = ([endNote y2] - [startNote y2]);
//	float newWidth = width + (beamExtensionLeft * BEAM_EXTENSION_WIDTH);
//	float endX = startX - (beamExtensionLeft * BEAM_EXTENSION_WIDTH);
	float endX = [[startNote staffAssoc] x1] + [(NWNote *)startNote  pointSize];
	float newWidth = [endNote stemPos] - endX;
	float endY = [endNote y2] - ((newWidth / width) * height);
	startY -= bHeight;
	endY -= bHeight;
	if ([[[subBeams lastObject] endNote] direction] == UP) {
		startX -= BEAMSADD;
		endX -= BEAMSADD;
	}
	else {
		startX += BEAMADD;
		endX += BEAMADD;
	}
	for (i = 0; i < numBeams; i++) {
        [DRAWER PSDrawBeam:startX :startY :endX :endY :bHeight];
		startY += (bDistance *direction);
		endY += (bDistance *direction);
	}
}
/*******************************/
- (void)drawBeamExtensionRight
{
	int i;
	int direction = [[subBeams lastObject] direction];
	int numBeams = [[subBeams lastObject] numBeams];
	float bHeight = [NSApp beamThickness] * pointSize;
	float bDistance = [NSApp beamSpacing] * pointSize;
	float startX = [endNote stemPos];
	float startY = [endNote y2];
	float width = ([endNote stemPos] - [startNote stemPos]);
	float height = ([endNote y2] - [startNote y2]);
	float endX = [[startNote staffAssoc] x2];
	float newWidth = endX - startX;
//	float newWidth = width + (beamExtensionRight * BEAM_EXTENSION_WIDTH);
//	float endX = startX + (beamExtensionRight * BEAM_EXTENSION_WIDTH);
	float endY = [endNote y2] + ((newWidth / width) * height);
	startY -= bHeight;
	endY -= bHeight;
	if ([[[subBeams lastObject] endNote] direction] == UP) {
		startX -= BEAMSADD;
		endX -= BEAMSADD;
	}
	else {
		startX += BEAMADD;
		endX += BEAMADD;
	}
	for (i = 0; i < numBeams; i++) {
        [DRAWER PSDrawBeam:startX :startY :endX :endY :bHeight];
		startY += (bDistance *direction);
		endY += (bDistance *direction);
	}
}
/*******************************/
- (void)clearFeatherBeams
{
    NSEnumerator *bEnum = [subBeams objectEnumerator];
    id sBeam;
    while ((sBeam = [bEnum nextObject])) {
		if ([sBeam featherType]) {
			[[score undoer] saveSubBeam:sBeam];
			[sBeam clearFeatherBeams];
		}
	}
}
/*******************************/
- (BOOL)createFeather:(int)fType startingAt:(id)note
{
    NSEnumerator *bEnum = [subBeams objectEnumerator];
    id sBeam, eNote, newBeam;
	NSInteger index = NSNotFound;
	if ([note chord]) note = [note chord];
    while ((sBeam = [bEnum nextObject])) {
		if (([sBeam startNote] == note) &&
			[sBeam startNote] != [sBeam endNote]) {
			[[score undoer] saveSubBeam:sBeam];
			[sBeam setFeatherType:fType];
			return YES;
		}
	}
	if ([noteList indexOfObject:note] != NSNotFound) {
		sBeam = [self findSubBeamWith:note];
		index = [subBeams indexOfObject:sBeam];
		if (sBeam && index != NSNotFound) {
			eNote = [sBeam endNote];
			[sBeam setEndNote:note];
			newBeam = [[NWSubBeam alloc] init];
			[newBeam setStartNote:note];
			[newBeam setNumBeams:[sBeam numBeams]];
			[newBeam setBeamDirection: [note direction] * -1];
			[newBeam setMasterBeam:self];
			[newBeam setEndNote:eNote];
			[subBeams insertObject:newBeam atIndex:index + 1];
			[[score undoer] saveSubBeam:newBeam];
			[newBeam setFeatherType:fType];
			return YES;
		}
	}
	return NO;
}	
/*******************************/
/*
	Undraw the new note;
	Insert the new note in the noteList;
	deassociate the beam and remove the subBeams;
	Recalculate the sub beam structure;
	Draw the beam structure and the staff;
 */
/*******************************/
- (void)addNoteToBeam:(id)newNote
{
    NSEnumerator *enum1;
    id image;
    [self undrawBeamGroup];
    [self removeBeam];
    [self removeSubBeams];
    [self insertNoteInList:newNote];
    startNote = [noteList objectAtIndex:0];
    endNote = [noteList lastObject];
    enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [image setIsBeamed:YES];
        [image setBeam:self];
    }
    [[noteList objectAtIndex:0] setIsFirstNote:YES];
    [self smartBeam:noteList];
    [self buildBeamsFromNoteList];
    [self drawBeamGroup];
}
/*******************************/
/*** IN HERE, the new note might be a chord which is already part of the chord beam...
****/
- (void)addNoteInRedo:(id)newNote
{
    NSEnumerator *enum1;
    NWNote *image;
    BOOL alreadyExists = NO;
    if ([newNote chord]) {
        if ([[[newNote chord] noteList] count] == 0) [[newNote chord] addNoteToChord:newNote];
        if (![[[newNote chord] noteList] containsObject:newNote]) {
            [[newNote chord] addNoteToChord:newNote];
        }
        newNote = [newNote chord];
    }
    enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (image == newNote) {
            alreadyExists = YES;
            break;
        }
        if ([image beatPos] == [newNote beatPos] &&
            [image measureNum] == [newNote measureNum] &&
            [image voiceNum] == [newNote voiceNum]) {
            if (isAChord([image routineCode])) {
                [(NWChord *)image addNoteToChord:newNote];
                [(NWChord *)image recalcChord];

                alreadyExists = YES;
            }
            else NSLog(@"BUILD A new CHORD - shouldn't happen");
        }
    }    
    [self removeBeam];
    [self removeSubBeams];
    
    if (!alreadyExists) [self insertNoteInList:newNote];
    startNote = [noteList objectAtIndex:0];
    endNote = [noteList lastObject];
    enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [image setIsBeamed:YES];
        [image setBeam:self];
    }
    [[noteList objectAtIndex:0] setIsFirstNote:YES];
    if ([noteList count] > 1) {
        [self smartBeam:noteList];    
        [self buildBeamsFromNoteList];
    }
}
/*******************************/
- (void)insertNoteInList:(id)note
{
    register int i;
    float pos;
    NSInteger tCount = [noteList count];
    for (i = 0; i < tCount; i++) {
        pos = ([note measureNum] * MEASURE_MULT) + [note beatPos];
        if (pos < ([[noteList objectAtIndex:i] measureNum] * MEASURE_MULT) + [[noteList objectAtIndex:i] beatPos]) {
            [noteList insertObject:note atIndex:i];
            return;
        }
    }
    [noteList addObject:note];
}
/*******************************/
/*
This is called if a member of the beam has been altered, and the
	number of subBeams should be changed.
	Remove the subBeams and build new subBeams
 */
/*******************************/
- (void)recalcBeam
{
    [self removeSubBeams];
    [self buildBeamsFromNoteList];
}
/*******************************/
- (void)buildBeamsFromNoteList
{
    id newBeam;
    id theNote;
    register int i;
    int nBeams;
    int cBeams;
    float bMult = [[[score mInfoList] objectAtIndex:[[noteList objectAtIndex:0]
        measureNum]] beatMultiplier];
    int dir = [[noteList objectAtIndex:0] direction] * - 1;
    cBeams = [self calcNumBeams:[noteList objectAtIndex:1]
                                             :[noteList objectAtIndex:0] :bMult];
    newBeam = [[NWSubBeam alloc] init];
    [newBeam setStartNote:[noteList objectAtIndex:0]];
    [newBeam setNumBeams:cBeams];
    [newBeam setBeamDirection:dir];
    [newBeam setMasterBeam:self];
	if ([noteList count] > 1) {
		if ([[noteList objectAtIndex:0] tuplet] != [[noteList objectAtIndex:1] tuplet] ||
		[[noteList objectAtIndex:0] tuplet2] != [[noteList objectAtIndex:1] tuplet2]) {
			newBeam = [self setSubBeam:newBeam :[noteList objectAtIndex:0] :dir :1];
			cBeams = 1;
		}
	}

    for (i = 1; i < [noteList count] - 1; i++) {
        bMult = [[[score mInfoList] objectAtIndex:[[noteList objectAtIndex:i]
            measureNum]] beatMultiplier];
//		if ([self beatFraction:[noteList objectAtIndex:i]] * bMult == 0.5 && i >= 4) {			
//			newBeam = [self setSubBeam:newBeam :[noteList objectAtIndex:i-1] :dir :1];
//			newBeam = [self setSubBeam:newBeam :[noteList objectAtIndex:i] :dir :cBeams];
//			NSLog(@"there are more than 4 notes");
//		} 		
        nBeams = [self calcNumBeams:[noteList objectAtIndex:i+1] :[noteList objectAtIndex:i] :bMult];
        if (nBeams != cBeams) {
            theNote = (nBeams > cBeams ? [noteList objectAtIndex:i]:
                       [noteList objectAtIndex:i-1]);
            newBeam = [self setSubBeam:newBeam :theNote :dir :nBeams];
            cBeams = nBeams;
        }
		else if ([self beatFraction:[noteList objectAtIndex:i]] * bMult == 0.5 && i >= 4) {			
			newBeam = [self setSubBeam:newBeam :[noteList objectAtIndex:i-1] :dir :1];
			newBeam = [self setSubBeam:newBeam :[noteList objectAtIndex:i] :dir :cBeams];
        }
		else if ([[noteList objectAtIndex:i] tuplet] != [[noteList objectAtIndex:i+1] tuplet] ||
			[[noteList objectAtIndex:i] tuplet2] != [[noteList objectAtIndex:i+1] tuplet2]) {
            newBeam = [self setSubBeam:newBeam :[noteList objectAtIndex:i] :dir :1];
            cBeams = 1;
		}
    }
    nBeams = [self calcLastNote:[noteList lastObject]];
    if (nBeams != cBeams) {
        theNote = (nBeams > cBeams ? [noteList lastObject]
                                   :[noteList objectAtIndex:[noteList count] - 2]);
        newBeam = [self setSubBeam:newBeam :theNote :dir :nBeams];
        cBeams = nBeams;
    }
    [newBeam setEndNote:[noteList lastObject]];
    [subBeams addObject:newBeam];
    measureNum = [startNote measureNum];
}
/*******************************/
- (float)beatFraction:note
{
    return [note beatPos] - (float)((int)[note beatPos]);
}
/*******************************/
- (int)decideOnShortBeamDirectionFor:(id)note
{
	MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:[note measureNum]];
//	float bMult = [mInfo beatMultiplier];
	float bPos = [note beatPos];
	float noteDur = [note noteDuration];
	float singleBeat = [mInfo realBeat:1.0];
	id prevNote = nil;
	id nextNote = nil;
	int i;
	if (note == startNote) return SB_RIGHT;
	if (note == endNote) return SB_LEFT;
	for (i = 0; i < [noteList count]; i++) {
		if ([noteList objectAtIndex:i] == note && i > 0 && i < [noteList count]-1) {
			prevNote = [noteList objectAtIndex:i-1];
			nextNote = [noteList objectAtIndex:i+1];
		}
	}
	if ([note tuplet2] != 1) {
		if (prevNote && [prevNote tuplet2] == [note tuplet2]) return SB_LEFT;
		else if (nextNote && [nextNote tuplet2] == [note tuplet2]) return SB_RIGHT;
	}
	if ([note tuplet] != 1) {
		if ([prevNote tuplet] == [note tuplet] && [nextNote tuplet] != [note tuplet]) return SB_LEFT;
		if ([nextNote tuplet] == [note tuplet] && [prevNote tuplet] != [note tuplet]) return SB_RIGHT;
	}
	if (fmod(bPos, 1.0) == 0.0 && noteDur < singleBeat) {
		return SB_RIGHT;
	}
	if (fmod(bPos, 0.5) == 0.0 && noteDur < singleBeat / 2.0) {
		return SB_RIGHT;
	}
	return SB_LEFT;
}
/*******************************/
- (NWSubBeam *)setSubBeam:(id)newBeam :(id)theNote :(int)dir :(int)nBeams
{
    [newBeam setEndNote:theNote];
    [subBeams addObject:newBeam];
    newBeam = [[NWSubBeam alloc] init];
    [newBeam setStartNote:theNote];
    [newBeam setNumBeams:nBeams];
    [newBeam setBeamDirection: dir];
    [newBeam setMasterBeam:self];
    return newBeam;
}
/*******************************/
- (int)calcLastNote:(id)note
{
    float dur;
    if (isAnyGraceNote([note routineCode])) {
        dur = [self durFromGraceNote:note];
    }
    else if (isAGraceRest([note routineCode])) {
        dur = [self durFromGraceRest:note];
    }
    else {
		return [self numBeamsFromType:note];
    }
    return [self beamsFromDuration:dur];
}
/*******************************/
- (int)calcNumBeams :(id)note2 :(id)note1 :(float)bMult
{
    float dur;
    float bMult2;
    if (isAnyGraceNote([note1 routineCode])) {
        dur = [self durFromGraceNote:note1];
    }
    else if (isAGraceRest([note1 routineCode])) {
        dur = [self durFromGraceRest:note1];
    }
    else {
        if ([note2 measureNum] == [note1 measureNum])
            dur = ([note2 beatPos] - [note1 beatPos]) * bMult;
        else {
            bMult2 = [[[score mInfoList] objectAtIndex:[note2 measureNum]]
                beatMultiplier];
            dur = (([[[score mInfoList] objectAtIndex:[note1 measureNum]] numBeats]
                    - [note1 beatPos]) * bMult) + ([note2 beatPos] * bMult2);
        }
        if ([note1 tuplet] != 1) {
			return [self numBeamsFromType:note1];
		}
			/*
			if ([note1 tuplet2] != 1) {
				dur = durRound(dur * ([note1 tuplet] / [note1 inTimeOf]) * ([note1 tuplet2] / [note1 inTimeOf2]));
				NSLog(@"the adjusted duration is %f\n", dur);
			}
            else dur = (durRound(dur * [note1 tuplet] / [note1 inTimeOf]));
			 */

    }
//	NSLog(@"dur %f numBeams %d", dur, [self beamsFromDuration:dur]);
    return [self beamsFromDuration:dur];
}
/*******************************/
- (int)numBeamsFromType:(id)note
{
	switch ([note routineCode]) {
		case DOUBLEWHOLENOTE: return 1;
		case WHOLENOTE: return 1;
		case HALFNOTE: return 1;
		case QUARTERNOTE: return 1;
		case EIGHTHNOTE: return 1;
		case SIXTEENNOTE: return 2;
		case THIRTYNOTE: return 3;
		case SIXTYNOTE: return 4;
		case ONETWENTYNOTE: return 5;
		case CHORD: return [self numBeamsFromType:[note mainNote]];
		case DOUBLEWHOLEREST: return 1;
		case WHOLEREST: return 1;
		case HALFREST: return 1;
		case QUARTERREST: return 1;
		case EIGHTHREST: return 1;
		case SIXTEENREST: return 2;
		case THIRTYREST: return 3;
		case SIXTYREST: return 4;
		case ONETWENTYREST: return 5;
		case N_DOUBLEWHOLENOTE: return 1;
        case N_WHOLENOTE: return 1;
        case N_HALFNOTE: return 1;
        case N_QUARTERNOTE: return 1;
        case N_EIGHTHNOTE: return 1;
        case N_SIXTEENNOTE: return 2;
        case N_THIRTYNOTE: return 3;
        case N_SIXTYNOTE: return 4;
        case N_LONGNOTE: return 1;
		case N_CHORD: return [self numBeamsFromType:[note mainNote]];
		default: return 1;
	}
	return 1;
}
			
/*******************************/
- (float)durFromGraceNote:image
{
    int nType = ([image routineCode] == GRACECHORD ? [image nANoteType] :
                 [image routineCode]);
    if (isANathanGraceNote([image routineCode]))
        return(durTable[nType - N_GRACEDOUBLEWHOLENOTE]);
    else return (durTable[nType - GRACEDOUBLEWHOLENOTE]);
}
/*******************************/
- (float)durFromGraceRest:(id)image
{
    int nType = [image routineCode];
    return (durTable[(nType - GRACEWHOLEREST) + 1]);
}
/*******************************/
- (float)realBeatDifference:(id)note2 :(id)note1
{
    float beats;
    if (isAnyGraceNote([note1 routineCode]) || isAnyGraceNote([note2 routineCode]))
        return 0.0;
    if (isAGraceRest([note1 routineCode]) || isAGraceRest([note2 routineCode]))
        return 0.0;
    if ([note2 measureNum] == [note1 measureNum])
        beats = ([note2 beatPos] - [note1 beatPos]);
    else beats = (([[[score mInfoList] objectAtIndex:[note1 measureNum]] numBeats] -
                   [note1 beatPos]) + [note2 beatPos]);
    return durRound(beats);
}
/*******************************/
/*
	returns the duration implied by the last subBeam
 */
/*******************************/
- (float)finalDuration
{
    float dur;
    if ([[noteList lastObject] routineCode] == CHORD) {
        switch([[subBeams lastObject] numBeams]) {
            case 1: dur = EIGHTH_DUR; break;
            case 2: dur = SIXTEEN_DUR; break;
            case 3: dur = THIRTY_DUR; break;
            case 4: dur = SIXTY_DUR; break;
            case 5: dur = ONETWENTY_DUR; break;
            default: dur = EIGHTH_DUR; break;
        }
        if ([[noteList lastObject] dotted]) {
            dur = dur * multForDots([[noteList lastObject] dotted]);
        }
        return durRound(dur * ([endNote inTimeOf] / [endNote tuplet]) * ([endNote inTimeOf2] / [endNote tuplet2]));
    }
    else return [[noteList lastObject] noteDuration];
}
/*******************************/
- (int)beamsFromDuration:(float)dur
{
    if (dur >= EIGHTH_DUR) return 1;
    else if (dur >= SIXTEEN_DUR) return 2;
    else if (dur >= THIRTY_DUR) return 3;
    else if (dur >= SIXTY_DUR) 	return 4;
    else if (dur >= ONETWENTY_DUR) return 5;
    else return 0;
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
- (float)getNewY:(float)xPos
{
    float deltaX = [endNote stemPos] - [startNote stemPos];
    if (deltaX == 0.0) return [startNote y2];
    return [startNote y2] - ((([startNote y2] - [endNote y2]) / deltaX) *
                             (xPos - [startNote stemPos]));
}
/*******************************/
- (int)findMaxBeamsAround:(id)note
{
	int numBeams = 1;
    NWSubBeam *sBeam = nil;
    NWSubBeam *nextBeam = nil;
    id checkNote = nil;
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    NSEnumerator *enum2 = [noteList objectEnumerator];
	if ([subBeams count] < 1) return numBeams;
    sBeam = [enum1 nextObject];
    while ((checkNote = [enum2 nextObject])) {
        if (checkNote == note) {
            if (checkNote == [sBeam endNote]) {
                nextBeam = [enum1 nextObject];
                if (nextBeam && [nextBeam numBeams] > [sBeam numBeams]) {
					return [nextBeam numBeams];
				}
				else {
					return [sBeam numBeams];			
				}
            }
            else {
				return [sBeam numBeams];
			}
        }
		if (checkNote == [sBeam endNote]) {
            sBeam = [enum1 nextObject];
            if (sBeam == nil) return numBeams;
        }
    }
    return [sBeam numBeams];	
}
/*******************************/
/*******************************/
/*******************************/
/*  NEW CODE */
/*******************************/
/*******************************/
- (NWSubBeam *)findShortBeamWith:(id)note
{
    NWSubBeam *sBeam = nil;
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    if ([subBeams count] < 1) return nil;
    while ((sBeam = [enum1 nextObject])) {
		if ([sBeam endNote] == note && [sBeam startNote] == note) return sBeam;
	}
    return nil;
}
/*******************************/
- (NWSubBeam *)findNonShortBeamWith:(id)note
{
    NWSubBeam *sBeam = nil;
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    if ([subBeams count] < 1) return nil;
    while ((sBeam = [enum1 nextObject])) {
		if ([sBeam endNote] == note && [sBeam startNote] != note) return sBeam;
		if ([sBeam startNote] == note && [sBeam endNote] != note) return sBeam;
	}
    return nil;
}
/*******************************/
- (NWSubBeam *)findSubBeamEnding:(id)note
{
    NWSubBeam *sBeam = nil;
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    if ([subBeams count] < 1) return nil;
    while ((sBeam = [enum1 nextObject])) {
		if ([sBeam endNote] == note) return sBeam;
	}
    return nil;
}
/*******************************/
- (NWSubBeam *)findSubBeamWith:(id)note
{
    NWSubBeam *sBeam = nil;
    NWSubBeam *nextBeam = nil;
    id checkNote = nil;
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    NSEnumerator *enum2 = [noteList objectEnumerator];
    if ([subBeams count] < 1) return nil;
    sBeam = [enum1 nextObject];
    while ((checkNote = [enum2 nextObject])) {
        if (checkNote == note) {
            if (checkNote == [sBeam endNote]) {
                nextBeam = [enum1 nextObject];
                if (nextBeam && [nextBeam numBeams] > [sBeam numBeams]) return nextBeam;
            }
            return sBeam;
        }
        if (checkNote == [sBeam endNote]) {
            sBeam = [enum1 nextObject];
            if (sBeam == nil) return nil;
        }
    }
    return sBeam;
}

/*******************************/
- (NWSubBeam *)locatedSubBeamWith:(id)note
{
	float beatCalc, endCalc;
    NWSubBeam *sBeam = nil;
    id checkNote = nil;
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    if ([subBeams count] < 1) return nil;
 	beatCalc = [note measureNum] * MEASURE_MULT + [note beatPos];
	while ((sBeam = [enum1 nextObject])) {
		checkNote = [sBeam endNote];
		endCalc = [checkNote measureNum] * MEASURE_MULT + [checkNote beatPos];
		if (endCalc >= beatCalc) return sBeam;
	}
    return nil;
}
/************************/
- (BOOL)lastBeamIsShortBeam
{
	NWSubBeam *sb = [subBeams lastObject];
	if ([sb startNote] == [sb endNote]) return YES;
	return NO;
}
/************************/
- (float)endDrawPosition
{
	float drawPos = [endNote y2];
	return drawPos;
}
/************************/
/*
 calculate the y2 position using the beam angle (this may not be the startNote and endNote start positions
 since we may have a beam with more than 1 base beams - and that drawing position may have to be offet
 */
- (float)calcShortBeamY:(float)x1Pos :(float)x2Pos :(float)y1Pos
{
 	float startY, endY;
 	int basicDirection = [[subBeams objectAtIndex:0] direction];
	if (basicDirection == DOWN) {
		startY = [self getTopBeamStart];
		endY = [self getTopBeamEnd];
	}
	else {
		startY = [self getBottomBeamStart];
		endY = [self getBottomBeamEnd];
	}
	float deltaX = [endNote stemPos] - [startNote stemPos];
	if (deltaX == 0.0) return y1Pos;
	float ratio = (endY - startY) / ([endNote stemPos] - [startNote stemPos]);
	float newY =  y1Pos + (ratio * (x2Pos - x1Pos));
	return newY;
}
/*******************************/
/*******************************/
#define MAX_BEAMS_ALLOWED 12
/*******************************/
- (int)calcMinBeams
{
	int min = MAX_BEAMS_ALLOWED;
	NSEnumerator *enum1 = [subBeams objectEnumerator];
	NWSubBeam *sb;
	while ((sb = [enum1 nextObject])) {
		if ([sb numBeams] < min) min = [sb numBeams];
	}
	if (min == MAX_BEAMS_ALLOWED) return 1;
	else return min;
}
/*******************************/
- (float)startY
{
	return [startNote y2];
}
/*******************************/
- (float)endY
{
	return [endNote y2];
}
/*******************************/
- (void)straightenBeam
{
	int i;
	id aNote;
	int minimumBeams = [self calcMinBeams];
	float beamOffset = 0.0;
	if (minimumBeams > 1 && [startNote direction] != [endNote direction]) {
		beamOffset = [NSApp beamSpacing] * pointSize * (minimumBeams - 1) * [endNote direction];
	}
	int dir = [self startDirection];
	float startY = [self startY];
	float endY = [self endY];
	NWSubBeam *lastBeam = [subBeams lastObject];
	if ([lastBeam numBeams] > minimumBeams && [lastBeam direction] == [endNote direction]) {
		beamOffset += [NSApp beamSpacing] * pointSize * ([lastBeam numBeams] - minimumBeams) * [lastBeam direction];
	}
	if (dir == DOWN) {
		if (startY > endY) [endNote sety2:startY + beamOffset];
		else [startNote sety2:endY - beamOffset];
	}
	else {
		if (startY < endY) [ endNote sety2:startY + beamOffset];
        else [startNote sety2:endY - beamOffset];
	}
	
    for (i = 1; i < [noteList count] - 1; i++)
        [self clipStem:[noteList objectAtIndex:i]];
	NSEnumerator *enum1 = [noteList objectEnumerator];
    while ((aNote = [enum1 nextObject])) {
        if ([aNote routineCode] == CHORD || [aNote routineCode] == GRACECHORD) [aNote checkDirection];
    }
}
/*******************************/
- (float)calcIntersection:(id)note
{
    
    float deltaX;
    float newY;
	float startY;
	float endY;
	if ([subBeams count]) {
		int minimumBeams = [self calcMinBeams];
		int basicDirection = [[subBeams objectAtIndex:0] direction];
		if (basicDirection == DOWN) {
			startY = [self getTopBeamStart];
			endY = [self getTopBeamEnd];
		}
		else {
			startY = [self getBottomBeamStart];
			endY = [self getBottomBeamEnd];
		}
		deltaX = [endNote stemPos] - [startNote stemPos];
		if (deltaX == 0.0) return [note y2];
		newY =  startY - (((startY - endY) / deltaX) * ([note stemPos] - [startNote stemPos]));
		int realNoteDirection = ([note y1] > newY ? DOWN : UP);
        
		if (minimumBeams > 1 && realNoteDirection == basicDirection) {
			float offset = [NSApp beamSpacing] * pointSize * (minimumBeams - 1) * basicDirection;
			newY += offset;
		}
        /* check for a special case where the note direction is reversed from the beam direction -
         then we need to extend the stem by the difference between the number of beams and the
         minimumBeams */
		NWSubBeam *sBeam = [self locatedSubBeamWith:note];
		if (sBeam) {
			int realNoteDirection = ([note y1] > newY ? DOWN : UP);
			if (sBeam && [sBeam direction] == realNoteDirection) {
				if ([sBeam numBeams] > minimumBeams) {
					float offset = [NSApp beamSpacing] * pointSize * ([sBeam numBeams] - minimumBeams) * [sBeam direction];
					newY += offset;
				}
			}
		}
		return newY;
	}
	else {
		deltaX = [endNote stemPos] - [startNote stemPos];
		if (deltaX != 0.0) {
			startY = [self startY];
			endY = [self endY];
			newY =  startY - (((startY - endY) / deltaX) * ([note stemPos] - [startNote stemPos]));
			return newY;
		}
	}
    return [note y2];
}
/*******************************/
- (float)getTopBeamStart
{
	int minimumBeams = [self calcMinBeams];
	int basicDirection = [[subBeams objectAtIndex:0] direction];
	if (basicDirection == DOWN) return [startNote y2];
	else if (minimumBeams > 1) {
		float offset = [NSApp beamSpacing] * pointSize * (minimumBeams - 1) * basicDirection;
		return [startNote y2] + offset;
	}
	else return [startNote y2];
}
/*******************************/
- (float)getBottomBeamStart
{
	int minimumBeams = [self calcMinBeams];
	int basicDirection = [[subBeams objectAtIndex:0] direction];
	if (basicDirection == UP) return [startNote y2];
	else if (minimumBeams > 1) {
		float offset = [NSApp beamSpacing] * pointSize * (minimumBeams - 1) * basicDirection;
		return [startNote y2] + offset;
	}
	else return [startNote y2];
}
/*******************************/
- (float)getTopBeamEnd
{
	float offset = 0.0;
	int minimumBeams = [self calcMinBeams];
	int basicDirection = [[subBeams objectAtIndex:0] direction];
	NWSubBeam *lastBeam = [subBeams lastObject];
	if (minimumBeams > 1) {
		if (basicDirection == DOWN) {
			if ([endNote direction] == basicDirection) {
				offset = [NSApp beamSpacing] * pointSize * (minimumBeams - 1) * basicDirection;
			}
		}
		else {
			if ([endNote direction] == basicDirection) {
				offset = [NSApp beamSpacing] * pointSize * (minimumBeams - 1) * basicDirection;
			}
		}
	}
	if ([lastBeam numBeams] > minimumBeams && [lastBeam direction] == [endNote direction]) {
		offset += [NSApp beamSpacing] * pointSize * ([lastBeam numBeams] - minimumBeams) * [lastBeam direction];
	}
	return [endNote y2] - offset;
}
/*******************************/
- (float)getBottomBeamEnd
{
	float offset = 0.0;
	int minimumBeams = [self calcMinBeams];
	int basicDirection = [[subBeams objectAtIndex:0] direction];
	NWSubBeam *lastBeam = [subBeams lastObject];
	if (minimumBeams > 1) {
		if (basicDirection == UP) {
			if ([endNote direction] == basicDirection) {
				offset = [NSApp beamSpacing] * pointSize * (minimumBeams - 1) * basicDirection;
			}
		}
		else {
			if ([endNote direction] == basicDirection) {
				offset = [NSApp beamSpacing] * pointSize * (minimumBeams - 1) * basicDirection;
			}
		}
	}
	if ([lastBeam numBeams] > minimumBeams && [lastBeam direction] == [endNote direction]) {
		offset += [NSApp beamSpacing] * pointSize * ([lastBeam numBeams] - minimumBeams) * [lastBeam direction];
	}
	return [endNote y2] - offset;
}
/*******************************/
/* use the start note direction to determine the basicDirection of the beam
 then use get the top or bottom beam ends to determine the beam angle
 */
/*******************************/
- (float)calcMasterIntersection:(id)note with:(NWSubBeam *)sub
{
	int minimumBeams = [self calcMinBeams];
	int basicDirection = [[subBeams objectAtIndex:0] direction];
	float startY, endY;
	if (basicDirection == DOWN) {
		startY = [self getTopBeamStart];
		endY = [self getTopBeamEnd];
	}
	else {
		startY = [self getBottomBeamStart];
		endY = [self getBottomBeamEnd];
	}
	float deltaX = [endNote stemPos] - [startNote stemPos];
	if (deltaX == 0.0) return [note y2];
	float newY =  startY - (((startY - endY) / deltaX) * ([note stemPos] - [startNote stemPos]));
	if (minimumBeams > 1 && [sub direction] != basicDirection) {
		float offset = [NSApp beamSpacing] * pointSize * (minimumBeams - 1) * basicDirection;
		newY += offset;
	}
	return newY;
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)clipStem:(id)note
{
    if (note == startNote || note == endNote) return;
    [note sety2:[self calcIntersection:note]];
}
/*******************************/
/*
	Called when the first note of a beam is flipped.  Flip all notes in the
	noteList and flip all subBeams
 */
/*******************************/
- (void)flipBeam
{
    NSEnumerator *enum1, *enum2;
    id aNote, sBeam;
    enum1 = [noteList objectEnumerator];
    while ((aNote = [enum1 nextObject])) {
        [aNote flipStem];
    }
    [self smartBeam:noteList withDir:[[noteList objectAtIndex:0] direction]];
    enum2 = [subBeams objectEnumerator];
    while ((sBeam = [enum2 nextObject])) {
        [sBeam setBeamDirection:[[noteList objectAtIndex:0] direction] * -1];
    }
    enum1 = [noteList objectEnumerator];
    while ((aNote = [enum1 nextObject])) {
        [self calcIntersection:aNote];
    }

}
/*******************************/
- (void)adjustBeamStructure:(NSMutableArray *)mNoteList
{
    int dir;
    NSEnumerator *enum1, *enum2;
    id aNote, sBeam;
    NSMutableArray *tempNoteList = [[NSMutableArray alloc] initWithCapacity:NOTES_IN_BEAM];
    enum1 = [mNoteList objectEnumerator];
    while ((aNote = [enum1 nextObject])) {
        if (isAnyNote ([aNote routineCode])){
            if ([aNote beam] == self) [tempNoteList addObject:aNote];
        }
    }
    [self smartBeam:tempNoteList];
    dir = [[tempNoteList objectAtIndex:0] direction] * -1;
    if ([[subBeams objectAtIndex:0] direction] != dir) {
        enum2 = [subBeams objectEnumerator];
        while ((sBeam = [enum2 nextObject])) [sBeam setBeamDirection:dir];
    }
    [tempNoteList removeAllObjects];
}
/*******************************/
- (void)setDefaultStems
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id aNote;
    while ((aNote = [enum1 nextObject])) [aNote setDefaultStem];
}
/*******************************/
- (void)redrawBeam
{
    [self adjustAllStems];
    [self drawBeamGroup];
}
/*******************************/
- (void)adjust:whichNote to:(float)newPos
{
    register int i;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id aNote;
    if ([noteList count] > 1) {
        [whichNote sety2:newPos];
        for (i = 1; i < [noteList count] - 1; i++)
            [self clipStem:[noteList objectAtIndex:i]];
        while ((aNote = [enum1 nextObject])) {
            if ([aNote routineCode] == CHORD || [aNote routineCode] == GRACECHORD) [aNote checkDirection];
        }
    }
}
/*******************************/
/*
Check to see if it is the first note in the group.  If so,
	keep the angle the same, and adjust the height of the beam.
	if it is the last note in the group adjust the angle of the beam.
 USED TO USE [self adjustBeamAngle:noteList :dir];
 */
/*******************************/
- (void)adjustBeam:(id)whichNote :(float)prevY
{
    register int i;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NSEnumerator *enum2 = [subBeams objectEnumerator];
    id aNote, sBeam;
    float dif = [whichNote y2] - prevY;
    if ([whichNote chord]) whichNote = [whichNote chord];
    if (whichNote == startNote) [endNote sety2:[endNote y2] + dif];
    else if (whichNote == endNote) ;
    else {
        [endNote sety2:[endNote y2] + dif];
        [startNote sety2:[startNote y2] + dif];
    }
    while ((sBeam = [enum2 nextObject])) [sBeam calcDirection];
    for (i = 1; i < [noteList count] - 1; i++)
        [self clipStem:[noteList objectAtIndex:i]];
   
    while ((aNote = [enum1 nextObject])) {
        if ([aNote routineCode] == CHORD || [aNote routineCode] == GRACECHORD) [aNote checkDirection];
    }
}
/*******************************/
- (void)adjustBeamNoAccAdjust:(id)whichNote :(float)prevY
{
    register int i;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NSEnumerator *enum2 = [subBeams objectEnumerator];
    id aNote, sBeam;
    float dif = [whichNote y2] - prevY;
    if ([whichNote chord]) whichNote = [whichNote chord];
    if (whichNote == startNote) [endNote sety2:[endNote y2] + dif];
    else if (whichNote == endNote) ;
    else {
        [endNote sety2:[endNote y2] + dif];
        [startNote sety2:[startNote y2] + dif];
    }
    while ((sBeam = [enum2 nextObject])) [sBeam calcDirection];
    for (i = 1; i < [noteList count] - 1; i++)
        [self clipStem:[noteList objectAtIndex:i]];
	
    while ((aNote = [enum1 nextObject])) {
        if ([aNote routineCode] == CHORD|| [aNote routineCode] == GRACECHORD) [aNote checkDirectionNoAccAdjust];
    }
}
/*******************************/
- (void)adjustAllStems
{
    int dir;
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    NSEnumerator *enum2 = [noteList objectEnumerator];
    id sBeam, note;
    [self setDefaultStems];
    [self smartBeam:noteList];
    if (noteList && [noteList count]) {
        dir = [[noteList objectAtIndex:0] direction] * -1;
        if ([[subBeams objectAtIndex:0] direction] != dir) {
            while ((sBeam = [enum1 nextObject])) [sBeam setBeamDirection:dir];
        }
        while ((note = [enum2 nextObject])) {
            [self clipStem:note];
            [note getExtendedEraseRect];
        }
    }
}
/*******************************/
- (void)resetStems
{
    int dir;
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    id sBeam;
    [self smartBeam:noteList];
    dir = [[noteList objectAtIndex:0] direction] * -1;
    if ([[subBeams objectAtIndex:0] direction] != dir) {
        while ((sBeam = [enum1 nextObject])) [sBeam setBeamDirection:dir];
    }
}
/*******************************/
- (void)recalcBeamStructure:(NSMutableArray *)mNoteList
{
    int dir;
    NSEnumerator *enum1 = [mNoteList objectEnumerator];
    NSEnumerator *enum2 = [subBeams objectEnumerator];
    id aNote, sBeam;
    NSRect startRect, endRect;
    NSMutableArray *tempNoteList = [[NSMutableArray alloc] initWithCapacity:NOTES_IN_BEAM];
    while ((aNote = [enum1 nextObject])) {
        if (isAnyNote ([aNote routineCode])){
            if ([aNote beam] == self)
                [tempNoteList addObject:aNote];
        }
    }
    startRect = [[tempNoteList objectAtIndex:0] getEraseRect];
    endRect = [[tempNoteList lastObject] getEraseRect];
    [[score documentView] setNeedsDisplayInRect:NSUnionRect(startRect, endRect)];
    [self smartBeam:tempNoteList];
    dir = [[tempNoteList objectAtIndex:0] direction] * -1;
    if ([[subBeams objectAtIndex:0] direction] != dir) {
        while ((sBeam = [enum2 nextObject])) [sBeam setBeamDirection:dir];
    }
    enum1 = [tempNoteList objectEnumerator];
    while ((aNote = [enum1 nextObject]))[score imageToCache:aNote];
    [tempNoteList removeAllObjects];
}
/*******************************/
- (int)getBeamDirection:(NSMutableArray *)bList
{
    float midLine = [[[bList objectAtIndex:0] staffAssoc] midLine];
    float distance = 0.0;
    float dist;
    register int i;
    int whichItem = 0;
    if ([[bList objectAtIndex:0] forceDirection] == BOTH) {
        for (i = 0; i < [bList count]; i++) {
            dist = fAbs([[bList objectAtIndex:i] furthestY1] - midLine);
            if (dist >= distance){
                distance = dist;
                whichItem = i;
            }
        }
        if ([[bList objectAtIndex:whichItem] furthestY1] >= midLine) return DOWN;
        else return UP;
    }
    else return [[bList objectAtIndex:0] forceDirection];
}
/*******************************/
- (void)smartBeam:(NSMutableArray *)bList
{
    register int i;
    int dir = [self getBeamDirection:bList];
    NSEnumerator *enum1 = [bList objectEnumerator];
    id aNote;
    while ((aNote = [enum1 nextObject])) [aNote checkStemFlip:dir];
    [self adjustBeamAngle:bList:dir];
    for (i = 1; i < [bList count] - 1; i++ ) {
        [self clipStem:[bList objectAtIndex:i]];
    }
    [self checkShortStems:bList:dir];
}
/*******************************/
- (void)smartBeam:(NSMutableArray *)bList withDir:(int)dir
{
    register int i;
    [self adjustBeamAngle:bList:dir];
    for (i = 1; i < [bList count] - 1; i++ ) {
        [self clipStem:[bList objectAtIndex:i]];
    }
    [self checkShortStems:bList:dir];
}
/*******************************/
- (void)adjustBeamAngle:(NSMutableArray *)bList :(int)dir
{
    float vertDist;
    float headDif = [[bList objectAtIndex:0] beamNotePos] - [[bList lastObject] beamNotePos];
    float xDif = [[bList lastObject] x1] - [[bList objectAtIndex:0] x1];
    float minVertDist = [[[bList objectAtIndex:0] staffAssoc] staffSpace];
    float maxVertDist = [[[bList objectAtIndex:0] staffAssoc] staffSpace] * MAX_DIST_STEPS;
	int staffSteps = (([[[bList lastObject] staffAssoc] y1] - [[[bList objectAtIndex:0] staffAssoc] y1]) / [[[bList objectAtIndex:0] staffAssoc] staffSpace]);
    int absSteps = khAbs([[bList lastObject] steps] - [[bList objectAtIndex:0] steps] + staffSteps);
    if (absSteps > MIN_ANGLED && (fAbs(headDif) / xDif < MIN_ANGLE)) headDif = 0.0;
	if (isARest([[bList objectAtIndex:0] routineCode])) {
		headDif = 0.0;
		[[bList objectAtIndex:0] sety2:[[bList lastObject] y2]];
	}
	else if (isARest([[bList lastObject] routineCode])) {
		headDif = 0.0;
		[[bList lastObject] sety2:[[bList objectAtIndex:0] y2]];
	}	
    if (headDif > 0.0 && absSteps > MIN_ANGLED) {
        vertDist = (headDif / BEAM_ADJUSTOR);
        if (vertDist < minVertDist) vertDist = minVertDist;
        if (vertDist > maxVertDist) vertDist = maxVertDist;
        if (dir == DOWN)
            [[bList objectAtIndex:0] sety2:[[bList lastObject] y2] + vertDist];
        else
            [[bList lastObject] sety2:[[bList objectAtIndex:0] y2] - vertDist];
    }
    else if (headDif < 0.0 && absSteps > MIN_ANGLED) {
        vertDist = -(headDif / BEAM_ADJUSTOR);
        if (vertDist < minVertDist) vertDist = minVertDist;
        if (vertDist > maxVertDist) vertDist = maxVertDist;
        if (dir == DOWN)
            [[bList lastObject] sety2:[[bList objectAtIndex:0] y2] + vertDist];
        else
            [[bList objectAtIndex:0] sety2:[[bList lastObject] y2] - vertDist];
    }
}
/*******************************/
- (void)checkShortStems:(NSMutableArray *)bList :(int)dir
{
    int sHeight, minSteps;
    id aNote1, aNote2;
    NSEnumerator *enum1 = [bList objectEnumerator];
    NSEnumerator *enum2;
    while ((aNote1 = [enum1 nextObject])) {
        sHeight = [aNote1 stemHeightInSteps] * dir;
        minSteps = [aNote1 minimumSteps];
        if (sHeight < minSteps) {
            enum2 = [bList objectEnumerator];
            while ((aNote2 = [enum2 nextObject])) {
                [aNote2 alterY2:(minSteps - sHeight) * dir];
            }
        }
    }
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    if ([startNote y2] < [endNote y2]) {
        theRect = NSMakeRect([startNote stemPos], [startNote y2], [endNote stemPos] - [startNote stemPos], [endNote y2] - [startNote y2]);
    }
    else {
        theRect = NSMakeRect([startNote stemPos], [endNote y2], [endNote stemPos] -
                             [startNote stemPos], [startNote y2] - [endNote y2]);
    }
	if (beamExtensionRight) theRect.size.width = ([[startNote staffAssoc] x2] - [startNote stemPos]);
	if (beamExtensionLeft) {
		theRect.origin.x = [[startNote staffAssoc] x1];
		theRect.size.width = [endNote stemPos] - [[startNote staffAssoc] x1];
	}
    return NSInsetRect(theRect, pointSize * -.25, pointSize * -.25);
}
/*******************************/
- (NSRect)getGroupEraseRect
{
    NSEnumerator *bEnum = [noteList objectEnumerator];
    id note;
    NSRect allRects = [self getEraseRect];
    while ((note = [bEnum nextObject])) {
        allRects = NSUnionRect(allRects, [note getEraseRect]);
    }
    return allRects;
}
/*******************************/
- (int)startDirection
{
    return [[subBeams objectAtIndex:0] direction];
}
/*******************************/
- (void)replaceNote:(id)prevImage with:(id)newImage
{
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    id sBeam;
    NSInteger index;
    if (startNote == prevImage) startNote = newImage;
    if (endNote == prevImage) endNote = newImage;
    while ((sBeam = [enum1 nextObject])) {
        if ([sBeam startNote] == prevImage) [sBeam setStartNote:newImage];
        if ([sBeam endNote] == prevImage) [sBeam setEndNote:newImage];
    }
    index = [noteList indexOfObject:prevImage];
    if (index !=NSNotFound) [noteList replaceObjectAtIndex:index withObject:newImage];
}
/*******************************/
- (void)undrawBeamGroup
{
    [[score documentView] setNeedsDisplayInRect:[self getGroupEraseRect]];
}
/*******************************/
- (void)drawBeamGroup
{
    [score listToCache:noteList];
}
/*******************************/
// a problem here - removeBeam should also empty the noteList....
// the note to be removed may be a note that has been turned into a chord -- if that is the case
/*******************************/
- (void)removeImageFromBeam:(id)theImage
{
    [noteList removeObject:theImage];
    [theImage setWasInBeam:self];
    [self removeSubBeams];
    if ([noteList count] < 2) {
        [self removeBeam];
    }
    else {
        startNote = [noteList objectAtIndex:0];
        [[noteList objectAtIndex:0] setIsFirstNote:YES];
        endNote = [noteList lastObject];
        [self buildBeamsFromNoteList];
        [self adjustAllStems];
    }
}
/*******************************/
- (void)resetBeam
{
    y1 = [[noteList objectAtIndex:0] y2];
    y2 = [[noteList lastObject] y2];
    [self adjustToPoints];
    [self clipAllStems];
}
/*******************************/
- (BOOL)crossesStaves 
{
	NSEnumerator *bEnum = [noteList objectEnumerator];
    id note = [bEnum nextObject];
	NWStaff *staff = [note staffAssoc];
    while ((note = [bEnum nextObject])) {
		if ([note staffAssoc] != staff) return YES;
    }
	return NO;
}
/*******************************/ // IN CASES WHERE THE BEAM DIRECTIONS ARE GOING OPPOSITE WAYS... IN XML/GUIDO TRANSFER
- (void)checkForStraightBeam
{
	id n1 = [noteList objectAtIndex:0];
	id n2 = [noteList lastObject];
	int numBeams = 1;
	float y1Pos, y2Pos, avg;
	if (isAnyNote([n1 routineCode]) && isAnyNote([n2 routineCode])) {
		if ([n1 direction] != [n2 direction] || [self crossesStaves]) {
  	  		y1Pos = [n1 y2];
    		y2Pos = [n2 y2];
			if (fabsf(y2Pos - y1Pos) <= [[[noteList objectAtIndex:0] staffAssoc] staffSpace] * 3.0) {
				numBeams = [[subBeams objectAtIndex:0] numBeams];
				if ([n1 direction] == DOWN) avg = MIN(y1Pos, y2Pos) - (numBeams * 2.0);
				else avg = MAX(y1Pos, y2Pos) + (numBeams * 2.0);
				[n1 sety2:avg];
				[n2 sety2:avg];
				
			}			
		}
	}
}
/*******************************/
- (void)clipAllStems
{
    register int i;
	int dir = DOWN;
	if ([noteList count] > 1) {
		if([[noteList objectAtIndex:0] y2] > [[noteList objectAtIndex:0] y1]) dir = UP;
		[self adjustBeamAngle:noteList :dir];
		for (i = 1; i < [noteList count] - 1; i++)
			[self clipStem:[noteList objectAtIndex:i]];
	}
}

/*******************************/
- (void)removeBeam
{
    register int i;
    for (i = 0; i < [noteList count]; i++) {
        [[noteList objectAtIndex:i] setBeam:nil];
        [[noteList objectAtIndex:i] setIsBeamed:NO];
        [[noteList objectAtIndex:i] setIsFirstNote:NO];
    }
}
/*******************************/
- (void)forceSelected:(BOOL)val 
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        [note forceSelected:val];
    }
}

/*******************************/
- (void)removeSubBeams
{
    [subBeams removeAllObjects];
    startNote = nil;
    endNote = nil;
}
/*******************************/
- (void)softRemoveSubBeams
{
    startNote = nil;
    endNote = nil;
}
/*******************************/
- (NSMutableArray *)noteList
{
    return noteList;
}
/*******************************/
- (NSMutableArray *)subBeams
{
    return subBeams;
}
/*******************************/
- (NWSubBeam *)lastSubBeam
{
    return [subBeams lastObject];
}
/*******************************/
- (void)writeNWGBeam:(NSMutableData *)outStream
{
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    id sBeam;
    if ([subBeams count] > 1) {
        while ((sBeam = [enum1 nextObject])) [sBeam nWGraceBeam:outStream];
    }
    else {
        [self nWGraceBeam:outStream];
    }
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    id sBeam;
    if ([subBeams count] > 1) {
        [self nWMasterBeam:outStream];
        while ((sBeam = [enum1 nextObject])) [sBeam writeNWImage:outStream];
    }
    else {
        [self nWSingleBeam:outStream];
    }
}
/*******************************/
- (void)nWSingleBeam:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWGrid(nWXCoord((int)[startNote x1])));
    short x2Pos = (short)(nWGrid(nWXCoord((int)[endNote x1])));
    short y1Pos = (short)[CONVERTER nWYCoord:(int)[startNote y2]];
    short y2Pos = (short)[CONVERTER nWYCoord:(int)[endNote y2]];
    short dir = ([[subBeams objectAtIndex:0] direction] == DOWN ?
                 NWBEAM_DRAWS_DOWN : NWBEAM_DRAWS_UP);
    short num = (short)[[subBeams objectAtIndex:0] numBeams];
    if (dir == NWBEAM_DRAWS_DOWN) {
        x1Pos += NWBEAM_OFFSET;
        x2Pos += NWBEAM_OFFSET;
    }
    else {
        x1Pos -= NWBEAM_OFFSET;
        x2Pos -= NWBEAM_OFFSET;
    }
    if (x1Pos <= x2Pos)
        writeNWSingleBeam(x1Pos, y1Pos, x2Pos, y2Pos, num, dir, outStream);
    else writeNWSingleBeam(x2Pos, y2Pos, x1Pos, y1Pos, num, dir, outStream);
}
/*******************************/
- (void)nWGraceBeam:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWGrid(nWXCoord((int)[startNote x1])));
    short x2Pos = (short)(nWGrid(nWXCoord((int)[endNote x1])));
    short y1Pos = (short)[CONVERTER nWYCoord:(int)[startNote y2]];
    short y2Pos = (short)[CONVERTER nWYCoord:(int)[endNote y2]];
    short dir = ([[subBeams objectAtIndex:0] direction] == DOWN ?
                 NWBEAM_DRAWS_DOWN : NWBEAM_DRAWS_UP);
    short num = (short)[[subBeams objectAtIndex:0] numBeams];
    if (dir == NWBEAM_DRAWS_DOWN) {
        x1Pos += NWBEAM_OFFSET;
        x2Pos += NWBEAM_OFFSET;
    }
    else {
        x1Pos -= NWBEAM_OFFSET;
        x2Pos -= NWBEAM_OFFSET;
    }
    if (x1Pos <= x2Pos)
        writeNWGraceBeam(x1Pos, y1Pos, x2Pos, y2Pos, num, dir, outStream);
    else writeNWGraceBeam(x2Pos, y2Pos, x1Pos, y1Pos, num, dir, outStream);
}
/*******************************/
- (void)nWMasterBeam:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWGrid(nWXCoord((int)[startNote x1])));
    short x2Pos = (short)(nWGrid(nWXCoord((int)[endNote x1])));
    short y1Pos = (short)[CONVERTER nWYCoord:(int)[startNote y2]];
    short y2Pos = (short)[CONVERTER nWYCoord:(int)[endNote y2]];
    short dir = ([[subBeams objectAtIndex:0] direction] == DOWN ?
                 NWBEAM_DRAWS_DOWN : NWBEAM_DRAWS_UP);
    if (dir == NWBEAM_DRAWS_DOWN) {
        x1Pos += NWBEAM_OFFSET;
        x2Pos += NWBEAM_OFFSET;
    }
    else {
        x1Pos -= NWBEAM_OFFSET;
        x2Pos -= NWBEAM_OFFSET;
    }
    if (x1Pos <= x2Pos)
        writeNWMasterBeam(x1Pos, y1Pos, x2Pos, y2Pos, 1, dir, outStream);
    else writeNWMasterBeam(x2Pos, y2Pos, x1Pos, y1Pos, 1, dir, outStream);
}
/*******************************/
- (void)createSaveNotes
{
    int theID;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id note;
    int what = [CONTROLLER activity];
    while ((note = [enum1 nextObject])) {
        theID = [note imageID];
        if ((what == COPYING || what == EXTRACTING) && isAChord([note routineCode]))
            theID = [[[note noteList] objectAtIndex:0] imageID];
        [saveNotes addObject:[NSNumber numberWithInt:theID]];
    }
}
/*******************************/
- (void)rebuildNoteList
{
    int saveID;
    id foundNote = nil;
    NSEnumerator *enum1 = [saveNotes objectEnumerator];
    id note, sBeam;
    while ((note = [enum1 nextObject])) {
        if ([note isKindOfClass:[NSNumber class]]) {
            saveID = [note intValue];
            foundNote = [score findNoteImageWithID:saveID beginningAt:measureNum :voiceNum];
            if (foundNote) {
                if (![noteList containsObject:foundNote]) [noteList addObject:foundNote];
            }
            else fprintf(stderr, "NO BEAM FOUND\n");
        }
        else {
            [CONTROLLER flashError];
            fprintf(stderr, "CORRUPTED BEAM IN MEASURE %d\n", measureNum+1);
        }
    }
    if ([noteList count] > 0) {
        startNote = [noteList objectAtIndex:0];
        endNote = [noteList lastObject];
        enum1 = [subBeams objectEnumerator];
        while ((sBeam = [enum1 nextObject]))
            [sBeam findStartEndNotesFrom:noteList];
        enum1 = [noteList objectEnumerator];
        while ((foundNote = [enum1 nextObject])) [foundNote getExtendedEraseRect]; // for imageBounds
    }
}
/*******************************/
- (void)copyBeamToAll
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        [image setBeam:self];
        [image setIsBeamed:YES];
        if (isAChord ([image routineCode])) {
            [image copyBeamToNotes];
            [image getExtendedEraseRect];
        }
    }
}
/*******************************/
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID
{
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    id image, cImage;
    while ((image = [enum1 nextObject])) {
        if ([image imageID] == lostID) return image;

        if (isAChord([image routineCode])) {
            enum2 = [[image noteList] objectEnumerator];
            while ((cImage = [enum2 nextObject])) {
                 if ([cImage imageID] == lostID) return image;
            }
        }
//		if ([image chord]) {
//			fprintf(stderr, "THE IMAGE USED TO BE IN A CHORD\n");
//		}
    }
    return nil;
}
/*******************************/
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID andScore:(ScoreView *)theScore
{
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    id image, cImage;
    while ((image = [enum1 nextObject])) {
        if ([image imageID] == lostID && [image score] == theScore) return image;
        if (isAChord([image routineCode])) {
            enum2 = [[image noteList] objectEnumerator];
            while ((cImage = [enum2 nextObject])) {
                if ([cImage imageID] == lostID && [image score] == theScore) return image;
            }
        }
    }
    return nil;
}
/*******************************/
- (BOOL)checkBadBeam
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    System *system = [score findSystemFromMeasure:[[noteList objectAtIndex:0]
        measureNum]];
    id note = [enum1 nextObject];	// past first one
    while ((note = [enum1 nextObject])) {
        if ([score findSystemFromMeasure:[note measureNum]] != system) return YES;
    }
    return NO;
}
/*******************************/
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList
{
    int saveID;
    id foundNote = nil;
    NSEnumerator *enum1 = [saveNotes objectEnumerator];
    id sNote, sBeam;
    while ((sNote = [enum1 nextObject])) {
        if ([sNote isKindOfClass:[NSNumber class]]) {
            saveID = [sNote intValue];
            foundNote = [self findNoteInList:pasteList withID:saveID];
            if (foundNote) {
                if (![noteList containsObject:foundNote]) [noteList addObject:foundNote];
                [foundNote setBeam:self];
                [foundNote setIsBeamed:YES];
            }
        }
    }
    if ([noteList count] < 2) return nil;
    startNote = [noteList objectAtIndex:0];
    endNote = [noteList lastObject];
    enum1 = [subBeams objectEnumerator];
    while ((sBeam = [enum1 nextObject])) [sBeam findStartEndNotesFrom:pasteList];
    return self;
}
/*******************************/
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList inScore:(ScoreView *)theScore
{
    int saveID;
    id foundNote = nil;
    NSEnumerator *enum1 = [saveNotes objectEnumerator];
    id sNote, sBeam;
    while ((sNote = [enum1 nextObject])) {
        if ([sNote isKindOfClass:[NSNumber class]]) {
            saveID = [sNote intValue];
            foundNote = [self findNoteInList:pasteList withID:saveID andScore:theScore];
            if (foundNote) {
                if (![noteList containsObject:foundNote]) [noteList addObject:foundNote];
                [foundNote setBeam:self];
                [foundNote setIsBeamed:YES];
            }
        }
    }
    if ([noteList count] < 2) return nil;
    startNote = [noteList objectAtIndex:0];
    endNote = [noteList lastObject];
    enum1 = [subBeams objectEnumerator];
     while ((sBeam = [enum1 nextObject])) 
        [sBeam findStartEndNotesFrom:pasteList andScore:theScore];
    return self;
}
/*******************************/
- (void)reconnectNotes
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id note;
    [[noteList objectAtIndex:0] setIsFirstNote:YES];
    while ((note = [enum1 nextObject])) {
        [note setIsBeamed:YES];
        [note setBeam:self];
    }
    startNote = [noteList objectAtIndex:0];
    endNote = [noteList lastObject];
    [self adjustAllStems];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    measureNum = [startNote measureNum];
    voiceNum = [startNote voiceNum];

    [saveNotes removeAllObjects];
    [self createSaveNotes];
    [super encodeWithCoder:aCoder];	
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeObject:subBeams forKey:@"subBeams"];
	    [aCoder encodeObject:saveNotes forKey:@"saveNotes"];
	    [aCoder encodeInt:beamExtensionLeft forKey:@"beamExtensionLeft"];
	    [aCoder encodeInt:beamExtensionRight forKey:@"beamExtensionRight"];
	}
	else {
	    [aCoder encodeObject:subBeams];
		[aCoder encodeObject:saveNotes];
		[aCoder encodeValuesOfObjCTypes:"ii", &beamExtensionLeft, &beamExtensionRight];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    NSEnumerator *enum1;
    id sBeam;
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		subBeams = [aDecoder decodeObjectForKey:@"subBeams"];
		saveNotes = [aDecoder decodeObjectForKey:@"saveNotes"];
		noteList = [[NSMutableArray alloc] initWithCapacity:2];
		if (activity == OPENING_FILE && rVersion < 296) {
			beamExtensionLeft = 0;
			beamExtensionRight = 0;
		}
		else {
			beamExtensionLeft = [aDecoder decodeIntForKey:@"beamExtensionLeft"];
			beamExtensionRight = [aDecoder decodeIntForKey:@"beamExtensionRight"];
		} 
	}
	else {
		subBeams = [aDecoder decodeObject];
		saveNotes = [aDecoder decodeObject];
		noteList = [[NSMutableArray alloc] initWithCapacity:2];
		if (activity == OPENING_FILE && rVersion < 296) {
			beamExtensionLeft = 0;
			beamExtensionRight = 0;
		}
		else [aDecoder decodeValuesOfObjCTypes:"ii", &beamExtensionLeft, &beamExtensionRight];
	}
    enum1 = [subBeams objectEnumerator];
    while ((sBeam = [enum1 nextObject])) {
        [sBeam setMasterBeam:self];
    }
    return self;
}

/*******************************/
- (BOOL)checkStartsBeamGroup:(id)image
{
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    NWSubBeam *sb;
    if ([subBeams count] < 2) return NO;
    while ((sb = [enum1 nextObject])) {
         if ([sb startNote] == image && [sb numBeams] > 1) return YES;
    }
    return NO;
}
/*******************************/
- (int)countEndsBeamGroup:(id)image
{
	int count = 0;
	NSEnumerator *enum1 = [subBeams objectEnumerator];
    NWSubBeam *sb;
    if ([subBeams count] < 2) return NO;
    while ((sb = [enum1 nextObject])) {
        if ([sb endNote] == image && [sb numBeams] > 1) count++;
    }
    return count;
}	
/*******************************/
- (BOOL)checkEndsBeamGroup:(id)image
{
    NSEnumerator *enum1 = [subBeams objectEnumerator];
    NWSubBeam *sb;
    if ([subBeams count] < 2) return NO;
    while ((sb = [enum1 nextObject])) {
        if ([sb endNote] == image && [sb numBeams] > 1) return YES;
    }
    return NO;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setStartNote:startNote];
    [newObj setEndNote:endNote];
    [newObj setNoteList:noteList];
    [newObj setSubBeams:subBeams];
	[newObj setBeamExtensionLeft:beamExtensionLeft];
	[newObj setBeamExtensionRight:beamExtensionRight];
	
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWBeam *newObj = [[NWBeam allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)setNoteList:(NSMutableArray *)nL { noteList = nL; }
- (void)setSubBeams:(NSMutableArray *)sB { subBeams = sB; }
/*******************************/
// still need to check short beams...
- (void)writeBeamAt:(id)note to:(NSMutableString *)stream
{
	NWSubBeam *sub, *prevSub, *nextSub;
	int i, cBeams, pBeams, nBeams, max;
	NSInteger sIndex, noteIndex;
	if ([note chord]) {
		if ([[[note chord] noteList] objectAtIndex:0] == note) note = [note chord];
		else return;  // only write the beam in the first note of the chord...
	}
	if (note == startNote) {
		sub = [subBeams objectAtIndex:0];
		noteIndex = 0;
	}
	else if (note == endNote) {
		sub = [subBeams lastObject];
		noteIndex = [noteList count] - 1;
	}
	else {
		sub = [self findSubBeamWith:note];
		noteIndex = [noteList indexOfObject:note];
	}	
	if (sub) {
		if (noteIndex == 0) {
			if ([subBeams count] > 1) nextSub = [subBeams objectAtIndex:1];
			else nextSub = nil;
			for (i = 1; i <= [sub numBeams]; ++i) {
				if ([sub startNote] == note && [sub endNote] == note && nextSub && [nextSub numBeams] < i) {
					if ([sub shortBeamDirection] == SB_RIGHT)
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">forward hook</beam>\n", i] to:stream];
					else 
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">backward hook</beam>\n", i] to:stream];
				}
				else [score append:[NSString stringWithFormat:@"<beam number=\"%d\">begin</beam>\n", i] to:stream];
			}
		}
		else if (noteIndex == [noteList count] - 1) {
			if ([subBeams count] > 1) prevSub = [subBeams objectAtIndex:[subBeams count] - 2];
			else prevSub = nil;
			for (i = 1; i <= [sub numBeams]; ++i) {
				if ([sub startNote] == note && [sub endNote] == note && prevSub && [prevSub numBeams] < i) {
					if ([sub shortBeamDirection] == SB_RIGHT)
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">forward hook</beam>\n", i] to:stream];
					else 
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">backward hook</beam>\n", i] to:stream];
				}
				else [score append:[NSString stringWithFormat:@"<beam number=\"%d\">end</beam>\n", i] to:stream];
			}
		}
		else {
			sIndex = [subBeams indexOfObject:sub];
			if (note == [sub startNote] && sIndex > 0) {  // it must be a new subBeam...
				prevSub = [subBeams objectAtIndex:sIndex - 1];
				pBeams = [prevSub numBeams];
				cBeams = [sub numBeams];
				max = (pBeams > cBeams ? pBeams : cBeams);
				for (i = 1; i <= max; ++i) {
					if ([sub startNote] == note && [sub endNote] == note && i > pBeams){
						if ([sub shortBeamDirection] == SB_RIGHT)
					 		[score append:[NSString stringWithFormat:@"<beam number=\"%d\">forward hook</beam>\n", i] to:stream];
						else 
							[score append:[NSString stringWithFormat:@"<beam number=\"%d\">backward hook</beam>\n", i] to:stream];
					}
					else if (cBeams >= i && pBeams >= i) {
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">continue</beam>\n", i] to:stream];
					}
					else if (cBeams < i && pBeams >= i) {
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">end</beam>\n", i] to:stream];
					}
					else if (cBeams >= i && pBeams < i) {
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">begin</beam>\n", i] to:stream];						
					}
				}
			}
		  	else if (note == [sub endNote] && sIndex < [subBeams count] - 1) {  // it must be the end of a subBeam...
				nextSub = [subBeams objectAtIndex:sIndex + 1];
				nBeams = [nextSub numBeams];
				cBeams = [sub numBeams];
				max = (nBeams > cBeams ? nBeams : cBeams);
				for (i = 1; i <= max; ++i) {
					if ([sub startNote] == note && [sub endNote] == note && i > nBeams) {
						if ([sub shortBeamDirection] == SB_RIGHT)
					 		[score append:[NSString stringWithFormat:@"<beam number=\"%d\">forward hook</beam>\n", i] to:stream];
						else 
							[score append:[NSString stringWithFormat:@"<beam number=\"%d\">backward hook</beam>\n", i] to:stream];
					}
					else if (cBeams >= i && nBeams >= i) {
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">continue</beam>\n", i] to:stream];
					}
					else if (cBeams < i && nBeams >= i) {
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">begin</beam>\n", i] to:stream];
					}
					else if (cBeams >= i && nBeams < i) {
						[score append:[NSString stringWithFormat:@"<beam number=\"%d\">end</beam>\n", i] to:stream];						
					}
				}
			}
			else {
				for (i = 0; i < [sub numBeams]; ++i) {
					[score append:[NSString stringWithFormat:@"<beam number=\"%d\">continue</beam>\n", i+1] to:stream];
				}
			}
		}
	}
}

/*******************************/
- (void)preRelease
{
}
/*******************************/
- (void)dealloc
{
    if ([noteList count] > 0) {
 //       NSLog(@"dealloc beam with %ld in measure %d -- %ld", [noteList count], [[noteList objectAtIndex:0] measureNum], self);
        NSEnumerator *enum1 = [noteList objectEnumerator];
        id note;
        while ((note = [enum1 nextObject])) {
            [note setBeam:nil];
            [note setIsBeamed:NO];
            [note setIsFirstNote:NO];
        }
        [noteList removeAllObjects];
        [saveNotes removeAllObjects];
        [subBeams removeAllObjects];
    }
}
/*******************************/
- (float)savey1 { return savey1;}
- (float)savey2 { return savey2;}
- (void)setSavey1:(float)val1 y2:(float)val2{
    savey1 = val1;
    savey2 = val2;
}

@end
