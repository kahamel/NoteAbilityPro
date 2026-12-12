/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import <stdio.h>
#import "NWAll.h"
#import "MKNote.h"
#import "MKNoteSender.h"
#import "MKNoteReceiver.h"
#import "params.h"
#import "MKNoteExterns.h"
#define DLSCONTROLLER [(Controller *)CONTROLLER dlsController]
#define AUDIOSYSTEM (AudioSystem *)[DLSCONTROLLER audioSystem]
#define AUDIOSYSTEM1 (AudioSystem *)[DLSCONTROLLER audioSystem1]
#define AUDIOSYSTEM2 (AudioSystem *)[DLSCONTROLLER audioSystem2]
#define AUDIOSYSTEM3 (AudioSystem *)[DLSCONTROLLER audioSystem3]
#define AUDIOSYSTEM4 (AudioSystem *)[DLSCONTROLLER audioSystem4]
#define AUDIOSYSTEM5 (AudioSystem *)[DLSCONTROLLER audioSystem5]
/*********************************/
#define CB_SIZE 36
@implementation MidiFilter

static id circularBuffer[CB_SIZE];
static int bufferLoc = 0;
static int readLoc = 0;
/*********************************/
- (id)init
{
    register int i;
    [super init];
	[self addNoteSender:[[MKNoteSender allocWithZone:[self zone]] init]];
    [self addNoteReceiver:[[MKNoteReceiver allocWithZone:[self zone]] init]];

    for (i = 0; i < CB_SIZE; i++) {
            circularBuffer[i] = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:4];
    }
    bufferLoc = 0;
    return self;
}
/*********************************/
/*		
		collect all note-ons in the buffer location
		if there is a note-off, send the noteList to the Chooser
		and increment to the next buffer position
*/
/*********************************/
//#define NOTESENDER(_i) NX_ADDRESS(noteSenders)[_i] /* For quick array access */

// probably only need a key number here not a copy of the note
/*********************************/
enum {NOTEON_MODE, NOTEOFF_MODE};
#define MIDIARRAY 128
static int filterMode = NOTEOFF_MODE;
static short keyNumArray[MIDIARRAY];
extern Boolean 	gListenToMe;
extern Boolean 	speechActive;

- realizeNote:(id)aNote fromNoteReceiver:(id)aNoteReceiver
{
 	ScoreView *theScore = SCORE;
    int type = [aNote noteType];
    int pitch = [aNote keyNum];
    int vel = [aNote parAsInt:MK_velocity];
    int tag = [aNote noteTag];
	int gNum = [theScore gStaffNumber];
    int channel = [theScore getChannelOfGStaff:gNum];
	BOOL midiMono = [CONTROLLER midiMono];
	int outDevice = [theScore outputDeviceOnStaff:gNum];
	BOOL isDuplicate = NO;
	NSButton *tog = [theScore midiToggle];
	
//	NSLog(@"aNote %d", [aNote noteType]);
	if  ([aNote noteType] == MK_mute) {
		if (MKIsNoteParPresent(aNote,MK_sysExclusive)) {
			[PLAYER decodeMaxFrom:aNote];
		}
	}
	else {
#ifdef DEBUG_NA
		NSLog(@"\n\nreceiving: %@\n\n", [aNote description]);
#endif
		if  ([aNote noteType] == MK_noteOn && speechActive && gListenToMe) stopListening();
		switch (outDevice) {
			case MIDI_OUT:
				switch (type) {
					case MK_noteOn:
						if (!keyNumArray[tag % MIDIARRAY]) {
							[PLAYER midiOutToChannel:channel :aNote];
							keyNumArray[tag % MIDIARRAY] = pitch;
						}
						else isDuplicate = YES;
						break;
					case MK_noteOff:
						pitch = keyNumArray[tag % MIDIARRAY];
						[PLAYER midiOutToChannel:channel :aNote];
						keyNumArray[tag % MIDIARRAY] = 0;
						break;
					case MK_noteUpdate:
//						NSLog(@"noteupdate\n");
						break;
					case MK_mute:
//						NSLog(@"mute\n");
						break;
				}				
				break;
			case QT_OUT:
				switch (type) {
					case MK_noteOn:
						if (!keyNumArray[tag % MIDIARRAY]) {
							keyNumArray[tag % MIDIARRAY] = pitch;
							turnNoteOnVel(pitch, vel);
						}
						else isDuplicate = YES;
						break;
					case MK_noteOff:
						pitch = keyNumArray[tag % MIDIARRAY];
						turnNoteOff(pitch);
						keyNumArray[tag % MIDIARRAY] = 0;
						break;
					}
				break;
			case DLS1_OUT:
			case DLS2_OUT:
			case DLS3_OUT:
			case DLS4_OUT:
			case DLS5_OUT:
			case DLS6_OUT:
				switch (type) {
					case MK_noteOn:
						if (!keyNumArray[tag % MIDIARRAY]) {
							[DLSCONTROLLER turnChannelNoteOnFrac:pitch :vel :channel :0.0 inModule:(outDevice-DLS1_OUT)];
							keyNumArray[tag % MIDIARRAY] = pitch;
						}
						else isDuplicate = YES;
						break;
					case MK_noteOff:
						pitch = keyNumArray[tag % MIDIARRAY];
						keyNumArray[tag % MIDIARRAY] = 0;
						[DLSCONTROLLER turnChannelNoteOffFrac:pitch :channel :0.0 inModule:(outDevice-DLS1_OUT)];
						break;
					case MK_mute:
						break;
				}
				break;
			case AU_OUT: 
				switch (type) {
					case MK_noteOn:
						if (!keyNumArray[tag % MIDIARRAY]) {
							[AUDIOSYSTEM auTurnChannelNoteOnFrac:pitch :vel :channel :0.0];
							keyNumArray[tag % MIDIARRAY] = pitch;
						}
						else isDuplicate = YES;
						break;
					case MK_noteOff:
						pitch = keyNumArray[tag % MIDIARRAY];
						keyNumArray[tag % MIDIARRAY] = 0;
						[AUDIOSYSTEM auTurnChannelNoteOffFrac:pitch :channel :0.0];
						break;
					case MK_mute:
						break;
				}
				break;
			case AU1_OUT: 
				switch (type) {
					case MK_noteOn:
						if (!keyNumArray[tag % MIDIARRAY]) {
							[AUDIOSYSTEM1 auTurnChannelNoteOnFrac:pitch :vel :channel :0.0];
							keyNumArray[tag % MIDIARRAY] = pitch;
						}
						else isDuplicate = YES;
						break;
					case MK_noteOff:
						pitch = keyNumArray[tag % MIDIARRAY];
						keyNumArray[tag % MIDIARRAY] = 0;
						[AUDIOSYSTEM1 auTurnChannelNoteOffFrac:pitch :channel :0.0];
						break;
					case MK_mute:
						break;
				}
				break;
			case AU2_OUT: 
				switch (type) {
					case MK_noteOn:
						if (!keyNumArray[tag % MIDIARRAY]) {
							[AUDIOSYSTEM2 auTurnChannelNoteOnFrac:pitch :vel :channel :0.0];
							keyNumArray[tag % MIDIARRAY] = pitch;
						}
						else isDuplicate = YES;
						break;
					case MK_noteOff:
						pitch = keyNumArray[tag % MIDIARRAY];
						keyNumArray[tag % MIDIARRAY] = 0;
						[AUDIOSYSTEM2 auTurnChannelNoteOffFrac:pitch :channel :0.0];
						break;
					case MK_mute:
						break;
				}
				break;
			case AU3_OUT: 
				switch (type) {
					case MK_noteOn:
						if (!keyNumArray[tag % MIDIARRAY]) {
							[AUDIOSYSTEM3 auTurnChannelNoteOnFrac:pitch :vel :channel :0.0];
							keyNumArray[tag % MIDIARRAY] = pitch;
						}
						else isDuplicate = YES;
						break;
					case MK_noteOff:
						pitch = keyNumArray[tag % MIDIARRAY];
						keyNumArray[tag % MIDIARRAY] = 0;
						[AUDIOSYSTEM3 auTurnChannelNoteOffFrac:pitch :channel :0.0];
						break;
					case MK_mute:
						break;
				}
				break;
			case AU4_OUT: 
				switch (type) {
					case MK_noteOn:
						if (!keyNumArray[tag % MIDIARRAY]) {
							[AUDIOSYSTEM4 auTurnChannelNoteOnFrac:pitch :vel :channel :0.0];
							keyNumArray[tag % MIDIARRAY] = pitch;
						}
						else isDuplicate = YES;
						break;
					case MK_noteOff:
						pitch = keyNumArray[tag % MIDIARRAY];
						keyNumArray[tag % MIDIARRAY] = 0;
						[AUDIOSYSTEM4 auTurnChannelNoteOffFrac:pitch :channel :0.0];
						break;
					case MK_mute:
						break;
				}
				break;
			case AU5_OUT: 
				switch (type) {
					case MK_noteOn:
						if (!keyNumArray[tag % MIDIARRAY]) {
							[AUDIOSYSTEM5 auTurnChannelNoteOnFrac:pitch :vel :channel :0.0];
							keyNumArray[tag % MIDIARRAY] = pitch;
						}
						else isDuplicate = YES;
						break;
					case MK_noteOff:
						pitch = keyNumArray[tag % MIDIARRAY];
						keyNumArray[tag % MIDIARRAY] = 0;
						[AUDIOSYSTEM5 auTurnChannelNoteOffFrac:pitch :channel :0.0];
						break;
					case MK_mute:
						break;
				}
				break;
		}
		if (tog && [tog state] && !isDuplicate) {
			if (midiMono) {    // just send noteOns as new events...
				if ([aNote noteType] == MK_noteOn) {
					[circularBuffer[bufferLoc] addObject:[NSNumber numberWithInt:[aNote keyNum]]];
					if (bufferLoc == CB_SIZE-1) bufferLoc = 0;
					else bufferLoc++;
				}
				else if ([aNote noteType] == MK_noteOff) { } // do nothing..
			}
			else {
				if ([aNote noteType] == MK_noteOn) {
					filterMode = NOTEON_MODE;
					[circularBuffer[bufferLoc] addObject:[NSNumber numberWithInt:[aNote keyNum]]];
				}
				else if ([aNote noteType] == MK_noteOff) {
					if ([circularBuffer[bufferLoc] count]) {
						if (filterMode == NOTEON_MODE) {
							if (bufferLoc == CB_SIZE-1) bufferLoc = 0;
							else bufferLoc++;
							filterMode = NOTEOFF_MODE;
						}
					}
				}
			}
		}
	}
    return aNote;
}
/*********************************/
- (void)processQueue
{
    int curLoc = bufferLoc;
    int oldRLoc = readLoc;
	NSButton *tog = [SCORE midiToggle];
	if (tog && [tog state]) {
		if (readLoc != curLoc) {
			while (readLoc != curLoc) {
				if ([circularBuffer[readLoc] count]) {
					[chooser midiNotes:circularBuffer[readLoc]];
					readLoc++;
					if (readLoc == CB_SIZE) {
						readLoc = 0;
					}
					[circularBuffer[oldRLoc] removeAllObjects];
					oldRLoc = readLoc;
					if  (speechActive && !gListenToMe) startListening();
				}
				else {
					readLoc++;
					if (readLoc == CB_SIZE) {
						readLoc = 0;
					}
					oldRLoc = readLoc;
				}
			}
		}
	}
}	
/*********************************/
- (void)flushQueue
{
    register int i;
    for (i = 0; i < CB_SIZE; i++) [circularBuffer[i] removeAllObjects];
    readLoc = 0;
    bufferLoc = 0;
}
/*********************************/
- (void)setChooser:(Chooser *)theChooser
{
    chooser = theChooser;
}
/*********************************/
- (void)dealloc
{
    register int i;
#ifdef DEBUG_NA
	NSLog(@"DEALLOC MidiFilter\n");
#endif	
    for (i = 0; i < CB_SIZE; i++) [circularBuffer[i] removeAllObjects];
    for (i = 0; i < CB_SIZE; i++) [circularBuffer[i] release];
    [super dealloc];
    return;
}
/*********************************/
@end
    
