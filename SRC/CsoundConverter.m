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

#import "NWAll.h"
//#import "midifile.h"
#import "CsoundConverter.h"

@implementation CsoundConverter

/**************************************/
typedef struct {
    int quanta;			// time (in ticks)
    unsigned int vel;		// velocity
} midiStore;

typedef struct {
    int	tempo;			// tempo(in beats)
    int quanta;			// time (in ticks)
} tempoStore;
/**************************************/

#define NUM_CHANNELS 16
#define HALF_CHANNELS 5
#define NUM_PARAMETERS 5
#define NUM_PITCHES 128
#define CHANNEL_MASK  0x0f
#define STATUS_MASK 0xf0
#define NOTEON	144
#define NOTEOFF	128
//#define PATCHCHANGE 192
#define OCTAVE 12
#define PCH_OFFSET 3
#define PCH_DEC 100.0
#define	SND_MAX_AMP 10000
#define MILLISECOND 1000
#define MIDI_MAX_AMP 127
#define DEF_QUANTA 60000.0
#define CHANNEL_INCREMENT 10
#define MAX_INSTR 90
#define	TEMPO_ARRAY_SIZE  100
/**************************************/
//static 	midiStore midiArray[NUM_CHANNELS][NUM_PITCHES];
//static 	short level;
//static	short trackCount;
//static	short current_track;
//static	int	maxAmp = SND_MAX_AMP;
static 	tempoStore tempoArray[TEMPO_ARRAY_SIZE];
static 	int tempoCounter = 0;

static	int	channelArray[NUM_CHANNELS]= {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16};
static	BOOL	shouldIncludeTempo = YES;
static	BOOL	allocNewInstr = YES;

/***********************************************/
extern NSMutableString *gString;
extern char guidoString[];

- init
{
    self = [super init];
    return self;    
}
/**************************************/
- (BOOL)convertFile:(NSString *)fileName
{
    NSData *theStream = [NSData dataWithContentsOfFile:fileName];

    return [self convertStream:theStream];
}
/**************************************/
- (void)parseScore:(ScoreView *)score
{
	NSEnumerator *enum1, *enum2, *enum3;
    NSMutableArray *aVoice;
	float beatsFromStart;
	int i, trans;
    id image, measure, cNote;
	int iNum = 0;
	BOOL foundVoice = NO;
//	BOOL hasFerm = NO;
	NSMutableArray *voiceList = [score voices];
	[self setHeader:[score scoreName]];
    for (i = 0; i < [voiceList count]; i++) {
		if ([score voiceContainsNotes:i]) {
			foundVoice = YES;
			iNum = i / [score voicesPerStaff] + 1;
			aVoice = [voiceList objectAtIndex:i];
			trans = [score playbackTransAt:(i / [score voicesPerStaff])];
			enum1 = [aVoice objectEnumerator];
			while ((measure = [enum1 nextObject])) {
				enum2 = [[measure noteList] objectEnumerator];
				while ((image = [enum2 nextObject])) {
					if (isAnyNote([image routineCode])) {						
						beatsFromStart = durRound([[CONTROLLER editor] calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
						if (isAChord([image routineCode])) {
							enum3 = [[image noteList] objectEnumerator];
							while ((cNote = [enum3 nextObject])) {
								if (isAnyNote([cNote routineCode]) && ![cNote isMuted]) {
									[self buildNoteMessage:cNote :iNum :trans at:beatsFromStart];
								}
							}
						}
						else if (isAnyNote([image routineCode])  && ![image isMuted]) {
							[self buildNoteMessage:image :iNum :trans at:beatsFromStart];
						}
					}
				}
			}
		}
	}
}
/**************************************/
- (void)buildNoteMessage:(id)note :(int)iNum :(int)trans at:(float)bPos;
{
	float amp = ([(NWNote *)note velocity] * 10000.0) / 127.0;
	float dur = [note fullDuration];
	float microPitch = (float)([note antescofoPitch] + trans * 100) / 100.0;
	float pitch = [self convertToPch:microPitch];
	[gString appendFormat:@"i%d\t%.3f\t%.3f\t%.1f\t%.4f\t\n", iNum, bPos, dur, amp, pitch];
}
/**************************************/
- (void)setPatchChange:(int)channel
{
    if (allocNewInstr && channelArray[channel] < MAX_INSTR ) {
        channelArray[channel] += CHANNEL_INCREMENT;
    }
}
/**************************************/
- (float)convertToPch:(float)pitch
{
	float basePitch = (((int)(pitch) / OCTAVE) + PCH_OFFSET);
	float fracPitch = fmod(pitch, 1.0);
	float semi = (((float)((int)(pitch) % OCTAVE) + fracPitch) / PCH_DEC);
	return basePitch + semi;
}
/**************************************/
- (void)setTempo:(int)newTempo :(int)quanta
{
    if (shouldIncludeTempo){
        (tempoArray[tempoCounter]).tempo = newTempo;
        (tempoArray[tempoCounter++]).quanta = quanta;
    }
}
/**************************************/
- (void)setHeader:(NSString *)title
{
    [gString appendFormat:@";**** Conversion From NoteAbility Pro file: %@\n\nf1\t0\t1024\t10\t1\t;SINE WAVE\n\n;************* SCORE *************\n\n", title];
}
/********************************/
- (void)closeOutputFile
{
    int i;
    if (shouldIncludeTempo) {
        sprintf((char *)guidoString, ";******** TEMPO STATEMENT ********\n\nt\t%.3f\t%d\t",(float)((tempoArray[0]).quanta / DEF_QUANTA),(tempoArray[0]).tempo);
        [gString appendFormat:@"%s", (char *)guidoString];
        for (i = 1; i < tempoCounter; i++) {
            sprintf((char *)guidoString, "%.3f\t%d\t%.3f\t%d\t",
                    (float)((tempoArray[i]).quanta / DEF_QUANTA),(tempoArray[i-1]).tempo,
                    (float)((tempoArray[i]).quanta / DEF_QUANTA),(tempoArray[i]).tempo);
            [gString appendFormat:@"%s", (char *)guidoString];
        }
    }
    sprintf((char *)guidoString, "\n\n\ne\n\n;****** END OF SCORE FILE ******\n");
    [gString appendFormat:@"%s", (char *)guidoString];
    tempoCounter = 0;
}
/****************************************/
- (BOOL)convertStream:(NSData *)theStream
{
	return NO;
}
/****************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC CsoundConverter\n");
#endif	
}
/****************************************/
@end
