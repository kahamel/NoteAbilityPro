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


#import <Foundation/Foundation.h>

#import "KHMidiFileWriter.h"

@class KHPart;
@class KHNote;
@class Player;
@class LinkedList;
@class LinkedListNode;
@class SettableNodePointer;
@class KHMidiFileWriter;


@interface KHScore : NSObject
{
//    NSMutableArray *parts;
    BOOL midifilesEvaluateTempo;
    KHNote *infoNote;
    KHMidiFileWriter *midiFileWriter;
}
@property (nonatomic, weak) Player *player;
@property (nonatomic, strong) NSMutableArray *parts;
@property (nonatomic, strong) NSMutableArray *noteList;


- (id)init;
- (KHScore *)addPart:(KHPart *)aPart;
- (NSUInteger)partCount;
- (void)removePart:(KHPart *)aPart;
- (void)releaseNotes;
- (void)removeAllParts;
- (void)setMidifilesEvaluateTempo:(BOOL)yesOrNo;
- (NSMutableArray *)parts;
- (void)setInfoNote:(KHNote *)info;
- (KHNote *)infoNote;
- (void)buildNoteList;
- (void)removeNoteList;
- (NSMutableArray *)noteList;

- (id)writeMidifile:(NSString *)path;
- (id)writeMidifileStream:(NSMutableData *) aStream;
- (void)replacePartAt:(int)index with:(KHPart *)newPart;
- (void)buildNoteListWith:(BOOL [])playTrack;
- (void)insertPart:(KHPart *)aPart atIndex:(NSUInteger)index;
@end

