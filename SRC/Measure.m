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
#import "NWNoteWriterNote.h"
#import <stdio.h>

#define BL_OFFSET 2.0
#define BL_VOFFSET 1.0
#define MID_LINE 4
#define BUTTON_HEIGHT (10.0 + 12.0 + BL_VOFFSET)
#define RECT_OFFSET ([theImage pointSize] / 4)
#define LARGE_VALUE 1000.0

//#define DEBUG_NA 


@implementation Measure

@synthesize mInfo;

/***********************************/
- (id)init
{
    self = [super init];
    if (self) {
        noteList = [[NSMutableArray alloc] initWithCapacity:8];
        hidden = NO;
    }
    return self;
}
/***********************************/
- (void)setHidden:(BOOL)yesOrNo
{
    id theImage;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    hidden = yesOrNo;
    while ((theImage = [enumerator nextObject])) {
        if (isATextImage([theImage routineCode])) {
            [theImage setHidden:yesOrNo];
            if (yesOrNo)
                [[(NWText *)theImage text] removeFromSuperview];
            else [[[score pageViewList] objectAtIndex:[theImage onPage]]
                                addSubview:[(NWText *)theImage text]];
        }
    }
}
/***********************************/
- (BOOL)hidden
{
    return hidden;
}
/***********************************/
- (void)setNoteList:(NSMutableArray *)newList
{
    noteList = newList;
}
/***********************************/
- (void)setMInfo:(MeasureInfo *)theInfo
{
    mInfo = theInfo;
}
/***********************************/
- (void)addImage:(id)theImage
{
    [self insertImage:theImage];
    [mInfo adjustMeasureRect:theImage];
}
/***********************************/
- (void)addImage:(id)theImage :(float)beatPos
{
    [theImage setBeatPos:beatPos];
    [theImage setMeasureNum:measureNum];
    [theImage setVoiceNum:voiceNum];
    [theImage countSteps];
    [self insertImage:theImage];
    [mInfo adjustMeasureRect:theImage];
}
/***********************************/
- (void)removeAllClefs
{
    NSEnumerator *enumerator = [noteList reverseObjectEnumerator];
    id note;
    while ((note = [enumerator nextObject])) {
        if (isAMoveableClef([note routineCode]) || isAClef([note routineCode]))
            [noteList removeObject:note];
    }
}
/***********************************/
- (void)removeClefsBefore:(float)bPos
{
    NSEnumerator *enumerator = [noteList reverseObjectEnumerator];
    id note;
	NSMutableArray *imagesToRemove = [NSMutableArray array];
    while ((note = [enumerator nextObject])) {
        if ([note beatPos] < bPos) {
            if (isAMoveableClef([note routineCode]) ||
                isAClef([note routineCode])) [imagesToRemove addObject:note];
        }
    }
	[noteList removeObjectsInArray:imagesToRemove];
}
/***********************************/
- (void)removeClef:(int)wasClef at:(float)startBeat
{
    NSEnumerator *enumerator = [noteList objectEnumerator];
    id note;
    int mClef = wasClef + (MOVETREBLECLEF - TREBLECLEF);
    while ((note = [enumerator nextObject])) {
         if ([note routineCode] == mClef && [note beatPos] == startBeat) {
             [noteList removeObject:note];
             return;
        }
    }
}
/***********************************/
- (void)removeAllRests
{
//   NSEnumerator *enumerator = [noteList reverseObjectEnumerator];
    id note;
	int i = 0;
	while (i < [noteList count]) {
		note = [noteList objectAtIndex:i];
		if (isAnyRest([note routineCode]) || [note routineCode] == MREST) {
			[UNDOER addRemovedImage:note];
			[self removeImage:note];
			i--;
		}
		++i;
	}
}
//		while ((note = [enumerator nextObject])) {
//        if (isAnyRest([note routineCode]) || [note routineCode] == MREST) {
//        }
//    }
// }
/***********************************/
-(BOOL)softRemoveImage:(id)theImage
{
    if (![noteList containsObject:theImage]) return NO;
    [noteList removeObject:theImage];
	if (isAnyNoteOrRest([theImage routineCode])) {
		if ([theImage hasFermata]) [[theImage fermata] removeTextFromView];
	}
	if ([theImage routineCode] == IMPORT_SOUND) [theImage detachSlider];
	if ([theImage routineCode] == IMPORT_BPF || [theImage routineCode] == AS_GFWDTEXT || [theImage routineCode] == AS_LFWDTEXT) [theImage detachButton];
    return YES;
}
/***********************************/
- (void)checkTies:(NWNote *)theImage
{
    if ([theImage startsTie]) {
        [theImage setStartsTie:NO];
        [[theImage tiedTo] setEndsTie:NO];
    }
    if ([theImage endsTie]) {
        [[theImage tiedFrom] setStartsTie:NO];
        [theImage setEndsTie:NO];
    }
}
/***********************************/
- (void)checkGliss:(NWNote *)theImage
{
    if ([theImage startsGliss]) {
        [theImage setStartsGliss:NO];
        [[theImage glissTo] setEndsGliss:NO];
    }
    if ([theImage endsGliss]) {
        [[theImage glissFrom] setStartsGliss:NO];
        [theImage setEndsGliss:NO];
    }
}
/***********************************/
- (void)checkTremoloBeam:(NWNote *)theImage
{
    if ([theImage startsTremoloBeam]) {
        [theImage setStartsTremoloBeam:NO];
        [[theImage tremoloBeamTo] setEndsTremoloBeam:NO];
    }
    if ([theImage endsTremoloBeam]) {
        [[theImage tremoloBeamFrom] setStartsTremoloBeam:NO];
        [theImage setEndsTremoloBeam:NO];
    }
}

/***********************************/
- (BOOL)didRemoveImage:(id)image from:(NSMutableArray *)nList
{
    if (![nList containsObject:image]) return NO;
    [nList removeObject:image];
	if (isAnyNoteOrRest([image routineCode])) {
		if ([image hasFermata]) [[image fermata] removeTextFromView];
	}
	if ([image routineCode] == IMPORT_SOUND) [image detachSlider];
	if ([image routineCode] == IMPORT_BPF || [image routineCode] == AS_GFWDTEXT || [image routineCode] == AS_LFWDTEXT) [image detachButton];	
    return YES;
}
/***********************************/
- (BOOL)reversibleRemoveImage:(id)theImage
{
    BOOL removed = NO;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NSEnumerator *enum2;
    id theBeam, note, image, theSlur;
    if ([self didRemoveImage:theImage from:noteList]) removed = YES;
    else {
        while ((image = [enum1 nextObject])) {
            if (isAChord([image routineCode])){
                if ([self didRemoveImage:theImage from:[image noteList]]) {
//                    [(NWNote *)theImage setChord:nil]; // note is no longer part of the chord
                    [image recalcChord];
                    if ([[image noteList] count] == 0) {
                        [noteList removeObject:image];
                    }
                    removed = YES;
                    break;
                }
            }
        }
    }
    if (isAnyNoteOrRest([theImage routineCode])) {
        if ([theImage isBeamed] && [theImage beam]) {
            if ([theImage chord] && ![[[theImage chord] noteList] count]) {
                 theBeam = [theImage beam];
                [[theImage beam] removeImageFromBeam:[theImage chord]];
                [[theImage chord] setIsBeamed:NO];
                [[theImage chord] setBeam:nil];
                [[theImage chord] setWasInBeam:theBeam];
                [theImage setWasInBeam:theBeam];
            }
            else {
                theBeam = [theImage beam];
                [[theImage beam] removeImageFromBeam:theImage];
                [theImage setIsBeamed:NO];
                [theImage setBeam:nil];
                [theImage setWasInBeam:theBeam];
            }
        }
#ifdef SMART_SLUR
		else if (isAnyNote([theImage routineCode])) {
			if ([theImage slurObject] && [theImage hasSlur]) {
				theSlur = [theImage slurObject];
				[theImage setWasInSlur:theSlur];
				[theSlur removeNoteFromSlur:theImage];
			}
		}
#endif
    }
    if (isAChord([theImage routineCode])){
        enum2 = [[theImage noteList] objectEnumerator];
        while ((note = [enum2 nextObject])) {
            [self checkTies:note];
            [self checkGliss:note];
        }
		[self checkTremoloBeam:theImage];
    }
    else if (isAnyNote([theImage routineCode])) {
        [self checkTies:theImage];
        [self checkGliss:theImage];
		[self checkTremoloBeam:theImage];
    }
    [score checkUnderscores:theImage];
    if (isATextImage([theImage routineCode])) {
        [score removeFromTextList:theImage];
        [[(NWText *)theImage text] removeFromSuperview];
    }
	if ([theImage routineCode] == AS_GFWDTEXT || [theImage routineCode] == AS_LFWDTEXT) {
		[theImage detachButton];
	}
	if ([theImage routineCode] == IMPORT_BPF) {
		[score removeFromBPFList:theImage];
		[theImage detachButton];
	}
#ifdef SMART_SLUR
	if ([theImage routineCode] == SMARTSLUR) {
		[theImage removeSlur];  // remove all notes from the slur...
		[score removeSlurFromScore:theImage];
	}
#endif
    if ([theImage routineCode] == LYRICS) {
        [score removeFromLyricList:theImage];
    }
    if (isAnArticulation([theImage routineCode])) {
        [[theImage noteAssoc] removeArticulation];
    }
	if ([theImage isSplitGraphic]) [score removeFromSplitGraphicList:theImage];
    return removed;
}
/***********************************/
// before any image is removed it should be retained in case it needs to be reinstated
- (void)removeTSAt:(float)bPos;
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        if ([image beatPos] > bPos) return;
        if ([image routineCode] == TIMESIG && [image beatPos] == bPos) {
            [noteList removeObject:image];
            return;
        }
    }
}
/***********************************/
- (void)removeImageAndFree:(id)theImage
{
    [self removeImage:theImage];
}
/***********************************/
- (void)removeTimeSigLike:(id)tSModel
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == TIMESIG) {
            if ([image num] == [tSModel num] && 
                [image timeSigType] == [tSModel timeSigType]) {
                [noteList removeObject:image];
                return;
            }
        }
    }
}
/***********************************/
- (BOOL)removeImageInTransfer:(id)theImage
{
    BOOL removed = NO;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id image;
    if ([self didRemoveImage:theImage from:noteList]) removed = YES;
    else {
        while ((image = [enum1 nextObject])) {
            if (isAChord([image routineCode])){
                if ([self didRemoveImage:theImage from:[image noteList]]){	
                    [image recalcChord];
                    if ([[image noteList] count] == 0) {
                        [noteList removeObject:image];
                    }
                    removed = YES;
                    break;
                }
            }
        }	
    }
	return removed;
}
/***********************************/
- (BOOL)removeImage:(id)theImage
{
    BOOL removed = NO;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id image;
    if ([self didRemoveImage:theImage from:noteList]) removed = YES;
    else {
        while ((image = [enum1 nextObject])) {
            if (isAChord([image routineCode])){
                if ([self didRemoveImage:theImage from:[image noteList]]){	
                    [image recalcChord];
                    if ([[image noteList] count] == 0) {
                        [noteList removeObject:image];
                    }
                    removed = YES;
                    break;
                }
            }
        }	
    }
    if (isAnyNoteOrRest([theImage routineCode])) {
        if([theImage beam]) [[theImage beam] removeImageFromBeam:theImage];
        if([theImage tupletImage]) [[theImage tupletImage]
                        removeImageFromTuplet:theImage];
		if([theImage tupletImage2]) [[theImage tupletImage2]
									removeImageFromTuplet:theImage];
   }
    if (isAnyNote([theImage routineCode])) {
        if ([theImage startsTie]) {
            [[theImage tiedTo] setTiedFrom:nil];
            [[theImage tiedTo] setEndsTie:NO];
        }
        if ([theImage endsTie]) {
            [[theImage tiedFrom] setTiedTo:nil];
            [[theImage tiedFrom] setStartsTie:NO];
            [[theImage tiedFrom] setIsFirstNote:NO];
        }
        [score checkUnderscores:theImage];
    }
    if (isATextImage([theImage routineCode])) {
        [score removeFromTextList:theImage];
        [[(NWText *)theImage text] removeFromSuperview];
    }
	if ([theImage routineCode] == IMPORT_BPF) {
        [score removeFromBPFList:theImage];
	}
#ifdef SMART_SLUR
	if ([theImage routineCode] == SMARTSLUR) {
		[theImage removeSlur];  // remove all notes from the slur...
		[score removeSlurFromScore:theImage];
	}
#endif
    if ([theImage routineCode] == LYRICS) {
        [score removeFromLyricList:theImage];
    }
    return removed;
}
/***********************************/
- (BOOL)removeNoteExceptBeam:(id)theImage
{
    BOOL removed = NO;
    id image;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    if ([self didRemoveImage:theImage from:noteList]) removed = YES;
    else {
        while ((image = [enum1 nextObject])) {
            if (isAChord([image routineCode])){
                if ([self didRemoveImage:theImage from:[image noteList]]) {	
                    [image recalcChord];
                    removed = YES;
                    break;
                }
            }	
        }
    }
    return removed;
}
/***********************************/
- (id)addRest:(id)theImage
{
    [self insertImage:theImage];
    return theImage;
}
/***********************************/
- (id)addNote:(id)theImage
{
    [self removeRests:theImage];
    [self insertImage:theImage];
    [mInfo adjustMeasureRect:theImage];
    return theImage;
}
/***********************************/
- (void)reinstateChord:(id)image
{
    NSInteger where;
    where = [noteList indexOfObject:image];
    if (where == NSNotFound) [self addNote:image];
    if (![image isBeamed]) [image recalcChord];
    else [image checkDirection]; // will not flip already fixed chord
}
/***********************************/
- (void)addAnyImageIfAbsent:(id)image
{
    BOOL alreadyHere = NO;
    NSInteger where = [noteList indexOfObject:image];
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id anImage;
    if (where != NSNotFound) alreadyHere = YES;
    else {
        while ((anImage = [enum1 nextObject])) {
            if (isAChord([anImage routineCode])) {
                where = [[anImage noteList] indexOfObject:image];
                if (where != NSNotFound) {
                    alreadyHere = YES;
                    break;
                }
            }
        }
    }
    if (!alreadyHere) [self addAnyImage:image];
}
/***********************************/
- (void)addAnyImage:(id)image
{
    if (isAChord([image routineCode])) [self addNote:image];
    else if (isAnyGraceNote([image routineCode]))
        [self insertGraceNoteOrChord:image];
    else if (isAnyNote([image routineCode]))
        [self addNoteOrChord:image update:NO];
    else if (isARest([image routineCode])) [self addRest:image];
    else [self addImage:image];
}
/***********************************/
- (id)addNoteOrChord:(id)theImage update:(BOOL)doUpdate
{
    id newImage;
    id prevImage = nil;
    NSInteger index;
    if (!isANathanNote([theImage routineCode]))
        prevImage = [self checkForChord:[theImage beatPos]];
    if (prevImage == nil) return [self addNote:theImage];
    else if ([prevImage routineCode] == CHORD){
        [[score documentView] setNeedsDisplayInRect:[prevImage getEraseRect]];
        if ([prevImage isBeamed]) {
            [[prevImage beam] undrawBeamGroup];            
        }
        [theImage setDataFromChord:prevImage];
        [prevImage addNoteToChord:theImage];
        [prevImage calcMainNote];
        [prevImage calcShifts];
        [theImage setChord:prevImage];
        [prevImage getExtendedEraseRect];
       if ([theImage articulation]) {
            [prevImage addArticulationImage:[theImage articulation]];
            [theImage removeArticulation];
        }
       [mInfo adjustMeasureRect:prevImage];
        if ([prevImage isBeamed]) [[prevImage beam] redrawBeam];
        else [score imageToCache:prevImage];
        return prevImage;
    }
    else {
        [[score documentView] setNeedsDisplayInRect:[prevImage getEraseRect]];
        if ([prevImage isBeamed]) {
            [[prevImage beam] undrawBeamGroup];       
        }
		newImage = [[NWChord alloc] init];
        [newImage setRoutineCode:CHORD];
        [newImage copyDataFromImage:prevImage];
        index = [noteList indexOfObject:prevImage];
        if (index != NSNotFound) {
            [noteList replaceObjectAtIndex:index withObject:newImage];
        }
        [theImage setDataFromChord:newImage];
        [newImage addNoteToChord:theImage];
		
		
        [newImage setImageID:[score nextID]];
        [newImage calcMainNote];	
        [newImage calcShifts];
        [theImage setChord:newImage];
        [prevImage setChord:newImage];
        if ([theImage articulation]) {
            [newImage addArticulationImage:[theImage articulation]];
            [theImage removeArticulation];
        }
        [mInfo adjustMeasureRect:newImage];
        if ([newImage isBeamed] && [newImage beam]) {
            [[newImage beam] replaceNote:prevImage with:newImage];
            [[newImage beam] redrawBeam];
        }
        else [score imageToCache:newImage];
        if ([newImage tupletImage]) {
            [[newImage tupletImage] replaceNote:prevImage with:newImage];
        }
		if ([newImage tupletImage2]) {
            [[newImage tupletImage2] replaceNote:prevImage with:newImage];
        }
		[newImage getExtendedEraseRect];
        return newImage;
    }
}
/***********************************/
- (id)insertGraceNoteOrChord:(id)theImage
{
    id newImage;
    id prevImage = nil;
    NSInteger index;
    if (!isANathanGraceNote([theImage routineCode]))
        prevImage = [self checkForGraceChord:[theImage beatPos]];
    if (prevImage == nil) {
        [self addImage:theImage];
        return theImage;
    }
    else if ([prevImage routineCode] == GRACECHORD){
        [theImage setDataFromChord:prevImage];
        [prevImage addNoteToChord:theImage];
        [prevImage calcMainNote];
        [prevImage calcShifts];
        [theImage setChord:prevImage];
        if ([theImage articulation]) {
            [prevImage addArticulationImage:[theImage articulation]];
            [theImage removeArticulation];
        }
        [mInfo adjustMeasureRect:prevImage];
        return prevImage;
    }
    else {
        newImage = [[NWGraceChord alloc] init];
        [newImage setRoutineCode:GRACECHORD];
        [newImage copyDataFromImage:prevImage];	
        index = [noteList indexOfObject:prevImage];
        if (index != NSNotFound) {
            [noteList replaceObjectAtIndex:index withObject:newImage];
        }
        [theImage setDataFromChord:newImage];
        [newImage addNoteToChord:theImage];
        [newImage setImageID:[score nextID]];
        [newImage calcMainNote];	
        [newImage calcShifts];
        [theImage setChord:newImage];
        [prevImage setChord:newImage];
        if ([theImage articulation]) {
            [newImage addArticulationImage:[theImage articulation]];
            [theImage removeArticulation];
        }
        [mInfo adjustMeasureRect:newImage];
        if ([newImage isBeamed] && [newImage beam]) {
            [[newImage beam] replaceNote:prevImage with:newImage];
        }
        if ([newImage tupletImage]) {
            [[newImage tupletImage] replaceNote:prevImage with:newImage];
        }
        if ([newImage tupletImage2]) {
            [[newImage tupletImage2] replaceNote:prevImage with:newImage];
        }
        return newImage;
    }
    return theImage;
}
/***********************************/
- (id)checkForGraceChord:(float)bPos
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        if (bPos == [image beatPos] &&
            isAGraceNote([image routineCode])) {
            return image;
        }
    }
    return nil;
}
/***********************************/
- (id)addGraceNoteOrChord:(id)theImage :(id)prevImage
{
    id newImage;
    if (prevImage){
        [theImage setDataFromChord:prevImage];
        [prevImage addNoteToChord:theImage];
        [prevImage calcMainNote];
        [prevImage calcShifts];
        [theImage setChord:prevImage];
        if ([theImage articulation]) {
            [prevImage addArticulationImage:[theImage articulation]];
            [theImage removeArticulation];
        }
        [mInfo adjustMeasureRect:prevImage];
        return prevImage;
    }
    else {
        newImage = [[NWGraceChord alloc] init];
        [newImage setRoutineCode:GRACECHORD];
        [newImage copyDataFromImage:theImage];	
        [self insertImage:newImage];
        [newImage setImageID:[score nextID]];
        [newImage calcMainNote];	
        [newImage calcShifts];
        [theImage setChord:newImage];
        if ([theImage articulation]) {
            [newImage addArticulationImage:[theImage articulation]];
            [theImage removeArticulation];
        }
        [mInfo adjustMeasureRect:newImage];
        return newImage;
    }
}
/***********************************/
- (id)buildNewChord:(id)theImage :(id)prevImage
{
    id newImage;
    if (prevImage){
        [theImage setDataFromChord:prevImage];
        [prevImage addNoteToChord:theImage];
        [prevImage calcMainNote];
        [prevImage calcShifts];
        [theImage setChord:prevImage];
        if ([theImage articulation]) {
            [prevImage addArticulationImage:[theImage articulation]];
            [theImage removeArticulation];
        }
        [mInfo adjustMeasureRect:prevImage];
        return prevImage;
    }
    else {
        newImage = [[NWChord alloc] init];
        [newImage setRoutineCode:CHORD];
        [newImage copyDataFromImage:theImage];	
        [self insertImage:newImage];
        [newImage setImageID:[score nextID]];
        [newImage calcMainNote];	
        [newImage calcShifts];
        [theImage setChord:newImage];
        if ([theImage articulation]) {
            [newImage addArticulationImage:[theImage articulation]];
            [theImage removeArticulation];
        }
        [mInfo adjustMeasureRect:newImage];
        return newImage;
    }
}
/***********************************/
- (id)addToChord:(id)theImage :(id)prevChord
{
    [theImage setDataFromChord:prevChord];	
    [prevChord addNoteToChord:theImage];
    [prevChord calcMainNote];
    [prevChord calcShifts];
    [theImage setChord:prevChord];
    [mInfo adjustMeasureRect:prevChord];
    return prevChord;
}
/***********************************/
- (id)buildChord:(id)theImage :(id)prevNote
{
    id newImage;
    NSInteger index;
    if (isAGraceNote([prevNote routineCode])) {
        newImage = [[NWGraceChord alloc] init];
        [newImage setRoutineCode:CHORD];
    }
    else {
        newImage = [[NWChord alloc] init];
        [newImage setRoutineCode:CHORD];
    }
    [newImage copyDataFromImage:prevNote];	
    index = [noteList indexOfObject:prevNote];
    if (index != NSNotFound) {
        [noteList replaceObjectAtIndex:index withObject:newImage];
    }
    [theImage setDataFromChord:newImage];
    [newImage addNoteToChord:theImage];
    [newImage calcMainNote];	
    [newImage calcShifts];
    [newImage setImageID:[score nextID]];
    [theImage setChord:newImage];
    [prevNote setChord:newImage];
    [mInfo adjustMeasureRect:newImage];
    return newImage;
}
/***********************************/
- (void)moveImageInMeasure:(id)theImage
{
    if ([self softRemoveImage:theImage]) {
        [self insertImage:theImage];
 //       [theImage release];		// decrement after adding
    }
}
/***********************************/
- (void)adjustGracePos:(id)image
{
    if ([noteList containsObject:image]) {
        [noteList removeObject:image];
        [self insertImage:image];
    }
}
/***********************************/
- (void)insertImage:(id)theImage	/*  SORT NOTES BY BEAT POSITION */
{	
    int count = 0;
    id image;
	float endPos;
    NSRect bounds;
	MSpine *spine;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    if (isANoteOrRestOrLyric([theImage routineCode])) {
        spine = [score spineFromMeasure:[theImage measureNum]];
        [spine createBeatPoint:[theImage beatPos]];
        if (isANoteOrRest([theImage routineCode])) {
            endPos = [theImage beatPos] + [mInfo beatsFromDuration:[theImage noteDuration]];
            if (endPos < [mInfo numBeats]) {
                [spine createBeatPoint:endPos];
            }            
        }
    }
    if ([noteList indexOfObject:theImage] == NSNotFound) {
        if (isALyric([theImage routineCode])) [self removePreviousLyric:theImage];
        while ((image = [enum1 nextObject])) {
            if ([image beatPos] >= [theImage beatPos]) {
                [noteList insertObject:theImage atIndex:count];
                bounds = [theImage getExtendedEraseRect];
                 return;
            }
            count++;
        }
        [noteList addObject:theImage];
        bounds = [theImage getExtendedEraseRect];
    }
}
/***********************************/
- (void)removePreviousLyric:(id)newImage
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NSMutableArray *imagesToRemove = [NSMutableArray array];
    id oldImage;
    while ((oldImage = [enum1 nextObject])) {
        if ([oldImage beatPos] > [newImage beatPos]) return;
        else if (isALyric([oldImage routineCode])) {
            if (([oldImage verse] == [newImage verse]) &&
                [oldImage beatPos] == [newImage beatPos]){
                [[score documentView] setNeedsDisplayInRect:[oldImage getEraseRect]];
                [imagesToRemove addObject:oldImage];
                break;
            }
        }
    }
    [noteList removeObjectsInArray:imagesToRemove];
}

/***********************************/
- (void)removeRests:(id)theImage
{
    float bPos = [theImage beatPos];
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
	NSMutableArray *imagesToRemove = [NSMutableArray array];
    while ((note = [enumerator nextObject])) {
        if (bPos == [note beatPos] && isARest([note routineCode])) {
            [[score documentView] setNeedsDisplayInRect:[note getEraseRect]];
			[imagesToRemove addObject:note];
        }
    }
	[noteList removeObjectsInArray:imagesToRemove];

}
/***********************************/  /** DOES NOT HANDLE GRACE NOTES **/
- (id)checkForChord:(float)bPos
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bPos == [note beatPos] &&
            isANote([note routineCode])) {
            return note;
        }
    }
    return nil;
}
/***********************************/
- (id)checkForSameBeatPos:(float)bPos
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bPos == [note beatPos] &&
            isAnyNoteOrRest([note routineCode])) {
            return note;
        }
    }
    return nil;
}
/***********************************/
- (void)resetImages
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((note = [enumerator nextObject])) {
            [note adjustToStaff];
            [note adjustToSpine];
            [mInfo adjustMeasureRect:note];
        }
    }
    [mInfo adjustKeySig];

}
/***********************************/
- (void)adjustImagesToStaffOnly
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((note = [enumerator nextObject])) {
            [note adjustToStaffWithoutSlurs]; // modified from adjustToStaff
            [mInfo adjustMeasureRect:note];
        }
    }
    [mInfo adjustKeySig];
}
/***********************************/
- (void)adjustImagesToStaff
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((note = [enumerator nextObject])) {
            [note adjustToStaff];
            [note adjustToSpine];
            [mInfo adjustMeasureRect:note];
        }
    }
    [mInfo adjustKeySig];
}
/***********************************/
- (void)adjustSplitCresc
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((note = [enumerator nextObject])) {
            if ([note isSplitCresc]) [note adjustToSpine];
			else if ([note isSplitTrill]) [note adjustToSpine];
			else if ([note isSplitLine]) [note adjustToSpine];
			else if ([note isSplitOctava]) [note adjustToSpine];
			else if ([note isSplitPedal]) [note adjustToSpine];
       }
    }
}
/***********************************/
- (void)adjustBPFEnding:(int)mNum
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((note = [enumerator nextObject])) {
            if ([note routineCode] == IMPORT_BPF) {
				if ([note measureNum2] == mNum) {
					[note setX2FromBeatPos];
				}
			}
        }
    }
}
/***********************************/
- (void)setToStaff:(NWStaff *)theStaff
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
        while ((note = [enumerator nextObject])) {
        [note setStaffAssoc:theStaff];
    }
}
/***********************************/
- (void)changeImages:(NWStaff *)staff to:(float)pSize
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((note = [enumerator nextObject])) {
            if ([note staffAssoc] == staff) {
                if (!(isTextOrLyric([note routineCode]) ||
                      isAGraceNote([note routineCode]))) {
                    [note setPointSize:pSize];
                    [note adjust];
                }
            }
        }
    }
}
/***********************************/
- (void)changeImages:(NWStaff *)staff by:(float)mult
{
    id note;
	float pSize = 24.0;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((note = [enumerator nextObject])) {
            if ([note staffAssoc] == staff) {
                if (!(isTextOrLyric([note routineCode]))) {
					pSize = [(NWImage *)note pointSize] * mult;
                    [note setPointSize:pSize];
                    [note adjust];
                }
            }
        }
    }
}
/***********************************/
- (void)adjustImagesToSpine
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    MSpine *wSpine;
    if (!hidden) {
        wSpine = [score spineFromMeasure:measureNum];
        while ((note = [enumerator nextObject])) {
           [note adjustToSpine];
        }
    }
    [mInfo adjustKeySig];
}
/***********************************/
- (id)nextNoteAfter:(float)bCounter
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bCounter < [note beatPos] && isANoteOrNathan([note routineCode]))
            return note;
    }
    return nil;
}
/***********************************/
- (id)nextNoteOrRestAfter:(float)bCounter
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bCounter < [note beatPos] && isAnyNoteOrRest([note routineCode]))
            return note;
    }
    return nil;
}

/***********************************/
- (id)nextUntiedNoteAfter:(float)bCounter
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bCounter < [note beatPos] && isANoteOrNathan([note routineCode]) && ![note tiedFrom])
            return note;
    }
    return nil;
}
/***********************************/
- (id)nextNoteOnOrAfter:(float)bCounter
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bCounter <= [note beatPos] &&
            isANoteOrNathan([note routineCode]))
            return note;
    }
    return nil;
}
/*********************************/
/* this has been altered to find any Note that is currently held past bPos */
/*********************************/
- (id)nextNoteEndingAfter:(float)bPos :(float)bMult onStaff:(NWStaff *)staff
{
    id note;
    
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (isANoteOrRest([note routineCode]) &&
            [note staffAssoc] == staff) {
            if (durRound(bPos) < durRound([note beatPos] + ([note noteDuration] / bMult)))
                return note;
        }
    }
    return nil;
}
/*********************************/
- (id)noteBefore:(float)bPos
{
    id note;
    NSEnumerator *enumerator = [noteList reverseObjectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (isANoteOrNathan([note routineCode])) {
            if ([note beatPos] < bPos) return note;
        }
    }
    return nil;
}
/*********************************/
- (id)lastNoteInMeasure
{
    id note;
    NSEnumerator *enumerator = [noteList reverseObjectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (isANoteOrNathan([note routineCode])) {
            return note;
        }
    }
    return nil;
}
/*********************************/
- (id)firstUntiedNoteInMeasure
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (isANoteOrNathan([note routineCode]) && ![note tiedFrom])
            return note;
    }
    return nil;
}

/*********************************/
- (id)firstNoteInMeasure
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (isANoteOrNathan([note routineCode]))
            return note;
    }
    return nil;
}
/***********************************/
- (float)nextBeatPositionAfter:(float)bCounter
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bCounter < [note beatPos] &&
            isANoteOrNathan([note routineCode]))
            return [note beatPos];
    }
    return NO_BEAT_POS;
}
/***********************************/
- (float)firstBeatInMeasure
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (isANoteOrNathan([note routineCode]))
            return [note beatPos];
    }
    return NO_BEAT_POS;
}
/***********************************/
- (id)searchForNote:(float)bCounter
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bCounter == [note beatPos] && isAnyNote([note routineCode]))
            return note;
    }
    return nil;
}
/***********************************/
- (NSMutableArray *)noteList
{
    return noteList;
}
/***********************************/
- (void)setMeasureNum:(int)num
{
    measureNum = num;
}
/***********************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/***********************************/
- (void)setVoiceNum:(int)num
{
    voiceNum = num;
}
/***********************************/
- (void)drawSymbolText:(id)pView
{
    id image;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
         while ((image = [enumerator nextObject])) {
            if (isAnyNoteOrRest([image routineCode])) {
                if ([image fermata] && [image hasFermata]) {
                    [[image fermata] printFermataText:pView];
                }
            }
        }
    }
}
/***********************************/
extern NSRect updateRect;
- (void)drawMeasure
{
    id image;
    NSEnumerator *enumerator = [noteList objectEnumerator];
	NSRect mRect = [mInfo measureRect];
    if (!hidden) {
		if (NSIntersectsRect(mRect, updateRect)) {
            while ((image = [enumerator nextObject])) {
				if (isADrawOrImportGraphic([image routineCode])) {
					[image drawImage];
				}
                else  if ([image routineCode] != TEXT) {
                     [image drawImage];
                }
			}
		}
		else {
			[self drawGraphicsAndTextOnly];
		}
	}
    //KAH Added this to draw duration bars
    
    if ([self measureNum] > 0) {
        [score drawDurationBarsCrossing:measureNum];
    }

}
/***********************************/
- (void)drawGraphicsAndTextOnly
{
    id image;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((image = [enumerator nextObject])) {
            if (isAGraphic([image routineCode])) [image drawImage];
            if (isATextImage([image routineCode])) {
				if ([image routineCode] != TEXT) [image drawImage]; // OTHER THAN TITLE TEXT...
			}
        }
    }
}	
/***********************************/
- (void)drawGraphics
{
    id image;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((image = [enumerator nextObject])) {
            if (isAGraphic([image routineCode])) [image drawImage];
        }
    }
}	
/***********************************/
- (int)checkAccidental:(id)note
{
    float nBPos = [note beatPos];
    int nAcc = [note accidental];
    int nSteps = [note totalSteps];
    NWStaff *staff = [note staffAssoc];
    float bDif = LARGE_VALUE;
    int acc = NOACC;
    BOOL tieException = NO;
    float bPos;
    NSMutableArray *chordNotes;
    id image, cImage;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NSEnumerator *enum2;
#ifdef NA_VERSION_2
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            bPos = [image beatPos];
            if ([image routineCode] == CHORD){
                chordNotes = [image noteList];
                enum2 = [chordNotes objectEnumerator];
                while ((cImage = [enum2 nextObject])) {
                    if (([cImage totalSteps] == nSteps) &&
                        (bPos < nBPos) &&
                        ([cImage staffAssoc] == staff)){
                        if (bDif > nBPos - bPos) {
                            bDif = nBPos - bPos;
                            acc = [cImage accidental];
                            tieException = ([self checkTiedFrom:cImage] ? YES : NO);
                        }
                    }
                }
            }
            else {
                if (([image totalSteps] == nSteps) &&
                    (bPos < nBPos) &&
                    ([image staffAssoc] == staff)){
                    if (bDif > nBPos - bPos) {
                        bDif = nBPos - bPos;
                        acc = [image accidental];
                        tieException = ([self checkTiedFrom:image] ? YES : NO);
                    }
                }
            }
        }
    }
    if (acc == NOACC) return NONE;
    else if (acc != nAcc) return YES;
    else if (tieException) return TIE_EXCEPTION;
    else return NO;
#else
    if ([CONTROLLER accidentalRule] == CLASSIC_ACC_RULE) {
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode])) {
                bPos = [image beatPos];
                if ([image routineCode] == CHORD){
                    chordNotes = [image noteList];
                    enum2 = [chordNotes objectEnumerator];
                    while ((cImage = [enum2 nextObject])) {
                        if (([cImage totalSteps] == nSteps) &&
                            (bPos < nBPos) &&
                            ([cImage staffAssoc] == staff)){
                            if (bDif > nBPos - bPos) {
                                bDif = nBPos - bPos;
                                acc = [cImage accidental];
                                tieException = ([self checkTiedFrom:cImage] ? YES : NO);
                            }
                        }
                    }
                }
                else {
                    if (([image totalSteps] == nSteps) &&
                        (bPos < nBPos) &&
                        ([image staffAssoc] == staff)){
                        if (bDif > nBPos - bPos) {
                            bDif = nBPos - bPos;
                            acc = [image accidental];
                            tieException = ([self checkTiedFrom:image] ? YES : NO);
                        }
                    }
                }
            }
        }
        if (acc == NOACC) return NONE;
        else if (acc != nAcc) return YES;
        else if (tieException) return TIE_EXCEPTION;
        else return NO;
    }
    else if ([CONTROLLER accidentalRule] == SINGLE_NOTE_ACC_RULE) {
        if (nAcc == NOACC || nAcc == NATURAL) return NO;
        else return YES;
    }
    else if ([CONTROLLER accidentalRule] == SINGLE_NOTE_NAT_ACC_RULE) {
        return YES;
    }
    else if ([CONTROLLER accidentalRule] == REPEAT_NOTE_ACC_RULE) {
        return YES;
    }
    return YES;
#endif
}
/***********************************/
- (BOOL) checkTiedFrom:(NWNote *)image
{
    id firstNote = image;
    id saveNote = image;
    if (![image tiedFrom]) return NO;
    else {
        while (image != nil) {
            firstNote = image;
            image = [image tiedFrom];
        }
    }
    if ([saveNote measureNum] != [firstNote measureNum]) return YES;
    else return NO;
}
/***********************************/
- (void)changeMNumTo:(int) newNum
{
    id image;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    measureNum = newNum;
    while ((image = [enumerator nextObject])) {
		if (isAGraphic([image routineCode])) {
			[image setMeasureNum2:newNum + [image measureNum2] - [image measureNum]];
			[image setMeasureNum:newNum];
		}
		else if (isASlur([image routineCode]) || [image routineCode] == SMARTSLUR) {
			[image setMeasureNum3:newNum + [image measureNum3] - [image measureNum]];
			[image setMeasureNum2:newNum + [image measureNum2] - [image measureNum]];
			[image setMeasureNum:newNum];
			
		}
        else [image setMeasureNum:newNum];
    }
}
/***********************************/
- (void)writeNWMeasure:(NSMutableData *)outStream
{
    id image;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    if (!hidden) {
        while ((image = [enumerator nextObject])) {
            [image writeNWImage:outStream];
        }
    }
}
/******************************/
- (void)linkObjects:(ScoreView *)theScore :(MeasureInfo *)theMInfo
{
    id image;
    NSEnumerator *enumerator = [noteList objectEnumerator];
	
#ifdef DEBUG_NA
    NSLog(@"linkObjects %d %d\n", measureNum, voiceNum);
#endif	
    score = theScore;
    mInfo = theMInfo;

		while ((image = [enumerator nextObject])) {	
		[image linkObjects:theScore];	
	}
}						
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
   NSInteger i;
    id image;
	if ([CONTROLLER importFromIPad] == YES) {
		measureNum = [aDecoder decodeIntForKey:@"measureNum"];
		voiceNum = [aDecoder decodeIntForKey:@"voiceNum"];
		hidden = [aDecoder decodeBoolForKey:@"hidden"];
	    noteList = [aDecoder decodeObjectForKey:@"noteList"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"iic",&measureNum,&voiceNum,&hidden];	
		noteList = [aDecoder decodeObject];
	}
	i = [noteList count] - 1;
	while (i >= 0) {
		image = [noteList objectAtIndex:i];
 		if (![image isKindOfClass:[NWImage class]])
			[noteList removeObjectAtIndex:i];
		else if ([(NWImage *)image pointSize] <= 1.0)
			[noteList removeObjectAtIndex:i];
		else if (!([image x1] < 50000.0 && [image x1] > -50000.0))
			[noteList removeObjectAtIndex:i];
        else if ([image routineCode] == CHORD) {
            if ([[image noteList] count] == 0) {
                NSLog(@"remove a chord with no notes");
                [noteList removeObjectAtIndex:i];
            }
        }
		else {
			if ([image measureNum] != measureNum) {
				[image setMeasureNum:measureNum];
			}
			if ([image voiceNum] != voiceNum) {
				[image setVoiceNum:voiceNum];
			}
		}
		i--;
	}
    score = nil;
    mInfo = nil;
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:measureNum forKey:@"measureNum"];
		[aCoder encodeInt:voiceNum forKey:@"voiceNum"];
		[aCoder encodeBool:hidden forKey:@"hidden"];
		[aCoder encodeObject:noteList forKey:@"noteList"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"iic",&measureNum,&voiceNum,&hidden];
	    [aCoder encodeObject:noteList];	
	}
}
/******************************/
- (int)measureNum
{
    return measureNum;
}
/******************************/
- (void)clearConnections:(id)image
{
    if (image) {
		if (isAnyNote([image routineCode])) {
			if ([image tiedTo]) {
                [[image tiedTo] setTiedFrom:nil];
				[[image tiedTo] setEndsTie:NO];
				[image setTiedTo:nil];
				[image setStartsTie:NO];
            }
            if ([image tiedFrom]) {
                [[image tiedFrom] setTiedTo:nil];
				[[image tiedFrom] setStartsTie:NO];
				[image setTiedFrom:nil];
				[image setEndsTie:NO];
            }

			if ([image glissTo] ) {
				[[image glissTo] setGlissFrom:nil];
				[[image glissTo] setEndsGliss:NO];
				[image setGlissTo:nil];
				[image setStartsGliss:NO];
			}
			if ([image glissFrom]) {
				[[image glissFrom] setGlissTo:nil];
				[[image glissFrom] setStartsGliss:NO];
				[image setGlissFrom:nil];
				[image setStartsGliss:NO];
			}
			if ([image tremoloBeamTo]) {
				[[image tremoloBeamTo] setTremoloBeamFrom:nil];
				[[image tremoloBeamTo] setEndsTremoloBeam:NO];
				[image setTremoloBeamTo:nil];
				[image setStartsTremoloBeam:NO];
			}
			if ([image tremoloBeamFrom]) {
				[[image tremoloBeamFrom] setTremoloBeamTo:nil];
				[[image tremoloBeamFrom] setStartsTremoloBeam:NO];
				[image setTremoloBeamFrom:nil];
				[image setStartsTremoloBeam:NO];
			}
#ifdef SMART_SLUR
			if ([image slurObject] && [image hasSlur]) {
				[[image slurObject] removeNoteFromSlurNoRecalc:image];
			
			}
#endif
        }
        NWTuplet *t = [image tupletImage];
        if (t  && [[t class] isKindOfClass:[NWTuplet class]]) {
            [t preRelease];
        }
        t = [image tupletImage2];
        if (t && [[t class] isKindOfClass:[NWTuplet class]]) {
            [t preRelease];
        }
	}
}	
/******************************/
- (id)findLyricAt:(float)bPos :(int)vNum
{
    id image;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image beatPos] > bPos) return nil;
        if (isALyric([image routineCode])) {
            if ([image beatPos] == bPos && [image verse] == vNum)
                return image;
        }
    }
    return nil;
}
/******************************/
- (id)findNoteAt:(float)bPos
{
    id image;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image beatPos] > bPos) return nil;
        if (isAnyNote([image routineCode])) {
            if ([image beatPos] == bPos) return image;
        }
    }
    return nil;
}
/******************************/
#define BEAM_X_OFF (pSize *.24)
#define BEAM_MIN_HEIGHT (pSize * .667)
/******************************/
- (float)checkNWBeamClip:(NWNoteWriterNote *)note
{
    id image;
	float newY;
	float pSize;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
		if ([image routineCode] == NW_MULTBEAM) {
			pSize = [(NWImage *)image pointSize];
			if ([image x1] - BEAM_X_OFF <= [note x1] && [image x2] + BEAM_X_OFF >= [note x1]) {
				pSize = [(NWImage *)image pointSize];
				newY = [self calcIntersection:[image x1] :[image x2] :[image y1] :[image y2] :[note x1]];
				if (fabsf (newY - [note y2]) < BEAM_MIN_HEIGHT) {
					return newY;
				}
			}
		}
		else if ([image routineCode] == NW_BEAMU) {
			pSize = [(NWImage *)image pointSize];
			if ([image x1] - BEAM_X_OFF <= [note x1] && [image x2] + BEAM_X_OFF  >= [note x1]) {
				newY = [self calcIntersection:[image x1] :[image x2] :[image y1] :[image y2] :[note x1]];
				if (fabsf (newY - [note y2]) < BEAM_MIN_HEIGHT) {
					return newY;
				}
			}
		}
	}
	return 0.0;
}
/******************************/
- (void)checkNWNoteClip:(id)beam
{
	float pSize = [(NWImage *)beam pointSize];
	float x1 = [beam x1] - BEAM_X_OFF;
	float x2 = [beam x2] + BEAM_X_OFF;
	float y1 = [beam y1];
	float y2 = [beam y2];
	float newY;
	id image;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
		if (isANoteWriterNote([image routineCode])) {
			if (x1 < [image x1] && x2 > [image x1]) {
				newY = [self calcIntersection:x1 :x2 :y1 :y2 :[image x1]];
				if (fabsf (newY - [image y2]) < BEAM_MIN_HEIGHT) {
					[image sety2:newY];
				}
			}
		}
	}			
}
/*******************************/
- (float)calcIntersection:(float)x1Pos :(float)x2Pos :(float)y1Pos :(float)y2Pos :(float)midX
{
	float deltaX = x2Pos - x1Pos;
	float deltaY = y2Pos - y1Pos;
	float newY = y1Pos + ((midX - x1Pos) * deltaY / deltaX);
	return newY;
}
/******************************/
- (int)voiceNum { return voiceNum; }
/******************************/
- (int)noteCount
{
	int count = 0;
	NSEnumerator *enum1 = [noteList objectEnumerator];
	id image;
	while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) count++;
	}
	return count;
}
/******************************/
- (void)preRelease
{
    id image, nImage;
    NSEnumerator *enum1 = [noteList objectEnumerator];
	NSEnumerator *cEnumerator;
#ifdef DEBUG_NA
	NSLog(@"PRERELEASE Measure m:%d v:%d\n", measureNum, voiceNum);  // clear the connections here...
#endif
    while ((image = [enum1 nextObject])) {
        [image preRelease];
		if (isAnyNote([image routineCode])) {
			if (isAChord([image routineCode])) {
				[score checkUnderscoreFrom:image];
				cEnumerator = [[image noteList] objectEnumerator];
				while ((nImage = [cEnumerator nextObject])) {
					[self clearConnections:nImage];
					[score checkUnderscoreFrom:nImage];
				}
			}
			else {
				[score checkUnderscoreFrom:image];
				[self clearConnections:image];
			}
		}
		else if (isAnyRest([image routineCode])) {
			[self clearConnections:image];
		}
    }
}
// see if this solves the dealloc problem...

/// TRY THIS...



/******************************/
- (void)dealloc
{
//    id image, nImage;
//	  int i;
//    NSEnumerator *enum1 = [noteList objectEnumerator];
//    NSEnumerator *cEnumerator;
/*	  while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if (isAChord([image routineCode])) {
				[score checkUnderscoreFrom:image];
                cEnumerator = [[image noteList] objectEnumerator];
                while ((nImage = [cEnumerator nextObject])) {
                    [self clearConnections:nImage];
					[score checkUnderscoreFrom:nImage];
                }
            }
            else {
				[score checkUnderscoreFrom:image];
				[self clearConnections:image];
			}
        }
        else if (isAnyRest([image routineCode])) {
            [self clearConnections:image];
        }
*/
#ifdef DEBUG_NA
		NSLog(@"     code: %d retainCount %d\n", [image routineCode], [image retainCount]);
#endif
//   }
// all the code above was moved to the prerelease method -- need to prerelease everything first....
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Measure m:%d v:%d\n", measureNum, voiceNum);
#endif
    [noteList removeAllObjects];
    mInfo = nil;
}
/******************************/


/*********************************/
- (id)cypherBefore:(float)bPos withSteps:(int)steps
{
    id note;
    NSEnumerator *enumerator = [noteList reverseObjectEnumerator];
    while ((note = [enumerator nextObject])) {
        if ([note routineCode] == CYPHER) {
            if ([note beatPos] < bPos && steps == [note steps]) return note;
        }
    }
    return nil;
}
/*********************************/
- (id)lastCypherInMeasureWithSteps:(int)steps
{
    id note;
    NSEnumerator *enumerator = [noteList reverseObjectEnumerator];
    while ((note = [enumerator nextObject])) {
        if ([note routineCode] == CYPHER   && steps == [note steps]) {
            return note;
        }
    }
    return nil;
}
/*********************************/
- (float)nextBeatPositionIncludingGraphicNotesAfter:(float)bCounter
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bCounter < [note beatPos] &&
            isAnyNote([note routineCode]))
            return [note beatPos];
    }
    return NO_BEAT_POS;
}
/***********************************/
- (float)firstBeatIncludingGraphicNotesInMeasure
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (isAnyNote([note routineCode]))
            return [note beatPos];
    }
    return NO_BEAT_POS;
}
/***********************************/
- (id)nextNoteIncludingGraphicNotesAfter:(float)bCounter
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (bCounter < [note beatPos] && isAnyNote([note routineCode]))
            return note;
    }
    return nil;
}
/***********************************/
- (id)firstNoteInMeasureIncludingGraphicNotes
{
    id note;
    NSEnumerator *enumerator = [noteList objectEnumerator];
    while ((note = [enumerator nextObject])) {
        if (isAnyNote([note routineCode]))
            return note;
    }
    return nil;
}
/*********************************/
@end
