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

/*
smart follower protocol...
we could take the event number and beatPos and just look for the next event in the top staff (or top 2 staves)
if the next event has not happened, and we are reaching the next position we should stop...

*/
#import "NWAll.h"

/***************************/
#define STRINGVAL(_x) [stringTable valueForStringKey:_x]
#define MIDI_CHANNELS 16
#define MIDI_IN_CHANNEL 1


float lastGlobalTime = -1.0;

static float prevConductorSec = 0.0;
static int ctNoteID = 0;
#define MIN_COND_TIME 0.1
/**************************/

/**************************/
#define QUARTER_TONE_UP 1.029297
#define QUARTER_TONE_DOWN 0.971537
#define NO_BEND 0x2000
#define LOW_VEL 40
#define LOW_AMP -10.0
#define MIDI_TIME_DELAY 0.341  // SYNC DELAY IN SECONDS
#define NUM_DSP_VOICES 8       // ALLOCATE 8 VOICES ON DSP
#define SYSEX_START 240
#define SYSEX_STOP 247
#define ARG_SIZE 16
#define NO_ARG -1
#define ASCII_SPACE 32
#define START_CHANNEL 7   // there are now 7 channels that are taken.... (6 AU..s)
#define MAX_MIDI_PORTS 16
#define NO_MIDI -1
#define NO_DRIVER -1
#define NUM_BANKS 8

/***************************/
@implementation Player

/***************************/
@synthesize controller, chooser, dlsController;
/***************************/
BOOL gChoosingInstrument = NO;
BOOL gSMFEvaluateTempo = NO;
/***************************/
static float deltaTime = 0.0;
static int activeMIDIOutputs = 0;
static int lastEvent = 0;
static float currentTempo = 60.0;
static BOOL firstEvent = YES;
static int midiMatrixSetting = NO_MIDI;


/*
 The bankArray holds the bank number in order a through g) these are
 syncd with the endPointArray in the midiController
 */

/***********************************/
static int bankArray[NUM_BANKS]= {NO_DRIVER, NO_DRIVER, NO_DRIVER, NO_DRIVER, NO_DRIVER, NO_DRIVER, NO_DRIVER, NO_DRIVER};
static int activeMIDIOuts[MAX_MIDI_PORTS]= {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}; 
/***************************/
/*
Make sure that the MIDI output objects are closed to MIDI input except in cases where the 
MIDI input and the MIDI output are on the same device....
if the same port is being used for both, Open it for input and output...
*/
/***************************/
static int getNextID(void)
{
	if (ctNoteID > 32000) ctNoteID = 0;
	ctNoteID++;
	return ctNoteID;
}
/*************************/
static int findBank(int bNum)
{
	if (bNum >= 0 && bNum < NUM_BANKS) return bankArray[bNum];
	return NO_DRIVER;
}
/**************************/
- (id)init
{
	self = [super init];
    if (self) {
        isRecording = NO;
        scorePlaying = NO;
        lockStop = NO;
        defaultConductor = [[KHConductor alloc] init];
        score = [[KHScore alloc] init];
        midiMatrixSetting = [[CONTROLLER getPreferences] midiMatrixSetting];
        midiController = [[MIDIController alloc] init];  // sets up MIDI Clients
         midiController.player = self;
         if ([CONTROLLER midiOn]) {
             if (midiMatrixSetting != NO_MIDI && midiMatrixSetting < [[midiController driversIn] count])
                 [midiController connectToInputDriverNumber:midiMatrixSetting];
         }
        [self loadDrivers];
        [self readMidiOutPreferences];
        argList = [[NSMutableArray alloc] initWithCapacity:4];
        deltaTime = 0.0;
        shouldUpdateTempo = NO;
       netConnector = [[NetConnector alloc] init];
       [netConnector createListener];
        scoreFollowingTempo = 60.0;
        tempoList = [[NSMutableArray alloc] initWithCapacity:4];
        minTrackingTime = MIN_COND_TIME;
        sfArray =  [[NSMutableArray alloc] initWithCapacity:4];
        sfVolumeArray = [[NSMutableArray alloc] initWithCapacity:4];
        beatPosArray = [[NSMutableArray alloc] initWithCapacity:16];
        followArrayCounter = 0;
        linkedToStaff = NO;
        channelCounter = START_CHANNEL;
         [self startKeyboardPlayer];
    }
    return self;
}
/** create a midi object for each midi port and retain it until the end' */
/**************************/
- (void)reloadAllPorts
{
    int proc = [CONTROLLER midiProc];
    if (proc == PLAYBACK) [self stopPlayBack];
    if (proc == KEYBOARD) [self stopKeyboardPlayer];
//	[self disposeAllMidiObjects];
//	[self clearMidiOutputs];
	midiMatrixSetting = [[CONTROLLER getPreferences] midiMatrixSetting];
	[self loadDrivers];
}
/**************************/
- (void)loadDrivers
{
    [midiController getInputSources];
    [midiController getOutputSources];
}
/**************************/
- (void)disposeAllMidiObjects
{
    NSLog(@"MIDI REMOVED");
/*
 if (midi) [self reallyKillMidi:midi];
	if (midiOut1) [self reallyKillMidi:midiOut1];
	if (midiOut2) [self reallyKillMidi:midiOut2];
	if (midiOut3) [self reallyKillMidi:midiOut3];
	if (midiOut4) [self reallyKillMidi:midiOut4];
	if (midiOut5) [self reallyKillMidi:midiOut5];
	if (midiOut6) [self reallyKillMidi:midiOut6];
	if (midiOut7) [self reallyKillMidi:midiOut7];
 */
}
/**************************/
- (void)clearMidiOutputs
{
    NSLog(@"MIDI REMOVED");
/*
	midiOut1 = nil;
	midiOut2 = nil;
	midiOut3 = nil;
	midiOut4 = nil;
	midiOut5 = nil;
	midiOut6 = nil;
	midiOut7 = nil;
	midiOut8 = nil;
	midi = nil;
 */
}
/**************************/
/***********************************/
- (void)clearActiveMidi
{
	int i;
	for (i= 0; i < NUM_BANKS; i++) bankArray[i] = NO_DRIVER;
	activeMIDIOutputs = 0;
	for (i = 0; i < MAX_MIDI_PORTS; i++) activeMIDIOuts[i] = 0;
}
/***********************************/
- (void)sendMidiPatch:(int)pNum to:(int)bank :(int)chan
{
    NSLog(@"MIDI removed sendMidiPatch");
/*
 MKMidi *midiObj;
	MKNote *aNote;
	if (chan < 0) chan = 1;
	if (chan > 16) chan = 16;
	if ([controller midiOn]) {
            midiObj = [self midiDeviceForBank:bank];
            if (midiObj) {
                aNote = [[MKNote alloc] initWithTimeTag:0.0];
                [aNote setPar:MK_midiChan toInt:chan];
                [aNote setPar:MK_programChange toInt:pNum];
                [MKConductor lockPerformance];
                [[midiObj channelNoteReceiver:chan] receiveNote:aNote];
                [MKConductor unlockPerformance];
                [aNote release];
            }
	}
 */
}

/***********************************/
/* bankArray holds the driver index for each bank */
/* bank a would be bank[0], bank b would be bank[1] */
/* activeMIDIOutputs have info on which drivers are active (in order) */
/***********************************/
- (void)readMidiOutPreferences
{
    register int i;
    int bank;
	activeMIDIOutputs = 0;
    for (i = 0; i < MAX_MIDI_PORTS; i++) {
		bank = [[CONTROLLER getPreferences] getEnabledPortsAt:i];
		if (bank != 0) { 
			if (i < [[midiController driversOut] count]) {
				activeMIDIOuts[i] = bank;
				activeMIDIOutputs += pow(2, i);
				bankArray[bank-1] = i;
			}
			else {
				[CONTROLLER setPortsAt:i with:0];
			}					
		}
		else activeMIDIOuts[i] = 0;
    }
}
/******************************/
- (void)changeMidiOutPort:(int)index :(int)bank
{
	bankArray[bank] = index;
	activeMIDIOuts[index] = bank+1;
	
}
/******************************/
- (void)calcActiveMidiOuts
{
	int i;
	int value;
	activeMIDIOutputs = 0;
	for (i = 0; i < MAX_MIDI_PORTS; i++) {
		if (i < [[midiController driversOut] count]) {
			value = bankArray[i];
			if (value > -1) activeMIDIOutputs += pow(2, value);
		}
	}
}
/******************************/
- (void)setMidiPortWith:(int)index
{
	midiMatrixSetting = index;
    [midiController connectToInputDriverNumber:midiMatrixSetting];
}
/**************************/
/**************************/
/**************************/
/*
- (MKMidi *)midiDeviceForBank:(int)bank
{
    NSLog(@"MIDI REMOVED");
	int device = findBank(bank);
	switch(device) {
		case 0: return midiOut1;
		case 1: return midiOut2;
		case 2: return midiOut3;
		case 3: return midiOut4;
		case 4: return midiOut5;
		case 5: return midiOut6;
		case 6: return midiOut7;
		case 7: return midiOut8;
	}
	return nil;
}
 */
/*
- (void)midiOutToChannel:(int)channel :(MKNote*)note
{
	int chan = channel % 16;
    int bank = (channel-1) / 16;
	int device = findBank(bank);
	switch(device) {
		case 0: if (midiOut1) [[midiOut1 channelNoteReceiver:chan] receiveNote:note]; break;
		case 1: if (midiOut2) [[midiOut2 channelNoteReceiver:chan] receiveNote:note]; break;
		case 2: if (midiOut3) [[midiOut3 channelNoteReceiver:chan] receiveNote:note]; break;
		case 3: if (midiOut4) [[midiOut4 channelNoteReceiver:chan] receiveNote:note]; break;
		case 4: if (midiOut5) [[midiOut5 channelNoteReceiver:chan] receiveNote:note]; break;
		case 5: if (midiOut6) [[midiOut6 channelNoteReceiver:chan] receiveNote:note]; break;
		case 6: if (midiOut7) [[midiOut7 channelNoteReceiver:chan] receiveNote:note]; break;
		case 7: if (midiOut8) [[midiOut8 channelNoteReceiver:chan] receiveNote:note]; break;
	}
}
*/
/**************************/
/**************************/
/**************************/
- (void)playSingleNote:(int)keyNum for:(float)dur inScore:(ScoreView *)theScore
{
	int vel = [controller currentVel];
	int gNum, channel, trans, outDevice, bank;
    if ([controller midiProc] != KEYBOARD) {
		if ([controller midiProc] == PLAYBACK) [self stopScore];
		else [self startKeyboardPlayer];
    }
	if (theScore) {
    	gNum = [theScore gStaffNumber];
    	channel = [theScore getChannelOfGStaff:gNum];
   		trans = [theScore playbackTransAt:gNum];
		outDevice = [theScore outputDeviceOnStaff:gNum];
		bank = [theScore getBankAt:gNum];
		keyNum = [theScore checkPercussionMap:keyNum :channel :bank];
		keyNum += trans;
	}
	else {
		gNum = 0;
		channel = 1;
		trans = 0;
		outDevice = DLS1_OUT;
		bank = 0;
	}
	switch (outDevice) {
		case MIDI_OUT:
			if ([controller midiOn]) {
            //  INSERT THE MIDI PLAYNOTE ROUTINES HERE
            }
			break;
		case QT_OUT:
			outDevice = DLS1_OUT;
		case DLS1_OUT:
		case DLS2_OUT:
		case DLS3_OUT:
		case DLS4_OUT:
		case DLS5_OUT:
		case DLS6_OUT:
		case AUDIO_OUT:
		case NETWORK_OUT:
			if ([controller dlsOn] && dlsController) {
				[dlsController playNote:keyNum :vel :channel for:dur inModule:outDevice-DLS1_OUT];
			}
			break;
		case AU_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem] auPlayNote:keyNum :vel :channel for:dur];
			}
			break;
		case AU1_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem1] auPlayNote:keyNum :vel :channel for:dur];
			}
			break;
		case AU2_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem2] auPlayNote:keyNum :vel :channel for:dur];
			}
			break;
		case AU3_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem3] auPlayNote:keyNum :vel :channel for:dur];
			}
			break;
		case AU4_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem4] auPlayNote:keyNum :vel :channel for:dur];
			}
			break;
		case AU5_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem5] auPlayNote:keyNum :vel :channel for:dur];
			}
			break;
	}
}
/**************************/

- (void)playPercussionAt:(int)pitch :(int)bank :(int)onChannel onDevice:(int)dev
{
//	int gChan = bank * 16 + onChannel;
	switch (dev) {
		case MIDI_OUT:
			if ([controller midiOn]) {
			}
			break;
		case QT_OUT:
            dev = DLS1_OUT;
		case DLS1_OUT:
		case DLS2_OUT:
		case DLS3_OUT:
		case DLS4_OUT:
		case DLS5_OUT:
		case DLS6_OUT:
			if ([controller dlsOn] && dlsController) {
				[dlsController playPercussion:pitch :bank :onChannel inModule:dev - DLS1_OUT]; 
			}
			break;
		case AU_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem] auPlayPercussion:pitch :bank :onChannel]; 
			}
			break;
		case AU1_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem1] auPlayPercussion:pitch :bank :onChannel ]; 
			}
			break;
		case AU2_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem2] auPlayPercussion:pitch :bank :onChannel ];  
			}
			break;
		case AU3_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem3] auPlayPercussion:pitch :bank :onChannel ];
			}
			break;
		case AU4_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem4] auPlayPercussion:pitch :bank :onChannel ];  
			}
			break;
		case AU5_OUT:
			if ([controller dlsOn] && dlsController) {
				[[dlsController audioSystem5] auPlayPercussion:pitch :bank :onChannel ];
			}
			break;
	}
} 		
/**************************/
- (void)startKeyboardPlayer
{
    int proc = [controller midiProc];
    if (proc != KEYBOARD) {
        [controller setMidiProc:KEYBOARD];
        scorePlaying = NO;
		if ([controller dlsOn] && dlsController) {
			[dlsController startAudio];
		}
    }
}
/**************************/
- (void)afterPerformance
{
}
/**************************/
- (void)stopKeyboardPlayer
{
}
/**************************/
- (void)setController:(Controller *)theController
{	
	controller = theController;
}
/**************************/
- (void)clearPerformer
{
	if (scheduler) [scheduler releaseEventList];
}
/**************************/
- (void)trashScore:(id)byeScore
{
    [byeScore releaseNotes];
    [byeScore removeAllParts];
    score = nil;
}
/**************************/
static int prevKeySig = 0;
static int prevNum = 0;
static int prevDenom = 0;

- (void)addTimeSig:(float)startTime :(int)mNum :(id)mInfo
{
    NSString *hexText;
    KHNote *aNote, *aNote2;
    int num, denom, denom2, tick, keySig;
    NSMutableArray *parts = [score parts];
    KHPart *aPart = [parts objectAtIndex:0];
    keySig = [mInfo keySigOn:0];
    num = [mInfo numBeats];
    denom = [mInfo typeBeats];
    if (mNum == 0 || prevNum != num || prevDenom != denom) {
        switch (denom) {
            case 1: denom2 = 0; tick = 48; break;
            case 2: denom2 = 1; tick = 48; break;
            case 4: denom2 = 2; tick = 24; break;
            case 8: denom2 = 3; tick = 12; break;
            case 16: denom2 = 4; tick = 6; break;
            case 32: denom2 = 5; tick = 3; break;
            default: denom2 = 2; tick = 24; break;
        }
        hexText = [NSString stringWithFormat:@"%d %d %d 8", num, denom2, tick];
        aNote = [[KHNote alloc] initWithTimeTag:startTime];
        [aNote setMessage:hexText];
        [aNote setNoteType:KH_timeSignature];
        [aPart addNote:aNote];
        prevNum = num;
        prevDenom = denom;
    }
    num = keySig;
    if (mNum == 0 || keySig != prevKeySig) {
        hexText = [NSString stringWithFormat:@"%d 0", num];
        aNote2 = [[KHNote alloc] initWithTimeTag:startTime];
        [aNote2 setMessage:hexText];
        [aNote2 setNoteType:KH_keySignature];
        [aPart addNote:aNote2];
        prevKeySig = keySig;
    }
}
/**************************/ // KAH -- CLEAN TO PLAY REMOTELY...
- (void)initializeScore:(float)tempo :(NSString *)title
{
    KHPart *aPart = [[KHPart alloc] init];
    [self resetChannelCounter];                    // for soundfiles...
    [dlsController clearAllMixerConnections];    // for soundfiles...
    KHNote *aNote = [[KHNote alloc] initWithTimeTag:0];
    KHNote *scoreNote = [[KHNote alloc] initWithTimeTag:0];
    aNote.noteType = KH_info;
    aNote.tempo = tempo;
    scoreNote.message = title;
    aNote.midiChan = 0;
    scoreNote.noteType = KH_info;
    scoreNote.tempo = tempo;
    scoreNote.message = title;
    scoreFollowingTempo = tempo;
    bpfTempo = tempo;
    bpfMetroSpeed = 60.0;
    lastEvent = 0;
    firstEvent = YES;
    [self trashScore:score];
    score = [[KHScore alloc] init];
    [score setMidifilesEvaluateTempo:NO];
    [score setInfoNote:scoreNote];
    [aPart setInfoNote:aNote];
    [score addPart:aPart];
    scheduler = [[Scheduler alloc] init];
}
/**************************/
- (KHScore *)getScore
{
    return score;
}
/**************************/
- (void)sortScore  // we only need to sort the score if we are saving a MIDI file
{
    if ([controller activity] == SAVING_FILE ) {
        NSMutableArray *pList = [score parts];
        NSEnumerator *enum1 = [pList objectEnumerator];
        KHPart *aPart;
        while ((aPart = [enum1 nextObject])) {
            if ([aPart noteCount]) {
                [aPart sort];
            }
        }
    }
}
/**************************/
- (void)setupVoice:(int)vNumber :(ScoreView *)theScore
{
    KHPart *aPart = [[KHPart alloc] init];
    KHNote *aNote = [[KHNote alloc] initWithTimeTag:0];
    int vPer = [theScore voicesPerStaff];
    [aNote setMidiChan:[theScore getChannelOfGStaff:(vNumber / vPer)]];
    [aNote setStaffID:(vNumber / vPer)];
    aNote.noteType = KH_info;
    aNote.message = [theScore getStaffLabelFromVoice:vNumber];
    [aPart setInfoNote:aNote];
    // could also include the track name
    [score addPart:aPart];
}
/**************************/
- (float)adjustQuarterTone:(double)freq :(int)acc 
{
    switch(acc) {
        case THREEQ_SHARP: return (freq * QUARTER_TONE_UP);
        case ONEQ_SHARP: return (freq * QUARTER_TONE_DOWN);	
        case ONEQ_FLAT: return (freq * QUARTER_TONE_UP);
        case THREEQ_FLAT: return (freq * QUARTER_TONE_DOWN);
    }
    return freq;
}
/**************************/
- (void)addANote:note :(int)key :(float)duration :(int)vel at:(float)time inVoice:(int)vNumber
{
    KHNote *aNote;
    KHNote *aNote2;
    NSMutableArray *parts = [score parts];
    KHPart *aPart = [parts objectAtIndex:vNumber+1];
    ScoreView *theScore = [controller scoreView];
    int adjustedPitch;
    float adjustment = 0.0;
    int gNum = [[note staffAssoc] gStaffNum];
    int acc = [note accidental];
    int channel = [theScore getChannelOfGStaff:gNum];
    int rawChannel = [theScore channelOnStaff:gNum];
    int bank = [theScore getBankAt:gNum];
    int soundMessage = [theScore outputDeviceOnStaff:gNum];
    if ([controller scoreView] && soundMessage == DLS3_OUT) key = [theScore checkPercussionMap:key :channel :bank];
    adjustedPitch = key;
    if (soundMessage == NOTHING_OUT || soundMessage == AUDIO_OUT) {}
    else if (soundMessage == NETWORK_OUT) {
        if ([note isExtendedNote] && [controller activity] != SAVING_FILE && [controller shouldPlayMax]) {
            [self addMaxExtendedNote:note inVoice:vNumber at:time];
        }
    }
    else if (soundMessage == MIDI_OUT) {
        if ([note isExtendedNote] && [controller activity] != SAVING_FILE && [controller shouldPlayMax]) {
            [self addMaxExtendedNote:note inVoice:vNumber at:time];
        }
        else {
             aNote = [[KHNote alloc] initWithTimeTag:time];
            [aNote setNoteType:KH_noteOn];
            [aNote setKeyNum:adjustedPitch];
            [aNote setMidiChan:rawChannel];
            [aNote setNoteTag:key];
            [aNote setVelocity:vel];
            [aNote setStaffID:gNum];
            [aPart addNote:aNote];
            if (acc >= THREEQ_FLAT) {
            }
            aNote2 = [[KHNote alloc] initWithTimeTag:time+duration];
            [aNote2 setNoteType:KH_noteOff];
            [aNote2 setNoteTag:key];
            [aNote2 setKeyNum:adjustedPitch];
            [aNote2 setVelocity:0];
            [aNote2 setStaffID:gNum];
            [aNote2 setMidiChan:rawChannel];
            [aPart addNote:aNote2];
        }
    }
    else if (soundMessage == QT_OUT || (soundMessage >= DLS1_OUT && soundMessage <= DLS6_OUT) || (soundMessage >= AU_OUT && soundMessage <= AU5_OUT )) {

        aNote = [[KHNote alloc] initWithTimeTag:time];
        [aNote setNoteType:KH_noteOn];
        if ((acc >= THREEQ_FLAT && acc <= THREEQ_SHARP) && [controller activity] != SAVING_FILE) {
            adjustment = 0.5;
            if (acc == ONEQ_SHARP || acc == THREEQ_FLAT) key--;
            adjustedPitch = (key << 8) + 100;
         }
        else if ((acc >= TQFLATD || acc <= NATARROWU) && [controller activity] != SAVING_FILE) {
            if (acc == TQFLATD) {
                key--;
                adjustedPitch = (key << 8) + 50;
            }
            else if (acc == TQFLATU) {
                key--;
                adjustedPitch = (key << 8) + 150;
            }
            else if (acc == FLATD) {
                key--;
                adjustedPitch = (key << 8) + 150;
            }
            else if (acc == FLATU) {
                adjustedPitch = (key << 8) + 50;
            }
            else if (acc == QFLATD) {
                adjustedPitch = (key << 8) + 50;
            }
            else if (acc == QFLATU) {
                adjustedPitch = (key << 8) + 150;
            }
            else if (acc == NATD || acc == NATARROWD) {
                key--;
                adjustedPitch = (key << 8) + 150;
            }
            else if (acc == NATU || acc == NATARROWU) {
                adjustedPitch = (key << 8) + 50;
            }
            else if (acc == QSHARPD) {
                key--;
                adjustedPitch = (key << 8) + 50;
            }
            else if (acc == QSHARPU) {
                key--;
                adjustedPitch = (key << 8) + 150;
            }
            else if (acc == SHARPD) {
                key--;
                adjustedPitch = (key << 8) + 150;
            }
            else if (acc == SHARPU) {
                adjustedPitch = (key << 8) + 50;
            }
            else if (acc == TQSHARPD) {
                adjustedPitch = (key << 8) + 50;
            }
            else if (acc == TQSHARPU) {
                adjustedPitch = (key << 8) + 150;
            }
        }
        [aNote setNoteTag:key];
        [aNote setKeyNum:adjustedPitch];
        [aNote setMidiChan:rawChannel];
        [aNote setVelocity:vel];
        [aNote setStaffID:gNum];

        if ([[CONTROLLER getPreferences] colourNotes]) {
             [aNote setNoteLink:note];
        }
 
        [aPart addNote:aNote];
        
        
        aNote2 = [[KHNote alloc] initWithTimeTag:time+duration];
        [aNote2 setNoteType:KH_noteOff];
        [aNote2 setNoteTag:key];
        [aNote2 setKeyNum:adjustedPitch];
        [aNote2 setMidiChan:rawChannel];
        [aNote2 setVelocity:0];
        [aNote2 setStaffID:gNum];
        
        if ([[CONTROLLER getPreferences] colourNotes]) {
            [aNote setNoteLink:note];
        }

        [aPart addNote:aNote2];
    }
}
/**************************/
- (void)addLastMessageAt:(float)endTime
{
    KHNote *endNote = [[KHNote alloc] initWithTimeTag:endTime + 1.0];
    NSMutableArray *parts = [score parts];
    KHPart *aPart = [parts objectAtIndex:1];
    [endNote setNoteType:KH_pitchBend];
    [endNote setValue1:NO_BEND];
    [endNote setMidiChan:1];
    [aPart addNote:endNote];
    [scheduler addEvent:STOP_SCORE at:endTime with:0];
}
/**************************/
- (void)addScrollTo:(int)pNum at:(float)time;
{
    if ([controller shouldScrollOnPlayback]) {
        if (pNum < [[[controller scoreView] pageList] count]) {
            [scheduler addEvent:JUMP_PAGE at:time with:pNum];
        }
    }
}
/**************************/
- (void)addTempoNoteChange:(int)noteType at:(float)time
{
	[scheduler addEvent:CHANGE_TEMPONOTE at:time with:noteType];
}
/**************************/
- (void)addTempoChange:(float)newTempo at:(float)time /// KH __ CHECK THIS!!!!!!
{
    NSMutableArray *parts;
    KHPart *aPart;
    KHNote *aNote;
    register int i;
    [scheduler addFloatEvent:UPDATE_TEMPO at:time with:newTempo];
    if ([controller activity] == SAVING_FILE) {
        parts = [score parts];
        if (gSMFEvaluateTempo) {
            for (i = 0; i < [parts count]; i++) {
                aPart = [parts objectAtIndex:i];
                aNote = [[KHNote alloc] initWithTimeTag:time];
                [aNote setNoteType:KH_tempo];
                [aNote setTempo:(double)newTempo];
                [aPart addNote:aNote];
            }
        }
        else {
            aPart = [parts objectAtIndex:0];
            aNote = [[KHNote alloc] initWithTimeTag:time];
            [aNote setNoteType:KH_tempo];
            [aNote setTempo:(double)newTempo];
            [aPart addNote:aNote];
        }
    }
    else {
        aPart = [parts objectAtIndex:1];
        aNote = [[KHNote alloc] initWithTimeTag:time];
        [aNote setStaffID:0];
        [aNote setNoteType:KH_tempo];
        [aNote setTempo:(double)newTempo];
        [(KHPart *)[[score parts] objectAtIndex:0] addNote:aNote];    }
}
/**************************/
- (void)changeScoreTempoRemote:(NSNumber *)newTempo
{
    if ([defaultConductor inPerformance]) {
        [defaultConductor setTempo:[newTempo floatValue]];
    }
    playbackTempo = [newTempo floatValue];
}
/**************************/
- (void)changeScoreTempo:(float)newTempo
{
     if ([defaultConductor inPerformance]) {
        [defaultConductor setTempo:newTempo];
    }
    playbackTempo = newTempo;
}
/**************************/
/**************************/
- (void)modMinTrackingTime:(float)newTime
{
	minTrackingTime = newTime;	
}
/**************************/
- (void)adjustMinTrackingTime:(float)newTime
{
	minTrackingTime = newTime;
	[[CONTROLLER minTrackingTimeOutlet] setFloatValue:newTime];
}
/**************************/
- (void)setTrackingMode:(int)newMode
{
	[netConnector setFollowValue:newMode];
	[[CONTROLLER followMethodOutlet] selectCellWithTag:newMode];
}
/**************************/
- (void)setLatency:(int)newLatency
{
	[netConnector setLatencyValue:newLatency];
	[[CONTROLLER latencyOutlet] setIntValue:newLatency];
	[[CONTROLLER latencySlider] setIntValue:newLatency];
}
/**************************/
- (void)setEventJumps:(int)newJumps
{
	[netConnector setEventJumps:newJumps];
	[[CONTROLLER eventJumpsOutlet] setIntValue:newJumps];
}
/**************************/
- (void)setEventErrors:(int)newErrors
{
	[netConnector setEventErrors:newErrors];
	[[CONTROLLER eventErrorsOutlet] setIntValue:newErrors];
}
/**************************/
- (void)setTempo:(NSTimer *)timer
{
    NSNumber *aNumber = [timer userInfo];
    float newTempo = [aNumber floatValue];
    if ([defaultConductor inPerformance]) {
        
        [defaultConductor  setTempo:(double)newTempo];
        
        bpfTempo = newTempo;
    }
    playbackTempo = newTempo;
}
/**************************/
- (void)simpleResetTempo:(NSTimer *)timer
{
    if ([defaultConductor inPerformance]) {
        [defaultConductor setTempo:scoreFollowingTempo];
        currentTempo = scoreFollowingTempo;
        playbackTempo = scoreFollowingTempo;
    }
}
/**************************/
- (void)rampTempoFrom:(float)start to:(float)end inTime:(float)dur
{	
    float diff = (end - start) / 5.0;
    NSNumber *aNum;
    float tDiff = dur / 5.0;
    int i;
    if (end != bpfTempo) {
        for (i = 1; i < 5; ++i) {
            aNum = [NSNumber numberWithFloat:start + (diff * i)];
            [NSTimer scheduledTimerWithTimeInterval:(tDiff * i) target:self selector:@selector(setTempo:) userInfo:aNum repeats:NO];
        }
    }
}
/**************************/
- (void)linkStaff:(int)whichStaff :(int)toStaff
{
	id firstNote, prevNote;
	float beatPos;
	int i;
	whichStaff--;
	toStaff--;
 	ScoreView *theScore = [controller playingScore];
    if (theScore) {
        linkedToStaff= YES;
        int mNum = 0;
        followArrayCounter = 0;
        float prevBeatPos = 0.0;
        [beatPosArray removeAllObjects];
        for (i = whichStaff ; i <= toStaff ; ++i) {
            if (i < [[theScore voices] count] / [theScore voicesPerStaff]) {
                mNum = 0;
                firstNote = [theScore findFirstNoteIn:mNum++ onStaff:i];
                while (!firstNote && mNum < [[theScore mInfoList] count]) {
                    firstNote = [theScore findFirstNoteIn:mNum++ onStaff:i];
                }
                if (firstNote) {
                    beatPos = [[controller editor] calcDurFrom:0 :0.0 to:[firstNote measureNum] :[firstNote beatPos] inScore:theScore];
                    [beatPosArray addObject:[NSNumber numberWithFloat:beatPos]];
                    prevNote = firstNote;
                    prevBeatPos = beatPos;
                    while ((firstNote = [theScore findNextNoteAfter:prevNote])) {
                        beatPos = [[controller editor] calcDurFrom:[prevNote measureNum] :[prevNote beatPos] to:[firstNote measureNum] :[firstNote beatPos] inScore:theScore];
                        beatPos += prevBeatPos;
                        [beatPosArray addObject:[NSNumber numberWithFloat:beatPos]];
                        prevNote = firstNote;
                        prevBeatPos = beatPos;
                    }
                }
            }
        }
        [beatPosArray sortUsingSelector:@selector(compare:)];
        prevBeatPos = -1.0;
        for (i =0; i < [beatPosArray count]; ++i) {
            beatPos = [[beatPosArray objectAtIndex:i] floatValue];
            if (beatPos == prevBeatPos) {
                [beatPosArray removeObjectAtIndex:i];
                i--;
            }
            prevBeatPos = beatPos;
        }
        lastGlobalTime = -1.0;
        [self startLinkTimer];
    }
}
/**************************/
- (void)stopLink
{
	if (linkedToStaff) {
		linkedToStaff = NO;
		if ([beatPosArray count]) [beatPosArray removeAllObjects];
		followArrayCounter = 0;
		[self stopLinkTimer];
	}
}
/**************************/
- (void)startLinkTimer
{
	if (!linkRef) {
		linkRef = [NSTimer scheduledTimerWithTimeInterval:0.05 target:self
            selector:@selector(checkFollow:) userInfo:nil repeats:YES];
	}
}
/**************************/
- (void)stopLinkTimer
{
	if ([linkRef isValid]) {
		[linkRef invalidate];
		linkRef = nil;
	}
}
/**************************/
- (void)checkFollow:(NSTimer *)timer
{
 double conductorBeat;
	float currentBeat;
	float wasTime;
	float minDist = 60.0 / scoreFollowingTempo * .125;
	float minDist2 = minDist / 2.0;
    conductorBeat = [defaultConductor timeInBeats];
    conductorBeat -= 1.0 ;
    wasTime = lastGlobalTime;
    if (followArrayCounter < [beatPosArray count]) {
        while (followArrayCounter < [beatPosArray count] - 1 && [[beatPosArray objectAtIndex:followArrayCounter] floatValue] <= wasTime) {
            followArrayCounter++;
        }
        currentBeat = [[beatPosArray objectAtIndex:followArrayCounter] floatValue];
        if (currentBeat < conductorBeat ) {
            [self followTempo:0.01];
        }
        else if (currentBeat - conductorBeat < minDist2) {
            [self followTempo:scoreFollowingTempo / 4.0];
        }
        else if (currentBeat - conductorBeat < minDist) {
            [self followTempo:scoreFollowingTempo / 2.0];
        }
    }
}
/**************************/
int ramping = NO;
int aCount = 0;
- (void)doBPFSync:(float)bSec
{
	double conductorBeat = 0.0;
	double conductorSec = 0.0;
	float adjust, increasedTempo;
	int latency = [netConnector latency];
	if ([controller midiProc] == PLAYBACK) {
        conductorBeat = [defaultConductor timeInBeats];
        conductorSec = [defaultConductor timeInSeconds];
        bSec +=  1.0 + (latency * 0.001);
        adjust = (bSec - conductorBeat);
        if (prevConductorSec == 0.0 || conductorSec - prevConductorSec > minTrackingTime) {
            if (adjust <= 0.0) [self changeScoreTempo:scoreFollowingTempo / 10.0];
            else {
                increasedTempo = 60.0 / (minTrackingTime) * (adjust * 0.8);  // aim just before the current beat..
                if (increasedTempo > 5.0 * scoreFollowingTempo) increasedTempo = 5.0 * scoreFollowingTempo;
                if (increasedTempo < 0.01) increasedTempo = 0.01;
                [self changeScoreTempo:increasedTempo];
            }
            prevConductorSec = conductorSec;
        }
    }
}
/**************************/
- (void)resetFollower
{
	lastEvent = 0;
	firstEvent = YES;
}
int checkForError;
/**************************/
- (void)doAnteScofoSync:(int)event :(float)tempoValue :(float)bSec
{
//	KHConductor *cond;
	double conductorBeat = 0.0;
	double conductorSec = 0.0;
	float tempo = scoreFollowingTempo;
	float adjust, syncTime;
	int method = [netConnector method];
	int latency = [netConnector latency];
	int minEventError = [netConnector eventErrors];
	int minEventJumps = [netConnector eventJumps];
	
//    NSLog(@"syncing to %d %f %f", event, tempoValue, bSec );
	if ([controller midiProc] == PLAYBACK) {
		if (event < lastEvent) {
		}
		else if (event - lastEvent > minEventJumps && checkForError <= minEventError && !firstEvent) {
			checkForError++;
			scoreFollowingTempo = tempoValue;
			[self followTempo:scoreFollowingTempo];
		}
		else {
			checkForError = 0;
			lastEvent = event;
			firstEvent = NO;
			scoreFollowingTempo = tempoValue;

			if ([defaultConductor inPerformance]) {
				conductorBeat = [defaultConductor timeInBeats];
				conductorSec = [defaultConductor timeInSeconds];
				lastGlobalTime = bSec + 1.0;
			
				if (prevConductorSec == 0.0 || conductorSec - prevConductorSec > minTrackingTime) {
					bSec +=  1.0 + (latency * 0.001);
					adjust = (bSec  - conductorBeat);
                    if (adjust == 0.0) adjust = 0.25;
                     if (method <= 1) {
                        if (adjust <= -1.0) {
                            tempo = scoreFollowingTempo / 1.5;
                            syncTime = 4.0 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else if (adjust <= -0.45) {
                    
                            tempo = scoreFollowingTempo / 1.5;

                            syncTime = 2.0 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else if (adjust <= -0.22) {
                            tempo = scoreFollowingTempo / 1.5;
                            
                            syncTime = 1.0 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else if (adjust <= 0.0) {
                            tempo = scoreFollowingTempo / 1.5;
                            syncTime = 0.5 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else {
                            tempo = (adjust * scoreFollowingTempo * 1.5);
                            syncTime = 0.667 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                    }
                   else if (method == 2) {
                        if (adjust <= -1.0) {

                            tempo = 1;

                            syncTime = 1.0 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else if (adjust <= -0.45) {
                            
                            tempo = 1;
                            
                            syncTime = 0.5 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else if (adjust <= -0.22) {
                            tempo = 1;
                            
                            syncTime = 0.25 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else if (adjust <= 0.0) {
                            tempo = (((0.25 + adjust) / 0.25) * scoreFollowingTempo);
                            syncTime = 0.25 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else {
                            tempo = (adjust * scoreFollowingTempo * 4.0);
                            syncTime = 0.25 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(simpleResetTempo:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                    }
                    else if (method == 3) {
                        if (adjust <= -1.0) {
                            tempo = 1;
                            syncTime = 1.0 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempoExtreme:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else if (adjust <= -0.45) {
                            tempo = 1;
                            syncTime = 0.5 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempoExtreme:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else if (adjust <= -0.22) {
                            tempo = 1;
                            syncTime = 0.25 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempoExtreme:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else if (adjust <= 0.0) {
                            tempo = (((0.25 + adjust) / 0.25) * scoreFollowingTempo);
                            syncTime = 0.25 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempoExtreme:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }
                        else {
                            tempo = (adjust * scoreFollowingTempo * 8.0);
                            syncTime = 0.125 * (60.0 / scoreFollowingTempo);
                            [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempoExtreme:) userInfo:nil repeats:NO];
                            [self followTempo:tempo];
                        }						
                    }
					prevConductorSec = conductorSec;
				}
			}
		}
	}

}

/**************************/
- (void)doSync:(float)bSec :(float)deltaMSec
{
	double conductorBeat = 0.0;
	double conductorSec = 0.0;
	float tempo = scoreFollowingTempo;
	float adjust, syncTime;
	NSInteger count = 0;
	int method = [netConnector method];
	int latency = [netConnector latency];
#ifdef DEBUG_IIMPE
	NSLog(@"bSec is %f  deltaMSec is %f\n", bSec, deltaMSec);
#endif
	TempoData *td;
	bSec += (1000 + latency);
	if ([controller midiProc] == PLAYBACK) {
        conductorBeat = [defaultConductor timeInBeats];
        conductorSec = [defaultConductor timeInSeconds];
        if (prevConductorSec == 0.0 || conductorSec - prevConductorSec > minTrackingTime) {
            td = [[TempoData alloc] initWithData:bSec * .001 :conductorBeat :conductorSec];
            [tempoList addObject:td];
            count = [tempoList count];
            if (count >= 10) {
                scoreFollowingTempo = [td longAverageTempo:tempoList];
                if (scoreFollowingTempo < 10.0) scoreFollowingTempo = 10.0;
            }
            else if (count >= 5) {
                scoreFollowingTempo = [td weightedAverageTempo:[tempoList objectAtIndex:count - 5]
                                                              :[tempoList objectAtIndex:count - 4]
                                                              :[tempoList objectAtIndex:count - 3]
                                                              :[tempoList objectAtIndex:count - 2]];
            }
            adjust = ((bSec * .001) - conductorBeat);
#ifdef DEBUG_IIMPE
            NSLog(@"SF is %f beats ahead of NAPro\n", adjust);
            NSLog(@"mSec delay in SF is %f\n", deltaMSec);
#endif
            adjust -= ((deltaMSec * .001) * scoreFollowingTempo) / 60.0;
#ifdef DEBUG_IIMPE
            NSLog(@"SF is NOW %f beats ahead of NAPro\n", adjust);
#endif
            if (method == 0) {
            if (adjust >= 1.0) tempo = 180.0;
                else if (adjust >= 0.5) tempo = 120.0;
                else if (adjust >= 0.25) tempo = 90.0;
                else if (adjust <= -1.0) tempo = 20.0;
                else if (adjust <= -0.5) tempo = 30.0;
                else if (adjust <= -0.25) tempo = 45.0;
                else tempo = 60.0;
                [self followTempo:tempo];
            }
            else if (method == 1) {
                if (adjust <= -1.0) {
                    tempo = 1.0;
                    syncTime = 1.0 * (60.0 / scoreFollowingTempo);
                    [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempo:) userInfo:nil repeats:NO];
                    [self followTempo:tempo];
                }
                else if (adjust <= -0.4) {
                    tempo = 1.0;
                    syncTime = 0.5 * (60.0 / scoreFollowingTempo);
                    [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempo:) userInfo:nil repeats:NO];
                    [self followTempo:tempo];
                }
                else if (adjust <= 0.0) {
                    tempo = (((0.5 + adjust) / 0.5) * scoreFollowingTempo);
                    syncTime = 0.5 * (60.0 / scoreFollowingTempo);
                    [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempo:) userInfo:nil repeats:NO];
                    [self followTempo:tempo];
                }
                else {
                    tempo = (adjust * scoreFollowingTempo * 2.0);
                    syncTime = 0.5 * (60.0 / scoreFollowingTempo);
                    [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempo:) userInfo:nil repeats:NO];
                    [self followTempo:tempo];
                }
            }
            else if (method == 2) {
                if (adjust <= -1.0) {
                    tempo = 1.0;
                    syncTime = 1.0 * (60.0 / scoreFollowingTempo);
                    [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempo:) userInfo:nil repeats:NO];
                    [self followTempo:tempo];
                }
                else if (adjust <= -0.45) {
                    tempo = 1.0;
                    syncTime = 0.5 * (60.0 / scoreFollowingTempo);
                    [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempo:) userInfo:nil repeats:NO];
                    [self followTempo:tempo];
                }
                else if (adjust <= -0.22) {
                    tempo = 1.0;
                    syncTime = 0.25 * (60.0 / scoreFollowingTempo);
                    [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempo:) userInfo:nil repeats:NO];
                    [self followTempo:tempo];
                }
                else if (adjust <= 0.0) {
                    tempo = (((0.25 + adjust) / 0.25) * scoreFollowingTempo);
                    syncTime = 0.25 * (60.0 / scoreFollowingTempo);
                    [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempo:) userInfo:nil repeats:NO];
                    [self followTempo:tempo];
                }
                else {
                    tempo = (adjust * scoreFollowingTempo * 4.0);
                    syncTime = 0.25 * (60.0 / scoreFollowingTempo);
                    [NSTimer scheduledTimerWithTimeInterval:syncTime target:self selector:@selector(resetTempo:) userInfo:nil repeats:NO];
                    [self followTempo:tempo];
                }
            }
            prevConductorSec = conductorSec;
        }
    }
}
/**************************/
- (void)restoreTempo
{
	[self followTempo:scoreFollowingTempo];
	currentTempo = scoreFollowingTempo;
}
/**************************/
- (void)resetTempo:(NSTimer *)timer
{
	[self followTempo:scoreFollowingTempo];
	currentTempo = scoreFollowingTempo;
}
/**************************/
/**************************/
- (void)followTempo:(float)newTempo
{
 	id scOutlet = nil;
	if (shouldUpdateTempo) {
		[controller externalChangeTempoTo:newTempo];
	}
	else {
		if ([defaultConductor inPerformance]) {
			[defaultConductor setTempo:(double)newTempo];
            playbackTempo = newTempo;
		}
		scOutlet = [playScore scoreFollowingTempoOutlet];
		if (scOutlet) {
			[scOutlet setFloatValue:newTempo];
		}		
	}
}
/**************************/
- (void)resetTempoExtreme:(NSTimer *)timer
{
	[self followTempo:1.0];
	currentTempo = 1.0;
}

/**************************/
- (void)stopPlay
{
    ScoreView *theScore = [controller scoreOrBackgroundScore];
    if (theScore) {
        if (scorePlaying) {
            [defaultConductor finishPerformance];
        }
    }
}

/**************************/
- (void)setJumpTime:(float)jt
{
    jumpBeginTime = jt;
}
/**************************/
- (void)jumpToMeasure:(int)startMeasure
{
	ScoreView *theScore = [controller scoreOrBackgroundScore];
	if (theScore) {
		if (scorePlaying) {
			[defaultConductor finishPerformance];
		}
		if (startMeasure < 1) startMeasure = 1;
        
        
        [[controller scoreOrBackgroundScore] jumpStartAllVoicesFrom:startMeasure - 1];
		[controller turnPlayFromOn];
	}
}
/******************************/
/******************************/
/******************************/

- (void)processMessage:(NSString *)message :(NSMutableArray *)numbers
{
	int iValue = 0;
	int iValue2 = 0;
	float fValue = 0.0;
	float fValue2 = 0.0;
	int i;
	NSMutableString *lyricString;
	NetworkNote netNote = {0.0, 0, 0.0, 0, 0, 0.0, 0};
	if ([message isEqualToString:@"sync"] || [message isEqualToString:@"/sync"]) {
		if ([numbers count]) {
			fValue = [[numbers objectAtIndex:0] floatValue];
			if ([numbers count] > 1) fValue2 = [[numbers objectAtIndex:1] floatValue];
			if (fValue) [self doSync:fValue :fValue2];
		}
	}
	else if ([message isEqualToString:@"syncf"] || [message isEqualToString:@"/syncf"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			if ([numbers count] > 1) fValue = [[numbers objectAtIndex:1] floatValue];
			if ([numbers count] > 2) fValue2 = [[numbers objectAtIndex:2] floatValue];
            fValue2 -= (1.0 + jumpBeginTime);  //because we are a beat ahead + the jumpValue of start
            if (fValue2 < 0.0) fValue = 0.0;
            
			if (iValue) [self doAnteScofoSync:iValue :fValue :fValue2];
		}
	}
	else if ([message isEqualToString:@"syncbpf"] || [message isEqualToString:@"/syncbpf"]) {
		if ([numbers count]) {
			fValue = [[numbers objectAtIndex:0] floatValue];
			if (fValue) [self doBPFSync:fValue ];
		}
	}
    else if ([message isEqualToString:@"asActionT"] || [message isEqualToString:@"/asActionT"]) {
        if ([numbers count] == 5)
            [[controller antescofoView] addActionToList:numbers];
        else if ([numbers count] == 4)
            [[controller antescofoView] addActionDirectToList:numbers];
    }
    else if ([message isEqualToString:@"asEventT"] || [message isEqualToString:@"/asEventT"]) {
    }
    else if ([message isEqualToString:@"startMonitor"] || [message isEqualToString:@"/startMonitor"]) {
        [[controller antescofoView] startMonitor];
    }

    else if ([message isEqualToString:@"asMidi"] || [message isEqualToString:@"/asMidi"]) {
        int pitch = [[numbers objectAtIndex:0] intValue];
        int vel = [[numbers objectAtIndex:1] intValue];
         if (vel > 0) {
            [[controller antescofoView] addNoteToList:pitch :vel];
        }
        else {
            [[controller antescofoView] addNoteOff:pitch :vel];            
        }
    }
    else if ([message isEqualToString:@"asMidiT"] || [message isEqualToString:@"/asMidiT"]) {
        float time = [[numbers objectAtIndex:0] floatValue];
        int pitch = [[numbers objectAtIndex:1] intValue];
        int vel = [[numbers objectAtIndex:2] intValue];        
        if (vel > 0) {
            [[controller antescofoView] addNoteToList:pitch :vel withTime:time];
       }
        else {
            [[controller antescofoView] addNoteOff:pitch :vel withTime:time];
        }
    }
    else if ([message isEqualToString:@"asMissed"] || [message isEqualToString:@"/asMissed"]) {
        if ([numbers count] > 1) {
            [[controller antescofoView] addMissedNoteToList:numbers];
        }
    }
    else if ([message isEqualToString:@"asMissedT"] || [message isEqualToString:@"/asMissedT"]) {
        if ([numbers count] > 2) {
            [[controller antescofoView] addMissedNoteToListWithTime:numbers];
        }
    }
    else if ([message isEqualToString:@"asLabel"] || [message isEqualToString:@"/asLabel"]) {
        if ([[numbers objectAtIndex:0] isKindOfClass:[NSString class]]) {
            NSString *str = [numbers objectAtIndex:0];
            [[controller antescofoView] addLabelToList:str];
         }
    }
    else if ([message isEqualToString:@"asLabelT"] || [message isEqualToString:@"/asLabelT"]) {
        if ([numbers count] > 1) {
            float time = [[numbers objectAtIndex:0] floatValue];
            if ([[numbers objectAtIndex:1] isKindOfClass:[NSString class]]) {
                NSString *str = [numbers objectAtIndex:1];
                [[controller antescofoView] addLabelToList:str withTime:time];
            }
        }
    }
    else if ([message isEqualToString:@"asGFWDT"] || [message isEqualToString:@"/asGFWDT"]) {
        if ([numbers count] > 1) {
            float time = [[numbers objectAtIndex:0] floatValue];
            if ([[numbers objectAtIndex:1] isKindOfClass:[NSString class]]) {
                NSString *str = [numbers objectAtIndex:1];
                [[controller antescofoView] addGFWDToList:str withTime:time];
            }
        }
    }
    else if ([message isEqualToString:@"asGroupT"] || [message isEqualToString:@"/asGroupT"]) {
        if ([numbers count] > 3) {
          }
    }
    
    else if ([message isEqualToString:@"setKey"] || [message isEqualToString:@"/setKey"]) {
        if ([numbers count] > 0) {
            int key = [[numbers objectAtIndex:0] intValue];
            [[controller antescofoView] setKeyTo:key];
        }        
    }
    else if ([message isEqualToString:@"endBang"] || [message isEqualToString:@"/endBang"]) {
        [[controller antescofoView] endBang];
    }
	else if ([message isEqualToString:@"reset"] || [message isEqualToString:@"/reset"]) {
		[self resetFollower];	
	}
	else if ([message isEqualToString:@"rnote"] || [message isEqualToString:@"/rnote"]) {
		if ([numbers count] < 7 || [numbers count] > 11) NSLog(@"illegal incoming note");
		else {
			float r, g, b;
			r = g = b = 0.0;
			float a = 1.0;
			NSInteger count = [numbers count];
			netNote.pitch = [[numbers objectAtIndex:0] floatValue];
			netNote.velocity = [[numbers objectAtIndex:1] intValue];
			netNote.duration = [[numbers objectAtIndex:2] floatValue];
			netNote.staff = [[numbers objectAtIndex:3] intValue];
			netNote.voiceOnStaff = ([[numbers objectAtIndex:4] intValue] % 3);
			netNote.beatPos = [[numbers objectAtIndex:5] floatValue];
			netNote.noteID = [[numbers objectAtIndex:6] intValue];
			if (count > 7) r = [[numbers objectAtIndex:7] floatValue];
			if (count > 8) g = [[numbers objectAtIndex:8] floatValue];
			if (count > 9) b = [[numbers objectAtIndex:9] floatValue];
			if (count > 10) a = [[numbers objectAtIndex:10] floatValue];
			NSColor *tColor = [NSColor colorWithCalibratedRed:r green:g blue:b alpha:a];
			if (netNote.pitch == 0) [chooser networkRest:&netNote];
			else [chooser networkNote:&netNote withDurationBar:NO andColor:tColor];
		}
	}
	else if ([message isEqualToString:@"mnote"] || [message isEqualToString:@"/mnote"]) {
		if ([numbers count] < 7 || [numbers count] > 11) NSLog(@"illegal incoming note");
		else {
			float r, g, b, a;
			r = g = b = 0.0;
			a = 1.0;
			NSInteger count = [numbers count];
			netNote.pitch = [[numbers objectAtIndex:0] floatValue];
			netNote.velocity = [[numbers objectAtIndex:1] intValue];
			netNote.duration = [[numbers objectAtIndex:2] floatValue];
			netNote.staff = [[numbers objectAtIndex:3] intValue];
			netNote.voiceOnStaff = ([[numbers objectAtIndex:4] intValue] % 3);
			netNote.beatPos = [[numbers objectAtIndex:5] floatValue];
			netNote.noteID = [[numbers objectAtIndex:6] intValue];
			if (count > 7) r = [[numbers objectAtIndex:7] floatValue];
			if (count > 8) g = [[numbers objectAtIndex:8] floatValue];
			if (count > 9) b = [[numbers objectAtIndex:9] floatValue];
			if (count > 10) a = [[numbers objectAtIndex:10] floatValue];
			NSColor *tColor = [NSColor colorWithCalibratedRed:r green:g blue:b alpha:a];
			if (netNote.pitch == 0) [chooser networkRest:&netNote];
			else [chooser networkNote:&netNote withDurationBar:YES andColor:tColor];
		}
	}
	else if ([message isEqualToString:@"gnote"] || [message isEqualToString:@"/gnote"]) {
		if ([numbers count] != 7) NSLog(@"illegal incoming note");
		else {
			netNote.pitch = [[numbers objectAtIndex:0] floatValue];
			netNote.velocity = [[numbers objectAtIndex:1] intValue];
			netNote.duration = [[numbers objectAtIndex:2] floatValue];
			netNote.staff = [[numbers objectAtIndex:3] intValue];
			netNote.voiceOnStaff = ([[numbers objectAtIndex:4] intValue] % 3);
			netNote.beatPos = [[numbers objectAtIndex:5] floatValue];
			netNote.noteID = [[numbers objectAtIndex:6] intValue];
			if (netNote.pitch == 0) [chooser networkGraceRest:&netNote];
			else [chooser networkNote2:&netNote :REGULAR_GRACENOTE withColor:NO];
		}
	}
	else if ([message isEqualToString:@"snote"] || [message isEqualToString:@"/snote"]) {
		if ([numbers count] != 7) NSLog(@"illegal incoming note");
		else {
			netNote.pitch = [[numbers objectAtIndex:0] floatValue];
			netNote.velocity = [[numbers objectAtIndex:1] intValue];
			netNote.duration = [[numbers objectAtIndex:2] floatValue];
			netNote.staff = [[numbers objectAtIndex:3] intValue];
			netNote.voiceOnStaff = ([[numbers objectAtIndex:4] intValue] % 3);
			netNote.beatPos = [[numbers objectAtIndex:5] floatValue];
			netNote.noteID = [[numbers objectAtIndex:6] intValue];
			if (netNote.pitch == 0) [chooser networkGraceRest:&netNote];
			else [chooser networkNote2:&netNote :NOSTEM_GRACENOTE withColor:NO];
		}
	}
	else if ([message isEqualToString:@"cnote"] || [message isEqualToString:@"/cnote"]) {
		if ([numbers count] != 7) NSLog(@"illegal incoming note");
		else {
			netNote.pitch = [[numbers objectAtIndex:0] floatValue];
			netNote.velocity = [[numbers objectAtIndex:1] intValue];
			netNote.duration = [[numbers objectAtIndex:2] floatValue];
			netNote.staff = [[numbers objectAtIndex:3] intValue];
			netNote.voiceOnStaff = ([[numbers objectAtIndex:4] intValue] % 3);
			netNote.beatPos = [[numbers objectAtIndex:5] floatValue];
			netNote.noteID = [[numbers objectAtIndex:6] intValue];
			if (netNote.pitch == 0) [chooser networkGraceRest:&netNote];
			else [chooser networkNote2:&netNote :NOSTEM_GRACENOTE withColor:YES];
		}
	}	
	else if ([message isEqualToString:@"dnote"] || [message isEqualToString:@"/dnote"]) {
		if ([numbers count] != 7) NSLog(@"illegal incoming note");
		else {
			netNote.pitch = [[numbers objectAtIndex:0] floatValue];
			netNote.velocity = [[numbers objectAtIndex:1] intValue];
			netNote.duration = [[numbers objectAtIndex:2] floatValue];
			netNote.staff = [[numbers objectAtIndex:3] intValue];
			netNote.voiceOnStaff = ([[numbers objectAtIndex:4] intValue] % 3);
			netNote.beatPos = [[numbers objectAtIndex:5] floatValue];
			netNote.noteID = [[numbers objectAtIndex:6] intValue];
			if (netNote.pitch == 0) [chooser networkGraceRest:&netNote];
			else [chooser networkNote2:&netNote :NOSTEM_DURATION_GRACENOTE withColor:NO];
		}
	}
	else if ([message isEqualToString:@"delete"] || [message isEqualToString:@"/delete"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			if ([controller scoreOrBackgroundScore]) 
				[[controller scoreOrBackgroundScore] removeFivosID:numbers];
		}
	}
	else if ([message isEqualToString:@"dynamic"] || [message isEqualToString:@"/dynamic"]) {
		if ([numbers count] >= 6) {
			netNote.pitch = [[numbers objectAtIndex:0] intValue];
            netNote.velocity = [[numbers objectAtIndex:1] intValue];
			netNote.duration = [[numbers objectAtIndex:2] floatValue];
			netNote.staff = [[numbers objectAtIndex:3] intValue];
			netNote.voiceOnStaff = ([[numbers objectAtIndex:4] intValue] % 3);
			netNote.beatPos = [[numbers objectAtIndex:5] floatValue];
			[chooser addDynamic:&netNote];
		}
	}
	else if ([message isEqualToString:@"lyric"] || [message isEqualToString:@"/lyric"]) {
		if ([numbers count] > 2) {
			fValue = [[numbers objectAtIndex:0] floatValue];
			fValue2 = ([[numbers objectAtIndex:1] floatValue] - fValue);
			lyricString = [NSMutableString stringWithString:@""];
			for (i = 2; i < [numbers count]; ++i) {
				if (i > 2) [lyricString appendString:@" "];
				[lyricString appendString:[numbers objectAtIndex:i]];
			}
			[chooser addLyricNote:fValue :fValue2 :lyricString];
		}
	}
	else if ([message isEqualToString:@"text"] || [message isEqualToString:@"/text"]) {
		if ([numbers count] > 2) {
			fValue = [[numbers objectAtIndex:0] floatValue];
			iValue = [[numbers objectAtIndex:1] intValue];
			lyricString = [NSMutableString stringWithString:@""];
			for (i = 2; i < [numbers count]; ++i) {
				if (i > 2) [lyricString appendString:@" "];
				[lyricString appendString:[numbers objectAtIndex:i]];
			}
			[chooser addExternalText:fValue :iValue :lyricString];
		}
	}
	
	else if ([message isEqualToString:@"select"] || [message isEqualToString:@"/select"]) {
		if ([numbers count]) {			
			iValue = [[numbers objectAtIndex:0] intValue];
			if ([controller scoreOrBackgroundScore]) 
				[[controller scoreOrBackgroundScore] selectFivosID:numbers];
		}
	}
		
	else if ([message isEqualToString:@"transpose"] || [message isEqualToString:@"/transpose"]) {
		if ([numbers count]) {			
			iValue = [[numbers objectAtIndex:0] intValue];
			[numbers removeObjectAtIndex:0];
			if ([controller scoreOrBackgroundScore]) 
				[[controller scoreOrBackgroundScore] transposeFivosID:iValue :numbers];
		}
	}
	else if ([message isEqualToString:@"slur"] || [message isEqualToString:@"/slur"]) {
		if ([numbers count]) {			
			if ([controller scoreOrBackgroundScore]) 
				[[controller scoreOrBackgroundScore] slurFivosID :numbers];
		}
	}
	else if ([message isEqualToString:@"retrieve"] || [message isEqualToString:@"/retrieve"]) {
		if ([controller scoreOrBackgroundScore]) 
			if ([[controller editList] count]) {
			[self sendMessagesNow:[controller editList] :@"0" fromScore:[controller scoreOrBackgroundScore]];
		}
	}	
	else if ([message isEqualToString:@"pause"] || [message isEqualToString:@"/pause"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			if (iValue && !isPaused) [CONTROLLER externalPause:YES];
			else if (!iValue && isPaused) [CONTROLLER externalPause:NO];
		}
	}
	else if ([message isEqualToString:@"jumpToMeasure"] || [message isEqualToString:@"/jumpToMeasure"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			[self jumpToMeasure:iValue];
		}
	}
	else if ([message isEqualToString:@"start"] || [message isEqualToString:@"/start"]) {
		[self jumpToMeasure:1];
	}
	else if ([message isEqualToString:@"stop"] || [message isEqualToString:@"/stop"]) {
		[self stopPlay];
	}
	else if ([message isEqualToString:@"goToMeasure"] || [message isEqualToString:@"/goToMeasure"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			if ([controller scoreOrBackgroundScore])
                
				[[controller scoreOrBackgroundScore] jumpMeasure:iValue];
		}
	}	
	else if (([message isEqualToString:@"metroSpeed"] || [message isEqualToString:@"/metroSpeed"])&& [numbers count]) {
		fValue = [[numbers objectAtIndex:0] floatValue];
		if (fValue > 0.0) bpfMetroSpeed = fValue;
	}
	else if (([message isEqualToString:@"tempo"] || [message isEqualToString:@"/tempo"]) && [numbers count]) {
		fValue = [[numbers objectAtIndex:0] floatValue];
		if (fValue > 0.0) [self followTempo:fValue];
	}
	else if (([message isEqualToString:@"newTempo"] || [message isEqualToString:@"/newTempo"])&& [numbers count]) {
		fValue = [[numbers objectAtIndex:0] floatValue];
		if (fValue > 0.0) [self followTempo:fValue];
	}
	else if (([message isEqualToString:@"sfTempo"] || [message isEqualToString:@"/sfTempo"]) && [numbers count]) {
		fValue = [[numbers objectAtIndex:0] floatValue];
		if (fValue > 0.0) scoreFollowingTempo = fValue;
	}
	else if ([message isEqualToString:@"restoreTempo"] || [message isEqualToString:@"/restoreTempo"]) {
		[self restoreTempo];
	}
	else if (([message isEqualToString:@"setTrackTime"] || [message isEqualToString:@"/setTrackTime"]) && [numbers count] ) {
		fValue = [[numbers objectAtIndex:0] floatValue];
		if (fValue > 0.0) [self adjustMinTrackingTime:fValue];
	}
	else if (([message isEqualToString:@"setTrackMode"] || [message isEqualToString:@"/setTrackMode"]) && [numbers count] ) {
		iValue = [[numbers objectAtIndex:0] intValue];
		if (iValue >= 0 && iValue <= 3) [self setTrackingMode:iValue];
	}
	else if (([message isEqualToString:@"setLatency"] || [message isEqualToString:@"/setLatency"]) && [numbers count] ) {
		iValue = [[numbers objectAtIndex:0] intValue];
		[self setLatency:iValue];
	}
	else if (([message isEqualToString:@"setEventJumps"] || [message isEqualToString:@"/setEventJumps"]) && [numbers count] ) {
		iValue = [[numbers objectAtIndex:0] intValue];
		[self setEventJumps:iValue];
	}
	else if (([message isEqualToString:@"setEventErrors"] || [message isEqualToString:@"/setEventErrors"]) && [numbers count] ) {
		iValue = [[numbers objectAtIndex:0] intValue];
		[self setEventErrors:iValue];
	}
	else if (([message isEqualToString:@"linkStaff"] || [message isEqualToString:@"/linkStaff"]) && [numbers count] ) {
		iValue = [[numbers objectAtIndex:0] intValue];
		if ([numbers count] > 1) iValue2 = [[numbers objectAtIndex:1] intValue];
		else iValue2 = iValue;
		[self linkStaff:iValue :iValue2];
	}
    else if ([message isEqualToString:@"scrollPage"] || [message isEqualToString:@"/scrollPage"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue] - 1;
			if (iValue < 0) iValue = 0;
			if ([controller scoreOrBackgroundScore])
				[[controller scoreOrBackgroundScore] scrollPage:iValue];
		}
	}
	else if ([message isEqualToString:@"scrollMeasure"] || [message isEqualToString:@"/scrollMeasure"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			if ([controller scoreOrBackgroundScore])
				[[controller scoreOrBackgroundScore] scrollMeasure:iValue];
		}
	}
	else if ([message isEqualToString:@"scrollTopMeasure"] || [message isEqualToString:@"/scrollTopMeasure"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			if ([controller scoreOrBackgroundScore])
				[[controller scoreOrBackgroundScore] scrollTopMeasure:iValue];
		}
	}
	else if ([message isEqualToString:@"highlightMeasure"] || [message isEqualToString:@"/highlightMeasure"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			if ([controller scoreOrBackgroundScore])
				[[controller scoreOrBackgroundScore] highlightMeasure:iValue];
		}
	}
	else if ([message isEqualToString:@"alignmentOnOff"] || [message isEqualToString:@"/alignmentOnOff"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			if ([controller scoreOrBackgroundScore]) {
				[[[controller scoreOrBackgroundScore] alignmentOutlet] setState:iValue];
				[[controller scoreOrBackgroundScore] toggleAlignment:self];
			}
		}
	}
	else if ([message isEqualToString:@"buttonsOnOff"] || [message isEqualToString:@"/buttonsOnOff"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue];
			if ([controller scoreOrBackgroundScore]) {
				[[controller scoreOrBackgroundScore] setShowButtons:iValue];
			}
		}
	}
    else if ([message isEqualToString:@"animationDuration"] || [message isEqualToString:@"/animationDuration"]) {
		if ([numbers count]) {
			fValue = [[numbers objectAtIndex:0] floatValue];
			if ([controller scoreOrBackgroundScore]) {
				[[controller scoreOrBackgroundScore] setAnimationDuration:fValue];
			}
		}
	}
    else if ([message isEqualToString:@"flashPage"] || [message isEqualToString:@"/flashPage"]) {
		if ([numbers count]) {
			iValue = [[numbers objectAtIndex:0] intValue] - 1;
			if (iValue < 0) iValue = 0;
			if ([controller scoreOrBackgroundScore])
				[[controller scoreOrBackgroundScore] flashPage:iValue];
		}
	}
	else if ([message isEqualToString:@"multiPageOnOff"] || [message isEqualToString:@"/multiPageOnOff"]) {
		if ([numbers count]) {
            iValue = [[numbers objectAtIndex:0] intValue];
            if ([controller scoreOrBackgroundScore]) {
                if (iValue == 0) {
                    [[controller scoreOrBackgroundScore] makeSinglePageDisplay];
                }
                else {
                    [[controller scoreOrBackgroundScore] makeMultiPageDisplay];
                }
            }
		}
	}

}
/**************************/
- (void)decodeMaxFromNetwork:(char *)text
{
	NSScanner *netScan;
	NSString *message;
	NSArray *numbers;
	int i, j;
	NSString *complete = [NSString stringWithCString:(char *)text encoding:NSUTF8StringEncoding];
	float dur;
	NSArray *strings = [complete componentsSeparatedByString:@";\n"];
	if ([strings count]) {
		for (i = 0; i < [strings count]; ++i) {
			if ([[strings objectAtIndex:i] length]) {
				numbers = [[strings objectAtIndex:i] componentsSeparatedByString:@" "];
				if ([numbers count]) {
					[argList removeAllObjects];
					message = [numbers objectAtIndex:0];
					for (j = 1; j < [numbers count]; j++) {
						netScan = [NSScanner scannerWithString:[numbers objectAtIndex:j]];
						[netScan setCharactersToBeSkipped:[NSCharacterSet whitespaceCharacterSet]];
						if ([message isEqualToString:@"lyric"] && j > 2) [argList addObject:[NSString stringWithString:[numbers objectAtIndex:j]]];
						if ([message isEqualToString:@"text"] && j > 2) [argList addObject:[NSString stringWithString:[numbers objectAtIndex:j]]];
						else if ([netScan scanFloat:&dur]) [argList addObject:[NSNumber numberWithFloat:dur]];
					}
					[self processMessage:message :argList];
				}
			}
		}
	}
}	
/**************************/
- (void)decodeMaxFrom:(id)aNote
{
 //   NSLog(@"MK removed decodeMaxFrom - was only used in MIDI as a sysex message - not needed");
/*
	unsigned nn = 0;
	unsigned dd = 0;
	int i = 0;
	char temp[256];
    
	NSString *message;
	NSScanner *sysExScan = [NSScanner scannerWithString:[aNote parAsString: MK_sysExclusive]];
	[sysExScan setCharactersToBeSkipped:[NSCharacterSet characterSetWithCharactersInString:@","]];
	[sysExScan scanHexInt: &nn];
	if (nn == SYSEX_START) {
		[argList removeAllObjects];
		while (nn != SYSEX_STOP && nn != ASCII_SPACE) {
			[sysExScan scanHexInt: &nn];
			if (nn != SYSEX_STOP && nn != ASCII_SPACE) temp[i++] = nn;
		}
		temp[i] = 0;
		message = [NSString stringWithCString:(char *)temp encoding:NSUTF8StringEncoding];
		while (dd != SYSEX_STOP) {
			i = 0;
			dd = 0;
			while (dd != ASCII_SPACE && dd != SYSEX_STOP) {
				[sysExScan scanHexInt: &dd];
				if (dd != SYSEX_STOP && dd != ASCII_SPACE) temp[i++] = dd;
			}
			temp[i] = 0;
			if (strchr((char *)temp,'b')) {
				[argList addObject:[NSNumber numberWithBool:YES]];
			}
			else if (strchr((char *)temp,'.')) {
				[argList addObject:[NSNumber numberWithFloat:atof((char*)temp)]];
			}
			else {
				[argList addObject:[NSNumber numberWithInt:atoi((char*)temp)]];
			}
		}
		[self processMessage:message :argList];		
	}
 */
}
/**************************/
- (void)addMaxText:(char *)mText inVoice:(int)vNumber at:(float)time
{
//    NSLog(@"MK removed addMaxText - was only used in MIDI as a sysex message - not needed");
/*

	char hexText[2048];
    NSMutableArray *parts;
    MKPart *aPart;
    MKNote *aNote;
    MKNote *aNote2;
    int vps = VOICES_PER_STAFF;
	NSMutableString *sysMessage;
	if ([controller midiOn]  && [controller activity] != SAVING_FILE) {
		parts = [score parts];
		aPart = [parts objectAtIndex:vNumber+1];		
		sysMessage = [NSMutableString stringWithFormat:@"f0"];
		[sysMessage retain];
		hexEncode((char *)mText, (char *)hexText);
		[sysMessage appendFormat:@",%s", (char *)hexText];
		[sysMessage appendFormat:@"f7"];
		if ([sysMessage length] < 255) {
			MKNote *aNote = [[MKNote alloc] initWithTimeTag:time];
			[aNote setNoteType:MK_mute];
			[aNote setPar:MK_sysExclusive toString:sysMessage];
			[aNote setPar:MK_midiChan toInt:((vNumber / vps) % 16) + 1];
			if ([controller activity] != SAVING_FILE) [aNote setPar:MK_text toInt:(vNumber / vps)];
			[aPart addNote:aNote];
			[aNote release];
		}
		else {
			NSString *aString = [sysMessage substringToIndex:255];
			NSString *bString = [sysMessage substringFromIndex:255];
			[aString retain];
			[bString retain];
			aNote = [[MKNote alloc] initWithTimeTag:time];
			[aNote setNoteType:MK_mute];
			[aNote setPar:MK_sysExclusive toString:aString];
			[aNote setPar:MK_midiChan toInt:((vNumber / vps) % 16) + 1];
			[aPart addNote:aNote];
			[aNote release];
			aNote2 = [[MKNote alloc] initWithTimeTag:time];
			[aNote2 setNoteType:MK_mute];
			[aNote2 setPar:MK_sysExclusive toString:bString];
			[aNote2 setPar:MK_midiChan toInt:((vNumber / vps) % 16) + 1];
			if ([controller activity] != SAVING_FILE) [aNote2 setPar:MK_text toInt:(vNumber / vps)];
			[aPart addNote:aNote2];
			[aNote2 release];
		}
		[parts release];
	}
 */
}	
/**************************/
- (void)addMaxExtendedNote:(id)note inVoice:(int)vNumber at:(float)time
{
    int protocol = [controller whichMessageProtocol];
    NSString *data;
    int staffID = vNumber / VOICES_PER_STAFF;
    int soundType = [[controller scoreView] outputDeviceOnStaff:staffID];
    if ([note isExtendedNote]) {
        if (protocol == OSCRECEIVE) {
            data = [[note getExtendedData] oscMessage];
        }
        else {
            data = [[note getExtendedData] message];
        }
        if (soundType == MIDI_OUT) {
            [self addMaxText:(char *)[data UTF8String] inVoice:vNumber at:time];
        }
        else {
            [self addNetMessage:data inVoice:vNumber at:time];
        }
    }
}
/**************************/
- (void)addControlBPF:(float)value inVoice:(int)vNumber at:(float)time :(int)type :(int)cNum
{
	if (type == VOLUME_MESSAGE) {
		[self sendVolumeSetting:(int)value inVoice:vNumber atTime:time];
	 }
	 else if (type == PAN_MESSAGE) {
		 [self sendPanningLocationFloat:value inVoice:vNumber atTime:time];
	 }
	 else if (type == MOD_MESSAGE) {
		 [self sendModValue:(int)value inVoice:vNumber atTime:time];
	 }
	 else if (type == BEND_MESSAGE) {
	 	 value = (value * 128);
		 [self sendBendValue:(int)value inVoice:vNumber atTime:time];
	 }
	 else if (type == CONTROLLER_MESSAGE) {
		 [self sendControllerValue:(int)value :cNum inVoice:vNumber atTime:time];
	 }
}
/**************************/
- (void)addMaxBPF:(NSString *)message inVoice:(int)vNumber at:(float)time
{
	int staffID = vNumber / VOICES_PER_STAFF;
	int soundType = [[controller scoreView] outputDeviceOnStaff:staffID];
	if (soundType == MIDI_OUT) {
		[self addMaxText:(char *)[message UTF8String] inVoice:vNumber at:time];
	}
	else {
		[self addNetMessage:message inVoice:vNumber at:time];
	}
}
/**************************/
- (void)addMax:(id)message inVoice:(int)vNumber at:(float)time
{
	int staffID = vNumber / VOICES_PER_STAFF;
	int soundType = [[controller scoreView] outputDeviceOnStaff:staffID];
	if ([message isKindOfClass:[NWText class]]) {
		if (soundType == MIDI_OUT) {
			[self addMaxText:(char *)[[[(NWText *)message text] string] UTF8String] inVoice:vNumber at:time];
		}
		else {
			[self addNetMessage:[[(NWText *)message text] string] inVoice:vNumber at:time];
		}
	}
}
/**************************/
- (void)setPlaybackStart:(float)startTime inVoice:(int)vNumber
{
//	int staffID = vNumber / VOICES_PER_STAFF;
//	int soundType = [[controller scoreView] outputDeviceOnStaff:staffID];
	NSString *message = [NSString stringWithFormat:@"playStart %.2f", startTime];
//	if (soundType == MIDI_OUT) {
//		[self addMaxText:(char *)[message UTF8String] inVoice:vNumber at:0.0];
//	}
//	else {
		[self addNetMessage:message inVoice:vNumber at:0.0];
//	}
}
/**************************/


/**************************/
- (void)sendNewTempoChange:(float)startTime :(float)tempo inVoice:(int)vNumber
{
	int staffID = vNumber / VOICES_PER_STAFF;
	int soundType = [[controller scoreView] outputDeviceOnStaff:staffID];
	NSString *message = [NSString stringWithFormat:@"newTempo %.2f", tempo];
	if (soundType == MIDI_OUT) {
		[self addMaxText:(char *)[message UTF8String] inVoice:vNumber at:startTime];
	}
	else {
		[self addNetMessage:message inVoice:vNumber at:startTime];
	}
}
/**************************/
- (void)addCounter:(int)mNum :(int)bNum :(float)bMult at:(float)time
{

	float fCombo = (float)(mNum * FLASH_MULT + bNum);
	[scheduler addFloatEvent:UPDATE_COUNTER at:time with:fCombo];
}
/**************************/
- (void)addPauseHooks:(int)mNum :(int)numBeats :(float)bMult at:(float)time
{
    NSMutableArray *parts;
    KHPart *aPart;
    KHNote *aNote;
    float rTime;
    int i;
    parts = [score parts];
    aPart = [parts objectAtIndex:1];
    if ([controller activity] != SAVING_FILE) {
        for (i = 0; i < numBeats; i++) {
            rTime = time + (i * bMult);
            aNote = [[KHNote alloc] initWithTimeTag:rTime];
            [aNote setNoteType:KH_hook];
            [aNote setValue1:1];
            [aPart addNote:aNote];
            rTime = time + ((i+.125) * bMult);
            aNote = [[KHNote alloc] initWithTimeTag:rTime];
            [aNote setNoteType:KH_hook];
            [aNote setValue1:1];
            [aPart addNote:aNote];
            rTime = time + ((i+.25) * bMult);
            aNote = [[KHNote alloc] initWithTimeTag:rTime];
            [aNote setNoteType:KH_hook];
            [aNote setValue1:1];
            [aPart addNote:aNote];
            rTime = time + ((i+.375) * bMult);
            aNote = [[KHNote alloc] initWithTimeTag:rTime];
            [aNote setNoteType:KH_hook];
            [aNote setValue1:1];
            [aPart addNote:aNote];
            rTime = time + ((i+.5) * bMult);
            aNote = [[KHNote alloc] initWithTimeTag:rTime];
            [aNote setNoteType:KH_hook];
            [aNote setValue1:1];
            [aPart addNote:aNote];
            rTime = time + ((i+.625) * bMult);
            aNote = [[KHNote alloc] initWithTimeTag:rTime];
            [aNote setNoteType:KH_hook];
            [aNote setValue1:1];
            [aPart addNote:aNote];
            rTime = time + ((i+.75) * bMult);
            aNote = [[KHNote alloc] initWithTimeTag:rTime];
            [aNote setNoteType:KH_hook];
            [aNote setValue1:1];
            [aPart addNote:aNote];
            rTime = time + ((i+.825) * bMult);
            aNote = [[KHNote alloc] initWithTimeTag:rTime];
            [aNote setNoteType:KH_hook];
            [aNote setValue1:1];
            [aPart addNote:aNote];
        }
    }
}
/**************************/
- (void)addFlash:(int)mNum at:(float)time
{
	[scheduler addEvent:FLASH_ONMEASURE at:time with:mNum];
}
/**************************/

- (void)addFlash:(int)mNum :(int)numBeats :(float)bMult at:(float)time
{
	[scheduler addEvent:FLASH_ONMEASURE at:time with:mNum];
}

/**************************/
- (void)addFlashBeat:(int)mNum :(int)bNum at:(float)time
{
    int combo = mNum * FLASH_MULT + bNum;
	[scheduler addEvent:FLASH_ONBEAT at:time with:combo];
}
/**************************/

- (void)addFlashBeat:(int)mNum :(int)bNum :(float)bMult at:(float)time
{
    int combo = mNum * FLASH_MULT + bNum;
	[scheduler addEvent:FLASH_ONBEAT at:time with:combo];
}

/**************************/
enum {LOWPRECISION = 0, MEDPRECISION, MEDHIGHPRECISION, HIGHPRECISION };
/**************************/

- (void)addMetroFlash :(int)mNum :(MeasureInfo *)mInfo atTime:(float)startTime
{
	short *beatArray = [mInfo beatArray];
	short next;
	short n32 = *(beatArray++);
	if ([[controller getPreferences] metronomeShouldFlash]) {
		[scheduler addEvent:METRO_STRONG at:startTime with:1];
		[scheduler addEvent:METRO_STRONG at:startTime + 0.5 with:0];
		while ((next = *(beatArray++))) {
			[scheduler addEvent:METRO_WEAK at:startTime + (n32 * 0.125) with:1];
			[scheduler addEvent:METRO_WEAK at:startTime + (n32 * 0.125) + 0.5 with:0];
			n32 = next;
		}
	}
}

/**************************/

- (void)addFlashSubBeat:(int)mNum :(int)bNum :(float)bMult at:(float)time inScore:(ScoreView *)theScore
{
    int combo = mNum * FLASH_MULT + bNum;
    float calc;
    float tempo = [theScore getTempoAt:mNum :(float)bNum :[theScore shouldUseTempoMap]];
    if (tempo / bMult <= 90.0) precision = HIGHPRECISION;
    else if (tempo / bMult <= 180.0) precision = MEDHIGHPRECISION;
    else if (tempo / bMult <= 360.0) precision = MEDPRECISION;
    else precision = LOWPRECISION;
      
    precision = MEDPRECISION;
     
    switch (precision) {
        case LOWPRECISION:
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time with:(float)combo];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.25*bMult) with:(float)(combo)+0.25];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(.50*bMult) with:(float)(combo)+0.50];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.75*bMult) with:(float)(combo)+0.75];
            break;
        case MEDPRECISION:
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time with:(float)combo];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.125*bMult) with:(float)(combo)+0.125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.25*bMult) with:(float)(combo)+0.25];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.375*bMult) with:(float)(combo)+0.375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(.50*bMult) with:(float)(combo)+0.50];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.625*bMult) with:(float)(combo)+0.625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.75*bMult) with:(float)(combo)+0.75];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.875*bMult) with:(float)(combo)+0.875];
            break;
        case MEDHIGHPRECISION:
            calc = (float)combo;
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time with:calc];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.0625*bMult) with:calc+0.0625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.125*bMult) with:calc+0.125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.1875*bMult) with:calc+0.1875];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.25*bMult) with:calc+0.25];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.3125*bMult) with:calc+0.3125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.375*bMult) with:calc+0.375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.4375*bMult) with:calc+0.4375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(.50*bMult) with:calc+0.50];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.5625*bMult) with:calc+0.5625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.625*bMult) with:calc+0.625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.6875*bMult) with:calc+0.6875];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.75*bMult) with:calc+0.75];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.8125*bMult) with:calc+0.8125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.875*bMult) with:calc+0.875];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.9375*bMult) with:calc+0.9375];
            break;
        case HIGHPRECISION:
            calc = (float)combo;
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time with:calc];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.03125*bMult) with:calc+0.03125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.0625*bMult) with:calc+0.0625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.09375*bMult) with:calc+0.09375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.125*bMult) with:calc+0.125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.15625*bMult) with:calc+0.15625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.1875*bMult) with:calc+0.1875];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.21875*bMult) with:calc+0.21875];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.25*bMult) with:calc+0.25];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.28125*bMult) with:calc+0.28125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.3125*bMult) with:calc+0.3125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.34375*bMult) with:calc+0.34375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.375*bMult) with:calc+0.375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.40625*bMult) with:calc+0.40625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.4375*bMult) with:calc+0.4375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.46875*bMult) with:calc+0.46875];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(.50*bMult) with:calc+0.50];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.53125*bMult) with:calc+0.53125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.5625*bMult) with:calc+0.5625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.59375*bMult) with:calc+0.59375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.625*bMult) with:calc+0.625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.65625*bMult) with:calc+0.65625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.6875*bMult) with:calc+0.6875];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.71875*bMult) with:calc+0.71875];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.75*bMult) with:calc+0.75];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.78125*bMult) with:calc+0.78125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.8125*bMult) with:calc+0.8125];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.84375*bMult) with:calc+0.84375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.875*bMult) with:calc+0.875];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.90625*bMult) with:calc+0.90625];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.9375*bMult) with:calc+0.9375];
            [scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.96875*bMult) with:calc+0.96875];
            break;
    }

/*
    int combo = mNum * FLASH_MULT + bNum;
	float calc;
	float tempo = [theScore getTempoAt:mNum :(float)bNum :[theScore shouldUseTempoMap]];
	if (tempo / bMult <= 90.0) precision = HIGHPRECISION;
	else if (tempo / bMult <= 180.0) precision = MEDHIGHPRECISION;
	else if (tempo / bMult <= 360.0) precision = MEDPRECISION;
	else precision = LOWPRECISION;
    
//    if (bMult == 1.0) precision = MEDPRECISION;
//    else if (bMult == 0.5 || bMult == 0.25) precision = LOWPRECISION;
//    else if (bMult == 2.0) precision = MEDHIGHPRECISION;
//    else if (bMult == 4.0) precision = HIGHPRECISION;
//    else precision = MEDPRECISION;
    
    precision = MEDPRECISION;
    
	switch (precision) {
		case LOWPRECISION:
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time with:(float)combo];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.25*bMult) with:(float)(combo)+0.25];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(.50*bMult) with:(float)(combo)+0.50];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.75*bMult) with:(float)(combo)+0.75];
			break;
		case MEDPRECISION:
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time with:(float)combo];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.125*bMult) with:(float)(combo)+0.125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.25*bMult) with:(float)(combo)+0.25];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.375*bMult) with:(float)(combo)+0.375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(.50*bMult) with:(float)(combo)+0.50];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.625*bMult) with:(float)(combo)+0.625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.75*bMult) with:(float)(combo)+0.75];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.875*bMult) with:(float)(combo)+0.875];
			break;
		case MEDHIGHPRECISION:
			calc = (float)combo;
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time with:calc];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.0625*bMult) with:calc+0.0625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.125*bMult) with:calc+0.125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.1875*bMult) with:calc+0.1875];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.25*bMult) with:calc+0.25];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.3125*bMult) with:calc+0.3125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.375*bMult) with:calc+0.375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.4375*bMult) with:calc+0.4375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(.50*bMult) with:calc+0.50];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.5625*bMult) with:calc+0.5625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.625*bMult) with:calc+0.625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.6875*bMult) with:calc+0.6875];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.75*bMult) with:calc+0.75];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.8125*bMult) with:calc+0.8125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.875*bMult) with:calc+0.875];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.9375*bMult) with:calc+0.9375];
			break;
		case HIGHPRECISION:
			calc = (float)combo;
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time with:calc];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.03125*bMult) with:calc+0.03125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.0625*bMult) with:calc+0.0625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.09375*bMult) with:calc+0.09375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.125*bMult) with:calc+0.125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.15625*bMult) with:calc+0.15625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.1875*bMult) with:calc+0.1875];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.21875*bMult) with:calc+0.21875];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.25*bMult) with:calc+0.25];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.28125*bMult) with:calc+0.28125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.3125*bMult) with:calc+0.3125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.34375*bMult) with:calc+0.34375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.375*bMult) with:calc+0.375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.40625*bMult) with:calc+0.40625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.4375*bMult) with:calc+0.4375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.46875*bMult) with:calc+0.46875];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(.50*bMult) with:calc+0.50];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.53125*bMult) with:calc+0.53125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.5625*bMult) with:calc+0.5625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.59375*bMult) with:calc+0.59375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.625*bMult) with:calc+0.625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.65625*bMult) with:calc+0.65625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.6875*bMult) with:calc+0.6875];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.71875*bMult) with:calc+0.71875];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.75*bMult) with:calc+0.75];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.78125*bMult) with:calc+0.78125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.8125*bMult) with:calc+0.8125];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.84375*bMult) with:calc+0.84375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.875*bMult) with:calc+0.875];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.90625*bMult) with:calc+0.90625];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.9375*bMult) with:calc+0.9375];
			[scheduler addFloatEvent:FLASH_ONSUBBEAT at:time+(0.96875*bMult) with:calc+0.96875];
			break;
	}
 */
}
/**************************/
/*
 #define METRO_LENGTH .10
 #define METRO_STRONG_PITCH	96
 #define METRO_WEAK_PITCH	84
 #define METRO_VEL 64
 #define METRO_QUIET_VEL 32
*/ 
- (void)addPlaybackMetro:(int)mNum :(int)numBeats :(int)typeBeats :(float)bMult at:(float)startTime inVoice:(int)voiceNum
{
	int i;
	switch(numBeats) {
		case 6:
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (1 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (2 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime + (3 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (4 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (5 * bMult) inVoice:voiceNum];
			break;
		case 9:
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (1 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (2 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime + (3 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (4 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (5 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime + (6 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (7 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (8 * bMult) inVoice:voiceNum];
			break;
		case 12:
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (1 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (2 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime + (3 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (4 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (5 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime + (6 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (7 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (8 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime + (9 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (10 * bMult) inVoice:voiceNum];
			[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (11 * bMult) inVoice:voiceNum];
			break;
		default: // all others...
			[self addAMetroNote:METRO_STRONG_PITCH :METRO_LENGTH :METRO_VEL at:startTime inVoice:voiceNum];
				for (i = 1; i < numBeats; i++) {
					[self addAMetroNote:METRO_WEAK_PITCH :METRO_LENGTH :METRO_QUIET_VEL at:startTime + (i * bMult) inVoice:voiceNum];
			}
			break;
	}		 	
}

/**************************/
- (void)addAMetroNote :(int)key :(float)duration :(int)vel at:(float)time inVoice:(int)vNumber
{
	KHNote *aNote2;
	NSMutableArray *parts = [score parts];
	KHPart *aPart = [parts objectAtIndex:vNumber+1];
	ScoreView *theScore = [controller scoreView];
	int soundMessage;
	int gNum = 0;  // always on the first track
	int rawChannel = [[[[theScore midiSetupArray] objectAtIndex:gNum] cellAtRow:0 column:MIDI_CHAN] intValue];
	soundMessage = [theScore outputDeviceOnStaff:gNum];
	if (soundMessage == NOTHING_OUT || soundMessage == AUDIO_OUT) {}
	else if (soundMessage == NETWORK_OUT) {}
	else if (soundMessage == MIDI_OUT) {
        // ADD IN A METRO IN MIDI...
	}
	else if (soundMessage == QT_OUT || (soundMessage >= DLS1_OUT && soundMessage <= DLS6_OUT) || (soundMessage >= AU_OUT && soundMessage <= AU5_OUT)) {
		KHNote *aNote = [[KHNote alloc] initWithTimeTag:time];
		[aNote setNoteType:KH_noteOn];
        aNote.keyNum = key;
        aNote.midiChan = rawChannel;
        aNote.noteTag = key;
        aNote.velocity = vel;
        if ([controller activity] != SAVING_FILE) aNote.staffID = gNum;
		[aPart addNote:aNote];
		aNote2 = [[KHNote alloc] initWithTimeTag:time+duration];
		[aNote2 setNoteType:KH_noteOff];
        aNote2.keyNum = key;
        aNote2.noteTag = key;
        aNote2.velocity = 0;
        aNote2.midiChan = rawChannel;
        if ([controller activity] != SAVING_FILE) aNote2.staffID = gNum;
		[aPart addNote:aNote2];
	}
}
/**************************/
- (void)startRecordingWithPath:(NSString *)path andType:(int)fileType
{
	AudioUnit outputUnit = [dlsController getOutputUnit];
	switch(fileType) {
		case 0:
			captor = [[OutputCapturer alloc] initForM4AFile]; break;
		case 1:
			captor = [[OutputCapturer alloc] initForCAFFile]; break;
		case 2:
			captor = [[OutputCapturer alloc] initForAIFFile]; break;
		case 3:
			captor = [[OutputCapturer alloc] initForWAVFile]; break;
		default:
			captor = [[OutputCapturer alloc] initForM4AFile]; break;
	}
	if (captor) {
		[captor initializeWith:outputUnit :path :0];
		[captor startRecording];
		[self setIsRecording:YES];
	}
}
/**************************/
- (void)stopRecording
{
	[self setIsRecording:NO];
	if (captor) {
		[captor stopRecording];
		captor = nil;
	}
}
/**************************/
- (void)setIsRecording:(BOOL)yesOrNo { isRecording = yesOrNo; }
- (BOOL)isRecording { return isRecording; }
/**************************/
- (void)doFlash:(int)mNum
{
 }
/**************************/
- (void)startScore:(float)tempo :(float)beatDelay :(ScoreView *)theScore
{
	if (tempo <= 0.0) tempo = 60.0;
    if ([defaultConductor inPerformance]) {
    }
    else {
        isPaused = NO;
        playScore = theScore;
        [playScore startMeters];
        [playScore updateVABar:NO];
        [playScore resetAllPageCursors];
        [[controller playingScore] beforePlayback];
        if ([controller dlsOn] && dlsController) {}
        [score buildNoteList];
        score.player = self;  // for messaging
        defaultConductor.player = self; // for messaging;
		[[controller playMenu] setTitle:@"Stop Play"];
		[[controller activityText] setStringValue:@"Playing Score..."];
		isPaused = NO;
 		[self startNetworkConnections:theScore];
		[tempoList removeAllObjects];
		[[controller tempoView] setTempoData:tempoList];
		scoreFollowingTempo = tempo;
		prevConductorSec = 0.0;
        
        playbackTempo = tempo;
        thisBeatTime = 0.0;
        
        [scheduler setConductor:defaultConductor];
        [scheduler startScheduler:0.0];
		scorePlaying = YES;
        
        [defaultConductor setScore:score];
        [defaultConductor setTempo:tempo];
        [defaultConductor setUsesSeparateThread:YES];
        [defaultConductor setTimeDelay:0.0]; // WAS 1.0....
        [defaultConductor startPerformance];
        [controller setMidiProc:PLAYBACK];
    }
}
/**************************/
- (void)stopScore
{
    if (!lockStop) {
		[self forceSoundfileStop];
        [defaultConductor finishPerformance];
	}
}
/**************************/
- (void)stopPlayBack
{
    lockStop = YES;
    [[controller playingScore] updateVABar:YES];
    [controller setMidiProc:PLAYBACK_HALTED];
    [defaultConductor setTempo:60.0];
    playbackTempo = 60.0;
    [scheduler stopScheduler];
    [scheduler setConductor:nil];
     if (isPaused) [self stopPauseFlash];
    isPaused = NO;
    if (score) [score removeNoteList];
 	if (isPaused) [self stopPauseFlash];
    isPaused = NO;
	[self sendAllNotesOff];
	[playScore stopMeters];
	if (isRecording) [self stopRecording];
	playScore = NULL;
    scorePlaying = NO;
	[self closeNetworkConnections];
	[self releaseSoundfilePlayers];
    [[controller playingScore] stopFlashMeasure];
	[[controller playingScore] resetAllPageCursors];
    [[controller playingScore] afterPlayback];
    [controller shutOff];
     [[controller activityText] setStringValue:@""];
    lockStop = NO;
	[self stopLink];
    [controller setMidiProc:PLAYBACK_HALTED];
    [NSTimer scheduledTimerWithTimeInterval:0.5 target:self selector:@selector(startKeyboardPlayer) userInfo:nil repeats:NO];
}
/**************************/
- (BOOL)pausePlayback
{
    
   if (isPaused) {
       [[controller activityText] setStringValue:@"Playing Score..."];
       [self stopPauseFlash];
       
       lastBeatCall = [NSDate date];
       
       [defaultConductor resume];
       [scheduler resumeScheduler];
       [self resumeSoundfiles];
       isPaused = NO;
    }
    else {
        [defaultConductor pause];
        [scheduler pauseScheduler];
        [self startPauseFlash];
		[self pauseSoundfiles];
        isPaused = YES;
        [[controller activityText] setStringValue:@"Playback Paused..."];
    }
    return isPaused;
}
/**************************/
- (void)setChooser:(Chooser *)theChooser
{
	chooser = theChooser;
}
/**************************/
- (BOOL)scorePlaying
{
	return scorePlaying;
}
/************************
- (id)midi
{
    return midi;
}
- (MKMidi *)midiOut
{
	return midiOut1;
}
***********************/
- (void)sendPanningLocationFloat:(float)precise inVoice:(int)vNum atTime:(float)time
{
    NSMutableArray *parts;
    KHNote *aNote;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    aNote = [[KHNote alloc] initWithTimeTag:time];
    if (outDevice == MIDI_OUT)
        [aNote setMidiChan:channel];
    else
        [aNote setMidiChan:rawChannel];
    [aNote setNoteType:KH_controlChange];
    [aNote setStaffID:whichStaff];
    [aNote setValue1:10];
    [aNote setValue2:(int)precise];
    parts = [score parts];
    [(KHPart *)[[score parts] objectAtIndex:vNum+1] addNote:aNote];
}

/**************************/
- (void)sendPanningLocation:(int)location inVoice:(int)vNum atTime:(float)time
{
    KHNote *aNote;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    aNote = [[KHNote alloc] initWithTimeTag:time];
    if (outDevice == MIDI_OUT)
        [aNote setMidiChan:channel];
    else
        [aNote setMidiChan:rawChannel];
    [aNote setNoteType:KH_controlChange];
    [aNote setStaffID:whichStaff];
    [aNote setValue1:10];
    [aNote setValue2:(location * 127.0 / 4.0)];
    [(KHPart *)[[score parts] objectAtIndex:vNum+1] addNote:aNote];
}
/**************************/
- (void)sendModValue:(int)mod inVoice:(int)vNum atTime:(float)time
{
    KHNote *aNote;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    aNote = [[KHNote alloc] initWithTimeTag:time];
    [aNote setNoteType:KH_controlChange];
    if (outDevice == MIDI_OUT)
        [aNote setMidiChan:channel];
    else
        [aNote setMidiChan:rawChannel];
    [aNote setStaffID:whichStaff];
    [aNote setValue1:1];
    [aNote setValue2:mod];
    [(KHPart *)[[score parts] objectAtIndex:vNum+1] addNote:aNote];
}
/**************************/
- (void)sendControllerValue:(int)mod :(int)whichControl inVoice:(int)vNum atTime:(float)time
{
    NSMutableArray *parts;
    KHNote *aNote;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    if (whichControl > 0 && whichControl < 128) {
        aNote = [[KHNote alloc] initWithTimeTag:time];
        [aNote setNoteType:KH_controlChange];
        if (outDevice == MIDI_OUT)
            [aNote setMidiChan:channel];
        else
            [aNote setMidiChan:rawChannel];
        [aNote setStaffID:whichStaff];
        [aNote setValue1:whichControl];
        [aNote setValue2:mod];
        parts = [score parts];
        [(KHPart *)[[score parts] objectAtIndex:vNum+1] addNote:aNote];
    }
}
/**************************/
- (void)sendBendValue:(int)bend inVoice:(int)vNum atTime:(float)time
{
    NSMutableArray *parts;
    KHNote *aNote;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    aNote = [[KHNote alloc] initWithTimeTag:time];
    [aNote setNoteType:KH_pitchBend];
    if (outDevice == MIDI_OUT) [aNote setMidiChan:channel];
    else [aNote setMidiChan:rawChannel];
    [aNote setStaffID:whichStaff];
    [aNote setValue1:bend]; // value between 0 and 127 -- 64 is the centre value
    parts = [score parts];
    [(KHPart *)[[score parts] objectAtIndex:vNum+1] addNote:aNote];
}
/**************************/
- (void)sendVolumeSetting:(int)volume inVoice:(int)vNum atTime:(float)time
{
    KHNote *aNote;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    aNote = [[KHNote alloc] initWithTimeTag:time];
    if (outDevice == MIDI_OUT)
        [aNote setMidiChan:channel];
    else
        [aNote setMidiChan:rawChannel];
    [aNote setStaffID:whichStaff];
    [aNote setValue1:7];
    [aNote setValue2:(int)volume];
    [(KHPart *)[[score parts] objectAtIndex:vNum+1] addNote:aNote];
}
/**************************/
/**************************/
- (void)sendPedalChange:(int)vel inVoice:(int)vNum at:(float)time
{
    KHNote *aNote;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    aNote = [[KHNote alloc] initWithTimeTag:time];
    [aNote setNoteType:KH_controlChange];
    if (outDevice == MIDI_OUT)
        [aNote setMidiChan:channel];
    else
        [aNote setMidiChan:rawChannel];
    [aNote setStaffID:whichStaff];
    [aNote setValue1:SUSTAIN_PEDAL];
    [aNote setValue2:vel];
    [(KHPart *)[[score parts] objectAtIndex:vNum+1] addNote:aNote];
}

/**************************/
- (void)sendPatchChange:(int)patchNum inVoice:(int)vNum at:(float)time
{
    NSMutableArray *parts;
    KHNote *aNote;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    if ((outDevice >= DLS1_OUT && outDevice <= DLS6_OUT) && ![dlsController dlsAllowsPatchChanges]) return;
    else {
        aNote = [[KHNote alloc] initWithTimeTag:time];
        if (outDevice == MIDI_OUT)
            [aNote setMidiChan:channel];
        else
            [aNote setMidiChan:rawChannel];
        [aNote setStaffID:whichStaff];
        aNote.noteType = KH_programChange;
        if ([controller activity] == SAVING_FILE && patchNum > 0)
             aNote.value1 = patchNum - 1;
        else aNote.value1 = patchNum;
        parts = [score parts];
        [(KHPart *)[parts objectAtIndex:vNum+1] addNote:aNote];
    }
}
/**************************/
- (void)sendBankChange:(int)patchNum inVoice:(int)vNum at:(float)time
{
    NSMutableArray *parts;
    KHNote *aNote;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    if ((outDevice >= DLS1_OUT && outDevice <= DLS6_OUT) && ![dlsController dlsAllowsPatchChanges]) return;
    else {
        aNote = [[KHNote alloc] initWithTimeTag:time];
        if (outDevice == MIDI_OUT)
            [aNote setMidiChan:channel];
        else
            [aNote setMidiChan:rawChannel];
        [aNote setStaffID:whichStaff];
        aNote.noteType = KH_bankChange;
        if ([controller activity] == SAVING_FILE && patchNum > 0) {}
        else aNote.value1 = patchNum;
        parts = [score parts];
        [(KHPart *)[parts objectAtIndex:vNum+1] addNote:aNote];
    }
}
/**************************/
- (void)sendKeySwitch:(int)patchNum inVoice:(int)vNum at:(float)time
{
    NSMutableArray *parts;
    KHNote *aNote, *aNoteOff;
    ScoreView *theScore = [controller scoreView];
    int whichStaff = (vNum / VOICES_PER_STAFF);
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int outDevice = [theScore outputDeviceOnStaff:whichStaff];
    int channel = [theScore getChannelOfGStaff:whichStaff];
    int rawChannel = [theScore channelOnStaff:whichStaff];
    if (patchNum >= 0) {
        aNote = [[KHNote alloc] initWithTimeTag:time];
        if (outDevice == MIDI_OUT)[aNote setMidiChan:channel];
        else [aNote setMidiChan:rawChannel];
        [aNote setNoteType:KH_noteOn];
        [aNote setKeyNum:patchNum];    // this is actually the pitch...
        [aNote setNoteTag:patchNum];
        [aNote setVelocity:10];
        [aNote setStaffID:whichStaff];
        aNoteOff = [[KHNote alloc] initWithTimeTag:time + 0.1];
        [aNoteOff setNoteType:KH_noteOff];
        [aNoteOff setKeyNum:patchNum];
        if (outDevice == MIDI_OUT)[aNoteOff setMidiChan:channel];
        else [aNoteOff setMidiChan:rawChannel];
        [aNoteOff setNoteTag:patchNum];
        [aNoteOff setKeyNum:patchNum];
        [aNoteOff setVelocity:0];
        [aNoteOff setStaffID:whichStaff];
        parts = [score parts];
        [(KHPart *)[parts objectAtIndex:vNum+1] addNote:aNote];
        [(KHPart *)[parts objectAtIndex:vNum+1] addNote:aNoteOff];
    }
}
/**************************/
-(void)wait:(double)seconds
{
    NSTimeInterval theInterval = 0;
    NSDate *date = [NSDate date];
	
    while (theInterval <= seconds)
    {
        theInterval = [[NSDate date] timeIntervalSinceDate:date];
    }
}
/************************
- (void)sendPedalOff:(MKMidi *)mDevice
{
	MKNote *aNote;
	int i;
	aNote = [[MKNote alloc] initWithTimeTag:0.0];
	[aNote setNoteType:MK_mute];
	[aNote setPar:MK_controlChange toInt:SUSTAIN_PEDAL];
	[aNote setPar:MK_controlVal toInt:PED_UP];
	for (i = 0; i < 16; i++) {
		[aNote setPar:MK_midiChan toInt:i];
		[[mDevice channelNoteReceiver:i] receiveNote:aNote];
	}
	[aNote release];
}
***********************/
- (void)sendNotesOff
{
    NSLog(@"MK removed sendNotesOff");
/*
	int temp = activeMIDIOutputs;
    if ([CONTROLLER midiOn] && midi) {
   }
	if (temp >= 128) {
		[self sendPedalOff:midiOut8];
		[midiOut8 allNotesOff];
		temp -= 128;
	}
	if (temp >= 64) {
		[self sendPedalOff:midiOut7];
		[midiOut7 allNotesOff];
		temp -= 64;
	}
	if (temp >= 32) {
		[self sendPedalOff:midiOut6];
		[midiOut6 allNotesOff];
		temp -= 32;
	}
	if (temp >= 16) {
		[self sendPedalOff:midiOut5];
		[midiOut5 allNotesOff];
		temp -= 16;
	}
	if (temp >= 8) {
		[self sendPedalOff:midiOut4];
		[midiOut4 allNotesOff];
		temp -= 8;
	}
	if (temp >= 4) {
		[self sendPedalOff:midiOut3];
		[midiOut3 allNotesOff];

		temp -= 4;
	}
	if (temp >= 2) {
		[self sendPedalOff:midiOut2];
		[midiOut2 allNotesOff];
		temp -= 2;
	}
	if (temp >= 1) {
		[self sendPedalOff:midiOut1];
        NSLog(@"about to send all notes off - rCount %ld", [midiOut1 retainCount]);
		[midiOut1 allNotesOff];
		temp -= 1;
	}
*/
}
/**************************/
- (void)forceAllNotesOff
{
   NSLog(@"MK removed sendNotesOff");
/*
	int temp = activeMIDIOutputs;
	if (temp >= 128) {
		[self sendPedalOff:midiOut8];
		[midiOut8 allNotesOffBlast];
		temp -= 128;
	}
	if (temp >= 64) {
		[self sendPedalOff:midiOut7];
		[midiOut7 allNotesOffBlast];
		temp -= 64;
	}
	if (temp >= 32) {
		[self sendPedalOff:midiOut6];
		[midiOut6 allNotesOffBlast];
		temp -= 32;
	}
	if (temp >= 16) {
		[self sendPedalOff:midiOut5];
		[midiOut5 allNotesOffBlast];
		temp -= 16;
	}
	if (temp >= 8) {
		[self sendPedalOff:midiOut4];
		[midiOut4 allNotesOffBlast];
		temp -= 8;
	}
	if (temp >= 4) {
		[self sendPedalOff:midiOut3];
		[midiOut3 allNotesOffBlast];
		temp -= 4;
	}
	if (temp >= 2) {
		[self sendPedalOff:midiOut2];
		[midiOut2 allNotesOffBlast];
		temp -= 2;
	}
	if (temp >= 1) {
		[self sendPedalOff:midiOut1];
		[midiOut1 allNotesOffBlast];
		temp -= 1;
	}
	if (activeMIDIOutputs) [self wait:0.5];
 */
}
/*******************************/
- (void)flashPause:(id)timer
{
    BOOL state = [[controller pauseButtonOutlet] state];
    [[controller pauseButtonOutlet] setState:!state];
    if ([[controller playingScore] tempPause])
        [[[controller playingScore] tempPause] setState:!state];
}
/*******************************/

/*******************************/
- (void)startPauseFlash
{
	[[controller pauseButtonOutlet] setState:YES];
    if ([[controller playingScore] tempPause])
        [[[controller playingScore] tempPause] setState:YES];
}
/*******************************/
/*******************************/
- (void)stopPauseFlash
{
	[[controller pauseButtonOutlet] setState:NO];
    if ([[controller playingScore] tempPause])
        [[[controller playingScore] tempPause] setState:NO];
}

/**************************/
-(float) deltaTime
{
    return deltaTime;
}
/**************************/
//- (id)quicktimeFilter { return quicktimeFilter; }
/**************************/
- (BOOL)isPaused {return isPaused; }
/**************************/
- (void)setDLSController:(DLSController *)theC 
{ 
	dlsController = theC;
}
/**************************/
/**************************/
- (NetConnector *)netConnector { return netConnector; }
/**************************/
- (void)startNetworkConnections:(ScoreView *)theScore
{
	[netConnector makeConnections:theScore];
}
/**************************/
- (void)closeNetworkConnections
{
	[netConnector closeAllSockets];
}
/**************************/
/**************************/
- (void)sendMessagesNow:(NSMutableArray *)eList :(NSString *)chars fromScore:(ScoreView *)theScore
{
	int number = [chars characterAtIndex:0] - 48;
	NSMutableString *text = [NSMutableString stringWithFormat:@"/napid %d", number];
	NSEnumerator *enum1 = [eList objectEnumerator];
	id note;
	while ((note = [enum1 nextObject])) {
		if (isAnyNoteOrRest([note routineCode])) {
			if ([note fivosID]) [text appendString:[NSString stringWithFormat:@" %d", [note fivosID]]];
		}
	}
	if (![netConnector outputConnected]) [netConnector makeConnections:theScore];	
	[netConnector setNetMessage:text onChannel:1 inScore:theScore];  // use the first output channel
}
/**************************/
- (void)sendNetMessage:(KHNote *)aNote fromScore:(ScoreView *)theScore
{
    NSString *text;
    int staff = 0;
    int outChannel = 0;
    if (netConnector) {
        if ([aNote hasNetworkMessage]) {
            staff = [aNote staffID];
            text = [aNote message];
            if (staff >= 0) outChannel = [theScore networkChannelOnStaff:staff];
            else if (staff == -1) outChannel = 1;
            if (outChannel) [netConnector setNetMessage:text onChannel:outChannel inScore:theScore];
        }
    }
}
/*********************
- (void)sendConTimbreOnMessage:(MKNote *)aNote fromScore:(ScoreView *)theScore
{
	int noteID = 0;
    int ctID = 0;
	if (netConnector) {
		int outChannel = 0;
		double duration = 0.25;
        if ([aNote isParPresent:MK_c2Ratio]) {
            ctID = [aNote parAsInt:MK_c2Ratio];
        }

		if ([aNote isParPresent:MK_waveLen]) {
			duration = [aNote parAsDouble:MK_waveLen];
			}
		if ([aNote isParPresent:MK_cRatio]) {
			noteID = [aNote parAsInt:MK_cRatio];
		}
		if (duration < 0.01) duration = 0.01;
		int keyNum = [aNote parAsInt:MK_keyNum];
        float finalPitch = (float)keyNum;
        if (keyNum > 127) {
            int adjustedPitch = keyNum;
            float fraction = ((float)(keyNum & 0x00FF) / 256.0);
            adjustedPitch = (keyNum >> 8);
            adjustedPitch %= 128;
            finalPitch = adjustedPitch + fraction;
       }
		int vel = [aNote parAsInt:MK_velocity];
		int staff = [aNote parAsInt:MK_text];
		if (staff >= 0) outChannel = [theScore networkChannelOnStaff:staff];
		else if (staff == -1) {
			outChannel = 1;
			staff = 0;
		}
		if (outChannel) {
            if (ctID) {
                [netConnector conTimbreProgramChange:ctID :staff :outChannel];
            }
            [netConnector conTimbreStartNoteData:finalPitch :vel :staff :duration :outChannel :noteID];
		}
	}
}
- (void)setConTimbreProgramChange:(MKNote *)aNote fromScore:(ScoreView *)theScore
{
 	if (netConnector) {
        int outChannel = 0;
        int pNum = [aNote parAsInt:MK_programChange];
        if (pNum < 1) pNum = 1;
        int staff = [aNote parAsInt:MK_text];
        if (staff >= 0) outChannel = [theScore networkChannelOnStaff:staff];
 		else if (staff == -1) {
			outChannel = 1;
			staff = 0;
		}
 		if (outChannel) {
			[netConnector conTimbreProgramChange:pNum :staff :outChannel];
		}
    }
}
- (void)turnConTimbreOff:(int)noteID :(int)chan fromScore:(ScoreView *)theScore
{
    [netConnector conTimbreStopNoteData:0.0 :1 :1 :noteID];  // we only need the note ID to turn it off...
}
- (void)sendConTimbreOffMessage:(MKNote *)aNote fromScore:(ScoreView *)theScore
{
	int noteID = 0;
	if (netConnector) {
		int outChannel = 0;
		int keyNum = [aNote parAsInt:MK_keyNum];
		int staff = [aNote parAsInt:MK_text];
		if (staff >= 0) outChannel = [theScore networkChannelOnStaff:staff];
		else if (staff == -1) {
			outChannel = 1;
			staff = 0;
		}
		if ([aNote isParPresent:MK_cRatio]) {
			noteID = [aNote parAsInt:MK_cRatio];
		}
		if (outChannel) {
			[netConnector conTimbreStopNoteData:keyNum :staff :outChannel :noteID];
		}
	}
}
- (void)sendConTimbreDynamic:(MKNote *)aNote fromScore:(ScoreView *)theScore
{
	float vel = -1.0;
	if (netConnector) {
		int outChannel = 0;
		int staff = [aNote parAsInt:MK_text];
		if (staff >= 0) outChannel = [theScore networkChannelOnStaff:staff];
		else if (staff == -1) {
			outChannel = 1;
			staff = 0;
		}
		if ([aNote isParPresent:MK_c2Phase]) {
			vel = [aNote parAsDouble:MK_c2Phase];
		}
		if (outChannel && vel) {
			[netConnector conTimbreDynamicData:vel :staff :outChannel];
		}
	}
}
*/
/**************************/
/**************************/
- (void)sendImmediateMessage:(NSString *)mess  :(ScoreView *)theScore
{
	if (![netConnector outputConnected]) [netConnector makeConnections:theScore];	
	[netConnector setNetMessage:mess onChannel:1 inScore:theScore];
}
/**************************/
// KH parse the string and divide into separate messages...

- (void)addNetMessage:(NSString *)message inVoice:(int)vNumber at:(float)time
{
    NSMutableArray *parts;
    KHPart *aPart;
    KHNote *aNote;
    NSString *text;
    int i;
    NSArray *stringList = [message componentsSeparatedByString:@";\n"];
    int vps = VOICES_PER_STAFF;
    if ([controller activity] != SAVING_FILE) {
        parts = [score parts];
        for (i = 0; i < [stringList count]; i++) {
            text = [stringList objectAtIndex:i];
            if ([text length] > 0) {
                if (vNumber == -1) {
                    aPart = [parts objectAtIndex:1];
                    aNote = [[KHNote alloc] initWithTimeTag:time];
                    [aNote setNoteType:KH_networkMessage];
                    [aNote setMessage:text];
                    [aNote setMidiChan:1];
                    [aNote setStaffID:-1];
                }
                else {
                    aPart = [parts objectAtIndex:vNumber+1];
                    aNote = [[KHNote alloc] initWithTimeTag:time];
                    [aNote setNoteType:KH_networkMessage];
                    [aNote setMessage:text];
                    [aNote setMidiChan:((vNumber / vps) % 16) + 1];
                    [aNote setStaffID:(vNumber / vps)];
                }
                [aPart addNote:aNote];
            }
        }
    }
}
/********************/
/* 
we need to keep track of the bus/channel for each soundfile --- they can each be put on a different
bus of the masterMixer  (0 and 1 are already reserved for DLS and AU)
*/
/********************/
/********************/
- (void)resetChannelCounter
{
	channelCounter = START_CHANNEL;
}
/********************/
- (void)addSoundFile:(NSString *)path volume:(float)vol at:(float)time in:(int)vNumber
{
    
    NSLog(@"addSoundFile - this is a problem becauyse the scheduler is not ready yet");
	int soundMessage = [[controller scoreView] outputDeviceOnStaff:(vNumber / VOICES_PER_STAFF)];
	AUGraph graph = [[controller dlsController] getGraph];
	FilePlayer *khPlayer;
	if (soundMessage == NOTHING_OUT || !graph) {}
	else {
		if ([[NSFileManager defaultManager] isReadableFileAtPath:path]) {
			khPlayer = [[FilePlayer alloc] init];
			if ([khPlayer loadAudioFileFromPath:path]) {
				[khPlayer createAudioUnitInGraph:graph onBus:channelCounter++];
				[khPlayer setDelegate:self];			
				[khPlayer setVolume:vol];  // set vol here
				[sfArray addObject:khPlayer];
				[sfVolumeArray addObject:[NSNumber numberWithFloat:vol]];
				[scheduler addEvent:PLAY_SOUNDFILE at:time with:(int)([sfArray count] - 1)];
			}
		}
	}
}
/********************/
- (void)pauseSoundfiles
{
	NSEnumerator *enum1 = [sfArray objectEnumerator];
	FilePlayer *sfPlayer;
	 while ((sfPlayer = [enum1 nextObject])) {
		if ([sfPlayer status] == STATUS_PLAYING ||
			[sfPlayer status] == STATUS_CUED) [sfPlayer pause];
	 }
}
/********************/
- (void)resumeSoundfiles
{
	NSEnumerator *enum1 = [sfArray objectEnumerator];
	FilePlayer *sfPlayer;
	while ((sfPlayer = [enum1 nextObject])) {
		if ([sfPlayer status] == STATUS_PAUSED) [sfPlayer resume];
	}	
}
/********************/
- (void)forceSoundfileStop
{
	int status;
	NSEnumerator *enum1 = [sfArray objectEnumerator];
	FilePlayer *sfPlayer;
	while ((sfPlayer = [enum1 nextObject])) {
		status = [sfPlayer status];
		if (status == STATUS_PLAYING || status == STATUS_PAUSED) [sfPlayer stop];		
		else if (status == STATUS_CUED || status == STATUS_INIT) {
			[self filePlayer:sfPlayer didFinishPlaying:YES];
		}
		else { 
		}
	}
}
/********************/
- (void)playSoundfile:(int)sfNumber
{
	float vol = 0.8;
	FilePlayer *thePlayer;
	if (sfNumber < [sfArray count]) {
		if (sfNumber < [sfVolumeArray count]) vol = [[sfVolumeArray objectAtIndex:sfNumber] floatValue];
		thePlayer = (FilePlayer *)[sfArray objectAtIndex:sfNumber];		
		[thePlayer prepare];
		[thePlayer startPlaying];
	}
}
/********************/
// USE A DELEGATE METHOD...
- (void)releaseSoundfilePlayers
{
	[sfArray removeAllObjects];
	[sfVolumeArray removeAllObjects];
}
/**************************/
- (void)filePlayer:(FilePlayer *)thePlayer didFinishPlaying:(BOOL)yesOrNo
{
    thePlayer = nil;
}
/********************/
/********************/
/********************/
- (void)playScreenNote:(int)keyNum
{
  ScoreView *theScore = [controller scoreView];
  int vel, gNum, channel, trans, outDevice, bank;
  
  vel = [controller currentVel];
  if (theScore) {
      gNum = [theScore gStaffNumber];
      channel = [theScore getChannelOfGStaff:gNum];
      trans = [theScore playbackTransAt:gNum];
      outDevice = [theScore outputDeviceOnStaff:gNum];
      bank = [theScore getBankAt:gNum];
  }
  else {
      gNum = 0;
      channel = 1;
      trans = 0;
      outDevice = DLS1_OUT;
      bank = 0;
  }
  lastGNum = gNum;
  if ([controller midiProc] != KEYBOARD) {
      if ([controller midiProc] == PLAYBACK) [self stopScore];
      else [self startKeyboardPlayer];
  }
  if (theScore) keyNum = [theScore checkPercussionMap:keyNum :channel :bank];
  keyNum += trans;
  switch (outDevice) {
      case MIDI_OUT:
          [self midiPlayScreenNote:keyNum :vel :channel :bank];
           break;
      case QT_OUT:
          outDevice = DLS1_OUT;
      case DLS1_OUT:
      case DLS2_OUT:
      case DLS3_OUT:
      case DLS4_OUT:
      case DLS5_OUT:
      case DLS6_OUT:
      case AUDIO_OUT:
      case NETWORK_OUT:
          if ([controller dlsOn] && dlsController) {
              [dlsController playScreenNote:keyNum :vel :channel inModule:outDevice-DLS1_OUT];
          }
          break;
      case AU_OUT:
          if ([controller dlsOn] && dlsController) {
              [[dlsController audioSystem] auPlayScreenNote:keyNum :vel :channel];
          }
          break;
      case AU1_OUT:
          if ([controller dlsOn] && dlsController) {
              [[dlsController audioSystem1] auPlayScreenNote:keyNum :vel :channel];
          }
          break;
      case AU2_OUT:
          if ([controller dlsOn] && dlsController) {
              [[dlsController audioSystem2] auPlayScreenNote:keyNum :vel :channel];
          }
          break;
      case AU3_OUT:
          if ([controller dlsOn] && dlsController) {
              [[dlsController audioSystem3] auPlayScreenNote:keyNum :vel :channel];
          }
          break;
      case AU4_OUT:
          if ([controller dlsOn] && dlsController) {
              [[dlsController audioSystem4] auPlayScreenNote:keyNum :vel :channel];
          }
          break;
      case AU5_OUT:
          if ([controller dlsOn] && dlsController) {
              [[dlsController audioSystem5] auPlayScreenNote:keyNum :vel :channel];
        }
        break;
    }
}
/**************************/
- (void)lastNoteOff
{
    ScoreView *theScore = [controller scoreView];
    int gNum, channel, outDevice, lChannel, bank;
    if (theScore) {
        gNum = lastGNum;
        channel = [theScore getChannelOfGStaff:gNum];
        outDevice = [theScore outputDeviceOnStaff:gNum];
        lChannel = [theScore channelOnStaff:gNum];
        bank = [theScore getBankAt:gNum];
}
    else {
        gNum = lastGNum;
        channel = 1;
        outDevice = DLS1_OUT;
        lChannel = 1;
        bank = 0;
    }
    if ([controller midiProc] != KEYBOARD) {
        if ([controller midiProc] == PLAYBACK) [self stopScore];
        else [self startKeyboardPlayer];
    }
    switch (outDevice) {
        case MIDI_OUT:
            [self midiLastNoteOff:channel :bank];
            break;
        case QT_OUT:
            outDevice = DLS1_OUT;
        case DLS1_OUT:
        case DLS2_OUT:
        case DLS3_OUT:
        case DLS4_OUT:
        case DLS5_OUT:
        case DLS6_OUT:
        case AUDIO_OUT:
        case NETWORK_OUT:
            if ([controller dlsOn] && dlsController) {
                [dlsController lastNoteOff:channel inModule:outDevice-DLS1_OUT];
            }
            break;
        case AU_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem] auLastNoteOff:channel];
            }
            break;
        case AU1_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem1] auLastNoteOff:channel];
            }
            break;
        case AU2_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem2] auLastNoteOff:channel];
            }
            break;
        case AU3_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem3] auLastNoteOff:channel];
            }
            break;
        case AU4_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem4] auLastNoteOff:channel];
            }
            break;
        case AU5_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem5] auLastNoteOff:channel];
            }
            break;
    }
}

/****************************************/
/****************************************/
/****************************************/
/****************************************/
//     NEW SCORE-BASED ROUTINES....
/****************************************/
/****************************************/
/****************************************/
/****************************************/
static int lastCTNoteID;

- (void)playScreenNote:(id)noteImage inScore:(ScoreView *)theScore
{
	int vel = [controller currentVel];
	int keyNum = [noteImage keyNote];
    int gNum = [[noteImage staffAssoc] gStaffNum];
    int channel = [theScore getChannelOfGStaff:gNum];
    int trans = [theScore playbackTransAt:gNum];
	int outDevice = [theScore outputDeviceOnStaff:gNum];
	int bank = [theScore getBankAt:gNum];
	int lChannel = [theScore channelOnStaff:gNum];  // not with bank
	lastGNum = gNum;
    if ([controller midiProc] != KEYBOARD) {
		if ([controller midiProc] == PLAYBACK) [self stopScore];
		else [self startKeyboardPlayer];
    }
	
    keyNum = [theScore checkPercussionMap:keyNum :channel :bank];
    keyNum += trans;
    switch (outDevice) {
		case MIDI_OUT:
            [self midiPlayScreenNote:keyNum :vel :channel :bank];
			break;
		case QT_OUT:
			outDevice = DLS1_OUT;  
		case DLS1_OUT:
		case DLS2_OUT:
		case DLS3_OUT:
		case DLS4_OUT:
		case DLS5_OUT:
		case DLS6_OUT:
		case AUDIO_OUT:
		case NETWORK_OUT:
			if ([theScore dlsOn] && dlsController) {
				[dlsController playScreenNote:keyNum :vel :channel inModule:outDevice-DLS1_OUT];
			}
			break;
		case AU_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem] auPlayScreenNote:keyNum :vel :lChannel];  // or through controller...
			}
			break;
		case AU1_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem1] auPlayScreenNote:keyNum :vel :lChannel];  // or through controller...
			}
			break;
		case AU2_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem2] auPlayScreenNote:keyNum :vel :lChannel];  // or through controller...
			}
			break;
		case AU3_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem3] auPlayScreenNote:keyNum :vel :lChannel];  // or through controller...
			}
			break;
		case AU4_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem4] auPlayScreenNote:keyNum :vel :lChannel];  // or through controller...
			}
			break;
		case AU5_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem5] auPlayScreenNote:keyNum :vel :lChannel];  // or through controller...
			}
		case CONTIMBRE_OUT:
			lastCTNoteID = getNextID();
			[netConnector conTimbreStartNote:noteImage :lastCTNoteID :gNum];
			break;
	}
}
/**************************/
- (void)lastNoteOffInScore:(ScoreView *)theScore
{
	//	int gNum = [[controller scoreView] gStaffNumber];
	int gNum = lastGNum;	// a static variable for now...
    int channel = [theScore getChannelOfGStaff:gNum];
	int outDevice = [theScore outputDeviceOnStaff:gNum];
	int lChannel = [theScore channelOnStaff:gNum];  // not with bank
    int bank = [theScore getBankAt:gNum];  // not with bank
    if ([controller midiProc] != KEYBOARD) {
        if ([controller midiProc] == PLAYBACK) [self stopScore];
        else [self startKeyboardPlayer];
    }
//    [noteOff setNoteTag:[noteOn noteTag]];
//    [noteOff setPar:MK_keyNum toInt:[noteOn keyNum]];
//    [noteOff setPar:MK_velocity toInt:0];
    switch (outDevice) {
		case MIDI_OUT:
            [self midiLastNoteOff:channel :bank];
			break;
		case QT_OUT:
			outDevice = DLS1_OUT;  
		case DLS1_OUT:
		case DLS2_OUT:
		case DLS3_OUT:
		case DLS4_OUT:
		case DLS5_OUT:
		case DLS6_OUT:
		case AUDIO_OUT:
		case NETWORK_OUT:
			if ([theScore dlsOn] && dlsController) {
				[dlsController lastNoteOff:channel inModule:outDevice-DLS1_OUT];
			}
			break;
		case AU_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem] auLastNoteOff:lChannel];
			}
			break;
		case AU1_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem1] auLastNoteOff:lChannel];
			}
			break;
		case AU2_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem2] auLastNoteOff:lChannel];
			}
			break;
		case AU3_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem3] auLastNoteOff:lChannel];
			}
			break;
		case AU4_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem4] auLastNoteOff:lChannel];
			}
			break;
		case AU5_OUT:
			if ([theScore dlsOn] && dlsController) {
				[[dlsController audioSystem5] auLastNoteOff:lChannel];
			}
		case CONTIMBRE_OUT:
			[netConnector conTimbreStopNote:lastCTNoteID :gNum];
			break;
	}
}
/**************************/
/**************************/
- (void)changeNote:(id)noteImage inScore:(ScoreView *)theScore
{
    
    [self lastNoteOffInScore:theScore];
    [self playScreenNote:noteImage inScore:theScore];
}
/**************************/
BOOL lastNoteHadPitchBend = NO;
/**************************/
- (void)addANote:note :(int)key :(float)duration :(int)vel at:(float)time inVoice:(int)vNumber inScore:(ScoreView *)theScore
{
   KHNote *aNote;
   KHNote *aNote2;
   NSMutableArray *parts = [score parts];
   KHPart *aPart = [parts objectAtIndex:vNumber+1];
   int adjustedPitch;
   float adjustment = 0.0;
   int gNum = [[note staffAssoc] gStaffNum];
   if (gNum >= NEW_MAX_STAVES) gNum = 0;
   int acc = [note accidental];
   int rawChannel = [theScore channelOnStaff:gNum];
   int soundMessage = [theScore outputDeviceOnStaff:gNum];
   adjustedPitch = key;
   if (soundMessage == NOTHING_OUT || soundMessage == AUDIO_OUT) {}
   else if (soundMessage == NETWORK_OUT) {
       if ([note isExtendedNote] && [controller activity] != SAVING_FILE && [controller shouldPlayMax]) {
           [self addMaxExtendedNote:note inVoice:vNumber at:time];
       }
   }
   else if (soundMessage == MIDI_OUT) {
       if ([note isExtendedNote] && [controller activity] != SAVING_FILE && [controller shouldPlayMax]) {
           [self addMaxExtendedNote:note inVoice:vNumber at:time];
       }
       else {
           aNote = [[KHNote alloc] initWithTimeTag:time];
           [aNote setNoteType:KH_noteOn];
           [aNote setKeyNum:adjustedPitch];
           [aNote setMidiChan:rawChannel];
           [aNote setNoteTag:key];
           [aNote setVelocity:vel];
           [aNote setStaffID:gNum];
           
           if ([[CONTROLLER getPreferences] colourNotes]) {
                [aNote2 setNoteLink:note];
           }

           [aPart addNote:aNote];
           if (acc >= THREEQ_FLAT) {
           }
           aNote2 = [[KHNote alloc] initWithTimeTag:time+duration];
           [aNote2 setNoteType:KH_noteOff];
           [aNote2 setNoteTag:key];
           
           [aNote2 setKeyNum:adjustedPitch];
           [aNote2 setVelocity:0];
           [aNote2 setStaffID:gNum];
           [aNote2 setMidiChan:rawChannel];
           
           if ([[CONTROLLER getPreferences] colourNotes]) {
                [aNote2 setNoteLink:note];
           }

           [aPart addNote:aNote2];
       }
   }
   else if (soundMessage == QT_OUT || (soundMessage >= DLS1_OUT && soundMessage <= DLS6_OUT) || (soundMessage >= AU_OUT && soundMessage <= AU5_OUT ) || soundMessage == CONTIMBRE_OUT) {
       aNote = [[KHNote alloc] initWithTimeTag:time];
       [aNote setNoteType:KH_noteOn];
       
       if ((acc >= THREEQ_FLAT && acc <= THREEQ_SHARP) && [controller activity] != SAVING_FILE) {
           adjustment = 0.5;
           if (acc == ONEQ_SHARP || acc == THREEQ_FLAT) key--;
           adjustedPitch = (key << 8) + 100;
        }
       else if ((acc >= TQFLATD || acc <= NATARROWU) && [controller activity] != SAVING_FILE) {
           if (acc == TQFLATD) {
               key--;
               adjustedPitch = (key << 8) + 50;
           }
           else if (acc == TQFLATU) {
               key--;
               adjustedPitch = (key << 8) + 150;
           }
           else if (acc == FLATD) {
               key--;
               adjustedPitch = (key << 8) + 150;
           }
           else if (acc == FLATU) {
               adjustedPitch = (key << 8) + 50;
           }
           else if (acc == QFLATD) {
               adjustedPitch = (key << 8) + 50;
           }
           else if (acc == QFLATU) {
               adjustedPitch = (key << 8) + 150;
           }
           else if (acc == NATD || acc == NATARROWD) {
               key--;
               adjustedPitch = (key << 8) + 150;
           }
           else if (acc == NATU || acc == NATARROWU) {
               adjustedPitch = (key << 8) + 50;
           }
           else if (acc == QSHARPD) {
               key--;
               adjustedPitch = (key << 8) + 50;
           }
           else if (acc == QSHARPU) {
               key--;
               adjustedPitch = (key << 8) + 150;
           }
           else if (acc == SHARPD) {
               key--;
               adjustedPitch = (key << 8) + 150;
           }
           else if (acc == SHARPU) {
               adjustedPitch = (key << 8) + 50;
           }
           else if (acc == TQSHARPD) {
               adjustedPitch = (key << 8) + 50;
           }
           else if (acc == TQSHARPU) {
               adjustedPitch = (key << 8) + 150;
           }
       }
       if ([note tuningValue] != 0 && [controller activity] != SAVING_FILE) {
           int tuningValue = [note tuningValue]  * 2;
           if (adjustedPitch > 127) {
               int theKey = adjustedPitch >> 8;
               int frac = adjustedPitch & 0x00FF;
               if (frac + tuningValue > 199) {
                   theKey++;
                   frac = frac + tuningValue - 200;
               }
               else if (frac + tuningValue < 0) {
                   theKey--;
                   frac = 200 + (frac + tuningValue);
               }
               else frac += tuningValue;  // this would mean frac + tuning equals 0
               adjustedPitch = (theKey << 8) + frac;
           }
           else {
               if (tuningValue < 0) {
                   key--;
                   adjustedPitch = (key << 8) + (200 + tuningValue);
               }
               else {
                   adjustedPitch = (key << 8) + tuningValue;
               }
           }
       }
       [aNote setNoteTag:key];
       [aNote setKeyNum:adjustedPitch];
       [aNote setMidiChan:rawChannel];
       [aNote setVelocity:vel];
       [aNote setStaffID:gNum];
       
       if ([[CONTROLLER getPreferences] colourNotes]) {
            [aNote setNoteLink:note];
       }

       [aPart addNote:aNote];
       aNote2 = [[KHNote alloc] initWithTimeTag:time+duration];
       [aNote2 setNoteType:KH_noteOff];
       [aNote2 setNoteTag:key];
       [aNote2 setKeyNum:adjustedPitch];
       [aNote2 setMidiChan:rawChannel];
       [aNote2 setVelocity:0];
       [aNote2 setStaffID:gNum];
       
       if ([[CONTROLLER getPreferences] colourNotes]) {
           [aNote2 setNoteLink:note];
       }

       [aPart addNote:aNote2];
   }
}

/**************************/
/**************************/
/**************************/
/**************************/
- (void)addDynamic:(float)dyn :(int)whichStaff at:(float)time inVoice:(int)vNum inScore:(ScoreView *)theScore
{
    NSMutableArray *parts = [score parts];
    KHNote *aNote;
    KHPart *aPart = [parts objectAtIndex:vNum+1];
    if (whichStaff >= NEW_MAX_STAVES) whichStaff = 0;
    int rawChannel = [theScore channelOnStaff:whichStaff];
     if (aPart) {
        aNote = [[KHNote alloc] initWithTimeTag:time];
        [aNote setNoteType:KH_controlChange];
        [aNote setMidiChan:rawChannel];
        [aNote setValue1:VOLUME_CONTROL];
        [aNote setValue2:(int)dyn];
        [aNote setStaffID:whichStaff];
        [aPart addNote:aNote];
    }
}
/**************************/
/**************************/
/**************************/
/**************************/
/*
 this is only used for tremolo beams - both beginning and endings
 if it is an endingBeam then don't play anything otherwise create the two alternating structures
 */
- (void)addChordOrnament:(NWNote *)note :(int)trans :(float)duration at:(float)time inVoice:(int)vNumber inScore:(ScoreView *)theScore
{
    int i;
    int soundMessage;
    int adjustedPitch;
    int gNum = [[note staffAssoc] gStaffNum];
    int rawChannel = [theScore channelOnStaff:gNum];
    NSMutableArray *list1, *list2;
    int transAdd = 0;
    int vel = DEFAULT_VELOCITY;
    BOOL isMuted = NO;
    
    if ([note endsTremoloBeam]) return;
    if (isAChord ([note routineCode])) {
        list1 = [NSMutableArray arrayWithArray:[(NWChord *)note noteList]];
    }
    else {
        list1 = [NSMutableArray arrayWithObject:note];
    }
    NWNote *beamTo = [note tremoloBeamTo];
    if (isAChord([beamTo routineCode])) {
        list2 = [NSMutableArray arrayWithArray:[(NWChord *)beamTo noteList]];
    }
    else if ([beamTo chord]) {
        list2 = [NSMutableArray arrayWithArray:[[beamTo chord] noteList]];
    }
    else {
        list2 = [NSMutableArray arrayWithObject:beamTo];
    }
    NSMutableArray *parts = [score parts];
    KHPart *aPart = [parts objectAtIndex:vNumber+1];
    float noteDur = 0.125;
    int numBeams = [[note tremoloBeam] numBeams];
    int rCode = (isAChord([(NWImage *)note routineCode]) ? [(NWNote *)[(NWChord *)note mainNote] routineCode] : [note routineCode]);
    switch (numBeams) {
        case 1: noteDur = getBaseDuration(rCode) * .5; break;
        case 2: noteDur = getBaseDuration(rCode) * .25; break;
        case 3: noteDur = getBaseDuration(rCode) * .125; break;
        case 4: noteDur = getBaseDuration(rCode) * .0625; break;
        default: noteDur = 0.125;
    }
    soundMessage = [theScore outputDeviceOnStaff:gNum];
    if (soundMessage == NOTHING_OUT || soundMessage == AUDIO_OUT) {}
    else if (soundMessage == NETWORK_OUT) {
        if ([note isExtendedNote] && [controller activity] != SAVING_FILE && [controller shouldPlayMax]) {
            [self addMaxExtendedNote:note inVoice:vNumber at:time];
        }
    }
    else if (soundMessage == MIDI_OUT) {
        if ([note isExtendedNote] && [controller activity] != SAVING_FILE && [controller shouldPlayMax]) {
            [self addMaxExtendedNote:note inVoice:vNumber at:time];
        }
        else {
            float remainingDur = duration;
            float sTime = time;
            while (remainingDur > 0.0) {
                for (i = 0; i < [list1 count]; ++i) {
                    isMuted = [[list1 objectAtIndex:i] isMuted];
                    if (!isMuted) {
                        vel = [theScore getVelocity:[list1 objectAtIndex:i] ];
                        transAdd = [[list1 objectAtIndex:i] transInterval] + trans;
                        adjustedPitch = [[list1 objectAtIndex:i] keyNote];
                        [self playNote:adjustedPitch + transAdd :rawChannel :vel :gNum :sTime for:noteDur in:aPart];
                    }
                }
                remainingDur -= noteDur;
                sTime += noteDur;
                for (i = 0; i < [list2 count]; ++i) {
                    isMuted = [[list2 objectAtIndex:i] isMuted];
                    if (!isMuted) {
                        vel = [theScore getVelocity:[list2 objectAtIndex:i] ];
                        transAdd = [[list2 objectAtIndex:i] transInterval] + trans;
                        adjustedPitch = [[list2 objectAtIndex:i] keyNote];
                        [self playNote:adjustedPitch + transAdd :rawChannel :vel :gNum :sTime for:noteDur in:aPart];
                    }
                }
                remainingDur -= noteDur;
                sTime += noteDur;
            }
        }
    }
    else if (soundMessage == QT_OUT || (soundMessage >= DLS1_OUT && soundMessage <= DLS6_OUT) || (soundMessage >= AU_OUT && soundMessage <= AU5_OUT)) {
        float remainingDur = duration;
        float sTime = time;
        while (remainingDur > 0.0) {
            for (i = 0; i < [list1 count]; ++i) {
                isMuted = [[list1 objectAtIndex:i] isMuted];
                if (!isMuted) {
                    vel = [theScore getVelocity:[list1 objectAtIndex:i] ];
                    transAdd = [[list1 objectAtIndex:i] transInterval] + trans;
                    adjustedPitch = [[list1 objectAtIndex:i] keyNote];
                    if ([[list1 objectAtIndex:i] accidental] >= THREEQ_FLAT) {
                        int p = [[list1 objectAtIndex:i] calcAdjustedPitch:adjustedPitch + transAdd];
                        [self playNote:p :rawChannel :vel :gNum :sTime for:noteDur in:aPart];
                    }
                    else
                        [self playNote:adjustedPitch + transAdd :rawChannel :vel :gNum :sTime for:noteDur in:aPart];
                }
            }
            remainingDur -= noteDur;
            sTime += noteDur;
            for (i = 0; i < [list2 count]; ++i) {
                isMuted = [[list2 objectAtIndex:i] isMuted];
                if (!isMuted) {
                    vel = [theScore getVelocity:[list2 objectAtIndex:i] ];
                    transAdd = [[list2 objectAtIndex:i] transInterval] + trans;
                    adjustedPitch = [[list2 objectAtIndex:i] keyNote];
                    if ([[list2 objectAtIndex:i] accidental] >= THREEQ_FLAT) {
                         int p = [[list2 objectAtIndex:i] calcAdjustedPitch:adjustedPitch + transAdd];
                         [self playNote:p :rawChannel :vel :gNum :sTime for:noteDur in:aPart];
                     }
                     else
                        [self playNote:adjustedPitch + transAdd :rawChannel :vel :gNum :sTime for:noteDur in:aPart];
                }
            }
            remainingDur -= noteDur;
            sTime += noteDur;
        }
    }
}
/**************************/
- (void)addOrnament:(NWNote *)note :(int)trans :(float)duration :(int)vel at:(float)time inVoice:(int)vNumber inScore:(ScoreView *)theScore tempo:(float)tempo
{
    int i;
    NSMutableArray *parts = [score parts];
    KHPart *aPart = [parts objectAtIndex:vNumber+1];
    int key = [note keyNote];
    int adjustedPitch;
    int gNum = [[note staffAssoc] gStaffNum];
    int channel = [theScore getChannelOfGStaff:gNum];
    int rawChannel = [theScore channelOnStaff:gNum];
    int bank = [theScore getBankAt:gNum];
    int soundMessage = [theScore outputDeviceOnStaff:gNum];
    if ([controller scoreView] && soundMessage == DLS3_OUT) key = [theScore checkPercussionMap:key :channel :bank];
    adjustedPitch = key;
    OrnamentStruct ornament = {0,0,0,0,0,0,0,0};
    int transAdd = [note transInterval] + trans;
    
    [note calculateOrnament:ornament];
    
    
    if (ornament[0] != -1) {  // this is used to stop an ornament from playing eg - the end of a tremolo beam
        float noteDur = (duration >= 0.25 ? (tempo / 60.0 * 0.0625) : duration / 3.0);
        if ([note tremolo] > 0 && [note tremolo] <= 4) {
            switch ([note tremolo]) {
                case 1: noteDur = getBaseDuration([note routineCode]) * .5; break;
                case 2: noteDur = getBaseDuration([note routineCode]) * .25; break;
                case 3: noteDur = getBaseDuration([note routineCode]) * .125; break;
                case 4: noteDur = getBaseDuration([note routineCode]) * .0625; break;
                default: noteDur = 0.125;
            }
        }
        if (soundMessage == NOTHING_OUT || soundMessage == AUDIO_OUT) {}
        else if (soundMessage == NETWORK_OUT) {
            if ([note isExtendedNote] && [controller activity] != SAVING_FILE && [controller shouldPlayMax]) {
                [self addMaxExtendedNote:note inVoice:vNumber at:time];
            }
        }
        else if (soundMessage == MIDI_OUT) {
            if ([note isExtendedNote] && [controller activity] != SAVING_FILE && [controller shouldPlayMax]) {
                [self addMaxExtendedNote:note inVoice:vNumber at:time];
            }
            else {
                float remainingDur = duration;
                adjustedPitch = ornament[0];
                float sTime = time;
                for (i = 1; i < 6 && remainingDur > 0.0; ++i) {
                    int nextPitch = ornament[i];  // HERE
                    if (nextPitch == -1) {  // IT IS A TRILL....
                        nextPitch = ornament[0];
                        i = 0;
                    }
                    if (!nextPitch) {
                        if (remainingDur > noteDur) {
                            [self playNote:adjustedPitch + transAdd :rawChannel :vel :gNum :sTime for:remainingDur in:aPart];
                        }
                        break;
                    }
                    else {
                        [self playNote:adjustedPitch + transAdd :rawChannel :vel :gNum :sTime for:noteDur in:aPart];
                        remainingDur -= noteDur;
                        sTime += noteDur;
                        adjustedPitch = nextPitch;
                    }
                }
            }
        }
        else if (soundMessage == QT_OUT || (soundMessage >= DLS1_OUT && soundMessage <= DLS6_OUT) || (soundMessage >= AU_OUT && soundMessage <= AU5_OUT )) {
            float remainingDur = duration;
            adjustedPitch = ornament[0];
            float sTime = time;
            for (i = 1; i < 6 && remainingDur > 0.0; ++i) {
                int nextPitch = ornament[i];  // HERE
                if (nextPitch == -1) {  // IT IS A TRILL....
                    nextPitch = ornament[0];
                    i = 0;
                }
                if (!nextPitch) {
                    if (remainingDur > 0.0) {
                        if (adjustedPitch < 128 || transAdd == 0) {
                            [self playNote:adjustedPitch + transAdd :rawChannel :vel :gNum :sTime for:remainingDur in:aPart];
                        }
                        else {
                            int p = (adjustedPitch >> 8) + transAdd;
                            int qt = adjustedPitch & 0x00FF;
                            int new = (p << 8) + qt;
                            [self playNote:new :rawChannel :vel :gNum :sTime for:remainingDur in:aPart];
                        }
                    }
                    break;
                }
                else {
                    if (adjustedPitch < 128 || transAdd == 0) {
                        [self playNote:adjustedPitch + transAdd :rawChannel :vel :gNum :sTime for:noteDur in:aPart];
                    }
                    else {
                         int p = (adjustedPitch >> 8);
                         int qt = adjustedPitch & 0x00FF;
                         int val = ((p + transAdd) << 8) + qt;
                        [self playNote:val :rawChannel :vel :gNum :sTime for:noteDur in:aPart];
                    }
                    remainingDur -= noteDur;
                    sTime += noteDur;
                    adjustedPitch = nextPitch;
                }
            }
        }
    }
}
/***************************/
/***************************/
/***************************/
- (void)playNote:(int)pitch :(int)rawChannel :(int)vel :(int)gNum :(float)time for:(float)duration in:(KHPart *)aPart
{
    KHNote *aNote = [[KHNote alloc] initWithTimeTag:time];
    [aNote setNoteType:KH_noteOn];
    [aNote setNoteTag:pitch];
    [aNote setKeyNum:pitch];
    [aNote setMidiChan:rawChannel];
    [aNote setVelocity:vel];
    [aNote setStaffID:gNum];
    [aPart addNote:aNote];
    KHNote *aNote2 = [[KHNote alloc] initWithTimeTag:time+duration];
    [aNote2 setNoteType:KH_noteOff];
    [aNote2 setNoteTag:pitch];
    [aNote2 setKeyNum:pitch];
    [aNote2 setMidiChan:rawChannel];
    [aNote2 setVelocity:0];
    [aNote2 setStaffID:gNum];
    [aPart addNote:aNote2];
}
/***************************/
/***************************/
#define MAX_PB 16383
#define CENTRED_PB 8192
#define RANGE_PB 8192
#define TIMER_INC 0.05
#define NOTE_GAP 0.0625
/***************************/

// try setting the limits of the pitch bend to the interval needed...
// then always glissing to the max or min...
- (void)sendGlissando:(int)startPitch :(int)endPitch :(float)duration inVoice:(int)vNum atTime:(float)time inScore:(ScoreView *)theScore
{
    KHNote *aNote;
    NSMutableArray *parts = [score parts];
    KHPart *aPart = [parts objectAtIndex:vNum+1];
    int gNum = vNum / [theScore voicesPerStaff];
    int outDevice = [theScore outputDeviceOnStaff:gNum];
    int channel = [theScore getChannelOfGStaff:gNum];
    int rawChannel = [theScore channelOnStaff:gNum];
    int distanceInSemitones = endPitch - startPitch;
    float timer = 0.0;
    int startPB = CENTRED_PB;
    int targetPB = (distanceInSemitones > 0 ? MAX_PB : 0);
    
    if (targetPB < 0) targetPB = 0;
    if (targetPB > MAX_PB) targetPB = MAX_PB;
    int newPB;
    float diff = (float)targetPB - (float)startPB;
    if (aPart && time > 0.0) {
        aNote = [[KHNote alloc] initWithTimeTag:time];
        [aNote setNoteType:KH_controlChange];
        [aNote setStaffID:gNum];
        if (outDevice == MIDI_OUT)  [aNote setMidiChan:channel];
        else  [aNote setMidiChan:rawChannel];
        [aNote setValue1:101];
        [aNote setValue2:0];
        [aPart addNote:aNote];
        aNote = [[KHNote alloc] initWithTimeTag:time];
        [aNote setNoteType:KH_controlChange];
        [aNote setStaffID:gNum];
        if (outDevice == MIDI_OUT)  [aNote setMidiChan:channel];
        else  [aNote setMidiChan:rawChannel];
        [aNote setValue1:100];
        [aNote setValue2:0];
        [aPart addNote:aNote];
        
        aNote = [[KHNote alloc] initWithTimeTag:time];
        [aNote setNoteType:KH_controlChange];
        [aNote setStaffID:gNum];
        if (outDevice == MIDI_OUT)  [aNote setMidiChan:channel];
        else  [aNote setMidiChan:rawChannel];
        [aNote setValue1:6];
        [aNote setValue2:(int)(distanceInSemitones > 0 ? distanceInSemitones : -distanceInSemitones)];  // distanceInSemitones
        [aPart addNote:aNote];
        aNote = [[KHNote alloc] initWithTimeTag:time];
        [aNote setNoteType:KH_controlChange];
        [aNote setStaffID:gNum];
        if (outDevice == MIDI_OUT)  [aNote setMidiChan:channel];
        else  [aNote setMidiChan:rawChannel];
        [aNote setValue1:38];
        [aNote setValue2:0];
        [aPart addNote:aNote];
        while (timer < duration) {
            newPB = (int)((diff * (timer / duration)) + startPB);
            if (newPB < 0) newPB = 0;
            if (newPB > MAX_PB) newPB = MAX_PB;
            aNote = [[KHNote alloc] initWithTimeTag:time + timer];
            [aNote setNoteType:KH_pitchBend];
            if (outDevice == MIDI_OUT) {
                [aNote setMidiChan:channel];
                [aNote setValue1:newPB];
            }
            else {
                [aNote setMidiChan:rawChannel];
                [aNote setValue1:newPB];
            }
            [aNote setStaffID:gNum];
            [aPart addNote:aNote];
            timer += TIMER_INC;
        }
        aNote = [[KHNote alloc] initWithTimeTag:time + duration + ONETWENTY_DUR];
        [aNote setNoteType:KH_pitchBend];
        if (outDevice == MIDI_OUT) [aNote setMidiChan:channel];
        else [aNote setMidiChan:rawChannel];
        [aNote setValue1:startPB];
        [aNote setStaffID:gNum];
        [aPart addNote:aNote];
        aNote = [[KHNote alloc] initWithTimeTag:time + duration + ONETWENTY_DUR];
        [aNote setNoteType:KH_controlChange];
        [aNote setStaffID:gNum];
        if (outDevice == MIDI_OUT) [aNote setMidiChan:channel];
        else [aNote setMidiChan:rawChannel];
        [aNote setValue1:100];
        [aNote setValue2:127];
        [aPart addNote:aNote];
        aNote = [[KHNote alloc] initWithTimeTag:time + duration + ONETWENTY_DUR];
        [aNote setNoteType:KH_controlChange];
        [aNote setStaffID:gNum];
        if (outDevice == MIDI_OUT) [aNote setMidiChan:channel];
        else [aNote setMidiChan:rawChannel];
        [aNote setValue1:101];
        [aNote setValue2:127];
        [aPart addNote:aNote];
    }
}
/***************************/
- (void)doPauseHook:(KHNote *)aNote
{
}
/**************************/
/**************************/
/**************************/
/**************************/
- (void)dealloc
{
    [argList removeAllObjects];
    [tempoList removeAllObjects];
}
/**************************/


#define NUM_DLS_CHANNELS 6




static ChannelNoteArray channelNoteArrays[NUM_DLS_CHANNELS];
//static ChannelNoteArray contimbreChannelNoteArray;
static ChannelNoteArray auChannelNoteArray;
static ChannelNoteArray au1ChannelNoteArray;
static ChannelNoteArray au2ChannelNoteArray;
static ChannelNoteArray au3ChannelNoteArray;
static ChannelNoteArray au4ChannelNoteArray;
static ChannelNoteArray au5ChannelNoteArray;
static ChannelNoteArray midiChannelNoteArray;

- (void)realizeNote:(KHNote *)aNote
{
ScoreView *score = [controller playingScore];
    double tempo;
    int patch = 0;
    int index;
    int control, adjustedPitch;
    int type = [aNote noteType];
    int pitch = [aNote keyNum];
    int vel = [aNote velocity];
    int channel = [aNote midiChan];
    int gNum = [aNote staffID];
    int outDevice = [score outputDeviceOnStaff:gNum];
    int bank = [score getBankAt:gNum]; // needed for MIDI
    float fraction = 0.0;
    
    thisBeatTime = [aNote timeTag];  // get the beat time
    lastBeatCall = [NSDate date];  // get the time
    
    UInt32 bendMSB;
    UInt32 bendLSB;

    ChannelNoteArray *whichArray = nil;
    AudioSystem *whichAS = nil;
    if ([aNote hasNetworkMessage]) {
        if (gNum == -1) outDevice = NETWORK_OUT;
        else outDevice = [score outputDeviceOnStaff:gNum];
    }
    
    if (outDevice < MIDI_OUT || outDevice > NOTHING_OUT) outDevice = DLS1_OUT;
    if (outDevice == QT_OUT && [self isRecording]) outDevice = DLS1_OUT;
    switch (outDevice) {
        case MIDI_OUT:
            whichArray = &midiChannelNoteArray;
            switch (type) {
                case KH_tempo:
                     tempo = [aNote tempo];
                    if (tempo > 4.0 && tempo < 1000.0) [self changeScoreTempo:tempo];
                     break;
                 case KH_noteOn:
                        [self midiMessage3:MIDI_NOTEON :pitch :vel :channel :bank];
                         index = pitch * 4;
                        (*whichArray)[channel][index] = pitch;
                    if ([[CONTROLLER getPreferences] colourNotes] && aNote.noteLink != nil) {

                         
                        [aNote.noteLink setIsSelected:YES];  // need to select all the notes
                        [aNote.noteLink checkTiedSelection:YES];
                          
                        [[playScore documentView] setNeedsDisplayInRect:[aNote.noteLink getExtendedAndTiedRect]];
                  }
                     break;
                 case KH_noteOff:
                     index = pitch * 4;
                    (*whichArray)[channel][index] = 0;
                     [self midiMessage3:MIDI_NOTEOFF :pitch :vel :channel :bank];
                    
                    if ([[CONTROLLER getPreferences] colourNotes] && aNote.noteLink != nil) {

                        if ([[CONTROLLER getPreferences] colourNotes] && aNote.noteLink != nil) {
                            [aNote.noteLink setIsSelected:NO];
                            [aNote.noteLink checkTiedSelection:NO];
      
                            [[playScore documentView] setNeedsDisplayInRect:[aNote.noteLink getExtendedAndTiedRect]];
                      }
                    }

                     break;
                  case KH_programChange:
                     patch = [aNote value1];
                    if (patch > 0) patch--;
                     if (patch != MAXSHORT) {
                         [self midiMessage2:MIDI_PROGRAM :patch :channel :bank];
                     }
                     break;
                 case KH_controlChange:
                     control = [aNote value1];
                     [self midiMessage3:MIDI_CONTROL :control :[aNote value2] :channel :bank];
                     break;
                 case KH_networkMessage:
                     [self sendNetMessage:aNote fromScore:score];
                     break;
                 case KH_bankChange:
                    [self midiMessage3:MIDI_CONTROL :0x00 :[aNote value1] :channel :bank];
                    [self midiMessage3:MIDI_CONTROL :0x20 :0 :channel :bank];
                    break;
                 case KH_hook:
                         [self doPauseHook:aNote];
                     break;
                 case KH_pitchBend:
                     
                    bendMSB = (([aNote value1] + 8192) >> 7) & 0x7F;
                    bendLSB = ([aNote value1] + 8192) & 0x7F;
                    [self midiMessage3:MIDI_PITCH :bendLSB :bendMSB :channel :bank];
                     break;
                 default: break;

            }
             break;
        case QT_OUT:
            outDevice = DLS1_OUT;  // just map this to the DLS1_OUT
        case DLS1_OUT:
        case DLS2_OUT:
        case DLS3_OUT:
        case DLS4_OUT:
        case DLS5_OUT:
        case DLS6_OUT:
            if (type == KH_noteOn || type == KH_noteOff) {
                adjustedPitch = pitch;
                if (pitch > 127) {
                    fraction = ((float)(pitch & 0x00FF) / 200.0);
                    adjustedPitch = (pitch >> 8);
                    adjustedPitch %= 128;  // just to be sure...
                }
                if (fraction >= 0.75) index = adjustedPitch * 4 + 3;
                else if (fraction >= 0.5) index = adjustedPitch * 4 + 2;
                else if (fraction >= 0.25) index = adjustedPitch * 4 + 1;
                else index = adjustedPitch * 4;
                whichArray = &(channelNoteArrays[(outDevice-DLS1_OUT)]);
            }
            else index = 0;
            switch (type) {
                case KH_tempo:
                    tempo = [aNote tempo];
                     if (tempo > 4.0 && tempo < 1000.0) [self changeScoreTempo:tempo];
                    break;
                case KH_noteOn:
                    if ([[CONTROLLER getPreferences] colourNotes] && aNote.noteLink != nil) {

                        [aNote.noteLink setIsSelected:YES];
                        [aNote.noteLink checkTiedSelection:YES];
                          [[playScore documentView] setNeedsDisplayInRect:[aNote.noteLink getExtendedAndTiedRect]];
                        
                    }
                    [dlsController turnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction inModule:(outDevice-DLS1_OUT)];
                    (*whichArray)[channel][index] = pitch;
                    break;
                case KH_noteOff:
                    if ([[CONTROLLER getPreferences] colourNotes] && aNote.noteLink != nil) {

                       [aNote.noteLink setIsSelected:NO];
                        [aNote.noteLink checkTiedSelection:NO];
                        [[playScore documentView] setNeedsDisplayInRect:[aNote.noteLink getExtendedAndTiedRect]];
                // need to select the tied notes as well - need a routine in NWNote (NWImage)
                        
                        
                     }
                     (*whichArray)[channel][index] = 0;
                    [dlsController turnChannelNoteOffFrac:adjustedPitch :channel :fraction inModule:(outDevice-DLS1_OUT)];
                    break;
                 case KH_programChange:
                    patch = [aNote value1];
                    if (patch != MAXSHORT) {
                        [dlsController changePatch:patch :channel inModule:(outDevice-DLS1_OUT)];
                    }
                    break;
                case KH_controlChange:
                    control = [aNote value1];
                    if (control == VOLUME_CONTROL) [dlsController changeVolume:[aNote value2] :channel inModule:(outDevice-DLS1_OUT)];
                    else if (control == PAN_CODE) [dlsController changePanLocation:[aNote value2] :channel inModule:(outDevice-DLS1_OUT)];
                    else if (control == SUSTAIN_PEDAL) [dlsController changePedal:[aNote value2] :channel inModule:(outDevice-DLS1_OUT)];
                    else if (control == MOD_CODE) [dlsController changeController:MOD_CODE :[aNote value2] :channel inModule:(outDevice-DLS1_OUT)];
                    else [dlsController changeController:control :[aNote value2] :channel inModule:(outDevice-DLS1_OUT)];
                    break;
                case KH_networkMessage:
                    [[controller player] sendNetMessage:aNote fromScore:score];
                    break;
                case KH_bankChange:
                     [dlsController changeBank:[aNote value1] forChannel:channel inModule:(outDevice-DLS1_OUT)];
                    break;
                case KH_hook:
                        [[controller player] doPauseHook:aNote];
                    break;
                case KH_pitchBend:
                    [dlsController changePitchBendRaw:[aNote value1] :channel inModule:(outDevice-DLS1_OUT)];
                    break;
                default: break;
            }
            break;
             
            case AU_OUT:
            case AU1_OUT:
            case AU2_OUT:
            case AU3_OUT:
            case AU4_OUT:
            case AU5_OUT:
                if (type == KH_noteOn || type == KH_noteOff)  {
                    adjustedPitch = pitch;
                    if (pitch > 127) {
                        fraction = ((float)(pitch & 0x00FF) / 200.0);
                        adjustedPitch = (pitch >> 8);
                        adjustedPitch %= 128;
                    }
                    index = (pitch > 127 ? (adjustedPitch * 2) + 1 : adjustedPitch * 2);
                }
                else index = 0;
            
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
                if (whichAS && whichArray) {
                    switch (type) {
                        case KH_tempo:
                             tempo = [aNote tempo];
                              if (tempo > 4.0 && tempo < 1000.0) [self changeScoreTempo:tempo];
                             break;
                        case KH_noteOn:
                            [whichAS auTurnChannelNoteOnFrac:adjustedPitch :vel :channel :fraction];
                            (*whichArray)[channel][index] = pitch;
                            break;
                        case KH_noteOff:
                            (*whichArray)[channel][index] = 0;
                            [whichAS auTurnChannelNoteOffFrac:adjustedPitch :channel :fraction];
                            break;
                         case KH_programChange:
                            patch = [aNote value1];
                            if (patch != MAXSHORT) {
                                [whichAS auChangePatch:patch :channel];
                            }
                            break;
                        case KH_controlChange:
                            control = [aNote value1];
                            if (control == VOLUME_CONTROL)
                                [whichAS auChangeVolume:[aNote value2] :channel];
                            else if (control == PAN_CODE)
                                [whichAS auChangePanLocation:[aNote value2] :channel];
                            else if (control == SUSTAIN_PEDAL)
                                [whichAS auChangePedal:[aNote value2] :channel];
                              else if (control == MOD_CODE)
                                  [whichAS auChangeController:MOD_CODE :[aNote value2] :channel];
                            else
                                [whichAS auChangeController:control :[aNote value2] :channel];
                              break;
                        case KH_networkMessage:
                            [[controller player] sendNetMessage:aNote fromScore:score];
                            break;
                        case KH_bankChange:
                            [whichAS auChangeBank:[aNote value1] forChannel:channel];
                             break;
                        case KH_hook:
                                [[controller player] doPauseHook:aNote];
                            break;
                        case KH_pitchBend:
                            [whichAS auChangePitchBend:[aNote value1] :channel];
                             break;
                        default: break;
                    }
                }
                break;
        case NETWORK_OUT:
        case NOTHING_OUT:
            switch (type) {
              case KH_tempo:
                 tempo = [aNote tempo];
                if (tempo > 4.0 && tempo < 1000.0) [self changeScoreTempo:tempo];
                    break;
                case KH_networkMessage:
                    [[controller player] sendNetMessage:aNote fromScore:score];
                    break;
            }
            break;
        case CONTIMBRE_OUT:
            break;
        default: break;
    }
}
/* ----------------------- */
- (void)sendAllNotesOff
{
    register int i,j;
    int soundType;
    int pitch, adjustedPitch,chan, bank;
    float fraction = 0.0;
    ChannelNoteArray *whichArray = nil;
    AudioSystem *whichAS = nil;
    ScoreView *score = [controller playingScore];
    int maxStaves = [score globalStaffCounter] +1 ;
    for (i = 0; i < maxStaves; i++) {
        soundType = [score outputDeviceOnStaff:i];
        chan = [score channelOnStaff:i];
        bank = [score getBankAt:i];
        switch (soundType) {
            case MIDI_OUT:
                whichArray = &midiChannelNoteArray;
                for (j = 0; j < NOTE_ARRAY_SIZE; j++) {
                    if ((*whichArray)[chan][j] != 0) {
                        pitch = (*whichArray)[chan][j];
                        if (pitch != 0) {
                            [self midiMessage3:MIDI_NOTEOFF :pitch :0 :chan :bank];
                        }
                    }
                }
                [self midiMessage3:MIDI_CONTROL :SUSTAIN_PEDAL :0 :chan :bank];
                break;
            case QT_OUT:
                soundType = DLS1_OUT;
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
                            fraction = ((float)(pitch & 0x00FF) / 200.0);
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
                                fraction = ((float)(pitch & 0x00FF) / 200.0);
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
                default: break;
        }
    }
}
/**************************/
- (void)passNotes:(NSMutableArray *)array  // we don't pass the notes if we are recording
{
    if ([controller midiProc] != RECORDER) {
        [chooser midiNotes:array];
    }
}
/**************************/
- (MIDIController *)midiController { return midiController; }

/********************/
- (void)newPlayNoteOn:(NSArray *)data
{
    int keyNum = [[data objectAtIndex:0] intValue];
    int vel = [[data objectAtIndex:1] intValue];
    if ([controller midiProc] == RECORDER) {
        [[controller midiRecorder] passNoteOn:keyNum :vel];
    }
    else {
        ScoreView *theScore = [controller scoreView];
        int gNum, channel, trans, outDevice, bank;
        if (theScore) {
              gNum = [theScore gStaffNumber];
              channel = [theScore getChannelOfGStaff:gNum];
              trans = [theScore playbackTransAt:gNum];
              outDevice = [theScore outputDeviceOnStaff:gNum];
              bank = [theScore getBankAt:gNum];
        }
        else {
              gNum = 0;
              channel = 1;
              trans = 0;
              outDevice = DLS1_OUT;
              bank = 0;
        }
        lastGNum = gNum;
        if ([controller midiProc] != KEYBOARD) {
              if ([controller midiProc] == PLAYBACK) [self stopScore];
              else [self startKeyboardPlayer];
        }
        if (theScore) keyNum = [theScore checkPercussionMap:keyNum :channel :bank];
        keyNum += trans;
        switch (outDevice) {
            case MIDI_OUT:
                  [self midiPlayScreenNote:keyNum :vel :channel :bank];
                  break;
            case QT_OUT:
                  outDevice = DLS1_OUT;
            case DLS1_OUT:
            case DLS2_OUT:
            case DLS3_OUT:
            case DLS4_OUT:
            case DLS5_OUT:
            case DLS6_OUT:
            case AUDIO_OUT:
            case NETWORK_OUT:
                  if ([controller dlsOn] && dlsController) {
                      [dlsController turnChannelNoteOn:keyNum :vel :channel inModule:outDevice-DLS1_OUT];
                  }
                  break;
              case AU_OUT:
                  if ([controller dlsOn] && dlsController) {
                      [[dlsController audioSystem] auTurnChannelNoteOn:keyNum :vel :channel];
                  }
                  break;
              case AU1_OUT:
                  if ([controller dlsOn] && dlsController) {
                      [[dlsController audioSystem1] auTurnChannelNoteOn:keyNum :vel :channel];
                  }
                  break;
              case AU2_OUT:
                  if ([controller dlsOn] && dlsController) {
                      [[dlsController audioSystem2] auTurnChannelNoteOn:keyNum :vel :channel];
                  }
                  break;
              case AU3_OUT:
                  if ([controller dlsOn] && dlsController) {
                      [[dlsController audioSystem3] auTurnChannelNoteOn:keyNum :vel :channel];
                  }
                  break;
              case AU4_OUT:
                  if ([controller dlsOn] && dlsController) {
                      [[dlsController audioSystem4] auTurnChannelNoteOn:keyNum :vel :channel];
                  }
                  break;
              case AU5_OUT:
                  if ([controller dlsOn] && dlsController) {
                      [[dlsController audioSystem5] auTurnChannelNoteOn:keyNum :vel :channel];
                }
                break;
        }
    }
}

/********************/
- (void)playNoteOn:(NSNumber *)key
{
    ScoreView *theScore = [controller scoreView];
    int vel, gNum, channel, trans, outDevice, bank;
    int keyNum = [key intValue];
    vel = [controller currentVel];
    if (theScore) {
        gNum = [theScore gStaffNumber];
        channel = [theScore getChannelOfGStaff:gNum];
        trans = [theScore playbackTransAt:gNum];
        outDevice = [theScore outputDeviceOnStaff:gNum];
        bank = [theScore getBankAt:gNum];
    }
    else {
        gNum = 0;
        channel = 1;
        trans = 0;
        outDevice = DLS1_OUT;
        bank = 0;
    }
    lastGNum = gNum;
    if ([controller midiProc] != KEYBOARD) {
        if ([controller midiProc] == PLAYBACK) [self stopScore];
        else [self startKeyboardPlayer];
    }
    if (theScore) keyNum = [theScore checkPercussionMap:keyNum :channel :bank];
    keyNum += trans;
    switch (outDevice) {
        case MIDI_OUT:
            [self midiPlayScreenNote:keyNum :vel :channel :bank];
            break;
        case QT_OUT:
            outDevice = DLS1_OUT;
        case DLS1_OUT:
        case DLS2_OUT:
        case DLS3_OUT:
        case DLS4_OUT:
        case DLS5_OUT:
        case DLS6_OUT:
        case AUDIO_OUT:
        case NETWORK_OUT:
            if ([controller dlsOn] && dlsController) {
                [dlsController turnChannelNoteOn:keyNum :vel :channel inModule:outDevice-DLS1_OUT];
            }
            break;
        case AU_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem] auTurnChannelNoteOn:keyNum :vel :channel];
            }
            break;
        case AU1_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem1] auTurnChannelNoteOn:keyNum :vel :channel];
            }
            break;
        case AU2_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem2] auTurnChannelNoteOn:keyNum :vel :channel];
            }
            break;
        case AU3_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem3] auTurnChannelNoteOn:keyNum :vel :channel];
            }
            break;
        case AU4_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem4] auTurnChannelNoteOn:keyNum :vel :channel];
            }
            break;
        case AU5_OUT:
            if ([controller dlsOn] && dlsController) {
                [[dlsController audioSystem5] auTurnChannelNoteOn:keyNum :vel :channel];
            }
            break;
    }
}
/********************/
- (void)playNoteOff:(NSNumber *)key
{
    int keyNum = [key intValue];
    if ([controller midiProc] == RECORDER) {
        [[controller midiRecorder] passNoteOff:keyNum];
    }
    else {
        ScoreView *theScore = [controller scoreView];
        int vel, gNum, channel, trans, outDevice, bank;
        vel = 0;
        if (theScore) {
            gNum = [theScore gStaffNumber];
            channel = [theScore getChannelOfGStaff:gNum];
            trans = [theScore playbackTransAt:gNum];
            outDevice = [theScore outputDeviceOnStaff:gNum];
            bank = [theScore getBankAt:gNum];
        }
        else {
            gNum = 0;
            channel = 1;
            trans = 0;
            outDevice = DLS1_OUT;
            bank = 0;
        }
        lastGNum = gNum;
        if ([controller midiProc] != KEYBOARD) {
            if ([controller midiProc] == PLAYBACK) [self stopScore];
            else [self startKeyboardPlayer];
        }
        if (theScore) keyNum = [theScore checkPercussionMap:keyNum :channel :bank];
        keyNum += trans;
        switch (outDevice) {
            case MIDI_OUT:
                [self midiPlayScreenNoteOff:keyNum :channel :bank];
                break;
            case QT_OUT:
                outDevice = DLS1_OUT;
            case DLS1_OUT:
            case DLS2_OUT:
            case DLS3_OUT:
            case DLS4_OUT:
            case DLS5_OUT:
            case DLS6_OUT:
            case AUDIO_OUT:
            case NETWORK_OUT:
                if ([controller dlsOn] && dlsController) {
                    [dlsController turnChannelNoteOff:keyNum  :channel inModule:outDevice-DLS1_OUT];
                }
                break;
            case AU_OUT:
                if ([controller dlsOn] && dlsController) {
                    [[dlsController audioSystem] auTurnChannelNoteOff:keyNum :channel];
                }
                break;
            case AU1_OUT:
                if ([controller dlsOn] && dlsController) {
                    [[dlsController audioSystem1] auTurnChannelNoteOff:keyNum :channel];
                }
                break;
            case AU2_OUT:
                if ([controller dlsOn] && dlsController) {
                    [[dlsController audioSystem2] auTurnChannelNoteOff:keyNum :channel];
                }
                break;
            case AU3_OUT:
                if ([controller dlsOn] && dlsController) {
                    [[dlsController audioSystem3] auTurnChannelNoteOn:keyNum :vel :channel];
                }
                break;
            case AU4_OUT:
                if ([controller dlsOn] && dlsController) {
                    [[dlsController audioSystem4] auTurnChannelNoteOff:keyNum :channel];
                }
                break;
            case AU5_OUT:
                if ([controller dlsOn] && dlsController) {
                    [[dlsController audioSystem5] auTurnChannelNoteOff:keyNum :channel];
                }
                break;
        }
    }
}
/********************/
static int lastMidiPitch = 0;
/********************/
- (void)midiPlayScreenNote:(int)keyNum :(int)vel :(int)channel :(int)bank
{
    int device = findBank(bank);
    lastMidiPitch = keyNum;
    [midiController playMidiOnDevice:MIDI_NOTEON :keyNum :vel :channel :device];
}
/********************/
- (void)midiPlayScreenNoteOff:(int)keyNum :(int)channel :(int)bank
{
    int device = findBank(bank);
    [midiController playMidiOnDevice:MIDI_NOTEOFF :keyNum :0 :channel :device];
}
/********************/
- (void)midiLastNoteOff:(int)channel :(int)bank
{
    int device = findBank(bank);
    [midiController playMidiOnDevice:MIDI_NOTEOFF :lastMidiPitch :0 :channel :device];
}
/********************/
- (void)midiMessage3:(int)status :(int)data1 :(int)data2 :(int)channel :(int)bank
{
    int device = findBank(bank);
    [midiController playMidiOnDevice:status :data1 :data2 :channel :device];
}
/********************/
- (void)midiMessage2:(int)status :(int)data1  :(int)channel :(int)bank
{
    int device = findBank(bank);
    [midiController playMidiProgramOnDevice:status :data1 :channel :device];
}
/********************/
- (KHConductor *)defaultConductor { return defaultConductor; }


/***************************************/
static NSDate *lastBeatCall;
- (double)timeInBeats
{
    if (thisBeatTime >  0.0) {
        double delay = [[NSDate date] timeIntervalSinceDate:lastBeatCall];
        lastBeatCall = [NSDate date];
        thisBeatTime = thisBeatTime + (delay *  playbackTempo / 60.0);

    }
    
/*
This only returns the beat time when there was an actual event - since the pauseHooks are put in
every 0.25 beats this is the resolution unless there was another event entered.
So, we can calculate the amount of time since the last timeInBeats call and we can calculate what the beat
would be based on the tempo
lastCall was 0.125 ago then the actual beatTime is thisBeatTime + (0.125 * 60 / tempo)
*/
    return thisBeatTime;
}

@end
