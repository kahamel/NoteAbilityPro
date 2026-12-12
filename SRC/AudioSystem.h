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


#import <Foundation/Foundation.h>
#include <CoreServices/CoreServices.h>
#include <CoreAudio/CoreAudio.h>
#include <AudioUnit/AudioUnit.h>
#include <AudioToolbox/AUGraph.h>
#include <CoreMIDI/MIDIServices.h>
#import <Cocoa/Cocoa.h>
#import <AudioToolbox/AudioToolbox.h>
#import "NWTypes.h"



#define NOTE_ARRAY_SIZE 512
#define COMPONENT_LONG_SIZE 5

@class AUEditController, AUPresetManager, DLSController, Controller;


/**************************/
/**************************/

@interface AudioSystem : NSObject {
    AUGraph subGraph;
    AUNode synthNode;
	AUNode effectNode;
	AUNode effect1Node;
    AUNode outputNode;
	AUNode subGraphNode;
    MusicDeviceInstrumentID channelInstrument[16];
	
	IBOutlet NSPopUpButton *synthPopup;
	IBOutlet NSPopUpButton *synthPresetPopup;
	IBOutlet NSPopUpButton *effectPopup;
	IBOutlet NSPopUpButton *effectPresetPopup;
	IBOutlet NSPopUpButton *effect1Popup;
	IBOutlet NSPopUpButton *effect1PresetPopup;
	IBOutlet NSButton *bypassEffectCheckbox;
	IBOutlet NSButton *bypassEffect1Checkbox;
	IBOutlet NSTextField *synthName;
	IBOutlet NSTextField *synthMfgName;
	IBOutlet NSTextField *effectName;
	IBOutlet NSTextField *effectMfgName;
	IBOutlet NSTextField *effect1Name;
	IBOutlet NSTextField *effect1MfgName;
	

	BOOL isPlaying;
	BOOL effectIsBypassed;
	BOOL effect1IsBypassed;
	BOOL synthIsSelected;
	BOOL effectIsSelected;
	BOOL effect1IsSelected;
	AudioComponentDescription selectedSynth;
	AudioComponentDescription selectedEffect;
	AudioComponentDescription selectedEffect1;	
	
	AUEditController *synthEditor;
	AUEditController *effectEditor;
	AUEditController *effect1Editor;
//	AudioUnitEditor *synthEditor;
//	AudioUnitEditor *effectEditor;
//	AudioUnitEditor *effect1Editor;
	
	
	AUPresetManager *synthPresetManager;
	AUPresetManager *effectPresetManager;
	AUPresetManager *effect1PresetManager;
	IBOutlet DLSController *dlsController;
	int synthBuffer[COMPONENT_LONG_SIZE];
	int effectsBuffer[COMPONENT_LONG_SIZE];
	int effects1Buffer[COMPONENT_LONG_SIZE];
	NoteInstanceID microtoneArray[NOTE_ARRAY_SIZE][NUMCHANS];
	/**************************/
	int auLastNoteOn;
	BOOL supportsQuarterTones;
	int auLastChannel;
	NSInteger tag; // identifies the individual AUsystem -- 0 1 2...
}
/**************************/
/**************************/
- (id)init;
- (UInt32)instrumentCount;
- (MusicDeviceInstrumentID)instrumentIDAtIndex:(UInt32)index;
- (NSString*)nameOfInstrument:(MusicDeviceInstrumentID)instrumentID;
+ (MIDIInstrument)instrumentIDToInstrument:(MusicDeviceInstrumentID)instrumentID;
+ (MIDIInstrumentKH)instrumentIDToInstrumentKH:(MusicDeviceInstrumentID)instrumentID;
+ (MusicDeviceInstrumentID)instrumentToInstrumentID:(MIDIInstrument)instrument;
- (MusicDeviceInstrumentID)currentInstrumentOnChannel:(int)channel;
- (void)setInstrument:(MusicDeviceInstrumentID)instrumentID forChannel:(int)channel;
- (void)setPanningLocation:(int)location;
- (void)processMIDIPacketList:(const MIDIPacketList*)packets sender:(id)sender;
- (void)handleMIDIMessage:(Byte*)message ofSize:(int)size;
- (void)setTag:(NSInteger)t;
- (NSInteger)tag;
/**************************/
- (IBAction)synthSelected:(id)sender;
- (IBAction)synthPresetSelected:(id)sender;
- (IBAction)effectPresetSelected:(id)sender;
- (IBAction)effectSelected:(id)sender;
- (IBAction)effect1PresetSelected:(id)sender;
- (IBAction)effect1Selected:(id)sender;

- (IBAction)saveAsSynthPreset:(id)sender;
- (IBAction)saveAsEffectPreset:(id)sender;
- (IBAction)saveAsEffect1Preset:(id)sender;

- (IBAction)saveSynthPreset:(id)sender;
- (IBAction)loadSynthPreset:(id)sender;
- (IBAction)saveEffectPreset:(id)sender;
- (IBAction)loadEffectPreset:(id)sender;
- (IBAction)saveEffect1Preset:(id)sender;
- (IBAction)loadEffect1Preset:(id)sender;

- (IBAction)editSynthClicked:(id)sender;
- (IBAction)editEffectClicked:(id)sender;
- (IBAction)editEffect1Clicked:(id)sender;
- (IBAction)bypassEffectClicked:(id)sender;
- (IBAction)bypassEffect1Clicked:(id)sender;
- (void)resetThisAudioUnit;


- (AUNode)setupAudioInMainGraph:(AUGraph)graph;
- (DLSController *)dlsController;
- (NSString *)getSynthName;
- (BOOL)allowsPatchChanges;
- (void)startNote:(Byte*)message ofSize:(int)size withFraction:(float)frac;
- (void)stopNote:(Byte*)message ofSize:(int)size withFraction:(float)frac;
- (void)getAUSynth:(AudioUnit *)theSynth;
- (void)halt;
- (void)resume;
- (void)playATune;



- (void)audioSystemInstrumentChanged:(NSNotification*)notification;
- (void)setDLSController:(DLSController *)c;
- (void)updateOnWindowClose:(AudioUnit)unit;

- (void)setConfig:(int)value;
- (int)getConfig;

- (NSString *)auInstrumentNameOnChannel:(int)channel;
- (void)auSelectInstrumentWithPatchNum:(int)patch :(int)bank onChannel:(int)channel;
- (void)auPlayScreenNote:(int)pitch :(int)vel :(int)channel;
- (void)auTurnChannelNoteOn:(int)pitch :(int)vel :(int)channel;
- (void)auTurnChannelNoteOff:(int)pitch :(int)channel;
- (void)auTurnChannelNoteOnFrac:(int)pitch :(int)vel :(int)channel :(float)fraction;
- (void)auTurnChannelNoteOffFrac:(int)pitch :(int)channel :(float)fraction;
- (void)auChangePatch:(int)patch :(int)channel;
- (void)auChangePanLocation:(int)bearing :(int)channel;
- (void)auChangeController:(int)whichController :(int)value :(int)channel;
- (void)auChangeVolume:(int)volume :(int)channel;
- (void)auChangePedal:(int)value :(int)channel;
- (void)auChangeBank:(int)bank forChannel:(int)channel;
- (void)auAllNotesOff; - (void)auDonePlayNoteFor:(NSTimer *)timer;
- (void)auPlayPercussion:(int)pitch :(int)kit :(int)onChannel;
- (void)auLastNoteOff:(int)channel;
- (void)auPlayNote:(int)keyNum :(int)vel :(int)channel for:(float)dur;

- (void)auChangePitchBend:(int)midiValue :(int)channel;
- (void)pitchBend:(AudioUnit *)sUnit :(int)channel :(short)value;
- (void)centrePitchBend:(AudioUnit *)sUnit :(int)channel;
- (void)aboutToQuit;
- (void)postInitialize;
- (BOOL)doesMenuItemExist:(NSString *)name in:(NSMenu *)menu;

@end
#define EFFECT_COMPONENT_KEY @"EffectComponent"
#define EFFECT1_COMPONENT_KEY @"Effect1Component"
#define SYNTH_COMPONENT_KEY @"SynthComponent"
#define SYNTH_COMPONENT_KEY_2 @"SynthComponent2"
#define SYNTH_COMPONENT_KEY_3 @"SynthComponent3"
#define SYNTH_COMPONENT_KEY_4 @"SynthComponent4"
#define SYNTH_COMPONENT_KEY_5 @"SynthComponent5"
#define SYNTH_COMPONENT_KEY_6 @"SynthComponent6"

#define kMyClientName CFSTR("NoteAbilityPro")


void MyNotifyProc(const MIDINotification *message, void *refCon);


