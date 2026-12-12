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

#import "KHMidiFileWriter.h"
#import "KHNote.h"

#define SEQUENCENUMBER 0
#define TRACKCHANGE 0x2f
#define TEMPOCHANGE 0x51
#define SMPTEOFFSET 0x54
#define TIMESIG 0x58
#define KEYSIG 0x59
#define MIDIPORT 0x21
#define CHANNELEVENT 0x20

#define DEFAULTTEMPO (120.0)
#define DEFAULTDIVISION 1024
#define MKMIDI_DEFAULTQUANTASIZE (1000)

enum {unrecognized = -1,endOfStream = 0,ok = 1,undefined,firstISysExcl,middleISysExcl,endISysExcl,sysExcl};


@implementation KHMidiFileWriter

@synthesize score;
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeBytes:(NSMutableData *)p :(const unsigned char *)bytes :(int)count
{
    [p appendBytes:bytes length:count];
    currentCount += count;
    return ok;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeByte:(NSMutableData *)p :(unsigned char)n
{
    [p appendBytes:&n length:1];
    currentCount += 1;
    return 1;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeShort:(NSMutableData *)p :(short)n
{
    n = NSSwapHostShortToBig(n);
    [p appendBytes:&n length:2];
    currentCount += 2;
    return 2;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeLong:(NSMutableData *)p :(int)n
{
    n = NSSwapHostIntToBig(n);
    [p appendBytes:&n length:4];
    currentCount += 4;
    return 4;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeChunkType:(NSMutableData *)p :(char *)buf
{
    [p appendBytes:buf length:4];
    currentCount += 4;
    return 4;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeVariableQuantity:(NSMutableData *)p :(int)n
{
    if ((n >= (1 << 28) && ![self writeByte:p :(((n>>28)&15)|128)]) ||
        (n >= (1 << 21) && ![self writeByte:p :(((n>>21)&127)|128)]) ||
    (n >= (1 << 14) && ![self writeByte:p :(((n>>14)&127)|128)]) ||
    (n >= (1 << 7) && ![self writeByte:p :(((n>>7)&127)|128)]))
      return endOfStream;
    return [self writeByte:p :(n&127)];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (id)init
{
    self = [super init];
    if (self) {
        tempo = DEFAULTTEMPO;
        quantaSize = MKMIDI_DEFAULTQUANTASIZE;
        lastTime = 0;
        division = DEFAULTDIVISION;
        currentTrack = -1;
        timeScale = (double)(division * quantaSize)/1000000.0;
        currentCount = 0;
        evaluateTempo = NO;
    }
    return self;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeHeader:(NSMutableData *)stream
{
    short lev = 1;
    short div = DEFAULTDIVISION;
    short ntracks = 1;
    if ((![self writeChunkType:stream :"MThd"]) || (![self writeLong:stream :6]) ||
        !([self writeShort:stream :lev]) || !([self writeShort:stream :ntracks]) || !([self writeShort:stream :div]))
        return endOfStream;
     return ok;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeTrackStart:(NSMutableData *)stream :(NSString *)title
{
    if (![self writeChunkType:stream :"MTrk"])
         return endOfStream;
     if (![self writeLong:stream :0])  /* This will be the length of the track, but is dummy'ed for now. */
         return endOfStream;
     lastTime = 0;
     currentTrack++;
     currentCount = 0;
     if (title) {
         int i = (int)[title lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
         if (i) {
             if (![self writeByte:stream :0] || ![self writeByte:stream :0xff] || ![self writeByte:stream :0x03] ||
                 ![self writeVariableQuantity:stream :i] ||
                 ![self writeBytes:stream :(const unsigned char *)[title UTF8String] :i])
                 return endOfStream;
         }
     }
    return ok;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeNoteOn:(NSMutableData*)stream :(unsigned char)keyNum :(unsigned char)velocity :(unsigned char)chan
{
    unsigned char bytes[3];
    if (keyNum > 127) keyNum = 127;
    if (velocity < 1) velocity = 1;
    bytes[0] = MIDI_NOTEON | chan;
    bytes[1] = keyNum;
    bytes[2] = velocity;
    int result = [self writeBytes:stream :(const unsigned char *)bytes :3];
    return result;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeNoteOff:(NSMutableData*)stream :(unsigned char)keyNum :(unsigned char)chan
{
    unsigned char bytes[3];
    if (keyNum > 127) keyNum = 127;
    bytes[0] = MIDI_NOTEOFF | chan;
    bytes[1] = keyNum;
    bytes[2] = 0;
    int result = [self writeBytes:stream :(const unsigned char *)bytes :3];
    return result;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeProgramChange:(NSMutableData*)stream :(unsigned char)pc :(unsigned char)chan
{
    unsigned char bytes[3];
    if (pc > 127) pc = 127;
    bytes[0] = MIDI_PROGRAM | chan;
    bytes[1] = pc;
    bytes[2] = 0;
    int result = [self writeBytes:stream :(const unsigned char *)bytes :2];
    return result;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeControlChange:(NSMutableData*)stream :(unsigned char)cc :(unsigned char)cv :(unsigned char)chan
{
    unsigned char bytes[3];
    if (cc > 127) cc = 127;
    if (cv > 127) cv = 127;
    bytes[0] = MIDI_CONTROL | chan;
    bytes[1] = cc;
    bytes[2] = cv;
    int result = [self writeBytes:stream :(const unsigned char *)bytes :3];
    return result;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writePitchBend:(NSMutableData*)stream :(int)value :(unsigned char)chan
{
    unsigned char bytes[3];
    bytes[0] = MIDI_PITCH | chan;
    bytes[1] = value & 0x7F;
    bytes[2] = (value >> 7) & 0x7F;
    int result = [self writeBytes:stream :(const unsigned char *)bytes :3];
    return result;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeTimeSig:(NSMutableData*)stream :(NSString *)message
{
    int nn, dd, cc, bb;
    unsigned int allData;
    NSScanner *timeSigScan = [NSScanner scannerWithString: message];
    [timeSigScan scanInt: &nn];
    [timeSigScan scanInt: &dd];
    [timeSigScan scanInt: &cc];
    [timeSigScan scanInt: &bb];
    allData = ((nn & 0xff) << 24) | ((dd & 0xff) << 16) | ((cc & 0xff) << 8) | (bb & 0xff);
    if (![self writeShort:stream :0xff58]) return 0;
    if (![self writeByte:stream :4]) return 0;
    if (![self writeLong:stream :allData]) return 0;
    return ok;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeKeySig:(NSMutableData*)stream :(NSString *)message
{
    int sf, mi;
    unsigned int allData;
    NSScanner *timeSigScan = [NSScanner scannerWithString: message];
    [timeSigScan scanInt: &sf];
    [timeSigScan scanInt: &mi];
    allData = ((sf & 0xff) << 8) | (mi & 0xff);
    if (![self writeShort:stream :0xff59]) return 0;
    if (![self writeByte:stream :2]) return 0;
    if (![self writeShort:stream :allData]) return 0;
    return ok;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeTempo:(NSMutableData *)stream :(int)beats_per_minute
{
    int n;
    tempo = beats_per_minute;
    n = (int)(0.5 + (60000000.0 / tempo));
    n &= 0x00ffffff;
    n |= 0x03000000;
    if (![self writeShort:stream :0xff51]) return 0;
    if (![self writeLong:stream :n]) return 0;
    return 1;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeTime:(NSMutableData *)stream :(int)timeTag
{
    int thisTime = (int)(0.5 + (timeScale * timeTag));
    int deltaTime = thisTime - lastTime;
    lastTime = thisTime;
    int result = [self writeVariableQuantity:stream :deltaTime];
    return result;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeNoteToMidifile:(NSMutableData *)stream :(KHNote *)note :(int)defaultChan
{
    int keyNum, vel, value1, value2;
    
    int chan = note.midiChan - 1;
    if (chan < 0 || chan > 15) chan = defaultChan;
    double t = note.timeTag;
    if (t < 0.0) t = 0.0;
    double tempo;
    int type = note.noteType;
    switch (type) {
        case KH_noteOn:
             [self writeTime:stream :(int)(t * quantaSize)];
            keyNum = [note keyNum];
            vel = [note velocity];
            [self writeNoteOn:stream :keyNum :vel :chan];
            break;
        case KH_noteOff:
            [self writeTime:stream :(int)(t * quantaSize)];
            keyNum = [note keyNum];
            vel = [note velocity];
            [self writeNoteOff:stream :keyNum :chan];
            break;
        case KH_tempo:
            tempo = note.tempo;
            if (tempo > 4.0 && tempo < 1000.0) {
                [self writeTime:stream :(int)(t * quantaSize)];
                [self writeTempo:stream :tempo];
            }
            break;
        case KH_programChange:
            value1 = note.value1;
            [self writeTime:stream :(int)(t * quantaSize)];
            [self writeProgramChange:stream :value1 :chan];
            break;
        case KH_controlChange:
            value1 = note.value1;
            value2 = note.value2;
            [self writeTime:stream :(int)(t * quantaSize)];
            [self writeControlChange:stream :value1 :value2 :chan];
            break;
       case KH_pitchBend:
            [self writeTime:stream :(int)(t * quantaSize)];
            [self writePitchBend:stream :note.value1 :chan];
            break;
       case KH_timeSignature:
            [self writeTime:stream :(int)(t * quantaSize)];
            [self writeTimeSig:stream :note.message];
            break;
        case KH_keySignature:
             [self writeTime:stream :(int)(t * quantaSize)];
             [self writeKeySig:stream :note.message];
             break;
    }
    
    return ok;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)writeTrackEnd:(NSMutableData *)stream :(double)time
{
    int cc;
    int trackLengthPos;
    NSRange replaceRange;

    if (![self writeTime:stream :time * quantaSize]) return endOfStream;
        
        
    if (![self writeByte:stream :0xff] ||![self writeByte:stream :TRACKCHANGE] || ![self writeByte:stream :0])
    return endOfStream;
    trackLengthPos = (int)[stream length] - (currentCount+4);
    cc = NSSwapHostIntToBig(currentCount);
    replaceRange.location = trackLengthPos;
    replaceRange.length = 4;
    [stream replaceBytesInRange: replaceRange withBytes: &cc];
    currentCount = 0;
    return ok;
}

- (int)writeFileEnd:(NSMutableData *)stream
{
  short ntracks = currentTrack+1;
  NSRange replaceRange;

  if (currentCount) {
      int err = [self writeTrackEnd:stream :0];
      if (err == endOfStream) return endOfStream;
  }
  replaceRange.location = 10;
  replaceRange.length = 2;

  ntracks = NSSwapHostShortToBig(ntracks);
  [stream replaceBytesInRange: replaceRange withBytes: &ntracks];
  return ok;
}

@end
