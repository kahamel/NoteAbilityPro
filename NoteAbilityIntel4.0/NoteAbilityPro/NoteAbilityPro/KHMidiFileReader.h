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
@class KHPart;
@class KHNote;

typedef struct {
    UInt32 quanta;                // time (in ticks)
    unsigned short metaevent:1; // set if the event is a midifile metaevent
    unsigned short ndata:7;     // number of bytes of data
    unsigned char data[3];      // array of data
} midievent_t;

@interface KHMidiFileReader : NSObject
{
//    double tempo;
//    double timeScale;
//    int currentTime; // int quanta
//    int currentTrack;
//    int currentOffset;
//    int division;
//    int currentCount;
//    int lastTime;
//    int quantaSize;
//    BOOL evaluateTempo;
    short current_read_track;
    short read_format;
    UInt32 current_read_pos;
    double read_tempo;
    UInt32 current_read_time;


}

@property (nonatomic, weak) KHScore *score;
@property (nonatomic, weak) NSData *stream;

- (id)init;
- (int)readMidiFile:(NSData *)d;
- (UInt32)MIDIFileReadPreamble:(NSData *)s :(short *)level :(short *)track_count;
- (UInt32)MIDIFileReadEvent:(NSData *)s :(midievent_t *)event;
- (UInt32)readTrackHeader:(NSData *)s :(midievent_t *)event;
- (UInt32)readMetaevent:(NSData *)s :(midievent_t *)event;
- (UInt32)KHReadData:(NSData *)s :(unsigned char *)buf :(UInt32)size;
- (UInt32)readChunkType:(NSData *)s :(char *)buf;
- (UInt32)readUInt32:(NSData *)s :(UInt32 *)n;
- (UInt32)readShort:(NSData *)s :(short *)n;
- (UInt32)readVariableQuantity:(NSData *)s :(UInt32 *)n;
- (void)addMidiMessage:(midievent_t *)event;
@end


