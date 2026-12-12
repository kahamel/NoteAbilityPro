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


#import "KHScore.h"
#import "KHPart.h"
#import "KHNote.h"
#import "KHMidiFileWriter.h"

@implementation KHScore

@synthesize player, parts, noteList;

#define DEFAULTTEMPO (120.0)
#define DEFAULTDIVISION 1024

/*---------------------------------------*/
/*---------------------------------------*/
- (id)init
{
    self = [super init];
    if (self != nil) {
        parts = [[NSMutableArray alloc] initWithCapacity:4];
        noteList = [[NSMutableArray alloc] initWithCapacity:32];
    }
    return self;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (NSUInteger)partCount { return [parts count];}
/*---------------------------------------*/
/*---------------------------------------*/
- (KHScore *)addPart:(KHPart *)aPart
{
    if (![aPart isKindOfClass:[KHPart class]]) return nil;
    [parts addObject:aPart];
    [aPart setScore:self];
    if ([parts indexOfObjectIdenticalTo: aPart] == NSNotFound)
        [parts addObject: aPart];
    return self;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)insertPart:(KHPart *)aPart atIndex:(NSUInteger) index
{
    if (![aPart isKindOfClass:[KHPart class]]) return;
    [parts insertObject:aPart atIndex:index];
    [aPart setScore:self];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (NSMutableArray *)parts
{
    return parts;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)releaseNotes
{
//    NSEnumerator *enum1 = [parts objectEnumerator];
//    KHPart *aPart;
//    while ((aPart = [enum1 nextObject] )) {
//        [[aPart notes] removeAllObjects];
//    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)removeAllParts
{
    [parts makeObjectsPerformSelector:@selector(unsetScore)];
    [parts removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)removePart: (KHPart *) aPart
{
    [aPart unsetScore];
    [parts removeObjectIdenticalTo: aPart];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)setMidifilesEvaluateTempo:(BOOL)yesOrNo
{
    midifilesEvaluateTempo = yesOrNo;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)setInfoNote:(KHNote *)info
{
    infoNote = info;
}
/*---------------------------------------*/
/*---------------------------------------*/
//- (KHNote *)infoNote { return infoNote; }
/*---------------------------------------*/
/*---------------------------------------*/
- (void)buildNoteList
{
    NSEnumerator *enum1 = [parts objectEnumerator];
    KHPart *aPart;
    while ((aPart = [enum1 nextObject])) {
        if ([aPart noteCount]) {
            [noteList addObjectsFromArray:[aPart notes]];
        }
    }
    [noteList sortUsingSelector: @selector(compare:)];
}
/*---------------------------------------*/
- (void)removeNoteList
{
    [noteList removeAllObjects];
}
/*---------------------------------------*/
- (NSMutableArray *)noteList { return noteList; }
- (KHNote *)infoNote { return infoNote; }
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
- (id)writeMidifile:(NSString *)path
{
    NSMutableData *stream = [[NSMutableData alloc] initWithCapacity:0];
    BOOL success;
    
    [self writeMidifileStream: stream];
    
    success = _KHOpenFileStreamForWriting(path, @"mid", stream, YES);
    if (!success) {
        return nil;
    }
    else {
        return self;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
BOOL _KHOpenFileStreamForWriting(NSString * fileName, NSString *defaultExtension, NSMutableData *theData, BOOL errorMsg)
{    if (!fileName) return NO;
    if (![fileName length]) return NO;

    if (defaultExtension) {
        if (![[fileName pathExtension] isEqualToString:defaultExtension]) {
            fileName = [fileName stringByAppendingPathExtension:defaultExtension];
        }
    }
    if (![theData writeToFile:fileName atomically:YES]) {
        return NO;
    }
    return YES;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (id)writeMidifileStream:(NSMutableData *)aStream
{
    int defaultChan;
    double tempo = 60.0;
    double lastTime = 0.0;
    int numOfParts;
    KHNote *curNote;
    KHPart *curPart;
    midiFileWriter = [[KHMidiFileWriter alloc] init];
    NSString *title;
    if (infoNote) {
        title = infoNote.message;
        if (title == nil) title = @"";
        tempo = infoNote.tempo;
        if (tempo == 0) tempo = DEFAULTTEMPO;
    }
    [midiFileWriter writeHeader:aStream];
    [midiFileWriter writeTrackStart:aStream :title];
    numOfParts = (int)[self partCount];
    if (numOfParts == 0) return self;
    curPart = [parts objectAtIndex:0];
    
    if ([curPart noteCount] > 0) {
        NSMutableArray *notes = [curPart notes];
        KHNote *anInfo = [curPart infoNote];
        defaultChan = 0;
        if (anInfo) {
            defaultChan = anInfo.midiChan - 1;
            if (defaultChan < 0) defaultChan = 0;
            if (defaultChan > 15) defaultChan = 15;
        }
        int numOfNotes = (int)[notes count];
        for (int noteIndex = 0; noteIndex < numOfNotes; noteIndex++) {
            curNote = [notes objectAtIndex: noteIndex];
            lastTime = curNote.timeTag;
            [midiFileWriter writeNoteToMidifile:aStream :curNote :defaultChan];
         }
        [midiFileWriter writeTrackEnd:aStream :lastTime];
        for (int partIndex = 1; partIndex < numOfParts; ++partIndex) {
            curPart = [parts objectAtIndex:partIndex];

            if ([curPart noteCount] > 0) {
                infoNote = [curPart infoNote];
                {
                    if (infoNote && infoNote.noteType == KH_title) {
                        title = infoNote .message;
                    }
                    else title = @"";
                }
                [midiFileWriter writeTrackStart:aStream :title];
                NSMutableArray *notes = [curPart notes];
                KHNote *anInfo = [curPart infoNote];
                defaultChan = 0;
                if (anInfo) {
                    defaultChan = anInfo.midiChan;
                 }
                int numOfNotes = (int)[notes count];
                for (int noteIndex = 0; noteIndex < numOfNotes; noteIndex++) {
                    curNote = [notes objectAtIndex: noteIndex];
                    lastTime = curNote.timeTag;
                    [midiFileWriter writeNoteToMidifile:aStream :curNote :defaultChan];
                }
                [midiFileWriter writeTrackEnd:aStream :lastTime];
            }
        }
    }    
    [midiFileWriter writeFileEnd:aStream];
    return self;
}
/*---------------------------------------*/
#define TRACKS 16
/*---------------------------------------*/
- (void)replacePartAt:(int)index with:(KHPart *)newPart
{
    if ([self partCount] > index) {
        [parts replaceObjectAtIndex:index withObject:newPart];
    }
}
- (void)buildNoteListWith:(BOOL [])playTrack
{
    
    NSEnumerator *enum1 = [parts objectEnumerator];
    KHPart *aPart;
    NSInteger counter = 0;
    while ((aPart = [enum1 nextObject])) {
        if (counter == 0) {
            if ([aPart noteCount]) {
                [noteList addObjectsFromArray:[aPart notes]];
            }
        }
        else if (counter > TRACKS+1) {}
        else if (playTrack[counter - 1]) {
            if ([aPart noteCount]) {
                 [noteList addObjectsFromArray:[aPart notes]];
             }
        }
        counter++;
    }
    [noteList sortUsingSelector: @selector(compare:)];
}
/*---------------------------------------*/

@end
