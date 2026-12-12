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

typedef enum _KHNoteType {
    KH_noteDur = 257,
    KH_noteOn,
    KH_noteOff,
    KH_noteUpdate,
    KH_mute,
    KH_bankChange,
    KH_programChange,
    KH_controlChange,
    KH_pitchBend,
    KH_hook,
    KH_tempo,    //267
    KH_keySignature, //268
    KH_timeSignature,  //269
    KH_networkMessage,
    KH_title,
    KH_sysEx,
    KH_info
} KHNoteType;

#define MAXINT  ((int)0x7fffffff)       /* max pos 32-bit int */
#define MAXSHORT ((short)0x7fff)
#define MK_ENDOFTIME (6000000000.0)     /* A long time, but not as long as MK_FOREVER */
@class NWNote;

@interface KHNote : NSObject


@property (nonatomic) short noteTag;
@property (nonatomic) KHNoteType noteType;
@property (nonatomic) double timeTag;
@property (nonatomic) short keyNum;
@property (nonatomic) short velocity;
@property (nonatomic) double tempo;
@property (nonatomic) short midiChan;
@property (nonatomic) short staffID;
@property (nonatomic) short value1;
@property (nonatomic) short value2;
@property (nonatomic, copy) NSString *message;
@property (nonatomic) short orderTag;
@property (nonatomic) double duration;

@property (nonatomic) NWNote *noteLink;

- initWithTimeTag:(double) aTimeTag;
- init;
- (void)setOrderTag:(short)ot;
- (short)orderTag;
- (NSInteger)compare:(KHNote *)aNote;
- (BOOL)hasNetworkMessage;

@end
