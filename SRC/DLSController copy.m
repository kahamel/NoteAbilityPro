/**************************/
/**************************/


// NOTE -- GET THE AUDIO SYSTEM AS A SUB-GRAPH.... and LINK IT INTO THIS GRAPH....



#import "midi_spec.h"
#import "NWAll.h"
/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "DLSController.h"
#import "DLSAudioSystem.h"
#import "Controller.h"
#include <AudioUnit/AudioUnit.h>
#include <AudioToolbox/AudioToolbox.h>

#define NUM_REV_TYPES 6
UInt32 reverbArray[NUM_REV_TYPES] = {kReverbRoomType_SmallRoom, kReverbRoomType_MediumRoom, kReverbRoomType_LargeRoom, 
kReverbRoomType_MediumHall, kReverbRoomType_LargeHall, kReverbRoomType_Plate };

#define PREFERENCES [[NSApp delegate] getPreferences]

#define NUM_DLS_MODULES 6
#define LAST_MODULE 5
#define QUICKTIME_INSTRUMENT @"Quicktime Music Synthesizer"
#define BANK_PATH @"/Audio/Sounds/Banks"

/**************************/
/**************************/
@implementation DLSController
/**************************/
/**************************/
- (void)awakeFromNib
{
	int i;
	DLSAudioSystem *dls;
	InstrumentsDataSource* instrumentsDataSource;
	
	[audioSystem setDLSController:self];
	
	
	dlsAudioSystem0 = [[DLSAudioSystem alloc] init];
	dlsAudioSystem1 = [[DLSAudioSystem alloc] init];
	dlsAudioSystem2 = [[DLSAudioSystem alloc] init];
	dlsAudioSystem3 = [[DLSAudioSystem alloc] init];
	dlsAudioSystem4 = [[DLSAudioSystem alloc] init];
	dlsAudioSystem5 = [[DLSAudioSystem alloc] init]; 

	[self buildMasterGraph];
	
	for (i = 0; i < NUM_DLS_MODULES; i++) {
		dls = [self dlsAudioSystemAt:i];
		[dls passGraph:graph]; 
		[dls setInstrument:1 forChannel:1];
	}
	[dlsAudioSystem0 passNode:synthNode0];
	[dlsAudioSystem1 passNode:synthNode1];
	[dlsAudioSystem2 passNode:synthNode2];
	[dlsAudioSystem3 passNode:synthNode3];
	[dlsAudioSystem4 passNode:synthNode4];
	[dlsAudioSystem5 passNode:synthNode5];
	activeDLS = 0;
    instrumentsDataSource = [[InstrumentsDataSource alloc] initWithAudioSystem:dlsAudioSystem0];
    [instrumentsTable setDataSource:instrumentsDataSource];
	
    [[NSNotificationCenter defaultCenter]
       addObserver:self selector:@selector(instrumentsTableSelectionChanged:)
       name:@"NSTableViewSelectionDidChangeNotification" object:instrumentsTable];
}
/**************************/
- (void)switchDisplayToModule:(int)whichModule
{
	if (whichModule != activeDLS) {
		[instrumentsTable deselectAll:self];
		switch(whichModule) {
			case 0: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem0]; break;
			case 1: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem1]; break;
			case 2: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem2]; break;
			case 3: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem3]; break;
			case 4: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem4]; break;
			case 5: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem5]; break;
		}
		activeDLS = whichModule;
		[instrumentsTable reloadData];
		[instrumentsTable setNeedsDisplay:YES];
		[self updateInstrument];
	}
}
/******************************/
- (void)loadAllInstruments
{
	NSLog(@"loadAllInstruments");	
	
}	
/*

 int channel = [[NSApp delegate] whichDLSChannel];
 int instrumentIndex = [instrumentsTable selectedRow];
 NSLog(@"updateInstrument");
 MusicDeviceInstrumentID instrumentID;
 DLSAudioSystem *whichSystem = dlsAudioSystem0;
 switch (activeDLS) {
 case 0: whichSystem = dlsAudioSystem0; break;
 case 1: whichSystem = dlsAudioSystem1; break;
 case 2: whichSystem = dlsAudioSystem2; break;
 case 3: whichSystem = dlsAudioSystem3; break;
 case 4: whichSystem = dlsAudioSystem4; break;
 case 5: whichSystem = dlsAudioSystem5; break;
 }
 instrumentID = [whichSystem instrumentIDAtIndex:instrumentIndex];
 [self updateMIDIDetails];
 [whichSystem setInstrument:instrumentID forChannel:channel-1];


*/ 

/******************************/
- (void)checkSoundFonts:(NSMutableArray *)pathArray
{
	NSEnumerator *enum1 = [pathArray objectEnumerator];
	NSString *path;
	int module = 0;
	int fontItem, index;
	NSPopUpButton *popup;
	DLSAudioSystem *dls;
	int saveActive = activeDLS;
	while ((path = [enum1 nextObject]) && module < 6) {
		popup = [audioSystem soundFontPopupAt:module];
		index = [popup indexOfItemWithTitle:[[path lastPathComponent] stringByDeletingPathExtension]];
		dls = [self dlsAudioSystemAt:module];
		fontItem = [dls currentSoundFontItem];
		if (index != NSNotFound) {
			if (index != fontItem) [self loadSoundFontAtPath:path inModule:module];
		}
		module++;
	}
	activeDLS = saveActive;
}
/******************************/
- (void)updateInstrumentDisplay
{
	[self switchDisplayToModule:activeDLS];
}
/******************************/
- (void)loadDLSUsing:(DLSOrchStruct)orch
{
	int module = 0;
	NSString *aString;
	NSMutableArray *theArray = orch.orchArray;
	NSEnumerator *enum1 = [theArray objectEnumerator];
	while ((aString = [enum1 nextObject])) {
		[self loadSoundFontWithTitle:aString InModule:module];
		module++;
	}	
}
/******************************/
- (int)getFontItemForMenu:(int)whichModule
{
	return [[self dlsAudioSystemAt:whichModule] currentSoundFontItem];
}
/******************************/
- (void)loadSoundFonts:(NSMutableArray *)pathArray
{
	NSEnumerator *enum1 = [pathArray objectEnumerator];
	NSString *path;
	int module = 0;
	int fontItem, index;
	NSPopUpButton *popup;
	DLSAudioSystem *dls;
	while ((path = [enum1 nextObject]) && module < 6) {
		popup = [audioSystem soundFontPopupAt:module];
		index = [popup indexOfItemWithTitle:[[path lastPathComponent] stringByDeletingPathExtension]];
		dls = [self dlsAudioSystemAt:module];
		fontItem = [dls currentSoundFontItem];
		if (index != NSNotFound) {
			if (index != fontItem) [self loadSoundFontAtPath:path inModule:module];
		}
		module++;
	}	
}
/**************************/
- (void)setAudioSystem:(AudioSystem *)as 
{ 
	int rType, rMix;
	rType = [PREFERENCES getReverbType];
	rMix = [PREFERENCES getReverbMix];
	usesSimpleReverb = ![PREFERENCES externalReverb];
	[[as reverbEngaged] setState:usesSimpleReverb];
	[[as reverbTypeMatrix] selectCellWithTag:rType];
	[[as reverbMixSlider] setIntValue:rMix];	
	audioSystem = as; 
}
/**************************/
- (id)init
{
	[super init];
	activeDLS = 0;
	usesSimpleReverb = YES;
	audioSystem = [[AudioSystem allocWithZone:[self zone]] init];
	return self;
}
/**************************/
- (void)dealloc
{

	if (graph){
		AUGraphStop(graph);
		AUGraphUninitialize(graph);
		AUGraphClose(graph);
		DisposeAUGraph(graph);
		graph = 0;
	}
	if (audioSystem) {
		[audioSystem release];
		audioSystem = nil;
	}
	if (dlsAudioSystem0) [dlsAudioSystem0 release];
 	if (dlsAudioSystem1) [dlsAudioSystem1 release];
 	if (dlsAudioSystem2) [dlsAudioSystem2 release];
 	if (dlsAudioSystem3) [dlsAudioSystem3 release];
 	if (dlsAudioSystem4) [dlsAudioSystem4 release];
 	if (dlsAudioSystem4) [dlsAudioSystem5 release];
    [super dealloc]; 
	return;	
}
/*******************************/
- (DLSAudioSystem *)dlsAudioSystemAt:(int)whichModule
{
	switch (whichModule) {
		case 0: return dlsAudioSystem0;
		case 1: return dlsAudioSystem1;
		case 2: return dlsAudioSystem2;
		case 3: return dlsAudioSystem3;
		case 4: return dlsAudioSystem4;
		case 5: return dlsAudioSystem5;
		default: return dlsAudioSystem0;
	}
}
/**************************/
- (void)loadSoundFontWithTitle:(NSString *)title InModule:(int)whichModule
{
	NSString *fullPath;
	DLSAudioSystem *dls = [self dlsAudioSystemAt:whichModule];
	NSPopUpButton *popup = [audioSystem soundFontPopupAt:whichModule];
	NSTextField *tf = [audioSystem fontDisplayAt:whichModule];
	ScoreView *score = [[NSApp delegate] scoreView];
	int menuItem;
	activeDLS = whichModule;
	[popup selectItemWithTitle:title];
	menuItem = [popup indexOfSelectedItem];
	if (graph) AUGraphStop(graph);	
	if (dls) {
		menuItem = [popup indexOfSelectedItem];
		[tf setStringValue:title];
		if (menuItem > 0 && menuItem <= [[audioSystem allSoundFonts] count]) {
			fullPath = [[audioSystem allSoundFonts] objectAtIndex:menuItem-1];
			[fullPath retain];
			if (menuItem == 1) [dls loadQTSynth];
			else [self loadSoundFontAtPath:fullPath inModule:whichModule];
			if (score) [score setSoundFont:fullPath inModule:whichModule];
			[fullPath release];
		}
	}
	if (graph) AUGraphStart(graph);
	[instrumentsTable reloadData];
	[instrumentsTable setNeedsDisplay:YES];
	[self updateInstrument];	
}	
/**************************/
- (BOOL)loadSoundFontAtPath:(NSString *)path inModule:(int)whichModule
{
	int index;
	NSPopUpButton *popup = [audioSystem soundFontPopupAt:whichModule];
	DLSAudioSystem *dls = [self dlsAudioSystemAt:whichModule];
	NSTextField *tf = [audioSystem fontDisplayAt:whichModule];
	activeDLS = whichModule;
	if (graph) AUGraphStop(graph);
	if (dls) {
		if ([path isEqualToString:QUICKTIME_INSTRUMENT]) {
			if ([dls currentSoundFontItem] != 1) {
				 [dls loadQTSynth];
				 [[popup itemAtIndex:[dls currentSoundFontItem]] setState:NO];
				 [dls setCurrentSoundFontItem:1];
				 [[popup itemAtIndex:1] setState:YES];
				 [tf setStringValue:QUICKTIME_INSTRUMENT];			
			}	
			else {
			}
			if (graph) AUGraphStart(graph);
			return YES;
		}
		if ([dls openFile:path]) {
			 index = [popup indexOfItemWithTitle:[[path lastPathComponent] stringByDeletingPathExtension]];
			 if (index != NSNotFound) {
				 [[popup itemAtIndex:[dls currentSoundFontItem]] setState:NO];
				 [dls setCurrentSoundFontItem:index];
				 [[popup itemAtIndex:index] setState:YES];
				 [tf setStringValue:[[path lastPathComponent] stringByDeletingPathExtension]];
//				 [[NSApp delegate] updateAllDLSTracks];
			}
			if (graph) AUGraphStart(graph);
			return YES;
		}
		else {
			[dls loadQTSynth];
		}
	}
	if (graph) AUGraphStart(graph);
	return NO;
}	
/**************************/
- (void)loadSoundFontInModule:(int)whichModule
{
	NSString *fullPath;
	DLSAudioSystem *dls = [self dlsAudioSystemAt:whichModule];
	NSPopUpButton *popup = [audioSystem soundFontPopupAt:whichModule];
	NSTextField *tf = [audioSystem fontDisplayAt:whichModule];
	NSString *title = [popup titleOfSelectedItem];
	ScoreView *score = [[NSApp delegate] scoreView];
	int menuItem;
	activeDLS = whichModule;
	if (graph) AUGraphStop(graph);	
	if (dls) {
		menuItem = [popup indexOfSelectedItem];
		[tf setStringValue:title];
		if (menuItem > 0 && menuItem <= [[audioSystem allSoundFonts] count]) {
			fullPath = [[audioSystem allSoundFonts] objectAtIndex:menuItem-1];
			[fullPath retain];
			if (menuItem == 1) [dls loadQTSynth];
			else [self loadSoundFontAtPath:fullPath inModule:whichModule];
			if (score) [score setSoundFont:fullPath inModule:whichModule];
			[fullPath release];
		}
	}
	if (graph) AUGraphStart(graph);
	[instrumentsTable reloadData];
	[instrumentsTable setNeedsDisplay:YES];
	[self updateInstrument];

}	

/**************************/
- (void)dlsAudioSystemInstrumentChanged:(NSNotification*)notification
{
#ifdef DEBUG_NA
	NSLog(@"dls instrument changed\n");
#endif
}
/**************************/
- (void)stopAudio
{
}	
/**************************/
- (void)startAudio
{
}
/**************************/
- (DLSAudioSystem *)dlsAudioSystem { return dlsAudioSystem0; }
- (DLSAudioSystem *)dlsAudioSystem0 { return dlsAudioSystem0; }
- (DLSAudioSystem *)dlsAudioSystem1 { return dlsAudioSystem1; }
- (DLSAudioSystem *)dlsAudioSystem2 { return dlsAudioSystem2; }
- (DLSAudioSystem *)dlsAudioSystem3 { return dlsAudioSystem3; }
- (DLSAudioSystem *)dlsAudioSystem4 { return dlsAudioSystem4; }
- (DLSAudioSystem *)dlsAudioSystem5 { return dlsAudioSystem5; }
/**************************/

/**************************/
/**************************/
/**** DLS ROUTINES ********/
/**************************/
/**************************/
/**************************/
- (void)updateInstrument
{
    int channel = [[NSApp delegate] whichDLSChannel];
    int instrumentIndex = [instrumentsTable selectedRow];
    MusicDeviceInstrumentID instrumentID;
	DLSAudioSystem *whichSystem = dlsAudioSystem0;
	switch (activeDLS) {
		case 0: whichSystem = dlsAudioSystem0; break;
		case 1: whichSystem = dlsAudioSystem1; break;
		case 2: whichSystem = dlsAudioSystem2; break;
		case 3: whichSystem = dlsAudioSystem3; break;
		case 4: whichSystem = dlsAudioSystem4; break;
		case 5: whichSystem = dlsAudioSystem5; break;
	}
	instrumentID = [whichSystem instrumentIDAtIndex:instrumentIndex];
	[self updateMIDIDetails];
	[whichSystem setInstrument:instrumentID forChannel:channel-1];
}
/**************************/
- (void)instrumentsTableSelectionChanged:(NSNotification*)notification
{
    int channel = [[NSApp delegate] whichDLSChannel];
    int instrumentIndex = [instrumentsTable selectedRow];
    MusicDeviceInstrumentID instrumentID;
	DLSAudioSystem *whichSystem = dlsAudioSystem0;
	switch (activeDLS) {
		case 0: whichSystem = dlsAudioSystem0; break;
		case 1: whichSystem = dlsAudioSystem1; break;
		case 2: whichSystem = dlsAudioSystem2; break;
		case 3: whichSystem = dlsAudioSystem3; break;
		case 4: whichSystem = dlsAudioSystem4; break;
		case 5: whichSystem = dlsAudioSystem5; break;
	}
	instrumentID = [whichSystem instrumentIDAtIndex:instrumentIndex];
	[self updateMIDIDetails];
	[whichSystem setInstrument:instrumentID forChannel:channel-1];
}
/**************************/
- (void)updateMIDIDetails
{
	Controller *controller = [NSApp delegate];
    int instrumentIndex = [instrumentsTable selectedRow];
    MusicDeviceInstrumentID instrumentID;
	MIDIInstrumentKH instrumentKH;
	switch (activeDLS) {
		case 0: 
			instrumentID = [dlsAudioSystem0 instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[controller passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[dlsAudioSystem0 nameOfInstrument:instrumentID]];
			break;
		case 1:
			instrumentID = [dlsAudioSystem1 instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[controller passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[dlsAudioSystem1 nameOfInstrument:instrumentID]];
			break;
		case 2:
			instrumentID = [dlsAudioSystem2 instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[controller passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[dlsAudioSystem2 nameOfInstrument:instrumentID]];
			break;
		case 3:
			instrumentID = [dlsAudioSystem3 instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[controller passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[dlsAudioSystem3 nameOfInstrument:instrumentID]];
			break;
		case 4:
			instrumentID = [dlsAudioSystem4 instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[controller passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[dlsAudioSystem4 nameOfInstrument:instrumentID]];
			break;
		case 5:
			instrumentID = [dlsAudioSystem5 instrumentIDAtIndex:instrumentIndex];
			instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
			[controller passDLSInstrument:instrumentKH.programChange + 1 :instrumentKH.bankData :[dlsAudioSystem5 nameOfInstrument:instrumentID]];
			break;
	}
}
/**************************/
- (int)instrumentNumberAtPatch:(int)pNumber inModule:(int)whichModule
{
    MusicDeviceInstrumentID instrumentID;
	MIDIInstrumentKH instrumentKH;
	if (whichModule > LAST_MODULE) whichModule = 0;
	switch(whichModule) {
		case 0: instrumentID = [dlsAudioSystem0 instrumentIDAtIndex:pNumber-1]; break;
		case 1: instrumentID = [dlsAudioSystem1 instrumentIDAtIndex:pNumber-1]; break;
		case 2: instrumentID = [dlsAudioSystem2 instrumentIDAtIndex:pNumber-1]; break;
		case 3: instrumentID = [dlsAudioSystem3 instrumentIDAtIndex:pNumber-1]; break;
		case 4: instrumentID = [dlsAudioSystem4 instrumentIDAtIndex:pNumber-1]; break;
		case 5: instrumentID = [dlsAudioSystem5 instrumentIDAtIndex:pNumber-1]; break;
		default: instrumentID = [dlsAudioSystem0 instrumentIDAtIndex:pNumber-1]; break;
	}
	instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
    return instrumentKH.programChange + 1;
}
/**************************/
- (int)instrumentBankAtPatch:(int)pNumber inModule:(int)whichModule
{
	MusicDeviceInstrumentID instrumentID;
	MIDIInstrumentKH instrumentKH;
	if (whichModule > LAST_MODULE) whichModule = 0;
	switch(whichModule) {
		case 0: instrumentID = [dlsAudioSystem0 instrumentIDAtIndex:pNumber-1]; break;
		case 1: instrumentID = [dlsAudioSystem1 instrumentIDAtIndex:pNumber-1]; break;
		case 2: instrumentID = [dlsAudioSystem2 instrumentIDAtIndex:pNumber-1]; break;
		case 3: instrumentID = [dlsAudioSystem3 instrumentIDAtIndex:pNumber-1]; break;
		case 4: instrumentID = [dlsAudioSystem4 instrumentIDAtIndex:pNumber-1]; break;
		case 5: instrumentID = [dlsAudioSystem5 instrumentIDAtIndex:pNumber-1]; break;
		default: instrumentID = [dlsAudioSystem0 instrumentIDAtIndex:pNumber-1]; break;
	}
	instrumentKH = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
    return instrumentKH.bankData;
}
/**************************/
- (NSString *)instrumentNameAtPatch:(int)pNumber inModule:(int)whichModule
{
    MusicDeviceInstrumentID instrumentID;
	if (whichModule > LAST_MODULE) whichModule = 0;
	switch(whichModule) {
		case 0: instrumentID = [dlsAudioSystem0 instrumentIDAtIndex:pNumber-1]; 
			return [dlsAudioSystem0 nameOfInstrument:instrumentID];
		case 1: instrumentID = [dlsAudioSystem1 instrumentIDAtIndex:pNumber-1]; 
			return [dlsAudioSystem1 nameOfInstrument:instrumentID];
		case 2: instrumentID = [dlsAudioSystem2 instrumentIDAtIndex:pNumber-1]; 
			return [dlsAudioSystem2 nameOfInstrument:instrumentID];
		case 3: instrumentID = [dlsAudioSystem3 instrumentIDAtIndex:pNumber-1]; 
			return [dlsAudioSystem3 nameOfInstrument:instrumentID];
		case 4: instrumentID = [dlsAudioSystem4 instrumentIDAtIndex:pNumber-1]; 
			return [dlsAudioSystem4 nameOfInstrument:instrumentID];
		case 5: instrumentID = [dlsAudioSystem5 instrumentIDAtIndex:pNumber-1];
			return [dlsAudioSystem0 nameOfInstrument:instrumentID];
	}
	instrumentID = [dlsAudioSystem0 instrumentIDAtIndex:pNumber-1]; 
	return [dlsAudioSystem0 nameOfInstrument:instrumentID];

}
/**************************/
- (NSString *)instrumentNameOnChannel:(int)channel inModule:(int)whichModule
{
	NSString *name;
	if (whichModule > LAST_MODULE) whichModule = 0;
	switch (whichModule) {
		case 0: name = [dlsAudioSystem0 nameOfInstrument:[dlsAudioSystem0 currentInstrumentOnChannel:channel-1]]; break; 
		case 1: name = [dlsAudioSystem1 nameOfInstrument:[dlsAudioSystem1 currentInstrumentOnChannel:channel-1]]; break;
		case 2: name = [dlsAudioSystem2 nameOfInstrument:[dlsAudioSystem2 currentInstrumentOnChannel:channel-1]]; break;
		case 3: name = [dlsAudioSystem3 nameOfInstrument:[dlsAudioSystem3 currentInstrumentOnChannel:channel-1]]; break; 
		case 4: name = [dlsAudioSystem4 nameOfInstrument:[dlsAudioSystem4 currentInstrumentOnChannel:channel-1]]; break; 
		case 5: name = [dlsAudioSystem5 nameOfInstrument:[dlsAudioSystem5 currentInstrumentOnChannel:channel-1]]; break;
		default: name = [dlsAudioSystem0 nameOfInstrument:[dlsAudioSystem0 currentInstrumentOnChannel:channel-1]]; break; 
	}
	return name;
}
/**************************/
- (void)selectInstrumentWithPatchNum:(int)patch :(int)bank onChannel:(int)channel inModule:(int)whichModule
{	
	MusicDeviceInstrumentID instrumentID = patch-1;
	if (bank > 0) instrumentID += (bank << 8);
	if (whichModule > LAST_MODULE) whichModule = 0;	
	[instrumentsTable deselectAll:self];
	switch(whichModule) {
		case 0: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem0]; break;
		case 1: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem1]; break;
		case 2: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem2]; break;
		case 3: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem3]; break;
		case 4: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem4]; break;
		case 5: [[instrumentsTable dataSource] replaceAudioSystem:dlsAudioSystem5]; break;
	}
	[instrumentsTable reloadData];
	switch(whichModule) {
		case 0: [dlsAudioSystem0 setInstrument:instrumentID forChannel:channel-1]; break;
		case 1: [dlsAudioSystem1 setInstrument:instrumentID forChannel:channel-1]; break;
		case 2: [dlsAudioSystem2 setInstrument:instrumentID forChannel:channel-1]; break;
		case 3: [dlsAudioSystem3 setInstrument:instrumentID forChannel:channel-1]; break;
		case 4: [dlsAudioSystem4 setInstrument:instrumentID forChannel:channel-1]; break;
		case 5: [dlsAudioSystem5 setInstrument:instrumentID forChannel:channel-1]; break;
	}
}
/**************************/
- (int)selectedInstrument
{
	return [instrumentsTable selectedRow];
}
/**************************/

/*******************************/
- (void)setSimpleReverbMode:(BOOL)yesOrNo
{
	usesSimpleReverb = yesOrNo;
}
/*******************************/
- (BOOL)getReverbMode
{
	return usesSimpleReverb;
}
/*******************************/
/**************************/
- (IBAction)changeReverbType:(id)sender
{
	int tag = [sender selectedTag];
	[self setReverbType:tag];
}
/**************************/
- (void)passReverbType:(int)rType
{
	[[audioSystem reverbTypeMatrix] selectCellWithTag:rType];
	[self setReverbType:rType];
}
/**************************/
- (void)passReverbMix:(float)rMix
{
	[[audioSystem reverbMixSlider] setFloatValue:rMix];
	[self setReverbMix:rMix];
}
/**************************/
- (IBAction)reverbSliderChanged:(id)sender
{
	float val = [sender floatValue];
	[self setReverbMix:val];
}
/*******************************/
- (AudioUnit)getOutputUnit
{

	AudioUnit outputUnit;
	if (graph) {
		AUGraphGetNodeInfo (graph, outputNode, NULL, NULL, NULL, &outputUnit);
		return outputUnit;
	}
	else return NULL;	
}
/*******************************/
- (void)changeReverbMode:(id)sender
{

	Boolean didUpdateGraph;
	AudioUnit synthUnit;
	UInt32 usesReverb;
	if (graph) {
		AUGraphStop(graph);
		AUGraphUninitialize(graph);
	}
	if ([sender state]) {
		 usesSimpleReverb = YES;
		 AUGraphDisconnectNodeInput(graph, reverbNode, 0);
		 AUGraphDisconnectNodeInput(graph, masterMixerNode, 0);
		 AUGraphConnectNodeInput (graph, mixerNode, 0, masterMixerNode, 0);
		 AUGraphConnectNodeInput (graph, subGraphNode, 0, masterMixerNode, 1);
	}
	else {
		 usesSimpleReverb = NO;
		 AUGraphDisconnectNodeInput(graph, masterMixerNode, 0);
		 AUGraphConnectNodeInput (graph, mixerNode, 0, reverbNode, 0);
		 AUGraphConnectNodeInput (graph, reverbNode, 0, masterMixerNode, 0);
		 AUGraphConnectNodeInput (graph, subGraphNode, 0, masterMixerNode, 1);
	}
	
	AUGraphOpen (graph);
	
	usesReverb = (usesSimpleReverb ? 1 : 0);
	AUGraphGetNodeInfo (graph, synthNode0, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						   0, &usesReverb, sizeof (usesReverb));
	AUGraphGetNodeInfo (graph, synthNode1, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphGetNodeInfo (graph, synthNode2, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphGetNodeInfo (graph, synthNode3, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphGetNodeInfo (graph, synthNode4, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphGetNodeInfo (graph, synthNode5, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphUpdate(graph, &didUpdateGraph);
	if (!usesSimpleReverb) {
		[self setReverbType:[[audioSystem reverbTypeMatrix] selectedTag]];
		[self setReverbMix:[[audioSystem reverbMixSlider] floatValue]];
	}
	if (graph) {
		AUGraphInitialize(graph);
		AUGraphStart(graph);
	}
	
}
/*******************************/
- (void)setReverbMix:(float)value
{
	AudioUnit reverbUnit;
	AUGraphGetNodeInfo (graph, reverbNode, NULL, NULL, NULL, &reverbUnit);
	AudioUnitSetParameter (reverbUnit, 0, kAudioUnitScope_Global, 0, value, 0);
}
/*******************************/
/*******************************/
- (void)setReverbType:(int)revType
{
	UInt32 rev;
    AudioUnit reverbUnit;
	if (revType < NUM_REV_TYPES) {
		rev = reverbArray[revType];
		AUGraphGetNodeInfo (graph, reverbNode, NULL, NULL, NULL, &reverbUnit);
		AudioUnitSetProperty (reverbUnit, kAudioUnitProperty_ReverbRoomType, kAudioUnitScope_Global,
							  0, &rev, sizeof(rev));
	}
}
/**************************/
- (BOOL)dlsAllowsPatchChanges
{
	return [dlsAudioSystem0 allowsPatchChanges];
}
/**************************/
static int lastNoteOn[6];
/**************************/
- (void)playScreenNote:(int)pitch :(int)vel :(int)channel inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = vel;
	lastNoteOn[whichModule] = pitch;
	
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
}
/**************************/
- (void)lastNoteOff:(int)channel inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = lastNoteOn[whichModule];
	message[2] = 0;	
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
}
/**************************/
- (void)turnChannelNoteOn:(int)pitch :(int)vel :(int)channel inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = vel;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
}
/**************************/
- (void)turnChannelNoteOff:(int)pitch:(int)channel inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = 0;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
}
/**************************/
- (void)turnChannelNoteOnFrac:(int)pitch :(int)vel :(int)channel :(float)fraction inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = vel;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 startNote:message ofSize:3 withFraction:fraction]; break;
		case 1: [dlsAudioSystem1 startNote:message ofSize:3 withFraction:fraction]; break;
		case 2: [dlsAudioSystem2 startNote:message ofSize:3 withFraction:fraction]; break;
		case 3: [dlsAudioSystem3 startNote:message ofSize:3 withFraction:fraction]; break;
		case 4: [dlsAudioSystem4 startNote:message ofSize:3 withFraction:fraction]; break;
		case 5: [dlsAudioSystem5 startNote:message ofSize:3 withFraction:fraction]; break;
	}
}
/**************************/
- (void)turnChannelNoteOffFrac:(int)pitch :(int)channel :(float)fraction inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = 0;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 stopNote:message ofSize:3 withFraction:fraction]; break;
		case 1: [dlsAudioSystem1 stopNote:message ofSize:3 withFraction:fraction]; break;
		case 2: [dlsAudioSystem2 stopNote:message ofSize:3 withFraction:fraction]; break;
		case 3: [dlsAudioSystem3 stopNote:message ofSize:3 withFraction:fraction]; break;
		case 4: [dlsAudioSystem4 stopNote:message ofSize:3 withFraction:fraction]; break;
		case 5: [dlsAudioSystem5 stopNote:message ofSize:3 withFraction:fraction]; break;
	}
}
/**************************/
- (void)allNotesOff
{
	Byte message[2];
	message[0] = MIDI_ALLNOTESOFF;
	message[1] = 0;
	if (dlsAudioSystem0) [dlsAudioSystem0 handleMIDIMessage:message ofSize:2];	
	if (dlsAudioSystem1) [dlsAudioSystem1 handleMIDIMessage:message ofSize:2];	
	if (dlsAudioSystem2) [dlsAudioSystem2 handleMIDIMessage:message ofSize:2];	
	if (dlsAudioSystem3) [dlsAudioSystem3 handleMIDIMessage:message ofSize:2];	
	if (dlsAudioSystem4) [dlsAudioSystem4 handleMIDIMessage:message ofSize:2];	
	if (dlsAudioSystem5) [dlsAudioSystem5 handleMIDIMessage:message ofSize:2];	
}

/**************************/
static int lastChannel = 1;
static int lastModule = 0;
- (void)playNote:(int)keyNum :(int)vel :(int)channel for:(float)dur inModule:(int)whichModule
{
	NSNumber *aNum = [[NSNumber numberWithInt:keyNum] retain];
	NSTimer *timer;
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	lastChannel = channel;
	lastModule = whichModule;
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = keyNum;
	message[2] = DEFAULT_DLS_VEL;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
	timer = [NSTimer scheduledTimerWithTimeInterval:(NSTimeInterval)dur target:self 
			selector:@selector(donePlayNoteFor:) userInfo:aNum repeats:NO];	
}
/**************************/
- (void)donePlayNoteFor:(NSTimer *)timer
{
	NSNumber *aNumber = [timer userInfo];
	Byte message[3];
	message[0] = MIDI_NOTEON | (lastChannel-1);
	message[1] = [aNumber intValue];
	message[2] = 0;
	switch (lastModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
	[aNumber release];
}
/**************************/
- (void)changePatch:(int)patch :(int)channel inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_PROGRAM + (channel-1);
	message[1] = patch-1;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:2]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:2]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:2]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:2]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:2]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:2]; break;
	}
}
/*******************************/
- (void)changeBank:(int)bank forChannel:(int)channel inModule:(int)whichModule
{
	Byte message1[3];
	Byte message2[3];
	if ([self dlsAllowsPatchChanges]) {
		message1[0] = MIDI_CONTROL + (channel-1);
		message1[1] = 0x00;
		message1[2] = 0;
		message2[0] = MIDI_CONTROL + (channel-1);
		message2[1] = 0x20;
		message2[2] = bank;
		switch(whichModule) {
			case 0: 
				[dlsAudioSystem0 handleMIDIMessage:message1 ofSize:3];
				[dlsAudioSystem0 handleMIDIMessage:message2 ofSize:3]; 
				break;
			case 1: 
				[dlsAudioSystem1 handleMIDIMessage:message1 ofSize:3];
				[dlsAudioSystem1 handleMIDIMessage:message2 ofSize:3]; 
				break;
			case 2: 
				[dlsAudioSystem2 handleMIDIMessage:message1 ofSize:3];
				[dlsAudioSystem2 handleMIDIMessage:message2 ofSize:3]; 
				break;
			case 3: 
				[dlsAudioSystem3 handleMIDIMessage:message1 ofSize:3];
				[dlsAudioSystem3 handleMIDIMessage:message2 ofSize:3]; 
				break;
			case 4: 
				[dlsAudioSystem4 handleMIDIMessage:message1 ofSize:3];
				[dlsAudioSystem4 handleMIDIMessage:message2 ofSize:3]; 
				break;
			case 5: 
				[dlsAudioSystem5 handleMIDIMessage:message1 ofSize:3];
				[dlsAudioSystem5 handleMIDIMessage:message2 ofSize:3]; 
				break;
		}
	}
}
/**************************/
- (void)changePanLocation:(int)bearing :(int)channel inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_CONTROL + (channel-1);
	message[1] = PAN_CODE;
	message[2] = bearing;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
}

/*******************************/
- (void)changePitchBend:(int)value :(int)channel inModule:(int)whichModule
{
	//	UInt32 pitchChange = kAUGroupParameterID_PitchBend + (channel-1);

	switch(whichModule) {
		case 0: [dlsAudioSystem0 pitchBend:value :channel]; break;
		case 1: [dlsAudioSystem1 pitchBend:value :channel]; break;
		case 2: [dlsAudioSystem2 pitchBend:value :channel]; break;
		case 3: [dlsAudioSystem3 pitchBend:value :channel]; break;
		case 4: [dlsAudioSystem4 pitchBend:value :channel]; break;
		case 5: [dlsAudioSystem5 pitchBend:value :channel]; break;
	}
}
/**************************/
- (void)changeController:(int)whichController :(int)value :(int)channel inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_CONTROL + (channel-1);
	message[1] = whichController;
	message[2] = value;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
}
/**************************/
- (void)changeVolume:(int)volume :(int)channel inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_CONTROL + (channel-1);
	message[1] = VOLUME_CONTROL;
	message[2] = volume;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
}
/**************************/
- (void)changePedal:(int)value :(int)channel inModule:(int)whichModule
{
	Byte message[3];
	if (whichModule > LAST_MODULE) whichModule = 0;
	message[0] = MIDI_CONTROL + (channel-1);
	message[1] = SUSTAIN_PEDAL;
	message[2] = value;
	switch(whichModule) {
		case 0: [dlsAudioSystem0 handleMIDIMessage:message ofSize:3]; break;
		case 1: [dlsAudioSystem1 handleMIDIMessage:message ofSize:3]; break;
		case 2: [dlsAudioSystem2 handleMIDIMessage:message ofSize:3]; break;
		case 3: [dlsAudioSystem3 handleMIDIMessage:message ofSize:3]; break;
		case 4: [dlsAudioSystem4 handleMIDIMessage:message ofSize:3]; break;
		case 5: [dlsAudioSystem5 handleMIDIMessage:message ofSize:3]; break;
	}
}
/**************************/
- (void)playPercussion:(int)pitch :(int)kit :(int)onChannel inModule:(int)whichModule;
{
#ifdef DEBUG_NA
	NSLog(@"DLS playPercussion %d - Not implemented...\n", pitch);
#endif
}
/*********************************************************************/
/*********************************************************************/
- (AudioSystem *)audioSystem { return audioSystem; }
/*********************************************************************/
/*********************************************************************/
- (void)buildMasterGraph
{
	UInt32 data = 1;
	AudioUnit synthUnit;
    UInt32	usesReverb, reverbType;
	int	rType, rMix;
	usesSimpleReverb = ![PREFERENCES externalReverb];
	rType = [PREFERENCES getReverbType];
	rMix = [PREFERENCES getReverbMix];
	ComponentDescription	description;

	reverbType = reverbArray[rType];
	[[audioSystem reverbEngaged] setState:usesSimpleReverb];
	[[audioSystem reverbTypeMatrix] selectCellWithTag:rType];
	[[audioSystem reverbMixSlider] setIntValue:rMix];

	description.componentManufacturer = kAudioUnitManufacturer_Apple;
	description.componentFlags			= 0;
    description.componentFlagsMask		= 0;
	
    NewAUGraph (&graph);

    description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphNewNode (graph, &description, 0, NULL, &synthNode0);	
	
    description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphNewNode (graph, &description, 0, NULL, &synthNode1);	

	description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphNewNode (graph, &description, 0, NULL, &synthNode2);	
	
 	description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphNewNode (graph, &description, 0, NULL, &synthNode3);	
	
 	description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphNewNode (graph, &description, 0, NULL, &synthNode4);	
	
	description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphNewNode (graph, &description, 0, NULL, &synthNode5);	
	
	description.componentType = kAudioUnitType_Mixer;
	description.componentSubType = kAudioUnitSubType_StereoMixer;  
	AUGraphNewNode (graph, &description, 0, NULL, &mixerNode);	
	
	description.componentType			= kAudioUnitType_Effect;
    description.componentSubType		= kAudioUnitSubType_MatrixReverb;
	AUGraphNewNode (graph, &description, 0, NULL, &reverbNode);
	
	description.componentType = kAudioUnitType_Output;
	description.componentSubType = kAudioUnitSubType_DefaultOutput;  
	AUGraphNewNode (graph, &description, 0, NULL, &outputNode);
	
	description.componentType = kAudioUnitType_Mixer;
	description.componentSubType = kAudioUnitSubType_StereoMixer;  
	AUGraphNewNode (graph, &description, 0, NULL, &masterMixerNode);	
	

	AUGraphOpen(graph);
	subGraphNode = [audioSystem setupAudioInMainGraph:graph];
	
	// we could have multiple subGraphs here...

    usesReverb = (usesSimpleReverb ? 1 : 0);
	AUGraphGetNodeInfo (graph, synthNode0, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
		0, &usesReverb, sizeof (usesReverb));
	AUGraphGetNodeInfo (graph, synthNode1, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));	
  	AUGraphGetNodeInfo (graph, synthNode2, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
 	AUGraphGetNodeInfo (graph, synthNode3, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
 	AUGraphGetNodeInfo (graph, synthNode4, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphGetNodeInfo (graph, synthNode5, NULL, NULL, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	
	AUGraphConnectNodeInput (graph, synthNode0, 0, mixerNode, 0);
	AUGraphConnectNodeInput (graph, synthNode1, 0, mixerNode, 1);
	AUGraphConnectNodeInput (graph, synthNode2, 0, mixerNode, 2);
	AUGraphConnectNodeInput (graph, synthNode3, 0, mixerNode, 3);
	AUGraphConnectNodeInput (graph, synthNode4, 0, mixerNode, 4);
	AUGraphConnectNodeInput (graph, synthNode5, 0, mixerNode, 5);
	
	if (usesSimpleReverb) {
		AUGraphConnectNodeInput (graph, mixerNode, 0, masterMixerNode, 0);
	}
	else {
		AUGraphConnectNodeInput (graph, mixerNode, 0, reverbNode, 0);
		AUGraphConnectNodeInput (graph, reverbNode, 0, masterMixerNode, 0);
	}
	
	AUGraphConnectNodeInput(graph, subGraphNode, 0, masterMixerNode, 1);
	AUGraphConnectNodeInput(graph, masterMixerNode, 0, outputNode, 0);
	
	AUGraphInitialize (graph);
	AUGraphGetNodeInfo (graph, masterMixerNode, NULL, NULL, NULL, &masterMixerUnit);
	AudioUnitSetProperty(masterMixerUnit,kAudioUnitProperty_MeteringMode,kAudioUnitScope_Global, 0, &data, sizeof(UInt32) );	

    AUGraphStart (graph);

	[self setReverbType:rType];
	[self setReverbMix:(float)rMix];
#ifdef DEBUG_NA
	UInt32 unum;
	AUGraphGetNodeCount(graph, &unum);
	NSLog(@"DLSInstrument started.. with %d units\n", unum);
#endif
}
/*********************************************************************/
- (AudioUnit)getMasterMixer
{
	if (!graph) return NULL;
	else return masterMixerUnit;
}
/*********************************************************************/
- (void)disconnectMixerChannel:(UInt32)mixerChannel
{
	if (graph && masterMixerNode) {
		AUGraphDisconnectNodeInput(graph, masterMixerNode, mixerChannel);
		AUGraphUpdate(graph, NULL);
	}
}
/*********************************************************************/
- (void)disconnectNode:(AUNode)node onMixerChannel:(UInt32)mixerChannel
{
	if (graph && masterMixerNode) {
		AUGraphDisconnectNodeInput(graph, masterMixerNode, mixerChannel);
		AUGraphUpdate(graph, NULL);

//		AUGraphRemoveNode(graph, node);
// we should really remove the node no longer used, but it crashes
// when we do...

	}
}
/*********************************************************************/
#define FIRST_FILE_CHANNNEL 2
- (void)clearAllMixerConnections
{
	AudioUnitNodeConnection aConnection;
	UInt32 numConnections;
	int i;
	OSStatus err = AUGraphCountNodeConnections(graph, masterMixerNode, &numConnections);
	AudioUnitNodeConnection *mixerConnections = calloc(numConnections, sizeof(AudioUnitNodeConnection));
	err = AUGraphGetNodeConnections(graph, masterMixerNode, mixerConnections, &numConnections);
	for (i = 0; i < numConnections; ++i) {
		aConnection = mixerConnections[i];
		if (aConnection.destInputNumber >= FIRST_FILE_CHANNNEL) {
			AUGraphDisconnectNodeInput(graph, masterMixerNode, aConnection.destInputNumber);
		}		
	}
	AUGraphUpdate(graph, NULL);
	free(mixerConnections);
}
/*********************************************************************/
- (void)connectSubGraph:(AUNode)sg :(int)whichBus
{
	if (graph && sg) {
		AUGraphConnectNodeInput (graph, sg, 0, masterMixerNode, whichBus);
		AUGraphUpdate(graph, NULL);
	}
}
//*********************************************************************/
- (AUGraph)getGraph { return graph; }
/*********************************************************************/
- (float)getVolumeOnMixerChannel:(int)mixerChannel
{
	Float32 vol = 1.0;
	if (graph && masterMixerUnit) AudioUnitGetParameter(masterMixerUnit, kStereoMixerParam_Volume, kAudioUnitScope_Input, mixerChannel, &vol);
	return vol;
}
/*********************************************************************/
- (void)setVolume:(float)vol onMixerChannel:(int)mixerChannel
{
	if (graph && masterMixerUnit) AudioUnitSetParameter(masterMixerUnit, kStereoMixerParam_Volume, kAudioUnitScope_Input, mixerChannel, vol, 0);
}	
/*********************************************************************/
@end