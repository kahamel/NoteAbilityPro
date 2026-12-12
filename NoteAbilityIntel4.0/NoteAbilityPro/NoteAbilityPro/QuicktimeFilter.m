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
/*********************************/

@implementation QuicktimeFilter

#define NOTE_ARRAY_SIZE 512
#define NUM_DLS_CHANNELS 6

typedef unsigned int ChannelNoteArray[NUMCHANS+1][NOTE_ARRAY_SIZE];

static ChannelNoteArray channelNoteArrays[NUM_DLS_CHANNELS];
static ChannelNoteArray contimbreChannelNoteArray;
static ChannelNoteArray auChannelNoteArray;
static ChannelNoteArray au1ChannelNoteArray;
static ChannelNoteArray au2ChannelNoteArray;
static ChannelNoteArray au3ChannelNoteArray;
static ChannelNoteArray au4ChannelNoteArray;
static ChannelNoteArray au5ChannelNoteArray;

//static unsigned int channelNoteArray[NUMCHANS+1][NOTE_ARRAY_SIZE];
//static unsigned int auChannelNoteArray[NUMCHANS+1][NOTE_ARRAY_SIZE];
//static unsigned int au1ChannelNoteArray[NUMCHANS+1][NOTE_ARRAY_SIZE];
//static unsigned int au2ChannelNoteArray[NUMCHANS+1][NOTE_ARRAY_SIZE];
//static unsigned int au3ChannelNoteArray[NUMCHANS+1][NOTE_ARRAY_SIZE];
//static unsigned int au4ChannelNoteArray[NUMCHANS+1][NOTE_ARRAY_SIZE];
//static unsigned int au5ChannelNoteArray[NUMCHANS+1][NOTE_ARRAY_SIZE];

/*********************************/
- (id)init
{
    register int i;
    [super init];
    for (i = 0; i <= NUMCHANS; i++) {
            [self addNoteSender:[[MKNoteSender allocWithZone:[self zone]] init]];
    }
    [self addNoteReceiver:[[MKNoteReceiver allocWithZone:[self zone]] init]];
    return self;
}
/*********************************/
- realizeNote:(id)aNote fromNoteReceiver:(id)aNoteReceiver
{
    int patch = 0;
	int index;
	int control, adjustedPitch;
    int type = [aNote noteType];
    int pitch = [aNote parAsInt:MK_keyNum];
    int vel = [aNote parAsInt:MK_velocity];
    int channel = [aNote parAsInt:MK_midiChan];
    int gNum = 0;
	int outDevice = DLS1_OUT;
//    float bearing = 0.0;
//    int noteTag = [aNote noteTag];
	float fraction = 0.0;
	AudioSystem *whichAS = nil;
	ChannelNoteArray *whichArray = nil;
	ScoreView *score = [controller playingScore];
    if ([aNote isParPresent:MK_text]) {
		gNum = [aNote parAsInt:MK_text];
		if (gNum == -1) outDevice = NETWORK_OUT;
		else outDevice = [score outputDeviceOnStaff:gNum];
	}
	if (outDevice == QT_OUT && [player isRecording]) outDevice = DLS1_OUT;  // force it to play on DLS...
	switch (outDevice) {
		case MIDI_OUT:
#ifdef DEBUG_NA
			NSLog(@"MIDI OUT received by QTFilter...\n");
#endif
			break;
		case QT_OUT:
			break;
		case DLS1_OUT:
		case DLS2_OUT:
		case DLS3_OUT:
		case DLS4_OUT:
		case DLS5_OUT:
		case DLS6_OUT:
			adjustedPitch = pitch;
			if (pitch > 127) {
				fraction = ((float)(pitch & 0x00FF) / 256.0);
				adjustedPitch = (pitch >> 8);
				adjustedPitch %= 128;  // just to be sure...
			}
			if (fraction == 0.75) index = adjustedPitch * 4 + 3;
			else if (fraction == 0.5) index = adjustedPitch * 4 + 2;
			else if (fraction == 0.25) index = adjustedPitch * 4 + 1;
			else index = adjustedPitch * 4;
			whichArray = &(channelNoteArrays[(outDevice-DLS1_OUT)]);
			
			switch (type) {
				case MK_noteOn:
					[dlsController turnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction inModule:(outDevice-DLS1_OUT)];
					(*whichArray)[channel][index] = pitch;					
//					channelNoteArray[channel][index] = pitch;
					break;
				case MK_noteOff:
					(*whichArray)[channel][index] = 0;					
//					channelNoteArray[channel][index] = 0;
					[dlsController turnChannelNoteOffFrac:adjustedPitch :channel :fraction inModule:(outDevice-DLS1_OUT)];
					break;
				case MK_mute:
					if ([aNote isParPresent:MK_programChange]) {
						patch = [aNote parAsInt:MK_programChange];
						if (patch != MAXINT) {
							[dlsController changePatch:patch :channel inModule:(outDevice-DLS1_OUT)];
						}
					}
					else if ([aNote isParPresent:MK_controlChange]) {
						control = [aNote parAsInt:MK_controlChange];
						if (control == VOLUME_CONTROL) [dlsController changeVolume:[aNote parAsInt:MK_controlVal] :channel inModule:(outDevice-DLS1_OUT)];
						else if (control == PAN_CODE) [dlsController changePanLocation:[aNote parAsInt:MK_controlVal] :channel inModule:(outDevice-DLS1_OUT)];
						else if (control == SUSTAIN_PEDAL) [dlsController changePedal:[aNote parAsInt:MK_controlVal] :channel inModule:(outDevice-DLS1_OUT)];
						else if (control == MOD_CODE) [dlsController changeController:MOD_CODE :[aNote parAsInt:MK_controlVal] :channel inModule:(outDevice-DLS1_OUT)];
						else {
							[dlsController changeController:control :[aNote parAsInt:MK_controlVal] :channel inModule:(outDevice-DLS1_OUT)];
						}
					}
					else if ([aNote isParPresent:MK_phase]) {
						[[controller player] sendNetMessage:aNote fromScore:score];
					}
					else if ([aNote isParPresent:MK_freq]) {
						patch = [aNote parAsInt:MK_freq];
						[dlsController changeBank:patch forChannel:channel inModule:(outDevice-DLS1_OUT)];
					}
					else if ([aNote isParPresent:MK_bright]) {
						[[controller player] doPauseHook:aNote];
					}
					else if ([aNote isParPresent:MK_pitchBend]) {
						[dlsController changePitchBendRaw:[aNote parAsInt:MK_pitchBend] :channel inModule:(outDevice-DLS1_OUT)];
					}
					else if ([aNote isParPresent:MK_c2Phase]) {
						float vol = [aNote parAsDouble:MK_c2Phase];
						[dlsController changeVolume:(int)vol :channel inModule:(outDevice-DLS1_OUT)];
					}
					break;
			}
			break;
		case AU_OUT: 
		case AU1_OUT: 
		case AU2_OUT: 
		case AU3_OUT: 
		case AU4_OUT: 
		case AU5_OUT: 
			adjustedPitch = pitch;
			if (pitch > 127) {
				fraction = ((float)(pitch & 0x00FF) / 256.0);
				adjustedPitch = (pitch >> 8);
				adjustedPitch %= 128;  // just to be sure...
			}
			if (outDevice == AU_OUT) {
				whichAS = [dlsController audioSystem];
				whichArray = &auChannelNoteArray;
			}				
			else if (outDevice == AU1_OUT) {
				whichAS = [dlsController audioSystem1];
				whichArray = &au1ChannelNoteArray;
			}
			else if (outDevice == AU2_OUT) {
				whichAS = [dlsController audioSystem2];
				whichArray = &au2ChannelNoteArray;
			}
			else if (outDevice == AU3_OUT) {
				whichAS = [dlsController audioSystem3];
				whichArray =  &au3ChannelNoteArray;
			}
			else if (outDevice == AU4_OUT) {
				whichAS = [dlsController audioSystem4];
				whichArray =  &au4ChannelNoteArray;
			}
			else if (outDevice == AU5_OUT) {
				whichAS = [dlsController audioSystem5];
				whichArray = &au5ChannelNoteArray;
			}
			index = (pitch > 127 ? (adjustedPitch * 2) + 1 : adjustedPitch * 2);
			if (whichAS && whichArray) {
				switch (type) {
					case MK_noteOn:
						[whichAS auTurnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction];
						(*whichArray)[channel][index] = pitch;
						break;
					case MK_noteOff:
						(*whichArray)[channel][index] = 0;
						[whichAS auTurnChannelNoteOffFrac:adjustedPitch :channel :fraction];
						break;
					case MK_mute:
						if ([aNote isParPresent:MK_programChange]) {
							patch = [aNote parAsInt:MK_programChange];
							if (patch != MAXINT) {
								[whichAS auChangePatch:patch :channel];
							}
						}
						else if ([aNote isParPresent:MK_controlChange]) {
							control = [aNote parAsInt:MK_controlChange];
							if (control == VOLUME_CONTROL) [whichAS auChangeVolume:[aNote parAsInt:MK_controlVal] :channel];
							else if (control == PAN_CODE) [whichAS auChangePanLocation:[aNote parAsInt:MK_controlVal] :channel];
							else if (control == SUSTAIN_PEDAL) [whichAS auChangePedal:[aNote parAsInt:MK_controlVal]:channel];
							else if (control == MOD_CODE) [whichAS auChangeController:MOD_CODE :[aNote parAsInt:MK_controlVal] :channel];
							else [whichAS auChangeController:control :[aNote parAsInt:MK_controlVal] :channel];
						}
						else if ([aNote isParPresent:MK_freq]) {
							patch = [aNote parAsInt:MK_freq];
							[whichAS auChangeBank:patch forChannel:channel];
						}
						else if ([aNote isParPresent:MK_phase]) {
							[[controller player] sendNetMessage:aNote fromScore:score];
						}
						else if ([aNote isParPresent:MK_pitchBend]) {
							[whichAS auChangePitchBend:[aNote parAsInt:MK_pitchBend] :channel];
						}
						else if ([aNote isParPresent:MK_c2Phase]) {
							float vol = [aNote parAsDouble:MK_c2Phase];
							[whichAS auChangeVolume:(int)vol :channel];
						}
						break;
				}
			}
			break;
		case NETWORK_OUT:
			switch (type) {
				case MK_mute:
					if ([aNote isParPresent:MK_phase]) {
						[[controller player] sendNetMessage:aNote fromScore:score];
					}
					break;
			}
            break;
		case CONTIMBRE_OUT:
            adjustedPitch = pitch;
            if (pitch > 127) {
                fraction = ((float)(pitch & 0x00FF) / 256.0);
                adjustedPitch = (pitch >> 8);
                adjustedPitch %= 128;
            }
			index = (pitch > 127 ? (adjustedPitch * 2) + 1 : adjustedPitch * 2);
            int noteID;
			switch (type) {
 				case MK_noteOn:
                    
                    noteID = [aNote parAsInt:MK_cRatio];
                    
                   [[controller player] sendConTimbreOnMessage:aNote fromScore:score];
                    contimbreChannelNoteArray[channel][index] = noteID;
                   break;
				case MK_noteOff:
                    contimbreChannelNoteArray[channel][index] = 0;
                    [[controller player] sendConTimbreOffMessage:aNote fromScore:score];
                    break;
				case MK_mute:
                    if ([aNote isParPresent:MK_programChange]) {
                        [[controller player] setConTimbreProgramChange:aNote fromScore:score];
                    }
                    else if ([aNote isParPresent:MK_c2Phase]) {
                        [[controller player] sendConTimbreDynamic:aNote fromScore:score];
                    }

                    break;
				default: break;
			}
            break;
		default: break;
	}
	
    return aNote;
}
/*********************************/
// we only need one noteReceiver since all the data can come in one stream
/*********************************/
- (void)sendAllNotesOff
{
	register int i,j;
	int soundType;
	int pitch, adjustedPitch,chan;
	float fraction = 0.0;
	AudioSystem *whichAS = nil;
	ChannelNoteArray *whichArray = nil;
	ScoreView *score = [controller playingScore];
	int maxStaves = [score globalStaffCounter] +1 ;
	for (i = 0; i < maxStaves; i++) {
		soundType = [score outputDeviceOnStaff:i];
		chan = [score channelOnStaff:i];
		switch (soundType) {
			case MIDI_OUT:
				break;
			case QT_OUT:
				break;
			case DLS1_OUT:
			case DLS2_OUT:
			case DLS3_OUT:
			case DLS4_OUT:
			case DLS5_OUT:
			case DLS6_OUT:
				whichArray = &(channelNoteArrays[(soundType-DLS1_OUT)]);
				for (j = 0; j < NOTE_ARRAY_SIZE; j++) {
					if ((*whichArray)[chan][j] != 0) {
						pitch = (*whichArray)[chan][j];
						if (pitch > 127) {
							fraction = ((float)(pitch & 0x00FF) / 256.0);
							adjustedPitch = (pitch >> 8);
							[dlsController turnChannelNoteOffFrac:adjustedPitch :chan :fraction inModule:(soundType-DLS1_OUT)];
							(*whichArray)[chan][j] = 0;					

						}
						else {
							[dlsController turnChannelNoteOffFrac:pitch :chan :0.0 inModule:(soundType-DLS1_OUT)];
							(*whichArray)[chan][j] = 0;					
						}
					}
				}
				[dlsController changePedal:0 :chan inModule:(soundType-DLS1_OUT)];				
				break;
			case AU_OUT:
			case AU1_OUT:
			case AU2_OUT:
			case AU3_OUT:
			case AU4_OUT:
			case AU5_OUT:
				if (soundType == AU_OUT) {
					whichAS = [dlsController audioSystem];
					whichArray = &auChannelNoteArray;
				}
				else if (soundType == AU1_OUT) {
					whichAS = [dlsController audioSystem1];
					whichArray = &au1ChannelNoteArray;
				}
				else if (soundType == AU2_OUT) {
					whichAS = [dlsController audioSystem2];
					whichArray = &au2ChannelNoteArray;
				}
				else if (soundType == AU3_OUT) {
					whichAS = [dlsController audioSystem3];
					whichArray = &au3ChannelNoteArray;
				}
				else if (soundType == AU4_OUT) {
					whichAS = [dlsController audioSystem4];
					whichArray = &au4ChannelNoteArray;
				}
				else if (soundType == AU5_OUT) {
					whichAS = [dlsController audioSystem5];
					whichArray = &au5ChannelNoteArray;
				}
				if (whichAS && whichArray) {
					for (j = 0; j < NOTE_ARRAY_SIZE; j++) {
						if ((*whichArray)[chan][j] != 0) {
							pitch = (*whichArray)[chan][j];
							if (pitch > 127) {
								fraction = ((float)(pitch & 0x00FF) / 256.0);
								adjustedPitch = (pitch >> 8);
								[whichAS auTurnChannelNoteOffFrac:adjustedPitch :chan :fraction];
								(*whichArray)[chan][j] = 0;
							}
							else {
								[whichAS auTurnChannelNoteOffFrac:pitch :chan :0.0];
								(*whichArray)[chan][j] = 0;
							}
						}
					}
					[whichAS auChangePedal:0 :chan];
				}
				break;
            case CONTIMBRE_OUT:
                for (j = 0; j < NOTE_ARRAY_SIZE; j++) {
                    if (contimbreChannelNoteArray[chan][j] != 0) {
                        int noteID = contimbreChannelNoteArray[chan][j];
                        [[controller player] turnConTimbreOff:noteID :chan fromScore:score];
                        contimbreChannelNoteArray[chan][j] = 0;
                    }
                }
                break;

			default: break;
		}
	}
}
/*********************************/
#define NUM_DLS_MODULES 6
- (void)forceAllNotesOff
{
	register int i,j, k;
	int soundType;
	int chan;
	ScoreView *score = [controller playingScore];
	int maxStaves = [score globalStaffCounter] + 1;
	AudioSystem *whichAS;
	for (i = 0; i < maxStaves; i++) {
		soundType = [score outputDeviceOnStaff:i];
		chan = [score channelOnStaff:i];
		switch (soundType) {
			case MIDI_OUT:
				break;
			case QT_OUT:
//				for (j = 0; j < NUM_MIDI_NOTES; j++) {
//					turnChannelNoteOff(j, chan);
//				}
				break;
			case DLS1_OUT:
			case DLS2_OUT:
			case DLS3_OUT:
			case DLS4_OUT:
			case DLS5_OUT:
			case DLS6_OUT:
				for (k = 0; k < NUM_DLS_MODULES; k++) {
					for (j = 0; j < NUM_MIDI_NOTES; j++) {
						[dlsController turnChannelNoteOffFrac:j :chan :0.0 inModule:k];
					}
				}
				break;
			case AU_OUT:
				whichAS = [dlsController audioSystem];
				for (j = 0; j < NUM_MIDI_NOTES; j++) {
					[whichAS auTurnChannelNoteOffFrac:j :chan :0.0];
				}
				break;
			case AU1_OUT:
				whichAS = [dlsController audioSystem1];
				for (j = 0; j < NUM_MIDI_NOTES; j++) {
					[whichAS auTurnChannelNoteOffFrac:j :chan :0.0];
				}
				break;
			case AU2_OUT:
				whichAS = [dlsController audioSystem2];
				for (j = 0; j < NUM_MIDI_NOTES; j++) {
					[whichAS auTurnChannelNoteOffFrac:j :chan :0.0];
				}
				break;
			case AU3_OUT:
				whichAS = [dlsController audioSystem3];
				for (j = 0; j < NUM_MIDI_NOTES; j++) {
					[whichAS auTurnChannelNoteOffFrac:j :chan :0.0];
				}
				break;
			case AU4_OUT:
				whichAS = [dlsController audioSystem4];
				for (j = 0; j < NUM_MIDI_NOTES; j++) {
					[whichAS auTurnChannelNoteOffFrac:j :chan :0.0];
				}
				break;
			case AU5_OUT:
				whichAS = [dlsController audioSystem5];
				for (j = 0; j < NUM_MIDI_NOTES; j++) {
					[whichAS auTurnChannelNoteOffFrac:j :chan :0.0];
				}
				break;
			default: break;
		}
	}
}

/*********************************/
- (id)channelNoteReceiver:(unsigned)channel
{
    return [self noteReceiver];
}
/*********************************/
- (void)setController:(Controller *)theC
{
#ifdef DEBUG_NA
	NSLog(@"QTFilter has controller && dlsController\n");
#endif
	controller = theC;
	dlsController = [controller dlsController];
	player = [controller player];
}
/*********************************/
- (void)dealloc
{
    //fprintf(stderr, "DEALLOC QTFILTER\n");
	controller = nil;
//	audioSystem = nil;
	dlsController = nil;
	player = nil;
    [super dealloc];
    return;
}
/*********************************/
@end
    
