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
	
	IBOutlet NSPopUpButton *midiSourcePopup;
	IBOutlet NSPopUpButton *synthPopup;
	IBOutlet NSPopUpButton *synthPresetPopup;
	IBOutlet NSPopUpButton *effectPopup;
	IBOutlet NSPopUpButton *effectPresetPopup;
	IBOutlet NSPopUpButton *effect1Popup;
	IBOutlet NSPopUpButton *effect1PresetPopup;
	IBOutlet NSButton *playButton;
	IBOutlet NSButton *stopButton;
	IBOutlet NSButton *bypassEffectCheckbox;
	IBOutlet NSButton *bypassEffect1Checkbox;
	IBOutlet NSTextField *synthName;
	IBOutlet NSTextField *synthMfgName;
	IBOutlet NSTextField *effectName;
	IBOutlet NSTextField *effectMfgName;
	IBOutlet NSTextField *effect1Name;
	IBOutlet NSTextField *effect1MfgName;
	IBOutlet NSPanel*		audioUnitPanel;
    IBOutlet NSSlider*		cutoffSlider;
	IBOutlet NSMatrix*		reverbTypeMatrix;
	IBOutlet NSSlider*		reverbMixSlider;
	IBOutlet NSTextField*	soundFontName0;
	IBOutlet NSTextField*	soundFontName1;
	IBOutlet NSTextField*	soundFontName2;
	IBOutlet NSTextField*	soundFontName3;
	IBOutlet NSTextField*	soundFontName4;
	IBOutlet NSTextField*	soundFontName5;
	IBOutlet NSButton*		reverbEngaged;
	IBOutlet NSPopUpButton *soundFontPopup0;
	IBOutlet NSPopUpButton *soundFontPopup1;
	IBOutlet NSPopUpButton *soundFontPopup2;
	IBOutlet NSPopUpButton *soundFontPopup3;
	IBOutlet NSPopUpButton *soundFontPopup4;
	IBOutlet NSPopUpButton *soundFontPopup5;

	BOOL isPlaying;
	BOOL effectIsBypassed;
	BOOL effect1IsBypassed;
	BOOL synthIsSelected;
	BOOL effectIsSelected;
	BOOL effect1IsSelected;
	ComponentDescription selectedSynth;
	ComponentDescription selectedEffect;
	ComponentDescription selectedEffect1;
	
	AUEditController *synthEditor;
	AUEditController *effectEditor;
	AUEditController *effect1Editor;
	AUEditController *dlsSynthEditor;
	
	AUPresetManager *synthPresetManager;
	AUPresetManager *effectPresetManager;
	AUPresetManager *effect1PresetManager;
	
	NSMutableArray *allSoundFonts;
	NSString *currentSoundFont;
	DLSController *dlsController;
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

- (IBAction)updateTracks:(id)sender;
- (IBAction)updateDLSTracks:(id)sender;
- (IBAction)chooseSoundFont:(id)sender;
- (IBAction)resetAudioUnits:(id)sender;
- (IBAction)engageReverb:(id)sender;
- (IBAction)cutoffSliderChanged:(id)sender;
- (IBAction)reverbSliderChanged:(id)sender;
- (IBAction)changeReverbType:(id)sender;
- (IBAction)soundFontSelected:(id)sender;
- (IBAction)loadDLSOrchestra:(id)sender;
- (IBAction)saveDLSOrchestra:(id)sender;


- (AUNode)setupAudioInMainGraph:(AUGraph)graph;
- (DLSController *)dlsController;
- (NSString *)getSynthName;
- (BOOL)allowsPatchChanges;
- (void)showAudioUnitPanel:(id)sender;
- (void)startNote:(Byte*)message ofSize:(int)size withFraction:(float)frac;
- (void)stopNote:(Byte*)message ofSize:(int)size withFraction:(float)frac;
- (void)getAUSynth:(AudioUnit *)theSynth;
- (NSSlider *)cutoffSlider;
- (NSMatrix *)reverbTypeMatrix;
- (NSSlider *)reverbMixSlider;
- (NSPanel *)audioUnitPanel;
- (NSButton *)reverbEngaged;
- (void)halt;
- (void)resume;
- (void)playATune;
- (NSTextField*)soundFontName0;
- (void)buildSoundFonts;
- (void)loadAllFonts;
//- (BOOL)loadSoundFontAtPath:(NSString *)path;
- (void)buildFontListOn:(NSPopUpButton *)sfPopup tag:(int)whichTag;

//- (void)loadSoundFontUsing:(NSPopUpButton *)sf :(int)whichModule :(int)menuItem;

- (void)audioSystemInstrumentChanged:(NSNotification*)notification;
- (void)setDLSController:(DLSController *)c;
- (void)updateOnWindowClose:(AudioUnit)unit;
- (BOOL)getReverbMode;
- (int)getSelectedReverbType;

- (NSString *)auInstrumentNameOnChannel:(int)channel;
- (void)auSelectInstrumentWithPatchNum:(int)patch :(int)bank onChannel:(int)channel;
- (void)auPlayScreenNote:(int)pitch :(int)vel :(int)channel;
- (void)auTurnChannelNoteOn:(int)pitch :(int)vel :(int)channel;
- (void)auTurnChannelNoteOff:(int)pitch:(int)channel;
- (void)auTurnChannelNoteOnFrac:(int)pitch :(int)vel :(int)channel :(float)fraction;
- (void)auTurnChannelNoteOffFrac:(int)pitch :(int)channel :(float)fraction;
- (void)auChangePatch:(int)patch :(int)channel;
- (void)auChangePanLocation:(int)bearing :(int)channel;
- (void)auChangeController:(int)whichController :(int)value :(int)channel;
- (void)auChangeVolume:(int)volume :(int)channel;
- (void)auChangePedal:(int)value :(int)channel;
- (void)auChangeBank:(int)bank forChannel:(int)channel;
- (void)auAllNotesOff;
- (void)auPlayNote:(int)keyNum :(int)vel :(int)channel for:(float)dur;
- (void)auDonePlayNoteFor:(NSTimer *)timer;
- (void)auPlayPercussion:(int)pitch :(int)kit :(int)onChannel;
- (void)auLastNoteOff:(int)channel;
- (int)getSelectedReverbMix;
- (NSMutableArray *)allSoundFonts;
- (NSPopUpButton *)soundFontPopupAt:(int)whichModule;
- (NSTextField *)fontDisplayAt:(int)whichModule;
- (void)saveOrchestraUsing:(DLSOrchStruct)orch;
- (void)readOrchestra:(NSString *)path;
- (void)auChangePitchBend:(int)midiValue :(int)channel;
- (void)pitchBend:(AudioUnit *)sUnit :(int)channel :(short)value;
- (void)centrePitchBend:(AudioUnit *)sUnit :(int)channel;
@end
#define EFFECT_COMPONENT_KEY @"EffectComponent"
#define EFFECT1_COMPONENT_KEY @"Effect1Component"
#define SYNTH_COMPONENT_KEY @"SynthComponent"
#define MIDI_SOURCE_COMPONENT_KEY @"MidiSource"

#define kMyClientName CFSTR("NoteAbilityPro")


void MyNotifyProc(const MIDINotification *message, void *refCon);


