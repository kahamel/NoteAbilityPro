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
//#import "MKNote.h"
//#import "MKNoteSender.h"
//#import "MKNoteReceiver.h"
//#import "params.h"
#import "DLSFilter.h"
/*********************************/
#define DLSCONTROLLER [CONTROLLER dlsController]
#define AUDIOSYSTEM [DLSCONTROLLER audioSystem]
#define AUDIOSYSTEM1 [DLSCONTROLLER audioSystem1]
#define AUDIOSYSTEM2 [DLSCONTROLLER audioSystem2]
#define AUDIOSYSTEM3 [DLSCONTROLLER audioSystem3]
#define AUDIOSYSTEM4 [DLSCONTROLLER audioSystem4]
#define AUDIOSYSTEM5 [DLSCONTROLLER audioSystem5]

@implementation DLSFilter

#define QT_NOTE_ARRAY_SIZE 256
static unsigned int channelNoteArray[NUMCHANS+1][QT_NOTE_ARRAY_SIZE];
static unsigned int auChannelNoteArray[NUMCHANS+1][QT_NOTE_ARRAY_SIZE];
static unsigned int au1ChannelNoteArray[NUMCHANS+1][QT_NOTE_ARRAY_SIZE];
static unsigned int au2ChannelNoteArray[NUMCHANS+1][QT_NOTE_ARRAY_SIZE];
static unsigned int au3ChannelNoteArray[NUMCHANS+1][QT_NOTE_ARRAY_SIZE];
static unsigned int au4ChannelNoteArray[NUMCHANS+1][QT_NOTE_ARRAY_SIZE];
static unsigned int au5ChannelNoteArray[NUMCHANS+1][QT_NOTE_ARRAY_SIZE];
/*********************************/
- (id)init
{
/*
 register int i;
    self = [super init];
    if (self ) {
        [self addNoteSender:[[MKNoteSender alloc] init]];
        for (i = 0; i <= NUMCHANS; i++) {
            [self addNoteReceiver:[[MKNoteReceiver alloc] init]];
        }
        controller = CONTROLLER;
        dlsController = [CONTROLLER dlsController];
    }
 */
    return self;
}
/*********************************/
- realizeNote:(id)aNote fromNoteReceiver:(id)aNoteReceiver
{
/*
    int adjustedPitch;
    int type = [aNote noteType];
    int pitch = [aNote parAsInt:MK_keyNum];
    int vel = [aNote parAsInt:MK_velocity];
    int channel = [aNote parAsInt:MK_midiChan];
	int outDevice = DLS1_OUT;
	float fraction = 0.0;
	int index = [aNote noteTag] % 128;
	NSArray *nr = [self noteReceivers];
	int whichReceiver =  (int)[nr indexOfObject:aNoteReceiver];
	channel = whichReceiver;
	if (channel < 1 || channel > 16) channel = 1;
	[nr release];
	switch(outDevice) {
		case DLS1_OUT:
		case DLS2_OUT:
		case DLS3_OUT:
		case DLS4_OUT:
		case DLS5_OUT:
		case DLS6_OUT:
			adjustedPitch = pitch;
			switch (type) {
				case MK_noteOn:
					[dlsController turnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction inModule:(outDevice-DLS1_OUT)];
					channelNoteArray[channel][index] = pitch;
					break;
				case MK_noteOff:
					pitch = channelNoteArray[channel][index];
					channelNoteArray[channel][index] = 0;
					[dlsController turnChannelNoteOffFrac:pitch :channel :fraction inModule:(outDevice-DLS1_OUT)];
					break;
				case MK_mute:
					break;
			}
			break;
		case AU_OUT: 
			adjustedPitch = pitch;
			switch (type) {
				case MK_noteOn:
					[AUDIOSYSTEM auTurnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction];
					auChannelNoteArray[channel][index] = pitch;
					break;
				case MK_noteOff:
					pitch = auChannelNoteArray[channel][index];
					auChannelNoteArray[channel][index] = 0;
					[AUDIOSYSTEM auTurnChannelNoteOffFrac:pitch :channel :fraction];
					break;
				case MK_mute:
					break;
			}
			break;
		case AU1_OUT: 
			adjustedPitch = pitch;
			switch (type) {
				case MK_noteOn:
					[AUDIOSYSTEM1 auTurnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction];
					au1ChannelNoteArray[channel][index] = pitch;
					break;
				case MK_noteOff:
					pitch = auChannelNoteArray[channel][index];
					au1ChannelNoteArray[channel][index] = 0;
					[AUDIOSYSTEM1 auTurnChannelNoteOffFrac:pitch :channel :fraction];
					break;
				case MK_mute:
					break;
			}
			break;
		case AU2_OUT: 
			adjustedPitch = pitch;
			switch (type) {
				case MK_noteOn:
					[AUDIOSYSTEM2 auTurnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction];
					au2ChannelNoteArray[channel][index] = pitch;
					break;
				case MK_noteOff:
					pitch = auChannelNoteArray[channel][index];
					au2ChannelNoteArray[channel][index] = 0;
					[AUDIOSYSTEM2 auTurnChannelNoteOffFrac:pitch :channel :fraction];
					break;
				case MK_mute:
					break;
			}
			break;
		case AU3_OUT: 
			adjustedPitch = pitch;
			switch (type) {
				case MK_noteOn:
					[AUDIOSYSTEM3 auTurnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction];
					au3ChannelNoteArray[channel][index] = pitch;
					break;
				case MK_noteOff:
					pitch = auChannelNoteArray[channel][index];
					au3ChannelNoteArray[channel][index] = 0;
					[AUDIOSYSTEM3 auTurnChannelNoteOffFrac:pitch :channel :fraction];
					break;
				case MK_mute:
					break;
			}
			break;
		case AU4_OUT: 
			adjustedPitch = pitch;
			switch (type) {
				case MK_noteOn:
					[AUDIOSYSTEM4 auTurnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction];
					au4ChannelNoteArray[channel][index] = pitch;
					break;
				case MK_noteOff:
					pitch = auChannelNoteArray[channel][index];
					au4ChannelNoteArray[channel][index] = 0;
					[AUDIOSYSTEM4 auTurnChannelNoteOffFrac:pitch :channel :fraction];
					break;
				case MK_mute:
					break;
			}
			break;
		case AU5_OUT: 
			adjustedPitch = pitch;
			switch (type) {
				case MK_noteOn:
					[AUDIOSYSTEM5 auTurnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction];
					au5ChannelNoteArray[channel][index] = pitch;
					break;
				case MK_noteOff:
					pitch = auChannelNoteArray[channel][index];
					au5ChannelNoteArray[channel][index] = 0;
					[AUDIOSYSTEM5 auTurnChannelNoteOffFrac:pitch :channel :fraction];
					break;
				case MK_mute:
					break;
			}
			break;
			
	}
 */
    return aNote;
}
/*********************************/
// we only need one noteReceiver since all the data can come in one stream
/*********************************/
- (void)sendAllNotesOff
{
	register int i,j;
//	int soundType;
	int pitch, adjustedPitch;
	float fraction = 0.0;
	for(i = 1; i <= NUMCHANS; i++) {
		for (j = 0; j < QT_NOTE_ARRAY_SIZE; j++) {
			if (channelNoteArray[i][j] != 0) {
				pitch = channelNoteArray[i][j];
				if (pitch > 127) {
					fraction = ((float)(pitch & 0x00FF) / 256.0);
					adjustedPitch = (pitch >> 8);
					[dlsController turnChannelNoteOffFrac:adjustedPitch :i :fraction inModule:0];  // this filter only uses module 1
					channelNoteArray[i][j] = 0;
				}
				else {
					[dlsController turnChannelNoteOffFrac:pitch : i :0.0 inModule:0];  // this filter only uses module 1
					channelNoteArray[i][j] = 0;
				}
			}
		}
	}
}
/*********************************/
- (void)dealloc
{
}
/*********************************/
@end
    
