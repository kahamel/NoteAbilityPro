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


#import <Cocoa/Cocoa.h>
#include <AudioUnit/AudioUnit.h>
#include <AudioToolbox/AUGraph.h>
#import "AudioSystem.h"
#import "DLSAudioSystem.h"
#import "KHMeteringView.h"
/**************************/
/**************************/
@interface DLSController : NSObject
{
//    IBOutlet NSTableView*	instrumentsTable;

	// ALL THESE WERE MOVED FROM AudioSystem ...
	IBOutlet NSPanel*		audioUnitPanel;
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
	IBOutlet NSScrollView *auScrollView;

	NSMutableArray *allSoundFonts;	// this should be in the DLS Controller...
	NSString *currentSoundFont;	// this should be in the DLS Controller...
	// TO HERE ...
	
	IBOutlet AudioSystem*			audioSystem;
	IBOutlet AudioSystem*			audioSystem1;
	IBOutlet AudioSystem*			audioSystem2;
	IBOutlet AudioSystem*			audioSystem3;
	IBOutlet AudioSystem*			audioSystem4;
	IBOutlet AudioSystem*			audioSystem5;
	
	DLSAudioSystem*			dlsAudioSystem0;
	DLSAudioSystem*			dlsAudioSystem1;
	DLSAudioSystem*			dlsAudioSystem2;
	DLSAudioSystem*			dlsAudioSystem3;
	DLSAudioSystem*			dlsAudioSystem4;
	DLSAudioSystem*			dlsAudioSystem5;
	int activeDLS;
    AUGraph graph;
    AUNode synthNode0;
	AUNode synthNode1;
	AUNode synthNode2;
	AUNode synthNode3;
	AUNode synthNode4;
	AUNode synthNode5;
	AUNode mixerNode;
    AUNode reverbNode;
    AUNode outputNode;
	AUNode masterMixerNode;
	AUNode subGraphNode;
	AUNode subGraphNode1;	
	AUNode subGraphNode2;   // for each of the 6 audioSystems	
	AUNode subGraphNode3;	
	AUNode subGraphNode4;   	
	AUNode subGraphNode5;   	
	AudioUnit masterMixerUnit;
	BOOL	usesSimpleReverb;
//    NSArray *topLevel;
}
/**************************/
// ALL THESE WERE MOVED FROM AudioSystem   NOV4/2010
- (IBAction)engageReverb:(id)sender;
- (IBAction)reverbSliderChanged:(id)sender;
- (IBAction)changeReverbType:(id)sender;

- (IBAction)soundFontSelected:(id)sender;
- (IBAction)loadDLSOrchestra:(id)sender;
- (IBAction)saveDLSOrchestra:(id)sender;
- (IBAction)updateAllTracks:(id)sender;
- (IBAction)showAudioUnitPanel:(id)sender;

- (IBAction)resetAudioUnits:(id)sender;

- (NSPanel *)audioUnitPanel;
- (NSMatrix *)reverbTypeMatrix;
- (NSSlider *)reverbMixSlider;
- (NSButton *)reverbEngaged;

- (void)readOrchestra:(NSString *)path;
- (void)saveOrchestraUsing:(DLSOrchStruct)orch;

- (void)buildSoundFonts;
- (void)loadAllFonts;
- (void)buildFontListOn:(NSPopUpButton *)sfPopup tag:(int)whichTag;
- (NSMutableArray *)allSoundFonts;
- (NSPopUpButton *)soundFontPopupAt:(int)whichModule;
- (NSTextField *)fontDisplayAt:(int)whichModule;

// TO HERE...

/**************************/
- (void)awakeFromNib;
- (void)dlsAudioSystemInstrumentChanged:(NSNotification*)notification;
- (void)startAudio;
- (void)stopAudio;


- (DLSAudioSystem *)dlsAudioSystem;
- (DLSAudioSystem *)dlsAudioSystem0;
- (DLSAudioSystem *)dlsAudioSystem1;
- (DLSAudioSystem *)dlsAudioSystem2;
- (DLSAudioSystem *)dlsAudioSystem3;
- (DLSAudioSystem *)dlsAudioSystem4;
- (DLSAudioSystem *)dlsAudioSystem5;

//- (void)setAudioSystem:(AudioSystem *)as;
- (AudioSystem *)audioSystem;
- (AudioSystem *)audioSystem1;
- (AudioSystem *)audioSystem2;
- (AudioSystem *)audioSystem3;
- (AudioSystem *)audioSystem4;
- (AudioSystem *)audioSystem5;

/****** DLS ROUTINES *******/
- (void)instrumentsTableSelectionChanged:(NSNotification*)notification;
- (void)updateMIDIDetails;
- (int)selectedInstrument;
- (void)allNotesOff;
- (void)donePlayNoteFor:(NSTimer *)timer;
- (BOOL)dlsAllowsPatchChanges;
- (void)loadSoundFontInModule:(int)whichModule;
- (BOOL)loadSoundFontAtPath:(NSString *)path inModule:(int)whichModule;
- (DLSAudioSystem *)dlsAudioSystemAt:(int)whichModule;
/**************************/
- (NSString *)instrumentNameOnChannel:(int)channel inModule:(int)whichModule;
- (void)lastNoteOff:(int)channel inModule:(int)whichModule;
- (void)playScreenNote:(int)pitch :(int)vel :(int)channel inModule:(int)whichModule;
- (void)playPercussion:(int)pitch :(int)kit :(int)onChannel inModule:(int)whichModule;
- (void)playNote:(int)keyNum :(int)vel :(int)channel for:(float)dur inModule:(int)whichModule;
- (void)changePatch:(int)patch :(int)channel inModule:(int)whichModule;
- (void)changePanLocation:(int)bearing :(int)channel inModule:(int)whichModule;
- (void)changeVolume:(int)volume :(int)channel inModule:(int)whichModule;
- (void)changePedal:(int)value :(int)channel inModule:(int)whichModule;
- (void)changeController:(int)whichController :(int)value :(int)channel inModule:(int)whichModule;
- (void)selectInstrumentWithPatchNum:(int)patch :(int)bank onChannel:(int)channel inModule:(int)whichModule;
- (void)turnChannelNoteOn:(int)pitch :(int)vel :(int)channel inModule:(int)whichModule;
- (void)turnChannelNoteOff:(int)pitch :(int)channel inModule:(int)whichModule;
- (void)turnChannelNoteOnFrac:(int)pitch :(int)vel :(int)channel :(float)fraction inModule:(int)whichModule;
- (void)turnChannelNoteOffFrac:(int)pitch :(int)channel :(float)fraction inModule:(int)whichModule;
- (NSString *)instrumentNameAtPatch:(int)pNumber inModule:(int)whichModule;
- (int)instrumentNumberAtPatch:(int)pNumber inModule:(int)whichModule;
- (int)instrumentBankAtPatch:(int)pNumber inModule:(int)whichModule;
- (void)switchDisplayToModule:(int)whichModule;
- (void)checkSoundFonts:(NSMutableArray *)pathArray;
- (void)loadSoundFonts:(NSMutableArray *)pathArray;
- (void)updateInstrumentDisplay;
- (void)buildMasterGraph;
- (void)updateInstrument;
- (void)loadAllInstruments;
- (void)changePitchBend:(int)value :(int)channel inModule:(int)whichModule;
- (void)changePitchBendRaw:(int)value :(int)channel inModule:(int)whichModule;


- (void)changeReverbMode:(BOOL)onOrOff;
- (void)passReverbType:(int)rType;
- (void)passReverbMix:(float)rMix;
- (void)setSimpleReverbMode:(BOOL)yesOrNo;
- (BOOL)getReverbMode;
- (void)setReverbMix:(float)value;
- (void)setReverbType:(int)revType;
- (int)getSelectedReverbMix;
- (int)getSelectedReverbType;

- (void)loadDLSUsing:(DLSOrchStruct)orch;
- (int)getFontItemForMenu:(int)whichModule;
- (void)loadSoundFontWithTitle:(NSString *)title InModule:(int)whichModule;
- (AudioUnit)getOutputUnit;
- (void)connectSubGraph:(AUNode)sg :(int)whichBus;
- (AudioUnit)getMasterMixer;
- (AUGraph)getGraph;
- (float)getVolumeOnMixerChannel:(int)mixerChannel;
- (void)setVolume:(float)vol onMixerChannel:(int)mixerChannel;
- (void)disconnectMixerChannel:(UInt32)mixerChannel;
- (void)disconnectNode:(AUNode)node onMixerChannel:(UInt32)mixerChannel;
- (void)clearAllMixerConnections;
- (void)changeBank:(int)bank forChannel:(int)channel inModule:(int)whichModule;
- (void)aboutToQuit;
- (void)loadAUConfiguration;
- (void)calcAUConfiguration;
- (void)getOutputDevices;
//- (NSTableView *)instrumentsTable;
- (int)activeDLS;
- (void)setActiveDLS:(int)val;
/**************************/
@end
