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


/**************************/
#import <Foundation/Foundation.h>
#include <CoreServices/CoreServices.h>
#include <CoreAudio/CoreAudio.h>
#include <AudioUnit/AudioUnit.h>
#include <AudioToolbox/AUGraph.h>
#include <CoreMIDI/MIDIServices.h>
#import <Cocoa/Cocoa.h>
#import <AudioToolbox/AudioToolbox.h>
#import "NWTypes.h"

@class DLSController;
/**************************/
#define NOTE_ARRAY_SIZE 512
/**************************/

@interface DLSAudioSystem : NSObject {
    AUGraph graph;
    AUNode synthNode;
    MusicDeviceInstrumentID channelInstrument[16];
	int		currentSoundFontItem;
	NSString *currentSoundFont;
	DLSController *dlsController;
	UInt32 bankData;	
    NoteInstanceID microtoneArray[NOTE_ARRAY_SIZE][NUMCHANS];

}
/**************************/
/**************************/
- (id)init;
- (BOOL)openFile:(NSString*)filename;
- (void)loadQTSynth;
- (UInt32)instrumentCount;
- (MusicDeviceInstrumentID)instrumentIDAtIndex:(UInt32)index;
- (NSString*)nameOfInstrument:(MusicDeviceInstrumentID)instrumentID;
- (NSString*)nameOfSoundFont;
+ (MIDIInstrument)instrumentIDToInstrument:(MusicDeviceInstrumentID)instrumentID;
+ (MIDIInstrumentKH)instrumentIDToInstrumentKH:(MusicDeviceInstrumentID)instrumentID;
+ (MusicDeviceInstrumentID)instrumentToInstrumentID:(MIDIInstrument)instrument;
- (MusicDeviceInstrumentID)currentInstrumentOnChannel:(int)channel;
- (void)setInstrument:(MusicDeviceInstrumentID)instrumentID forChannel:(int)channel;
- (NSString *)getSynthName;
- (void)processMIDIPacketList:(const MIDIPacketList*)packets sender:(id)sender;
- (void)handleMIDIMessage:(Byte*)message ofSize:(int)size;
/**************************/
- (BOOL)allowsPatchChanges;
- (void)startNote:(Byte*)message ofSize:(int)size withFraction:(float)frac;
- (void)stopNote:(Byte*)message ofSize:(int)size withFraction:(float)frac;
- (void)getDLSSynth:(AudioUnit *)theSynth;
- (void)halt;
- (void)resume;
- (int)currentSoundFontItem;
- (void)setCurrentSoundFontItem:(int)item;
- (NSString *)currentSoundFont;
- (void)setCurrentSoundFont:(NSString *)fontName;
- (void)setDLSController:(DLSController *)theC;
- (DLSController *)dlsController;
- (void)passGraph:(AUGraph)theGraph;
- (void)passNode:(AUNode)theNode;
- (void)pitchBend:(int)midiValue :(int)channel;
- (void)dlsAudioSystemInstrumentChanged:(NSNotification*)notification;
- (int)highestPatchNumber;
- (void)pitchBendRaw:(int)bendValue :(int)channel;
@end

