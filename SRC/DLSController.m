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


#import "midi_spec.h"
#import "NWAll.h"
#import "localStrings.h"
#import "DLSController.h"
#import "DLSAudioSystem.h"
#import "Controller.h"
#include <AudioUnit/AudioUnit.h>
#include <AudioToolbox/AudioToolbox.h>


#define NUM_REV_TYPES 6
UInt32 reverbArray[NUM_REV_TYPES] = {kReverbRoomType_SmallRoom, kReverbRoomType_MediumRoom, kReverbRoomType_LargeRoom, 
kReverbRoomType_MediumHall, kReverbRoomType_LargeHall, kReverbRoomType_Plate };


#define NUM_DLS_MODULES 6
#define LAST_MODULE 5
#define QUICKTIME_INSTRUMENT @"Quicktime Music Synthesizer"
#define BANK_PATH @"/Audio/Sounds/Banks"
#define NAPROGM @"NAProGM"
#define NAPROPERCUSSION @"NAPercussion"

/**************************/
/**************************/
@implementation DLSController
/**************************/


//#define DEBUG_NA 1
/**************************/
- (void)awakeFromNib
{
	int i;
	DLSAudioSystem *dls;
#ifdef DEBUG_NA
    NSLog(@"DLSController:awakeFromNib");
#endif
//	InstrumentsDataSource* instrumentsDataSource;
 	if (dlsAudioSystem0 == nil) {
		dlsAudioSystem0 = [[DLSAudioSystem alloc] init];
		dlsAudioSystem1 = [[DLSAudioSystem alloc] init];
		dlsAudioSystem2 = [[DLSAudioSystem alloc] init];
		dlsAudioSystem3 = [[DLSAudioSystem alloc] init];
		dlsAudioSystem4 = [[DLSAudioSystem alloc] init];
		dlsAudioSystem5 = [[DLSAudioSystem alloc] init]; 

		[self buildMasterGraph];
#ifdef DEBUG_NA
    NSLog(@"DLSController:passingSynthNodes");
#endif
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

		[self buildSoundFonts];
		[audioUnitPanel setFrameAutosaveName:@"AudioUnitPanel"];
		[audioUnitPanel setFloatingPanel:YES];
		[audioUnitPanel setDelegate:CONTROLLER];
		NSPoint p = {20.0, 1000.0};
		[[auScrollView documentView] scrollPoint:p];
		[self getOutputDevices];
	}
/*
	if (instrumentsTable) {
 		instrumentsDataSource = [[InstrumentsDataSource alloc] initWithAudioSystem:dlsAudioSystem0];
		[instrumentsTable setDataSource:instrumentsDataSource];
	
		[[NSNotificationCenter defaultCenter]
		addObserver:self selector:@selector(instrumentsTableSelectionChanged:)
		name:@"NSTableViewSelectionDidChangeNotification" object:instrumentsTable];
	}
*/
}
// the configuration is calculated by 0 1 2 3 for each audio unit using 2 bits..
/**************************/
- (void)loadAUConfiguration
{
	int temp = 0;
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
	int config = [[defaults objectForKey:@"AUConfiguration"] intValue];
	if (config > 4095) config = 0;
	if (config >= 1024) {
		temp = (config / 1024);
		if (audioSystem5) [audioSystem5 setConfig:temp];
		config -= (temp * 1024);
	}
	if (config >= 256) {
		temp = (config / 256);
		if (audioSystem4) [audioSystem4 setConfig:temp];
		config -= (temp * 256);
	}
	if (config >= 64) {
		temp = (config / 64);
		if (audioSystem3) [audioSystem3 setConfig:temp];
		config -= (temp * 64);
	}
	if (config >= 16) {
		temp = (config / 16);
		if (audioSystem2) [audioSystem2 setConfig:temp];
		config -= (temp * 16);
	}
	if (config >= 4) {
		temp = (config / 4);
		if (audioSystem1) [audioSystem1 setConfig:temp];
		config -= (temp * 4);
	}
	if (config > 0) {
		temp = config;
		if (audioSystem) [audioSystem setConfig:temp];
	}
}
/**************************/
- (void)calcAUConfiguration
{
	int configuration = 0;
	if (audioSystem) configuration += [audioSystem getConfig];
	if (audioSystem1) configuration += [audioSystem1 getConfig] * 4;
	if (audioSystem2) configuration += [audioSystem2 getConfig] * 16;
	if (audioSystem3) configuration += [audioSystem3 getConfig] * 64;
	if (audioSystem4) configuration += [audioSystem4 getConfig] * 256;
	if (audioSystem5) configuration += [audioSystem5 getConfig] * 1024;
	[[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithInt:configuration] forKey:@"AUConfiguration"];
}
/**************************/
- (void)switchDisplayToModule:(int)whichModule
{
	NSLog(@"deprectated switchDisplayToModule");
/*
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
*/
}
/******************************/
- (void)loadAllInstruments
{
	NSLog(@"loadAllInstruments");	
	
}
/******************************/
- (IBAction)resetAudioUnits:(id)sender;
{
	if (audioSystem) [audioSystem resetThisAudioUnit];
	if (audioSystem1) [audioSystem1 resetThisAudioUnit];
	if (audioSystem2) [audioSystem2 resetThisAudioUnit];
	if (audioSystem3) [audioSystem3 resetThisAudioUnit];
	if (audioSystem4) [audioSystem4 resetThisAudioUnit];
	if (audioSystem5) [audioSystem5 resetThisAudioUnit];
}
/******************************/
/*

 int channel = [CONTROLLER whichDLSChannel];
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
    int fontItem;
    NSInteger index;
	NSPopUpButton *popup;
	DLSAudioSystem *dls;
	int saveActive = activeDLS;
	while ((path = [enum1 nextObject]) && module < 6) {
		popup = [self soundFontPopupAt:module];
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
	NSLog(@"deprectated updateInstrumentDisplay");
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
    int fontItem;
    NSInteger index;
	NSPopUpButton *popup;
	DLSAudioSystem *dls;
	while ((path = [enum1 nextObject]) && module < 6) {
		popup = [self soundFontPopupAt:module];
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
//- (void)setAudioSystem:(AudioSystem *)as 
//{ 
//	int rType, rMix;
//	rType = [PREFERENCES getReverbType];
//	rMix = [PREFERENCES getReverbMix];
//	usesSimpleReverb = ![PREFERENCES externalReverb];
//	[reverbEngaged setState:usesSimpleReverb];
//	[reverbTypeMatrix selectCellWithTag:rType];
//	[reverbMixSlider setIntValue:rMix];	
//	audioSystem = as; 
//}
/***************************************/
/***************************************/
/*************  NEW  *******************/
/***************************************/
/***************************************/
/***************************************/
- (void)engageReverb:(id)sender
{
	BOOL newState = [(NSButton *)sender state];
	if ([CONTROLLER playingScore] == nil) {
		[self changeReverbMode:newState];
	}
	else [sender setState:!newState];
}
/**************************/
- (NSMatrix *)reverbTypeMatrix { return reverbTypeMatrix; }
- (NSSlider *)reverbMixSlider { return reverbMixSlider; }
- (NSButton *)reverbEngaged { return reverbEngaged; }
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
- (IBAction)changeReverbType:(id)sender
{
	int tag = (int)[(NSButton *)sender selectedTag];
	[self setReverbType:tag];
}
/**************************/
- (void)passReverbType:(int)rType
{
	[reverbTypeMatrix selectCellWithTag:rType];
	[self setReverbType:rType];
}
/**************************/
- (void)passReverbMix:(float)rMix
{
	[reverbMixSlider setFloatValue:rMix];
	[self setReverbMix:rMix];
}
/**************************/
- (int)getSelectedReverbMix
{
	return [reverbMixSlider intValue];
}
/**************************/
- (int)getSelectedReverbType
{
	return (int)[(NSCell *)[(NSMatrix *)reverbTypeMatrix selectedCell] tag];
}
/**************************/
- (IBAction)reverbSliderChanged:(id)sender
{
	float val = [sender floatValue];
	[self setReverbMix:val];
}
/**************************/
- (IBAction)soundFontSelected:(id)sender
{
	int tag = (int)[(NSButton *)sender tag];
	[self loadSoundFontInModule:tag];
}
/******************************/
- (IBAction)loadDLSOrchestra:(id)sender
{
    NSArray *orchTypes = [[NSArray alloc] initWithObjects:@"norc", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:[[[PREFERENCES directoryOutlet] stringValue] stringByStandardizingPath]]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:orchTypes];
    if ([openReq runModal]) {
		[self readOrchestra:[[[openReq URLs] objectAtIndex:0] path]];
	}
}
/****************************************/
- (void)readOrchestra:(NSString *)path
{
 	DLSOrchStruct orch;
    BOOL success = NO;
    NSUnarchiver *ts = NULL;
    NSData *dataStream;
	dataStream = [[NSData alloc] initWithContentsOfFile:path];	
	if (dataStream) {
		ts = [[NSUnarchiver alloc] initForReadingWithData:dataStream];
		if (ts) {
			[ts decodeValueOfObjCType:"i" at:&orch.version];
			if (orch.version == DLS_FILE_VERSION_1) {
			}
			[ts decodeValueOfObjCType:"i" at:&orch.numModules];
			orch.orchArray = [ts decodeObject];
			success = YES;
			[self loadDLSUsing:orch];
		}
	}
	if (!success) {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Alert"];
        [alert setInformativeText:CANTOPENFILE_STRING];
        [alert addButtonWithTitle:OK_STRING];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertFirstButtonReturn) {}
	}
}	
/******************************/
- (IBAction)saveDLSOrchestra:(id)sender
{	
	int fontItem;
	DLSOrchStruct orch;
	orch.orchArray = [[NSMutableArray alloc] initWithCapacity:DLS_DEFAULT_MODULES];
	orch.version = DLS_FILE_VERSION_1;
	orch.numModules = DLS_DEFAULT_MODULES;
	fontItem = [self getFontItemForMenu:0];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup0 itemTitleAtIndex:fontItem]]];
	fontItem = [self getFontItemForMenu:1];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup1 itemTitleAtIndex:fontItem]]];
	fontItem = [self getFontItemForMenu:2];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup2 itemTitleAtIndex:fontItem]]];
	fontItem = [self getFontItemForMenu:3];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup3 itemTitleAtIndex:fontItem]]];
	fontItem = [self getFontItemForMenu:4];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup4 itemTitleAtIndex:fontItem]]];
	fontItem = [self getFontItemForMenu:5];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup5 itemTitleAtIndex:fontItem]]];
	[self saveOrchestraUsing:orch];
}
/******************************/
- (void)saveOrchestraUsing:(DLSOrchStruct)orch
{
	NSArchiver *ts = NULL;
	NSMutableData *data = [[NSMutableData alloc] initWithCapacity:1024];
    NSArray *orchTypes = [[NSArray alloc] initWithObjects:@"norc", nil];
	NSString *fileName;
	
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setDirectoryURL:[NSURL fileURLWithPath:[[[PREFERENCES directoryOutlet] stringValue] stringByStandardizingPath]]];
	[saveReq setTitle:@"NoteAbility Save DLS Orchestra"];
    [saveReq setAllowedFileTypes:orchTypes];
	[saveReq setAccessoryView:nil];
	if ([saveReq runModal]) {
		fileName = [[saveReq URL] path];
		ts = [[NSArchiver alloc] initForWritingWithMutableData:data];
		if (ts) {
			[ts encodeValueOfObjCType:"i" at:&orch.version];
			[ts encodeValueOfObjCType:"i" at:&orch.numModules];
			[ts encodeObject:orch.orchArray];
			[data writeToFile:fileName atomically:YES];
		}
	}
}
/******************************/
/**************************/
- (IBAction)updateAllTracks:(id)sender
{
	[CONTROLLER updateDLSAndAUTracks];
}
/*******************************/
- (IBAction)showAudioUnitPanel:(id)sender
{
	if ([audioUnitPanel isVisible]) [audioUnitPanel orderOut:self];
	else [audioUnitPanel orderFront:sender];
}
/*******************************/
- (NSPanel *)audioUnitPanel { return audioUnitPanel; }
/******************************/
- (void)buildSoundFonts
{
	[self loadAllFonts];
	[self buildFontListOn:soundFontPopup0 tag:0];
	[self buildFontListOn:soundFontPopup1 tag:1];
	[self buildFontListOn:soundFontPopup2 tag:2];
	[self buildFontListOn:soundFontPopup3 tag:3];
	[self buildFontListOn:soundFontPopup4 tag:4];
	[self buildFontListOn:soundFontPopup5 tag:5];	
}
/******************************/
- (void)loadAllFonts
{
	NSFileManager *mgr = [NSFileManager defaultManager];
	NSArray *libraryPaths = NSSearchPathForDirectoriesInDomains(NSLibraryDirectory, NSUserDomainMask | NSLocalDomainMask, YES);
	NSEnumerator *pathEnum = [libraryPaths objectEnumerator];
	id iterator;
	allSoundFonts = [NSMutableArray arrayWithCapacity:8];
	[allSoundFonts addObject:[NSString stringWithFormat:QUICKTIME_INSTRUMENT]];
	while (iterator = [pathEnum nextObject])
	{
		NSString *searchPath = [iterator stringByAppendingFormat:BANK_PATH];
		NSDirectoryEnumerator *dirEnum = [mgr enumeratorAtPath:searchPath];
		id file;
		while (file = [dirEnum nextObject])
		{
			if ([[file pathExtension] isEqualToString:@"sf2"] || [[file pathExtension] isEqualToString:@"SF2"])
			{
				[allSoundFonts addObject:[NSString stringWithFormat:@"%@/%@", searchPath, file]];	
			}
		}
	}
}
/******************************/
- (NSMutableArray *)allSoundFonts { return allSoundFonts; }
/******************************/
- (void)buildFontListOn:(NSPopUpButton *)sfPopup tag:(int)whichTag
{
	NSEnumerator *enum1= [allSoundFonts objectEnumerator];
	id iterator;
	NSString *title;
	[sfPopup removeAllItems];
	SEL action = [sfPopup action];
	NSMenu *menu = [sfPopup menu];
	NSMenuItem *newItem;
	while (iterator = [enum1 nextObject]) {
		title = [[iterator lastPathComponent] stringByDeletingPathExtension];
		newItem = [menu addItemWithTitle:title action:action keyEquivalent:@""];
		[newItem setTarget:self];			
		[newItem setTag:whichTag];				
	}
	[sfPopup insertItemWithTitle:@"Choose SoundFont" atIndex:0];
    
    if (whichTag == 1 || whichTag == 4) {
        [sfPopup selectItemWithTitle:QUICKTIME_INSTRUMENT];
        [[sfPopup selectedItem] setState:YES];
    }
    else if (whichTag == 0 || whichTag == 3) {
        [sfPopup selectItemWithTitle:NAPROGM];
        [[sfPopup selectedItem] setState:YES];
    }
    else if (whichTag == 2 || whichTag == 5) {
        [sfPopup selectItemWithTitle:NAPROPERCUSSION];
        [[sfPopup selectedItem] setState:YES];
        
    }

//	[[sfPopup itemAtIndex:currentSoundFontItem] setState:YES];
//	[[sfPopup itemAtIndex:1] setState:YES];
	
}
/**************************/
- (NSPopUpButton *)soundFontPopupAt:(int)whichModule
{
	switch (whichModule) {
		case 0: return soundFontPopup0;
		case 1: return soundFontPopup1;
		case 2: return soundFontPopup2;
		case 3: return soundFontPopup3;
		case 4: return soundFontPopup4;
		case 5: return soundFontPopup5;
		default: return soundFontPopup0;
	}
}
/**************************/
- (NSTextField *)fontDisplayAt:(int)whichModule
{
	switch (whichModule) {
		case 0: return soundFontName0;
		case 1: return soundFontName1;
		case 2: return soundFontName2;
		case 3: return soundFontName3;
		case 4: return soundFontName4;
		case 5: return soundFontName5;
		default: return soundFontName0;
	}
}
/**************************/





/**************************/
/**************************/
/**************************/
/**************************/
/**************************/
- (id)init
{
	self = [super init];
    if (self) {
        activeDLS = 0;
        usesSimpleReverb = YES;
        [[NSBundle mainBundle] loadNibNamed:@"AUMain" owner:self topLevelObjects:nil];
    }
	return self;
}
/**************************/
- (void)dealloc
{
	[self calcAUConfiguration];
	if (graph){
		AUGraphStop(graph);
		AUGraphUninitialize(graph);
		AUGraphClose(graph);
		DisposeAUGraph(graph);
		graph = 0;
	}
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
	NSPopUpButton *popup = [self soundFontPopupAt:whichModule];
	NSTextField *tf = [self fontDisplayAt:whichModule];
	ScoreView *score = SCORE;
	NSInteger menuItem;
	activeDLS = whichModule;
	[popup selectItemWithTitle:title];
	menuItem = (int)[popup indexOfSelectedItem];
	if (graph) AUGraphStop(graph);	
	if (dls) {
		menuItem = [popup indexOfSelectedItem];
		[tf setStringValue:title];
		if (menuItem > 0 && menuItem <= [allSoundFonts count]) {
			fullPath = [allSoundFonts objectAtIndex:menuItem-1];
			if (menuItem == 1) [dls loadQTSynth];
			else [self loadSoundFontAtPath:fullPath inModule:whichModule];
			if (score) [score setSoundFont:fullPath inModule:whichModule];
		}
	}
	if (graph) AUGraphStart(graph);
	[CONTROLLER reloadAllInstrumentTables];
}
/**************************/
- (BOOL)loadSoundFontAtPath:(NSString *)path inModule:(int)whichModule
{
	NSInteger index;
	NSPopUpButton *popup = [self soundFontPopupAt:whichModule];
	DLSAudioSystem *dls = [self dlsAudioSystemAt:whichModule];
	NSTextField *tf = [self fontDisplayAt:whichModule];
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
				 [dls setCurrentSoundFontItem:(int)index];
				 [[popup itemAtIndex:index] setState:YES];
				 [tf setStringValue:[[path lastPathComponent] stringByDeletingPathExtension]];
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
	NSPopUpButton *popup = [self soundFontPopupAt:whichModule];
	NSTextField *tf = [self fontDisplayAt:whichModule];
	NSString *title = [popup titleOfSelectedItem];
	ScoreView *score = SCORE;
	NSInteger menuItem;
	activeDLS = whichModule;
	if (graph) AUGraphStop(graph);	
	if (dls) {
		menuItem = [popup indexOfSelectedItem];
		[tf setStringValue:title];
		if (menuItem > 0 && menuItem <= [allSoundFonts count]) {
			fullPath = [allSoundFonts objectAtIndex:menuItem-1];
			if (menuItem == 1) [dls loadQTSynth];
			else [self loadSoundFontAtPath:fullPath inModule:whichModule];
			if (score) [score setSoundFont:fullPath inModule:whichModule];
		}
	}
	if (graph) AUGraphStart(graph);
	
	[CONTROLLER reloadAllInstrumentTables];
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
- (int)activeDLS { return activeDLS; }
- (void)setActiveDLS:(int)val { activeDLS = val; }
/**************************/
- (void)updateInstrument
{
	NSLog(@"deprectated updateInstrument");

/*
    int channel = [CONTROLLER whichDLSChannel];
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
*/
}
/**************************/
- (void)instrumentsTableSelectionChanged:(NSNotification*)notification
{
	NSLog(@"deprectated instrumentsTableSelectionChanged");
/*
    int channel = [CONTROLLER whichDLSChannel];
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
*/
}
/**************************/
- (void)updateMIDIDetails
{
	NSLog(@"deprectated updateMIDIDetails");

/*
	Controller *controller = CONTROLLER;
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
*/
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
	if (name == nil || [name length] == 0) return @"No Instrument";
	else return name;
}
/**************************/
- (void)selectInstrumentWithPatchNum:(int)patch :(int)bank onChannel:(int)channel inModule:(int)whichModule
{	
	NSLog(@"deprectated selectInstrumentWithPatchNum");
/*
	MusicDeviceInstrumentID instrumentID = patch-1;
	int count;
	switch (whichModule) {
		case 0:  count = [dlsAudioSystem0 instrumentCount]; break;
		case 1:  count = [dlsAudioSystem1 instrumentCount]; break;
		case 2:  count = [dlsAudioSystem2 instrumentCount]; break;
		case 3:  count = [dlsAudioSystem3 instrumentCount]; break;
		case 4:  count = [dlsAudioSystem4 instrumentCount]; break;
		case 5:  count = [dlsAudioSystem5 instrumentCount]; break;
		default: count = [dlsAudioSystem0 instrumentCount];
	}
	if (patch > count) instrumentID = 0;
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
*/
}
/**************************/
- (int)selectedInstrument
{
	NSLog(@"deprectated selectedInstrument");
	return 0;
//	return [instrumentsTable selectedRow];
}
/**************************/

/*******************************/
- (AudioUnit)getOutputUnit
{

	AudioUnit outputUnit;
	if (graph) {
		AUGraphNodeInfo (graph, outputNode, NULL, &outputUnit);
		return outputUnit;
	}
	else return NULL;	
}
/*******************************/
- (void)changeReverbMode:(BOOL)onOrOff
{

	Boolean didUpdateGraph;
	AudioUnit synthUnit;
	UInt32 usesReverb;
	if (graph) {
		AUGraphStop(graph);
		AUGraphUninitialize(graph);
	}
	if (onOrOff) {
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
	AUGraphNodeInfo (graph, synthNode0, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						   0, &usesReverb, sizeof (usesReverb));
	AUGraphNodeInfo (graph, synthNode1, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphNodeInfo (graph, synthNode2, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphNodeInfo (graph, synthNode3, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphNodeInfo (graph, synthNode4, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphNodeInfo (graph, synthNode5, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphUpdate(graph, &didUpdateGraph);
	if (!usesSimpleReverb) {
		[self setReverbType:(int)[reverbTypeMatrix selectedTag]];
		[self setReverbMix:[reverbMixSlider floatValue]];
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
	AUGraphNodeInfo (graph, reverbNode, NULL,  &reverbUnit);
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
		AUGraphNodeInfo (graph, reverbNode, NULL,  &reverbUnit);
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
- (void)turnChannelNoteOff:(int)pitch :(int)channel inModule:(int)whichModule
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
	NSNumber *aNum = [NSNumber numberWithInt:keyNum];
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
	int bankM = 0;  // I just switched these around
	int bankL = bank; // I just switched these around
	if ([self dlsAllowsPatchChanges]) {
		if (bank >= 16384) {
			bankL = bank & 0x007F;
			bankM = bank >> 8 & 0x007F;
		}
		message1[0] = MIDI_CONTROL + (channel-1);
		message1[1] = 0x00;
		message1[2] = bankM;
		message2[0] = MIDI_CONTROL + (channel-1);
		message2[1] = 0x20;
		message2[2] = bankL;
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
/*******************************/
- (void)changePitchBendRaw:(int)value :(int)channel inModule:(int)whichModule
{
    
	switch(whichModule) {
		case 0: [dlsAudioSystem0 pitchBendRaw:value :channel]; break;
		case 1: [dlsAudioSystem1 pitchBendRaw:value :channel]; break;
		case 2: [dlsAudioSystem2 pitchBendRaw:value :channel]; break;
		case 3: [dlsAudioSystem3 pitchBendRaw:value :channel]; break;
		case 4: [dlsAudioSystem4 pitchBendRaw:value :channel]; break;
		case 5: [dlsAudioSystem5 pitchBendRaw:value :channel]; break;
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
 	[self playNote:pitch :80 :onChannel for:0.5 inModule:whichModule];

}
/*********************************************************************/
/*********************************************************************/
- (AudioSystem *)audioSystem { return audioSystem; }
- (AudioSystem *)audioSystem1 { return audioSystem1; }
- (AudioSystem *)audioSystem2 { return audioSystem2; }
- (AudioSystem *)audioSystem3 { return audioSystem3; }
- (AudioSystem *)audioSystem4 { return audioSystem4; }
- (AudioSystem *)audioSystem5 { return audioSystem5; }

/*********************************************************************/
/*********************************************************************/
- (void)buildMasterGraph
{
	UInt32 data = 1;
	AudioUnit synthUnit;
    UInt32	usesReverb, reverbType;
	int	rType, rMix;
    OSErr err;
    
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph");
#endif
	usesSimpleReverb = ![PREFERENCES externalReverb];
	rType = [PREFERENCES getReverbType];
	rMix = [PREFERENCES getReverbMix];
	AudioComponentDescription	description;

	reverbType = reverbArray[rType];
	[reverbEngaged setState:usesSimpleReverb];
	[reverbTypeMatrix selectCellWithTag:rType];
	[reverbMixSlider setIntValue:rMix];

	[self loadAUConfiguration];

	description.componentManufacturer = kAudioUnitManufacturer_Apple;
	description.componentFlags			= 0;
    description.componentFlagsMask		= 0;
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph");
#endif
    err = NewAUGraph (&graph);
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph NewAUGraph %d", err);
#endif
    description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    err = AUGraphAddNode (graph, &description, &synthNode0);
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph AUGraphAddNode %d", err);
#endif
    description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphAddNode (graph, &description, &synthNode1);	

	description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphAddNode (graph, &description,  &synthNode2);	
	
 	description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphAddNode (graph, &description, &synthNode3);	
	
 	description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphAddNode (graph, &description, &synthNode4);	
	
	description.componentType			= kAudioUnitType_MusicDevice;
    description.componentSubType		= kAudioUnitSubType_DLSSynth;
    AUGraphAddNode (graph, &description, &synthNode5);	
	
	description.componentType = kAudioUnitType_Mixer;
	description.componentSubType = kAudioUnitSubType_StereoMixer;  
	err = AUGraphAddNode (graph, &description, &mixerNode);
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph AUGraphAddNode Mixer %d", err);
#endif

	description.componentType			= kAudioUnitType_Effect;
    description.componentSubType		= kAudioUnitSubType_MatrixReverb;
	AUGraphAddNode (graph, &description, &reverbNode);
	
	description.componentType = kAudioUnitType_Output;
	description.componentSubType = kAudioUnitSubType_DefaultOutput;  
	err = AUGraphAddNode (graph, &description, &outputNode);
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph AUGraphAddNode Mixer %d", err);
#endif

	description.componentType = kAudioUnitType_Mixer;
	description.componentSubType = kAudioUnitSubType_StereoMixer;  
	err = AUGraphAddNode (graph, &description, &masterMixerNode);
	
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph AUGraphAddNode MasterMixer %d", err);
#endif

	AUGraphOpen(graph);
	subGraphNode = [audioSystem setupAudioInMainGraph:graph];
	subGraphNode1 = [audioSystem1 setupAudioInMainGraph:graph];
	subGraphNode2 = [audioSystem2 setupAudioInMainGraph:graph];
	subGraphNode3 = [audioSystem3 setupAudioInMainGraph:graph];
	subGraphNode4 = [audioSystem4 setupAudioInMainGraph:graph];
	subGraphNode5 = [audioSystem5 setupAudioInMainGraph:graph];
	
	// we could have multiple subGraphs here...

    usesReverb = (usesSimpleReverb ? 1 : 0);
	AUGraphNodeInfo (graph, synthNode0, NULL, &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
		0, &usesReverb, sizeof (usesReverb));
	AUGraphNodeInfo (graph, synthNode1, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));	
  	AUGraphNodeInfo (graph, synthNode2, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
 	AUGraphNodeInfo (graph, synthNode3, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
 	AUGraphNodeInfo (graph, synthNode4, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	AUGraphNodeInfo (graph, synthNode5, NULL,  &synthUnit);
	AudioUnitSetProperty (synthUnit, kMusicDeviceProperty_UsesInternalReverb, kAudioUnitScope_Global,
						  0, &usesReverb, sizeof (usesReverb));
	
	AUGraphConnectNodeInput (graph, synthNode0, 0, mixerNode, 0);
	AUGraphConnectNodeInput (graph, synthNode1, 0, mixerNode, 1);
	AUGraphConnectNodeInput (graph, synthNode2, 0, mixerNode, 2);
	AUGraphConnectNodeInput (graph, synthNode3, 0, mixerNode, 3);
	AUGraphConnectNodeInput (graph, synthNode4, 0, mixerNode, 4);
	err = AUGraphConnectNodeInput (graph, synthNode5, 0, mixerNode, 5);
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph AUGraphAddNode Connect nodes 1 %d", err);
#endif
	
	if (usesSimpleReverb) {
		AUGraphConnectNodeInput (graph, mixerNode, 0, masterMixerNode, 0);
	}
	else {
		AUGraphConnectNodeInput (graph, mixerNode, 0, reverbNode, 0);
		AUGraphConnectNodeInput (graph, reverbNode, 0, masterMixerNode, 0);
	}
	
	AUGraphConnectNodeInput(graph, subGraphNode, 0, masterMixerNode, 1);
	AUGraphConnectNodeInput(graph, subGraphNode1, 0, masterMixerNode, 2);
	AUGraphConnectNodeInput(graph, subGraphNode2, 0, masterMixerNode, 3);
	AUGraphConnectNodeInput(graph, subGraphNode3, 0, masterMixerNode, 4);
	AUGraphConnectNodeInput(graph, subGraphNode4, 0, masterMixerNode, 5);
	err = AUGraphConnectNodeInput(graph, subGraphNode5, 0, masterMixerNode, 6);
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph AUGraphAddNode Connect nodes 2 %d", err);
#endif

	err = AUGraphConnectNodeInput(graph, masterMixerNode, 0, outputNode, 0);
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph AUGraphAddNode Connect nodes 3 %d", err);
#endif

	err = AUGraphInitialize (graph);
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph AUGraphInitialize %d", err);
#endif

	AUGraphNodeInfo (graph, masterMixerNode, NULL,  &masterMixerUnit);
	AudioUnitSetProperty(masterMixerUnit,kAudioUnitProperty_MeteringMode,kAudioUnitScope_Global, 0, &data, sizeof(UInt32) );	

    err = AUGraphStart (graph);
#ifdef DEBUG_NA
    NSLog(@"DLSController:buildMasterGraph AUGraphStart %d", err);
#endif

	[self setReverbType:rType];
	[self setReverbMix:(float)rMix];
//#ifdef DEBUG_NA
	UInt32 unum;
	AUGraphGetNodeCount(graph, &unum);
//#endif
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
#define FIRST_FILE_CHANNNEL 7   /// THIS IS NOW 7.....
- (void)clearAllMixerConnections
{
	UInt32 numConnections;
	int i;
	OSStatus err = AUGraphCountNodeInteractions(graph, masterMixerNode, &numConnections);
    if (numConnections > FIRST_FILE_CHANNNEL) {
        AUNodeInteraction *mixerConnections = calloc(numConnections, sizeof(AUNodeInteraction));
        err = AUGraphGetNodeInteractions(graph, masterMixerNode, &numConnections, mixerConnections);
        for (i = 0; i < numConnections; ++i) {
            AUNodeInteraction interaction = mixerConnections[i];
            if (interaction.nodeInteractionType == kAUNodeInteraction_Connection) {
                UInt32 destNum = interaction.nodeInteraction.connection.destInputNumber;
                if (destNum >= FIRST_FILE_CHANNNEL) {
                     AUGraphDisconnectNodeInput(graph, masterMixerNode, destNum);
                }
            }
        }
        AUGraphUpdate(graph, NULL);
        free(mixerConnections);
    }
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
- (void)aboutToQuit
{
	if (audioSystem) [audioSystem aboutToQuit];
	if (audioSystem1) [audioSystem1 aboutToQuit];
	if (audioSystem2) [audioSystem2 aboutToQuit];
	if (audioSystem3) [audioSystem3 aboutToQuit];
	if (audioSystem4) [audioSystem4 aboutToQuit];
	if (audioSystem5) [audioSystem5 aboutToQuit];
}


#include "CoreAudio/CoreAudioTypes.h"

- (void)getOutputDevices
{
/*
	UInt32 sz;
	AudioHardwareGetPropertyInfo(kAudioHardwarePropertyDevices,&sz,NULL);
	AudioDeviceID *audioDevices=(AudioDeviceID *)malloc(sz);
	AudioHardwareGetProperty(kAudioHardwarePropertyDevices,&sz,audioDevices);
	UInt32 deviceCount = (sz / sizeof(AudioDeviceID));
	
	UInt32 i;
	for(i=0;i<deviceCount;++i)
	{
		NSString *s;
		UInt32 outputChannelCount=0;
		{
			AudioDeviceGetPropertyInfo(
									   audioDevices[i],0,false,
									   kAudioDevicePropertyStreamConfiguration,
									   &sz,NULL
									   );
			AudioBufferList *bufferList=(AudioBufferList *)malloc(sz);
			AudioDeviceGetProperty(
								   audioDevices[i],0,false,
								   kAudioDevicePropertyStreamConfiguration,
								   &sz,bufferList
								   );
			
			UInt32 j;
			for(j = 0;j < bufferList->mNumberBuffers; ++j)
				outputChannelCount += bufferList->mBuffers[j].mNumberChannels;
			
			free(bufferList);
		}
		
		// skip devices without any output channels
		if(outputChannelCount==0)
			continue;
		
		// output some device info
		{
			sz=sizeof(CFStringRef);
			
			AudioDeviceGetProperty(
								   audioDevices[i],0,false,
								   kAudioDevicePropertyDeviceUID,
								   &sz,&s
								   );
			NSLog(@"DeviceUID: [%@]",s);
			[s release];
			
			AudioDeviceGetProperty(
								   audioDevices[i],0,false,
								   kAudioObjectPropertyName,
								   &sz,&s
								   );
			NSLog(@"    Name: [%@]",s);
			[s release];			
			NSLog(@"    OutputChannels: %d",outputChannelCount);
		}
	}
*/
}

@end
