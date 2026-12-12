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


#import "KHNote.h"

@implementation KHNote

@synthesize noteTag, noteType, timeTag, velocity, tempo, midiChan, staffID, value1, value2, message, orderTag, keyNum, duration, noteLink;
/*---------------------------------------*/
/*---------------------------------------*/
- initWithTimeTag:(double) aTimeTag
{
    self = [super init];
    if (self != nil) {
        noteTag   = MAXSHORT;
        noteType  = KH_mute;
        timeTag   = aTimeTag;
        value1 = 0;
        value2 = 0;
        message = @"";
        orderTag = 0;
        duration = 0.0;
        
        noteLink = nil;
    }
    return self;
}
/*---------------------------------------*/
/*---------------------------------------*/
- init
{
  return [self initWithTimeTag: MK_ENDOFTIME];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)setOrderTag:(short)ot { orderTag = ot; }
/*---------------------------------------*/
/*---------------------------------------*/
NSInteger KHNoteCompare(KHNote *el1, KHNote *el2)
{
    double t1,t2;
    if (el1 == el2)
        return NSOrderedSame;
    if (!el1)
        return NSOrderedDescending;
    if (!el2)
        return NSOrderedAscending;
    t1 = el1->timeTag;
    t2 = el2->timeTag;
    if (t2 == t1)
        return ((ABS(el1->orderTag)) < (ABS(el2->orderTag))) ? NSOrderedAscending : NSOrderedDescending;
    return (t1 < t2) ? NSOrderedAscending : NSOrderedDescending;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (NSInteger) compare: (KHNote *) aNote
{
    if (![aNote isKindOfClass:[KHNote class]]) return NSOrderedAscending;
    return KHNoteCompare(self, aNote);
}
/*---------------------------------------*/
/*---------------------------------------*/
- (BOOL)hasNetworkMessage
{
    if (noteType == KH_networkMessage && [message length] > 0) return YES;
    else return NO;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (short)orderTag { return orderTag; }

- (void)dealloc
{
//    NSLog(@"KHNote dealloc- note %d at time %f", orderTag, timeTag);
}

/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    KHNote *newObj = [[KHNote allocWithZone:zone] init];
    newObj.noteTag = noteTag;
    newObj.noteType = noteType;
    newObj.timeTag = timeTag;
    newObj.keyNum = keyNum;
    newObj.velocity = velocity;
    newObj.tempo = tempo;
    newObj.midiChan = midiChan;
    newObj.staffID = staffID;
    newObj.value1 = value1;
    newObj.value2 = value2;
    if (message == nil) newObj.message = @"";
    else newObj.message = [NSString stringWithString:message];
    newObj.orderTag = orderTag;
    newObj.noteLink = noteLink; // just copy the pointer
    return newObj;
}
/*******************************/
@end

