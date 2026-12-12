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

@class KHScore;
@class KHNote;


@interface KHPart : NSObject

{
        
//    NSMutableArray *notes;
    BOOL isSorted;
    int highestOrderTag;  // keeps a counter of all notes added
    KHNote *infoNote;
}
@property (nonatomic, assign) KHScore *score;
@property (nonatomic, strong) NSMutableArray *notes;

- (id)init;
- (id)sort;
- (BOOL)isSorted;
- (void)addToScore:(KHScore *)newScore;
- (void)addNote: (KHNote *) aNote;
- (NSUInteger) noteCount;
- (BOOL)isEmpty;
- (NSMutableArray *)notes;
- (void)unsetScore;
- (void)setScore:(KHScore *)newScore;
- (void)setInfoNote:(KHNote *)info;
- (KHNote *)infoNote;
- (void)printPart;
- (id)copy;
- (void)quantizeWith:(float)qValue :(float)swallowRestValue;
- (void)adjustAssociatedNoteOff:(KHNote *)aNote :(int)index by:(double)addTime;
- (void)emptyPart;
- (void)removeHooks;
@end

