/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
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
    IBOutlet NSTableView*	instrumentsTable;
    IBOutlet NSSlider*		cutoffSlider;
	IBOutlet NSMatrix*		reverbTypeMatrix;
	IBOutlet NSSlider*		reverbMixSlider;
	DLSAudioSystem*			dlsAudioSystem0;
	DLSAudioSystem*			dlsAudioSystem1;
	DLSAudioSystem*			dlsAudioSystem2;
	DLSAudioSystem*			dlsAudioSystem3;
	DLSAudioSystem*			dlsAudioSystem4;
	DLSAudioSystem*			dlsAudioSystem5;
	int activeDLS;
	AudioSystem*			audioSystem;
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
	AudioUnit masterMixerUnit;
	BOOL	usesSimpleReverb;
}
/**************************/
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

- (void)setAudioSystem:(AudioSystem *)as;
- (AudioSystem *)audioSystem;

/****** DLS ROUTINES *******/

//- (void)passFilterCutoff:(float)fCut;
//- (int)getSelectedFilterCutoff;

//- (IBAction)playNote:(id)sender;
//- (IBAction)stopNote:(id)sender;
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
- (void)turnChannelNoteOff:(int)pitch:(int)channel inModule:(int)whichModule;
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
- (void)changeReverbMode:(id)sender;
- (IBAction)reverbSliderChanged:(id)sender;
- (IBAction)changeReverbType:(id)sender;
- (void)passReverbType:(int)rType;
- (void)passReverbMix:(float)rMix;
- (void)setSimpleReverbMode:(BOOL)yesOrNo;
- (BOOL)getReverbMode;
- (void)setReverbMix:(float)value;
- (void)setReverbType:(int)revType;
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
/**************************/
@end
