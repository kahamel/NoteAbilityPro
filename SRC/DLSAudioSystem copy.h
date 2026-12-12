/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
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
/**************************/

@interface DLSAudioSystem : NSObject {
    AUGraph graph;
    AUNode synthNode;
    MusicDeviceInstrumentID channelInstrument[16];
	int		currentSoundFontItem;
	NSString *currentSoundFont;
	DLSController *dlsController;
	UInt32 bankData;
	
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
@end

