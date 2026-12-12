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


#import "AudioSystem.h"
#import "AUPresetManager.h"
#import "Controller.h"
#import "DLSController.h"
#import "Preferences.h"
#import "NWTypes.h"

//#import "NSStringFSSpec.h"
#import <AudioUnit/AudioUnitProperties.h>

/* NOTES...

There should be two AU streams - 1 for Apple DLS (possibly with other sound fonts included) and 1 for other Audio Units.
- they can probably  be connect to the same Mixer output...
- that way the two calls - DLS and AU can be handled separately
- it is possible that both the DLS and the AU will both use Apple DLS....
*/
/**************************/
/**************************/
/*******************************/
/*******************************/
//#define DEBUG_NA 1

/*******************************/

@implementation DLSAudioSystem

/*******************************/
#pragma mark INITIALIZATIONS & DEALLOC
/*******************************/
- (id)init
{
	int i,j;
#ifdef DEBUG_NA
	NSLog(@"init DLSAudioSystem\n");
#endif
	for (i = 0; i < NOTE_ARRAY_SIZE; i++) {
		for (j= 0; j < NUMCHANS; j++) {
			microtoneArray[i][j] = 0;
		}
	}
	currentSoundFontItem = 1;
	currentSoundFont = @"Quicktime Music Synthesizer";
	for (i = 0; i < 16; i++) channelInstrument[i] = 0;
	bankData = 0;
	[[NSNotificationCenter defaultCenter] addObserver:self
		selector:@selector(dlsAudioSystemInstrumentChanged:) name:@"instrumentChanged" object:nil];
	
    return self;
}
/*******************************/
- (void)setDLSController:(DLSController *)theC {dlsController = theC; }
- (DLSController *)dlsController { return dlsController; }
/*******************************/
- (void)dealloc
{
	if (graph)  graph = 0;
	if (synthNode) synthNode = 0;
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"instrumentChanged" object:nil];
}
/*******************************/
- (void)awakeFromNib
{
#ifdef DEBUG_NA
	NSLog(@"awake DLSAudioSystem\n");
#endif	
	
}
/*******************************/
#pragma mark SETTING UP AUDIO
/*******************************/
- (void)passGraph:(AUGraph)theGraph
{
	graph = theGraph;
}
/*******************************/
- (void)passNode:(AUNode)theNode
{
	synthNode = theNode;
}

/*******************************/
/*******************************/
#define kMusicDeviceProperty_SoundBankURL 1100
/*******************************/
- (void)loadQTSynth
{
	NSString *fileName = @"/System/Library/Components/CoreAudio.component/Contents/Resources/gs_instruments.dls";
    AudioUnit	synthUnit;
	OSStatus	error;
    AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);
		NSURL *urlName = [NSURL fileURLWithPath:fileName];
		error = AudioUnitSetProperty (
									  synthUnit,
									  kMusicDeviceProperty_SoundBankURL, kAudioUnitScope_Global,
									  0,
									  &urlName, sizeof (urlName)
									  );
		
}
/*******************************/
- (BOOL)openFile:(NSString *)filename
{
    AudioUnit	synthUnit;
    OSStatus	error;
	AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);
	if ([filename isEqualToString:@"NAProGM"]) {
		filename = @"/Library/Audio/Sounds/Banks/NAProGM.sf2";
	}
    else if ([filename isEqualToString:@"NAPercussion"]) {
        filename = @"/Library/Audio/Sounds/Banks/NAPercussion.sf2";
    }
    NSURL *urlName = [NSURL fileURLWithPath:filename];
    error = AudioUnitSetProperty (
                              synthUnit,
                              1100, kAudioUnitScope_Global,
                              0,
                              &urlName, sizeof (urlName)
                              );

    if (error) return NO;
	[self setCurrentSoundFont:filename];
	return YES;   
}
/*******************************/
#pragma mark SETTING INSTRUMENTS
/*******************************/
/* ALL synthnode are changed to dlsnode */
- (UInt32)instrumentCount
{
    OSErr		result;
    AudioUnit		synthUnit;
    UInt32		count;
    UInt32		size = sizeof (count);
    result = AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);    
    result = AudioUnitGetProperty (
        synthUnit, kMusicDeviceProperty_InstrumentCount,
        kAudioUnitScope_Global, 0,
        (void*)&count, &size
    );
    
    if (result == noErr)
        return count;
    else
        return 0;
}
/*******************************/
/**************************/
- (int)highestPatchNumber
{
	MIDIInstrumentKH instrument;
	MusicDeviceInstrumentID instrumentID;
	int highestPatch = 0;
	int i;
	int iCount = [self instrumentCount];
	for (i = 0; i < iCount; ++i) {
		instrumentID = [self instrumentIDAtIndex:i];
		if (instrumentID) {
	 		instrument = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			int cPatch = instrument.programChange + 1;
			if (cPatch > highestPatch) highestPatch = cPatch;
		}
	}
	return highestPatch;
}
/**************************/

/*******************************/
- (MusicDeviceInstrumentID)instrumentIDAtIndex:(UInt32)index
{
    OSErr 						result;
    AudioUnit					synthUnit;
    MusicDeviceInstrumentID 	instrumentID;
    UInt32						size = sizeof (instrumentID);
    result = AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);    
    result = AudioUnitGetProperty (
        synthUnit, kMusicDeviceProperty_InstrumentNumber,
        kAudioUnitScope_Global, index, &instrumentID, &size
    );
    if (result == noErr)
        return instrumentID;
    else
        return 0;
}
/*******************************/
/*******************************/
- (NSString*)nameOfInstrument:(MusicDeviceInstrumentID)instrumentID
{
    OSErr				result;
    AudioUnit			synthUnit;
    char				name[256];
    UInt32				size = sizeof (name);
    AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);
    result = AudioUnitGetProperty (
        synthUnit, kMusicDeviceProperty_InstrumentName,
        kAudioUnitScope_Global, instrumentID, &name, &size
    );
	if (strlen((char *)name) > 32) return @"";
    else if (result == noErr)
        return [NSString stringWithCString:name encoding:NSUTF8StringEncoding];
    else
        return @"";
}
/*******************************/
- (NSString*)nameOfSoundFont
{
    OSErr				result;
    AudioUnit			synthUnit;
    char				name[256];
    UInt32				size = sizeof (name);  
	MusicDeviceInstrumentID instrumentID = [self instrumentIDAtIndex:0];
    AUGraphNodeInfo (graph, synthNode, NULL,  &synthUnit);
    result = AudioUnitGetProperty (
								   synthUnit, kMusicDeviceProperty_BankName,
								   kAudioUnitScope_Global, instrumentID, &name, &size
								   );
    if (result == noErr)
        return [NSString stringWithCString:name encoding:NSUTF8StringEncoding];
    else
        return @"";
}
/*******************************/
- (NSString *)getSynthName
{
	return @"DLSMusicDevice";
}

/*******************************/
+ (MIDIInstrument)instrumentIDToInstrument:(MusicDeviceInstrumentID)instrumentID
{
    MIDIInstrument instrument;    
    instrument.bankSelectMSB = (instrumentID >> 16) & 0x7F;
    instrument.bankSelectLSB = (instrumentID >> 8)  & 0x7F;
    instrument.programChange = instrumentID & 0x7F;    
    return instrument;
}
/*******************************/
/*******************************/
+ (MIDIInstrumentKH)instrumentIDToInstrumentKH:(MusicDeviceInstrumentID)instrumentID
{
    MIDIInstrumentKH instrument;    
    instrument.bankData = (instrumentID >> 8) & 0x7FFF;
    instrument.programChange = instrumentID & 0x7F;    
    return instrument;
}
/*******************************/
/*******************************/
+ (MusicDeviceInstrumentID)instrumentToInstrumentID:(MIDIInstrument)instrument
{
    MusicDeviceInstrumentID instrumentID =
        (instrument.bankSelectMSB << 16) |
        (instrument.bankSelectLSB << 8)  |
        instrument.programChange;
    return instrumentID;
}
/*******************************/
/*******************************/
- (MusicDeviceInstrumentID)currentInstrumentOnChannel:(int)channel
{
    return channelInstrument[channel];
}
/*******************************/

- (void)setInstrument:(MusicDeviceInstrumentID)instrumentID forChannel:(int)channel
{
    AudioUnit		synthUnit;
    MIDIInstrument	instrument;
	Boolean isRunning = NO;
	AUGraphIsRunning(graph, &isRunning);
	if (isRunning) {
		AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);
		instrument = [DLSAudioSystem instrumentIDToInstrument:instrumentID];

        
		MusicDeviceMIDIEvent (synthUnit, 0xB0 | channel, 0x00, instrument.bankSelectMSB, 0);
		MusicDeviceMIDIEvent (synthUnit, 0xB0 | channel, 0x20, instrument.bankSelectLSB, 0);
		MusicDeviceMIDIEvent (synthUnit, 0xC0 | channel, instrument.programChange, 0, 0);
		channelInstrument[channel] = instrumentID;
		bankData = instrument.bankSelectMSB;
		[[NSNotificationCenter defaultCenter] postNotificationName:@"instrumentChanged" object:self];
		channelInstrument[channel] = instrumentID;	  // update it anyway...
		
	}
	else {
		channelInstrument[channel] = instrumentID;	
	}
	
}
/*******************************/
#pragma mark EFFECTS CONTROLS
/*******************************/

/*******************************/
#pragma mark MIDI CONTROLS
/*******************************/
- (void)processMIDIPacketList:(const MIDIPacketList*)packets sender:(id)sender
{
    int						i, j;
    const MIDIPacket*		packet;
    Byte					message[256];
    int						messageSize = 0;
    packet = packets->packet;
    for (i = 0; i < packets->numPackets; i++) {
        for (j = 0; j < packet->length; j++) {
            if (packet->data[j] >= 0xF8) continue;				// skip over real-time data            
             if ((packet->data[j] & 0x80) != 0 && messageSize > 0) {
                [self handleMIDIMessage:message ofSize:messageSize];
                messageSize = 0;
            }
            message[messageSize++] = packet->data[j];			// push the data into the message
        }
        packet = MIDIPacketNext (packet);
    }
    if (messageSize > 0)
        [self handleMIDIMessage:message ofSize:messageSize];
}
/*******************************/
- (void)startNote:(Byte*)message ofSize:(int)size withFraction:(float)frac
{
    AudioUnit		synthUnit;
	int channel = message[0] & 0x0F;
//	int mPitch =  message[1];
	int index;
	MusicDeviceNoteParams noteInfo;
	ComponentResult err;
	NoteInstanceID midiPitch = message[1];
	noteInfo.argCount = 2;
	noteInfo.mPitch = midiPitch + frac;
	noteInfo.mVelocity = (float)message[2];
	index = (int)(noteInfo.mPitch * 4.0);	
	if (microtoneArray[index][channel]) {}
	else {
		Boolean isRunning = NO;
		AUGraphIsRunning(graph, &isRunning);
		if (isRunning) {
			AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);    
			MusicDeviceInstrumentID instrumentID = [self currentInstrumentOnChannel:channel];
			err = MusicDeviceStartNote(synthUnit, instrumentID, channel, &midiPitch, 0, &noteInfo);
  			microtoneArray[index][channel] = midiPitch;
		}
	}
}
/*******************************/
- (void)stopNote:(Byte*)message ofSize:(int)size withFraction:(float)frac
{
    AudioUnit		synthUnit;
    int channel = message[0] & 0x0F;
	int mPitch =  message[1];
	float compPitch = (mPitch + frac);
	int index = (int)(compPitch * 4.0);
	ComponentResult err;
	NoteInstanceID midiPitch = microtoneArray[index][channel];
	microtoneArray[index][channel] = 0;
	Boolean isRunning = NO;
	AUGraphIsRunning(graph, &isRunning);
	if (isRunning) {
		AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);    
		err = MusicDeviceStopNote(synthUnit, channel, midiPitch, 0);
	}
}
/*******************************/
- (void)handleMIDIMessage:(Byte*)message ofSize:(int)size
{
    AudioUnit		synthUnit;
    BOOL			instrumentChanged = NO;
#ifdef DEBUG_NA
	NSLog(@"DLS handleMIDIMessage\n");
#endif
	Boolean isRunning = NO;
	AUGraphIsRunning(graph, &isRunning);
    
	if (isRunning) {
		AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);
 		MusicDeviceMIDIEvent (synthUnit, message[0], message[1], message[2], 0);
	}
    if ((message[0] & 0xF0) == 0xC0) {
        int channel = message[0] & 0x0F;
		if ([self allowsPatchChanges]) {
			MIDIInstrument instrument = [DLSAudioSystem instrumentIDToInstrument:channelInstrument[channel]];
			instrument.programChange = message[1];
			channelInstrument[channel] = [DLSAudioSystem instrumentToInstrumentID:instrument];
			instrumentChanged = YES;
		}
    }
     else if ((message[0] & 0xF0) == 0xB0) {
        int channel = message[0] & 0x0F;
		if ([self allowsPatchChanges]) {
			if (message[1] == 0x00) {
//              Don't actually change the main instrument value
//				MIDIInstrument instrument = [DLSAudioSystem instrumentIDToInstrument:channelInstrument[channel]];
//				instrument.bankSelectMSB = message[2];
//				channelInstrument[channel] = [DLSAudioSystem instrumentToInstrumentID:instrument];
//				instrumentChanged = YES;
			}
			else if (message[1] == 0x20) {
				MIDIInstrument instrument = [DLSAudioSystem instrumentIDToInstrument:channelInstrument[channel]];
				instrument.bankSelectLSB = message[2];
				channelInstrument[channel] = [DLSAudioSystem instrumentToInstrumentID:instrument];
				instrumentChanged = YES;
                
                [self setInstrument:channelInstrument[channel] forChannel:channel];

			}
		}
    }
    if (instrumentChanged)
        [[NSNotificationCenter defaultCenter] postNotificationName:@"instrumentChanged" object:self];
}
/*******************************/
- (void)pitchBend:(int)midiValue :(int)channel
{
    AudioUnit		synthUnit;
	UInt32 param = kAUGroupParameterID_PitchBend + (channel-1);
	int bendValue = (midiValue << 7);
	Boolean isRunning = NO;
	AUGraphIsRunning(graph, &isRunning);
	if (isRunning) {
		AUGraphNodeInfo (graph, synthNode, NULL, &synthUnit);    
		AudioUnitSetParameter(synthUnit, param, kAudioUnitScope_Group, 0, bendValue, 0);
	}
}
/*******************************/
- (void)pitchBendRaw:(int)bendValue :(int)channel
{
    AudioUnit		synthUnit;
	UInt32 param = kAUGroupParameterID_PitchBend + (channel-1);
	Boolean isRunning = NO;
	AUGraphIsRunning(graph, &isRunning);
	if (isRunning) {
		AUGraphNodeInfo (graph, synthNode, NULL,  &synthUnit);
		AudioUnitSetParameter(synthUnit, param, kAudioUnitScope_Group, 0, bendValue, 0);
	}
}

/**************************/
- (void)dlsAudioSystemInstrumentChanged:(NSNotification*)notification
{
#ifdef DEBUG_NA
	MIDIInstrument kh = [DLSAudioSystem instrumentIDToInstrument: channelInstrument[0]];
	NSLog(@"notification %d %d %d\n", kh.programChange, kh.bankSelectMSB, kh.bankSelectLSB);
#endif
}
/*******************************/
- (BOOL)allowsPatchChanges
{
	return YES;
}
/*******************************/
- (void)getDLSSynth:(AudioUnit *)theSynth
{
		AUGraphNodeInfo(graph, synthNode, NULL,  theSynth);
}
/*******************************/
- (void)halt
{
	Boolean test1 = YES;
	Boolean test2 = YES;
	if (graph) {
		AUGraphIsInitialized(graph, &test1);
		AUGraphIsRunning(graph, &test2);
		if (test1 && test2) {
			AUGraphStop(graph);
		}
	}
}
/*******************************/
- (void)resume 
{
	Boolean test1 = YES;
	Boolean test2 = YES;
	if (graph) {
		AUGraphIsInitialized(graph, &test1);
		AUGraphIsRunning(graph, &test2);
		if (test1 && !test2) {
			AUGraphStart(graph);
		}
	}
}
/*******************************/
- (int)currentSoundFontItem { return currentSoundFontItem; }
- (void)setCurrentSoundFontItem:(int)item { currentSoundFontItem = item; }
- (NSString *)currentSoundFont { return currentSoundFont; }
/*******************************/
- (void)setCurrentSoundFont:(NSString *)fontName
{
	currentSoundFont = [NSString stringWithString:fontName];
}
/*******************************/
@end
