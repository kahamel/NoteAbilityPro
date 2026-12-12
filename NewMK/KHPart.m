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

#import "KHPart.h"
#import "KHNote.h"
#import "KHScore.h"
#import "Utilities.h"

@implementation KHPart

@synthesize score, notes;
/*************************/
- (void)printPart
{
   for (KHNote *aNote  in notes) {
       NSLog(@"%d  %d  %f", aNote.orderTag, aNote.noteType, aNote.timeTag);
    }
}
/*************************/
- (id)init
{
    self = [super init];
      if (self != nil) {
          notes    = [[NSMutableArray alloc] initWithCapacity:32];
          isSorted = YES;
          highestOrderTag = 0;
      }
      return self;

}
/*---------------------------------------*/
/*---------------------------------------*/
static id sortIfNeeded(KHPart *self)
{
    if (!self->isSorted) {
       [self->notes sortUsingSelector: @selector(compare:)];
        self->isSorted = YES;
        return self;
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (BOOL)isSorted
{
    return isSorted;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (id)sort
{
    return sortIfNeeded(self);
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)addToScore:(KHScore *)newScore
{
    [newScore addPart:self];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)addNote:(KHNote *) aNote
{
    [aNote setOrderTag:highestOrderTag++];
    [notes addObject:aNote];
    isSorted = NO;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (NSUInteger)noteCount
{
    return [notes count];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (BOOL)isEmpty
{
    return ([notes count] == 0);
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSMutableArray *)notes;
{
    return notes;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)setScore:(KHScore *)newScore
{
    if (score) [score removePart:self];
    score = newScore;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)unsetScore
{
    score = nil;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)setInfoNote:(KHNote *)info
{
    infoNote = info;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (KHNote *)infoNote { return infoNote; }
/*---------------------------------------*/
/*---------------------------------------*/
- (id)copy
{
    KHPart *newPart = [[KHPart alloc] init];
    newPart.infoNote = [infoNote copy];
    for (KHNote *note in notes) {
        [newPart addNote:[note copy]];
    }
    return newPart;
}
/*---------------------------------------*/
/*---------------------------------------*/
/* Quantize by doing the following:
    1) adjust noteons to the closed qValue
    2) adjust durations of notes to the closed qValue
    3) adjust the noteOffs to fill gaps of <= swallowValue
 
 during quantization we set the duration property of the note for ease
 of transfer to the score.
*/
/*---------------------------------------*/
/*---------------------------------------*/
- (void)quantizeWith:(float)qValue :(float)swallowRestValue
{
    KHNote *aNote;
    double timeTag = 0.0;
    double newTimeTag = 0.0;
    double duration, newDuration, gap, beatAlign;
    for (int i = 0; i < [self noteCount]; ++i) {
        aNote = [notes objectAtIndex:i];
        if (aNote.noteType ==  KH_noteOn) {
            timeTag = aNote.timeTag;
            newTimeTag = khRoundDuration(timeTag, qValue);
            aNote.timeTag = newTimeTag;
            if (newTimeTag != timeTag) {
                 [self adjustAssociatedNoteOff:aNote :i by:newTimeTag - timeTag];
            }
        }
    }
    KHNote *noteOff;
    for (int i = 0; i < [self noteCount]; ++i) {
        aNote = [notes objectAtIndex:i];
         if (aNote.noteType == KH_noteOn) {
             noteOff = [self findNoteOff:aNote :i];
             if (noteOff) {
                 duration = noteOff.timeTag - aNote.timeTag;
                 newDuration = khRoundDuration(duration, qValue);
                 if (newDuration == 0.0) newDuration = qValue;
                 if (newDuration != duration) {
                     noteOff.timeTag = aNote.timeTag + newDuration;
                 }
             }
        }
    }
    if (swallowRestValue <= 1.0) beatAlign = 1.0;
    else beatAlign = swallowRestValue;
    for (int i = 0; i <  [self noteCount]; ++i) {
        aNote = [notes objectAtIndex:i];
         if (aNote.noteType == KH_noteOff) {
             if (fmod(aNote.timeTag, beatAlign) == 0.0) {
             }
             else {
                gap = [self findRestAfter:aNote :i];
                if (gap > 0.0) {
                     if (gap > swallowRestValue) gap = swallowRestValue;
                     aNote.timeTag += gap;
                }
                else if (gap == -1.0) { // last note in part - extend it to the beat
                    aNote.timeTag = ceil(aNote.timeTag);
                }
            }
        }
    }
    isSorted = NO;
    [self sort];
    [self setDurations];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)setDurations
{
    KHNote *aNote, *noteOff;
    for (int i = 0; i <  [self noteCount]; ++i) {
        aNote = [notes objectAtIndex:i];
         if (aNote.noteType == KH_noteOn) {
             noteOff = [self findNoteOff:aNote :i];
             if (noteOff) {
                 aNote.duration = noteOff.timeTag - aNote.timeTag;
             }
         }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (double)findRestAfter:(KHNote *)aNote :(int)index
{
    KHNote *cNote;
    for (int i = index + 1; i < [self noteCount]; ++i) {
        cNote = [notes objectAtIndex:i];
        if (cNote.noteType == KH_noteOn) {
            if (cNote.timeTag >= aNote.timeTag) {
                return cNote.timeTag - aNote.timeTag;
            }
        }
    }
    return -1.0;  // a return value of -1 suggest that this is the last note in the part and there is no next note.
}
/*---------------------------------------*/
/*---------------------------------------*/
- (KHNote *)findNoteOff:(KHNote *)aNote :(int)index
{
    KHNote *cNote;
    int pitch = aNote.keyNum;
    for (int i = index + 1; i < [self noteCount]; ++i) {
        cNote = [notes objectAtIndex:i];
        if (cNote.noteType == KH_noteOff && cNote.keyNum == pitch) {
            return cNote;
        }
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)adjustAssociatedNoteOff:(KHNote *)aNote :(int)index by:(double)addTime
{
    KHNote *cNote;
    int pitch = aNote.keyNum;  // or use noteTag...
    for (int i = index + 1; i < [self noteCount]; ++i) {
        cNote = [notes objectAtIndex:i];
        if (cNote.noteType == KH_noteOff && cNote.keyNum == pitch) {
            cNote.timeTag += addTime;
            break;
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)emptyPart
{
    [notes removeAllObjects];
    infoNote = nil;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)removeHooks
{
    NSMutableArray *notesToRemove = [[NSMutableArray alloc] initWithCapacity:16];
    NSLog(@"removeHooks start %ld", [self noteCount]);
    for (KHNote *aNote in notes) {
        if (aNote.noteType == KH_hook) [notesToRemove addObject:notes];
    }
    if ([notes count] > 0) [notes removeObjectsInArray:notesToRemove];
    NSLog(@"removeHooks end %ld", [self noteCount]);
}
/*---------------------------------------*/
/*---------------------------------------*/
@end
