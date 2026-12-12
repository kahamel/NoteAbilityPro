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


#import "KHMidiFileReader.h"
#import "KHScore.h"
#import "KHPart.h"
#import "KHNote.h"
#import "Utilities.h"

#define DEFAULTTEMPO (120.0)
#define DEFAULTDIVISION 1024
#define MKMIDI_DEFAULTQUANTASIZE (1000)




enum {unrecognized = -1,endOfStream = 0,ok = 1,undefined,firstISysExcl,middleISysExcl,endISysExcl,sysExcl};

#define DEFAULT_QUANTASIZE (1000)
#define DEFAULT_TEMPO (120.0)
#define MF_PATCHCHANGE 192
#define CHANNELPRESSURE 208
#define SCALE_QUANTA(quanta) ((UInt32)(0.5 + (read_time_scale * (double)quanta)))
#define MIDI_SEQUENCENUMBER 0x00
#define MIDI_TEXT 0x01
#define MIDI_COPYRIGHT 0x02
#define MIDI_TRACKNAME 0x03
#define MIDI_INSTRUMENTNAME 0x04
#define MIDI_LYRIC 0x05
#define MIDI_MARKER 0x06
#define MIDI_CUEPOINT 0x07
#define MIDI_PROGRAMNAME 0x08
#define MIDI_DEVICENAME 0x09
#define MIDI_CHANNELEVENT 0x20
#define MIDI_PORT 0x21
#define MIDI_TRACKCHANGE 0x2f
#define MIDI_TEMPOCHANGE 0x51
#define MIDI_SMPTEOFFSET 0x54
#define MIDI_TIMESIG 0x58
#define MIDI_KEYSIG 0x59
#define MIDI_SEQUENCER_DATA 0x7f


#define MIDI_METAEVENT_TEMPO_CHANGE 0
#define MIDI_METAEVENT_TRACK_CHANGE 1


static double read_time_scale;
static UInt32 read_division = 0;
static UInt32 quantasize = DEFAULT_QUANTASIZE;
/*--------------------------*/
/*--------------------------*/

@implementation KHMidiFileReader

@synthesize score, stream;

/*--------------------------*/
/*--------------------------*/
- (id)init
{
    self = [super init];
    current_read_track= -1;
    read_format = 0;
    current_read_pos = 0;
    read_tempo = DEFAULT_TEMPO;
    current_read_time = 0;
    return self;
}
/*--------------------------*/
/*--------------------------*/
static UInt32 calc_midievent_size(short status)
{
    status = status & 0xf0;
    if (status == MF_PATCHCHANGE) return 2;
    else if (status == CHANNELPRESSURE) return 2;
    else return 3;
}
/*--------------------------*/
/*--------------------------*/
- (int)readMidiFile:(NSData *)d
{
    stream = d;
    read_tempo = DEFAULT_TEMPO;
    read_time_scale = 0;
    current_read_track = -1;
    read_format = 0;
    current_read_time = 0;
    read_division = 0;
    current_read_pos = 0;
    quantasize = DEFAULT_QUANTASIZE;
    short trackCount;
    if ([self MIDIFileReadPreamble:stream :&read_format :&trackCount]) {
        if (read_format == 2) return -1;
        for (int i = 0; i < trackCount; ++i) {
            midievent_t trackEvent;
            midievent_t noteEvent;
            UInt32 result = [self readTrackHeader:stream :&trackEvent];
            if (result == 1) {
                while ([self MIDIFileReadEvent:stream :&noteEvent]) {
                }
            }
        }
    }
    return 1;
}
/*--------------------------*/
/*--------------------------*/
- (UInt32)MIDIFileReadPreamble:(NSData *)s :(short *)level :(short *)track_count
{
    char typebuf[8];
    UInt32 size;
    short fmt, tracks, div;
    current_read_pos = 0;
    if (![self readChunkType:s :typebuf]) return 0;
    if (strcmp(typebuf,"MThd")) return 0;
    if (![self readUInt32:s :&size]) return 0;
       if (size != 6) return 0;
    if (![self readShort:s :&fmt]) return 0;
       if (fmt < 0 || fmt > 1) return 0;
    if (![self readShort:s :&tracks]) return 0;
          if (![self readShort:s :&div]) return 0;
    *track_count = fmt? tracks : 1;  // was tracks-1
    *level = read_format = fmt;
    read_tempo = 120.0;
    read_division = div;
    current_read_track = -1;
    read_time_scale = 60000000.0 / (double)(read_division * quantasize);
    return 1;
}
/*--------------------------*/
/*--------------------------*/
- (UInt32)MIDIFileReadEvent:(NSData *)s :(midievent_t *)event
{
    static unsigned char running_status, the_byte;
    UInt32 delta_time;
    if (current_read_track < 0 && ![self readTrackHeader:s :0]) return 0;
    while (1) {
        UInt32 quanta_time;
        if (![self readVariableQuantity:s :&delta_time]) return 0;
        current_read_time += delta_time;
        quanta_time = SCALE_QUANTA(current_read_time);
        if (! [self KHReadData:s :&the_byte :1]) return 0;
        if (the_byte == 255) {
            event->quanta = quanta_time;
            [self readMetaevent:s :event];
        }
        else {  // not dealing with sysex messages here....
            short data = 0;
            if (the_byte & 128)
                running_status = the_byte;
            else
                data = 1;
            event->metaevent = 0;
            event->quanta = quanta_time;
            event->ndata = calc_midievent_size(running_status);
            event->data[0] = running_status;
            if (event->ndata > 1) {
                if (data) event->data[1] = the_byte;
                else if (![self KHReadData:s :&event->data[1] :1]) return 0;
                if (event->ndata > 2)
                    if (![self KHReadData:s :&event->data[2] :1]) return 0;
            }
            [self addMidiMessage:event];
            return 1;
        }
    }
}
/*--------------------------*/
/*--------------------------*/
- (UInt32)readTrackHeader:(NSData *)s :(midievent_t *)event
{
    char typebuf[8];
    UInt32 size;
    if (![self readChunkType:s :typebuf]) return 0;
    if (strcmp(typebuf,"MTrk")) return 0;
    current_read_track++;
    current_read_time = 0;
    if (score) {
        KHPart *p = [[KHPart alloc] init];
        [score addPart:p];
    }
    if (![self readUInt32:s :&size]) return 0;
    if (event) {
        event->metaevent = 1;
        event->ndata = 3;
        event->data[0] = MIDI_METAEVENT_TRACK_CHANGE;
        event->data[1] = (current_read_track >> 8) & 0x7f;
        event->data[2] = current_read_track & 0xff;
    }
    return 1;
}
/*--------------------------*/
/*--------------------------*/
- (UInt32)readMetaevent:(NSData *)s :(midievent_t *)event
{
    KHPart *part;
    unsigned char theByte;
    double rt;
    double time = (double)event->quanta / 60000.0;
    if (time < 0.0) time = 0.0;
    if (current_read_track < [score partCount])
         part = [[score parts] objectAtIndex:current_read_track];
    else part = [[score parts] lastObject];
    if (![self KHReadData:s :&theByte :1]) return 0;
    if (theByte == MIDI_TRACKCHANGE) {
        [self KHReadData:s :&theByte :1];
        return [self readTrackHeader:s :event];
    }
    else if (theByte == MIDI_TEMPOCHANGE) {
        UInt32 temp;
        if (![self readUInt32:s :&temp]) return 0;
        if ((temp >> 24) == 3)  {
            rt = 60000000.0 / (double)(temp & 0xffffff);
            KHNote *note = [[KHNote alloc] initWithTimeTag:time];
            note.noteType = KH_tempo;
            note.midiChan = 1;  // put all Meta messges on channel 1;
            note.tempo = (double)khRound(rt);
            note.staffID = 0;
            [part addNote:note];
            if (current_read_track == 0) {
                if ([score infoNote]) {
                    [[score infoNote] setTempo:(double)rt];
                }
                else {
                    KHNote *note = [[KHNote alloc] initWithTimeTag:0.0];
                    note.noteType = KH_info;
                    note.tempo = (double)khRound(rt);
                    [score setInfoNote:note];
                    
                }
            }
            else {
                if ([part infoNote]) {
                    [[part infoNote] setTempo:(double)rt];
                }
                KHNote *note = [[KHNote alloc] initWithTimeTag:0.0];
                note.noteType = KH_info;
                note.tempo = (double)khRound(rt);
                [part setInfoNote:note];
            }
            return 1;
        }
        else return -1;
    }
    else if (theByte == MIDI_TEXT || theByte == MIDI_COPYRIGHT ||
             theByte == MIDI_TRACKNAME || theByte == MIDI_INSTRUMENTNAME ||
             theByte == MIDI_LYRIC ||  theByte == MIDI_MARKER || theByte == MIDI_CUEPOINT ||
             theByte == MIDI_PROGRAMNAME ||theByte == MIDI_DEVICENAME || theByte == MIDI_SEQUENCER_DATA) {
        UInt32 length;
        if (![self readVariableQuantity:s :&length]) return 0;
        unsigned char string[255];
        if (![self KHReadData:s :&(string[0]) :length]) return 0;
        string[length] = 0;
        KHNote *note = [[KHNote alloc] initWithTimeTag:time];
        note.noteType = KH_title;
        note.midiChan = 1;
        note.staffID = 0;
        note.message = [NSString stringWithFormat:@"%s", (const char *)string];
        [part addNote:note];
        if (current_read_track == 0) {
            if ([score infoNote]) {
                [[score infoNote] setMessage:[NSString stringWithFormat:@"%s", (const char *)string]];
            }
            else {
                KHNote *note = [[KHNote alloc] initWithTimeTag:0.0];
                note.noteType = KH_info;
                note.message = [NSString stringWithFormat:@"%s", (const char *)string];
                [score setInfoNote:note];
            }
        }
        else {
            if ([part infoNote]) {
                [[part infoNote] setMessage:[NSString stringWithFormat:@"%s", (const char *)string]];
            }
            else {
                KHNote *note = [[KHNote alloc] initWithTimeTag:0.0];
                note.noteType = KH_info;
                note.message = [NSString stringWithFormat:@"%s", (const char *)string];
                [part setInfoNote:note];
            }
        }
    }
    else if (theByte == MIDI_KEYSIG) {
        unsigned char len, sf, mi;
        if (![self KHReadData:s :&len :1]) return 0;
        if (len != 2) return 0;
              if (![self KHReadData:s :&sf :1]) return 0;
                    if (![self KHReadData:s :&mi :1]) return 0;
        KHNote *note = [[KHNote alloc] initWithTimeTag:time];
        note.noteType = KH_keySignature;
        note.midiChan = 1;
        note.staffID = 0;
        note.message = [NSString stringWithFormat:@"%d %d", sf, mi];
        [part addNote:note];
    }
    else if (theByte == MIDI_TIMESIG) {
        unsigned char len, nn, dd, cc, bb;
        if (![self KHReadData:s :&len :1]) return 0;
        if (len != 4) return 0;
        if (![self KHReadData:s :&nn :1]) return 0;
        if (![self KHReadData:s :&dd :1]) return 0;
        if (![self KHReadData:s :&cc :1]) return 0;
        if (![self KHReadData:s :&bb :1]) return 0;
        KHNote *note = [[KHNote alloc] initWithTimeTag:time];
        note.noteType = KH_timeSignature;
        note.midiChan = 1;
        note.staffID = 0;
        note.message = [NSString stringWithFormat:@"%d %d %d 8", nn, dd, cc];
        [part addNote:note];
    }
    else if (theByte == MIDI_PORT || theByte == MIDI_CHANNELEVENT) {
        unsigned char len, port;
        if (![self KHReadData:s :&len :1]) return 0;
        if (len != 1) return 0;
        if (![self KHReadData:s :&port :1]) return 0;
    }
    else if (theByte == MIDI_SMPTEOFFSET) {
        unsigned char len, hr, mn, se, fr, ff;
        if (![self KHReadData:s :&len :1]) return 0;
        if (len != 5) return 0;
        if (![self KHReadData:s :&hr :1]) return 0;
        if (![self KHReadData:s :&mn :1]) return 0;
        if (![self KHReadData:s :&se :1]) return 0;
        if (![self KHReadData:s :&fr :1]) return 0;
        if (![self KHReadData:s :&ff :1]) return 0;
    }
    else if (theByte == MIDI_SEQUENCENUMBER) {
        unsigned char len;
        short seq;
        if (![self KHReadData:s :&len :1]) return 0;
        if (len != 2) return 0;
        if (![self readShort:s :&seq]) return 0;
    }
    return -1;
}
/*--------------------------*/
/*--------------------------*/
- (UInt32)readChunkType:(NSData *)s :(char *)buf
{
    UInt32 count = [self KHReadData:s :(unsigned char *)buf :4];
    buf[4] = '\0';
    return (count == 4)? 1 : 0;
}
/*--------------------------*/
/*--------------------------*/
- (UInt32)readUInt32:(NSData *)s :(UInt32 *)n
{
    UInt32 count = [self KHReadData:s :(unsigned char *)n :4];
    *n = NSSwapBigIntToHost(*n);
    return (count == 4)? 1 : 0;
}
/*--------------------------*/
/*--------------------------*/
- (UInt32)readShort:(NSData *)s :(short *)n
{
    UInt32 count = [self KHReadData:s :(unsigned char *)n :2];
    *n = NSSwapBigShortToHost(*n);
    return (count == 2)? 1 : 0;
}
/*--------------------------*/
/*--------------------------*/
- (UInt32)readVariableQuantity:(NSData *)s :(UInt32 *)n
{
    UInt32 m = 0;
    unsigned char temp;
    while ([self KHReadData:s :&temp :1] > 0) {
        if (128 & temp)
            m = (m<<7) + (temp & 127);
        else {
            *n = (m<<7) + (temp & 127);
            return 1;
        }
    }
    return 0;
}
/*--------------------------*/
/*--------------------------*/
- (UInt32)KHReadData:(NSData *)s :(unsigned char *)buf :(UInt32)size
{
    NSRange range = {current_read_pos,size};
    if (current_read_pos >= [s length]) return 0;
    [s getBytes:buf range:range];
    current_read_pos += size;
    return size;
}
/*--------------------------*/
/*--------------------------*/
- (void)addMidiMessage:(midievent_t *)event
{
    int channel = event->data[0] & 0x0f;
    int status = event->data[0] & 0xf0;
    int byte1 = event->data[1];
    int byte2 = event->data[2];
    double time = (double)event->quanta / 60000.0;
    KHPart *part;
    if (time < 0.0) time = 0.0;
    KHNote *note = [[KHNote alloc] initWithTimeTag:time];
    if (current_read_track < [score partCount])
         part = [[score parts] objectAtIndex:current_read_track];
    else part = [[score parts] lastObject];
    
    if (status ==  MIDI_NOTEON) {
        if (byte2 == 0) note.noteType = KH_noteOff;
        else note.noteType = KH_noteOn;
        note.midiChan = channel + 1;
        note.keyNum = byte1;
        note.velocity = byte2;
        note.noteTag = byte1;
        note.staffID = channel;
        [part addNote:note];
    }
    else if (status == MIDI_NOTEOFF) {
        note.noteType = KH_noteOff;
        note.midiChan = channel + 1;
        note.keyNum = byte1;
        note.velocity = byte2;
        note.noteTag = byte1;
        note.staffID = channel;
        [part addNote:note];
    }
    else if (status == MIDI_PROGRAM) {
//        NSLog(@"ignore program change");
    }
    else if (status == MIDI_CONTROL) {
//        NSLog(@"ignore control change");
    }
    else if (status == MIDI_PITCH) {
//        NSLog(@"ignore pitch bend");
    }
    else if (status == MIDI_SYSEXCL) {
//        NSLog(@"ignore system exclusive");
    }
    else if (status == MIDI_CHANPRES) {
//        NSLog(@"ignore aftertouch ");
    }
    else if (status == MIDI_POLYPRES) {
//        NSLog(@"ignore poly touch ");
    }
}

@end
