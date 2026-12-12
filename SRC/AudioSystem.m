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
#import "AUEditController.h"
#import "AUPresetManager.h"
#import "Controller.h"
#import "DLSController.h"
#import "localStrings.h"


#import "AudioUnitEditor.h"



#define QUICKTIME_INSTRUMENT @"Quicktime Music Synthesizer"
#define NAPROGM @"NAProGM"
#define NAPROPERCUSSOIN @"NAProPercussion"
#define BANK_PATH @"/Audio/Sounds/Banks"
#define DLSAUDIOSYSTEM [dlsController dlsAudioSystem]
/*******************************/


@protocol NSMenuItem;



/* NOTES...

There should be two AU streams - 1 for Apple DLS (possibly with other sound fonts included) and 1 for other Audio Units.
- they can probably  be connect to the same Mixer output...
- that way the two calls - DLS and AU can be handled separately
- it is possible that both the DLS and the AU will both use Apple DLS....
*/

// In order to save the factory presets, we should be able to call loadFactoryPresetWithNumber



/* 
- saving the data with the file should work as follows:
- each file saves the synth and effects presets --- and the DLS sound bank (like a preset)
- the preferences can work the same way (for new documents)
- the audio systems has to be rebuilt when a new document is loaded ... time consuming...
*/
/**************************/
/**************************/
@interface AudioSystem (PrivateMethods)
/*******************************/
/*******************************/
/*******************************/
- (void)tearDownAudio;
- (NSInteger)indexToInsertItemWithTitle:(NSString *)title sortedInMenu:(NSMenu *)menu;
- (void)updatePopup:thePopup withComponentType:(OSType)componentType selected:(AudioComponentDescription *)selectedDesc itemAction:(SEL)itemAction resetMenuFirst:(BOOL)resetMenuFirst;
- (void)updatePresetMenu:(NSPopUpButton *)popupMenu usingPresetManager:(AUPresetManager *)manager;
- (void)updateMenus;

- (void)presetDidChangeForAudioUnit:(AudioUnit)unit manager:(AUPresetManager *)manager;

- (NSArray *)nameComponentsForComponentWithDescription:(const AudioComponentDescription *)scd;

- (void)synthComponentSelected:(id)sender;
- (void)effectComponentSelected:(id)sender;
- (void)effect1ComponentSelected:(id)sender;

- (const AudioComponentDescription *)synthComponentDescription;
- (const AudioComponentDescription *)effectComponentDescription;
- (const AudioComponentDescription *)effect1ComponentDescription;

- (void)updateSelectedSynthName;
- (void)updateSelectedEffectName;
- (void)updateSelectedEffect1Name;

@end
/**************************/
/**************************/

@implementation AudioSystem

/**************************/
/**************************/

// these should not be static any longer since we will have several of them.....

/*******************************/
#pragma mark INITIALIZATIONS & DEALLOC
/*******************************/

//#define DEBUG_NA 1



- (id)init
{
	int i, j;
	supportsQuarterTones = YES;
	auLastChannel = 1;
	synthBuffer[0] = 0x61756d75;
	synthBuffer[1] = 0x646c7320;
	synthBuffer[2] = 0x6170706c;
	synthBuffer[3] = 0x10000000;
	synthBuffer[4] = 0x0001003b;
	effectsBuffer[0] = 0x61756678;
	effectsBuffer[1] = 0x6d726576;
	effectsBuffer[2] = 0x6170706c;
	effectsBuffer[3] = 0x10000000;
	effectsBuffer[4] = 0x0001005a;
	effects1Buffer[0] = 0x61756678;
	effects1Buffer[1] = 0x6d726576;
	effects1Buffer[2] = 0x6170706c;
	effects1Buffer[3] = 0x10000000;
	effects1Buffer[4] = 0x00010047;
	
	for (i = 0; i < NOTE_ARRAY_SIZE; i++) {
		for (j= 0; j < NUMCHANS; j++) {
			microtoneArray[i][j] = 0;
		}
	}	
    return self;
}
/**************************/

- (void)setTag:(NSInteger)t { tag = t; }
- (NSInteger)tag { return tag; }
/**************************/
- (void)audioSystemInstrumentChanged:(NSNotification*)notification
{
#ifdef DEBUG_NA
	NSLog(@"au instrument changed\n");
#endif
}
/*******************************/
- (void)updateOnWindowClose:(AudioUnit)unit
{
	AudioUnit cUnit;
	[self getAUSynth:&cUnit];
	if (unit == cUnit) {
		[SCORE updateAllTracks];
	}
}
/*******************************/
- (void)setDLSController:(DLSController *)c 
{ 
	dlsController = c;
}
/*******************************/
- (void)aboutToQuit
{
//	NSLog(@"audioSystem aboutToQuit");
}
/*******************************/
- (void)dealloc
{	
	[self tearDownAudio];
}
/*******************************/
- (void)awakeFromNib
{
    
#ifdef DEBUG_NA
    NSLog(@"Audio System:AwakeFromNib");
#endif
    
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

	tag = (int)[synthName tag];
	
	NSData *componentDescData = [defaults dataForKey:EFFECT_COMPONENT_KEY];
	effectIsSelected = NO;
	
	
	if (componentDescData)
	{
		effectIsSelected = YES;
		[componentDescData getBytes:&selectedEffect length:sizeof selectedEffect];
	}
	else {
		effectIsSelected = YES;
		componentDescData = [NSData dataWithBytes:effectsBuffer length:20];
		[componentDescData getBytes:&selectedEffect length:20];
	}
	componentDescData = [defaults dataForKey:EFFECT1_COMPONENT_KEY];
	effect1IsSelected = YES;
	if (componentDescData)
	{
		effect1IsSelected = YES;
		[componentDescData getBytes:&selectedEffect1 length:20];
	}
	else {
		effect1IsSelected = YES;
		componentDescData = [NSData dataWithBytes:effects1Buffer length:20];
		[componentDescData getBytes:&selectedEffect1 length:20];
	}
#ifdef DEBUG_NA
    NSLog(@"Audio System:loadingFromPresents");
#endif

	switch (tag) {
		case 0:	componentDescData = [defaults dataForKey:SYNTH_COMPONENT_KEY]; break;
		case 1:	componentDescData = [defaults dataForKey:SYNTH_COMPONENT_KEY_2]; break;
		case 2:	componentDescData = [defaults dataForKey:SYNTH_COMPONENT_KEY_3]; break;
		case 3:	componentDescData = [defaults dataForKey:SYNTH_COMPONENT_KEY_4]; break;
		case 4:	componentDescData = [defaults dataForKey:SYNTH_COMPONENT_KEY_5]; break;
		case 5:	componentDescData = [defaults dataForKey:SYNTH_COMPONENT_KEY_6]; break;
		default:componentDescData = [defaults dataForKey:SYNTH_COMPONENT_KEY]; break;
	}
	synthIsSelected = NO;
    
    
	if (componentDescData)
	{
		synthIsSelected = YES;
		[componentDescData getBytes:&selectedSynth length:20];
 	}
	else {
		synthIsSelected = YES;
		componentDescData = [NSData dataWithBytes:synthBuffer length:20];
		[componentDescData getBytes:&selectedSynth length:20];
	}
	effectIsBypassed = [bypassEffectCheckbox state];
	effect1IsBypassed = [bypassEffect1Checkbox state];	
	[self updateMenus];


	[[NSNotificationCenter defaultCenter]
	 addObserver:self selector:@selector(audioSystemInstrumentChanged:)
	 name:@"instrumentChanged" object:self];
#ifdef DEBUG_NA
    NSLog(@"Audio System:AwakeFromNib done");
#endif

}
/*******************************/
- (int)getConfig
{
	if (!effectIsBypassed && !effect1IsBypassed) return 3;
	else if (!effect1IsBypassed) return 2;
	else if (!effectIsBypassed) return 1;
	return 0;
}
/*******************************/
- (void)setConfig:(int)value
{
	if (value == 3) {
		[bypassEffectCheckbox setState:NO];
		effectIsBypassed = [bypassEffectCheckbox state];
		[bypassEffect1Checkbox setState:NO];
		effect1IsBypassed = [bypassEffect1Checkbox state];
	}
	else if (value == 2) {
		[bypassEffect1Checkbox setState:NO];
		 effect1IsBypassed = [bypassEffect1Checkbox state];
	}
	else if (value == 1) {
		[bypassEffectCheckbox setState:NO];
		 effectIsBypassed = [bypassEffectCheckbox state];	
	}
}
/*******************************/
#pragma mark SETTING UP AUDIO
/*******************************/
- (AUNode)setupAudioInMainGraph:(AUGraph)graph
{
	int i;
	OSStatus err;
    
#ifdef DEBUG_NA
    NSLog(@"Audio System:setupAudioInMainGraph");
#endif
//	ComponentDescription desc;
	AUGraphNewNodeSubGraph(graph, &subGraphNode);
	AUGraphGetNodeInfoSubGraph(graph, subGraphNode, &subGraph);  // keep the subGraph around	
	NSData *descData;
	if (![self synthComponentDescription])
	{
		descData = [[[[synthPopup itemAtIndex:1] submenu] itemAtIndex:0] representedObject];
		[descData getBytes:&selectedSynth length:20];
		switch (tag) {
			case 0: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY];
			case 1: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_2];
			case 2: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_3];
			case 3: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_4];
			case 4: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_5];
			case 5: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_6];
			default: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY];
		}
		synthIsSelected = YES;
        
	}
	if (![self effectComponentDescription])
	{
		descData = [[[[effectPopup itemAtIndex:1] submenu] itemAtIndex:0] representedObject];
		[descData getBytes:&selectedEffect length:sizeof selectedEffect];
		if (tag == 0) [[NSUserDefaults standardUserDefaults] setObject:descData forKey:EFFECT_COMPONENT_KEY];
		effectIsSelected = YES;
	}
	if (![self effect1ComponentDescription])
	{
		descData = [[[[effect1Popup itemAtIndex:1] submenu] itemAtIndex:0] representedObject];
		[descData getBytes:&selectedEffect1 length:sizeof selectedEffect1];
		if (tag == 0) [[NSUserDefaults standardUserDefaults] setObject:descData forKey:EFFECT1_COMPONENT_KEY];
		effect1IsSelected = YES;
	}
    
	err = AUGraphAddNode(subGraph, [self synthComponentDescription], &synthNode);
#ifdef DEBUG_NA
    NSLog(@"Audio System:setupAudioInMainGraph create synthNode %d", err);
#endif
    
	err = AUGraphAddNode(subGraph, [self effectComponentDescription], &effectNode);
	err = AUGraphAddNode(subGraph, [self effect1ComponentDescription], &effect1Node);
    AudioComponentDescription outputDesc = {0};
    outputDesc.componentFlags = 0;
	outputDesc.componentFlagsMask = 0;   
	outputDesc.componentType = kAudioUnitType_Output;
	outputDesc.componentSubType = kAudioUnitSubType_GenericOutput;  // use a generic output device...
	outputDesc.componentManufacturer = kAudioUnitManufacturer_Apple;
	AUGraphAddNode(subGraph, &outputDesc, &outputNode);
	
	// connect nodes
	if (effectIsBypassed && effect1IsBypassed) {
		err = AUGraphConnectNodeInput(subGraph, synthNode, 0, outputNode, 0);
	}
	else if (effectIsBypassed) {
		err = AUGraphConnectNodeInput(subGraph, synthNode, 0, effect1Node, 0);
		AUGraphConnectNodeInput(subGraph, effect1Node, 0, outputNode, 0);
	}
	else if (effect1IsBypassed) {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, effectNode, 0);
		AUGraphConnectNodeInput(subGraph, effectNode, 0, outputNode, 0);
	}
	else {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, effectNode, 0);
		AUGraphConnectNodeInput(subGraph, effectNode, 0, effect1Node, 0);
		AUGraphConnectNodeInput(subGraph, effect1Node, 0, outputNode, 0);
	}
	 
	
	
	synthPresetManager = [[AUPresetManager alloc] initWithGraph:subGraph node:synthNode];
	[synthPresetManager setDelegate:self];
	effectPresetManager = [[AUPresetManager alloc] initWithGraph:subGraph node:effectNode];
	[effectPresetManager setDelegate:self];
	effect1PresetManager = [[AUPresetManager alloc] initWithGraph:subGraph node:effect1Node];
	[effect1PresetManager setDelegate:self];
	AudioUnit theUnit;
	AUGraphNodeInfo(subGraph, synthNode, NULL, &theUnit);
	if (synthPresetManager) 
		[self updatePresetMenu:synthPresetPopup usingPresetManager:synthPresetManager];
	AUGraphNodeInfo(subGraph, effectNode, NULL, &theUnit);
	if (effectPresetManager) 
		[self updatePresetMenu:effectPresetPopup usingPresetManager:effectPresetManager];
	AUGraphNodeInfo(subGraph, effect1Node, NULL,&theUnit);
	if (effect1PresetManager)
		[self updatePresetMenu:effect1PresetPopup usingPresetManager:effect1PresetManager];
	
	for (i = 0; i < 16; i++) channelInstrument[i] = 0;
#ifdef DEBUG_NA
	NSLog(@"Synthesizer is %@\n", [self getSynthName]);
#endif
	[self updateSelectedSynthName];
	[self updateSelectedEffectName];
	[self updateSelectedEffect1Name];
    
#ifdef DEBUG_NA
    NSLog(@"Audio System:setupAudioInMainGraph done");
#endif
	return subGraphNode;
}
/*******************************/
- (void)postInitialize
{
	[self updatePresetMenu:synthPresetPopup usingPresetManager:synthPresetManager];
	[self updatePresetMenu:effectPresetPopup usingPresetManager:effectPresetManager];
	[self updatePresetMenu:effect1PresetPopup usingPresetManager:effect1PresetManager];	
}
/*******************************/
- (void)tearDownAudio
{

}
/*******************************/
#pragma mark MENU CONTROLS
/*******************************/
- (NSInteger)indexToInsertItemWithTitle:(NSString *)title sortedInMenu:(NSMenu *)menu
{
	NSArray *itemArray = [menu itemArray];
	NSMutableArray *itemTitleArray = [NSMutableArray array];
	NSEnumerator *itemEnum = [itemArray objectEnumerator];
	id iterator;
	while (iterator = [itemEnum nextObject])
		[itemTitleArray addObject:[iterator title]];
	
	// can't do it if an item with the same title is already there
	if ([itemTitleArray containsObject:title])
		return -1;
	
	[itemTitleArray addObject:title];
	[itemTitleArray sortUsingSelector:@selector(caseInsensitiveCompare:)];
	NSInteger result = [itemTitleArray indexOfObject:title];
	return result;
}


- (void)updatePopup:thePopup withComponentType:(OSType)componentType selected:(AudioComponentDescription *)selectedDesc itemAction:(SEL)itemAction resetMenuFirst:(BOOL)resetMenuFirst
{
    NSInteger menuIndex;
    OSErr err;
    if (resetMenuFirst) {
        [thePopup removeAllItems];
    }
    AudioComponentDescription cd;
    cd.componentFlags = 0;
    cd.componentFlagsMask = 0;
    cd.componentType = componentType;
    cd.componentSubType = 0;
    cd.componentManufacturer = 0;
    AudioComponent comp;
    NSInteger numComponents = AudioComponentCount(&cd);
    if (numComponents > 0) {
        AudioComponentDescription theComp;
        AudioComponent prev = NULL;
        do {
            comp = AudioComponentFindNext(prev, &cd);
            err = AudioComponentGetDescription(comp, &theComp);
            if (err) {}
            else {
                CFStringRef name;
                err = AudioComponentCopyName(comp, &name);
                NSArray *names = [(__bridge NSString *)name componentsSeparatedByString:@": "];
                if ([names count] > 1) {
                    NSString *compName = [names objectAtIndex:1];
                    NSString *mfgName = [names objectAtIndex:0];
                    NSMenuItem *mfgItem = [thePopup itemWithTitle:mfgName];
                    if (!mfgItem) {
                        menuIndex = [self indexToInsertItemWithTitle:mfgName sortedInMenu:[thePopup menu]];
                        if (menuIndex >= 0) {
                            mfgItem = [[thePopup menu] insertItemWithTitle:mfgName action:NULL keyEquivalent:@"" atIndex:menuIndex];
                            NSMenu *newSubmenu = [[NSMenu alloc] initWithTitle:mfgName];
                            [mfgItem setSubmenu:newSubmenu];
                        }
                    }
                    NSMenu *submenu = [mfgItem submenu];
                    if (![self doesMenuItemExist:compName in:submenu]) {
                        NSMenuItem *newItem = [[NSMenuItem alloc] initWithTitle:compName action:itemAction keyEquivalent:@""];
                        [newItem setRepresentedObject:[NSData dataWithBytes:&theComp length:sizeof theComp]];
                        [newItem setTarget:self];
                         [submenu addItem:newItem];
                    }
                }
            }
            prev = comp;
        }
        while (comp != NULL);
    }
}
- (BOOL)doesMenuItemExist:(NSString *)name in:(NSMenu *)menu
{
    NSArray *itemArray = [menu itemArray];
    NSMutableArray *itemTitleArray = [NSMutableArray array];
    NSEnumerator *itemEnum = [itemArray objectEnumerator];
    id iterator;
    while (iterator = [itemEnum nextObject])
        [itemTitleArray addObject:[iterator title]];
     if ([itemTitleArray containsObject:name])
        return YES;
    return NO;
}
// the action for the popup menu is used as the action for the new menu items
// but it will work differently. instead of the sender being the NSPopUpButton
// it will be the NSMenuItem. also, the action goes through the responder
// chain instead of being targetting directly at the popupMenu's target.

- (void)updatePresetMenu:(NSPopUpButton *)popupMenu usingPresetManager:(AUPresetManager *)manager
{
	// clear the menu
	[popupMenu removeAllItems];
	NSMenu *menu = [popupMenu menu];
	SEL action = [popupMenu action];

	// add an "Untitled" preset. this is a user preset that only changes the
	// name, not any parameter values.
	NSMenuItem *newItem;
	//	NSString *newPresetName = NSLocalizedString(@"NewUserPresetName", @"Untitled");
	[menu addItemWithTitle:@"Untitled" action:action keyEquivalent:@""];
	
	// factory presets
	NSEnumerator *objEnum;
	NSArray *factoryPresets = [manager factoryPresetNames];
    
	if (factoryPresets && [factoryPresets count] > 0)
	{
		// add separator item
		[menu addItem:[NSMenuItem separatorItem]];
		
		objEnum = [factoryPresets objectEnumerator];
		id presetName;
		
		while (presetName = [objEnum nextObject])
		{
			newItem = [menu addItemWithTitle:presetName action:action keyEquivalent:@""];
 			[newItem setRepresentedObject:[NSNumber numberWithInteger:[manager presetNumberForFactoryPresetWithName:presetName]]];
			[newItem setTarget:self];			
		}
	}
	
	// user presets
	NSArray *userPresets = [manager userPresets];
    if (userPresets) {
        if ([menu numberOfItems] > 0 && [userPresets count] > 0)
            [menu addItem:[NSMenuItem separatorItem]];
        
        // add all presets to the menu as only the filename without the extension
        objEnum = [userPresets objectEnumerator];
        id presetPath;
        while (presetPath = [objEnum nextObject])
        {
            NSString *filename = [[presetPath lastPathComponent] stringByDeletingPathExtension];
            
            newItem = [menu addItemWithTitle:filename action:action keyEquivalent:@""];
            [newItem setRepresentedObject:presetPath];
            [newItem setTarget:self];			
        }
        
        // now check for a user preset not found by the scan
        NSString *currentPresetName = [manager presetName];
        if (![manager currentPresetIsFactory])
        {
            NSMenuItem *item =[menu itemWithTitle:currentPresetName];
            if (item == nil)
            {
                // add another separator first
                if ([menu numberOfItems] > 0)
                    [menu insertItem:[NSMenuItem separatorItem] atIndex:0];
                [popupMenu insertItemWithTitle:currentPresetName atIndex:0];
            }
        }
        // select current preset
        [popupMenu selectItemWithTitle:currentPresetName];
	}
}
/*******************************/
- (void)updateMenus
{
	// synth popup
	[self updatePopup:synthPopup withComponentType:kAudioUnitType_MusicDevice selected:&selectedSynth itemAction:@selector(synthComponentSelected:) resetMenuFirst:YES];
	[synthPopup insertItemWithTitle:@"Select AU Synthesizer" atIndex:0];
	
	// effect popup
	[self updatePopup:effectPopup withComponentType:kAudioUnitType_Effect selected:&selectedEffect itemAction:@selector(effectComponentSelected:) resetMenuFirst:YES];
	// add in MusicEffect components
	[self updatePopup:effectPopup withComponentType:'aumf' selected:&selectedEffect itemAction:@selector(effectComponentSelected:) resetMenuFirst:NO];
	[effectPopup insertItemWithTitle:@"Select AU Effect" atIndex:0];

	[self updatePopup:effect1Popup withComponentType:kAudioUnitType_Effect selected:&selectedEffect1 itemAction:@selector(effect1ComponentSelected:) resetMenuFirst:YES];
	// add in MusicEffect components
	[self updatePopup:effect1Popup withComponentType:'aumf' selected:&selectedEffect1 itemAction:@selector(effect1ComponentSelected:) resetMenuFirst:NO];
	[effect1Popup insertItemWithTitle:@"Select AU Effect" atIndex:0];
}
/*******************************/
#pragma mark OTHER CONTROLS
/*******************************/
// this method is currently needed because some audio units are re-registering
// themselves every time they are loaded. these extra components show up when
// searching for components, but they return empty names.
// sometime in the future, when most audio units handle this correctly, there
// won't be any need for this absurb way of finding components.
// also, before any audio units are loaded, this doesn't apply since no
// AU has had a chance to re-register itself.
- (NSArray *)nameComponentsForComponentWithDescription:(const AudioComponentDescription *)scd
{
    AudioComponentDescription cd;
    cd.componentFlags = 0;
    cd.componentFlagsMask = 0;
    cd.componentType = scd->componentType;
    cd.componentSubType = 0;
    cd.componentManufacturer = 0;
    AudioComponentDescription theComp;
    AudioComponent prev = NULL;
    AudioComponent comp;
    do
    {
        comp = AudioComponentFindNext(prev, &cd);
        OSErr err = AudioComponentGetDescription(comp, &theComp);
        if (err) {}
        else {
        if (theComp.componentType == scd->componentType && theComp.componentSubType == scd->componentSubType && theComp.componentManufacturer == scd->componentManufacturer)
            break;
        }
        prev = comp;
    }
    while (comp);
    CFStringRef compName;
    OSErr err = AudioComponentCopyName(comp, &compName);
    if (err) return nil;
    return [(__bridge NSString *)compName componentsSeparatedByString:@": "];
}
/**************************/
- (NSString *)getSynthName
{
	NSArray *nameComponents = [self nameComponentsForComponentWithDescription:[self synthComponentDescription]];
	if (nameComponents){
		if ([nameComponents count] > 1) 
			return [nameComponents objectAtIndex:1];
		else return [nameComponents objectAtIndex:0]; 
	}
	return @"Default Audio Unit";
}
/**************************/
- (void)updateSelectedSynthName
{
	NSArray *nameComponents = [self nameComponentsForComponentWithDescription:[self synthComponentDescription]];
	if (nameComponents)
	{
		[synthMfgName setStringValue:[nameComponents objectAtIndex:0]];
		if ([nameComponents count] > 1) 
			[synthName setStringValue:[nameComponents objectAtIndex:1]];
	}
}
/**************************/
- (void)updateSelectedEffectName
{
	NSArray *nameComponents = [self nameComponentsForComponentWithDescription:[self effectComponentDescription]];
	if (nameComponents)
	{
		[effectMfgName setStringValue:[nameComponents objectAtIndex:0]];
		if ([nameComponents count] > 1) [effectName setStringValue:[nameComponents objectAtIndex:1]];
	}
}
/**************************/
- (void)updateSelectedEffect1Name
{
	NSArray *nameComponents = [self nameComponentsForComponentWithDescription:[self effect1ComponentDescription]];
	if (nameComponents)
	{
		[effect1MfgName setStringValue:[nameComponents objectAtIndex:0]];
		if ([nameComponents count] > 1) [effect1Name setStringValue:[nameComponents objectAtIndex:1]];
	}
}
/**************************/
- (const AudioComponentDescription *)synthComponentDescription
{
	if (synthIsSelected)
		return (const AudioComponentDescription *)&selectedSynth;
	return nil;
}
/**************************/
- (const AudioComponentDescription *)effectComponentDescription
{
	if (effectIsSelected)
		return (const AudioComponentDescription *)&selectedEffect;
	return nil;
}
/**************************/
- (const AudioComponentDescription *)effect1ComponentDescription
{
	if (effect1IsSelected)
		return (const AudioComponentDescription *)&selectedEffect1;
	return nil;
}
/**************************/
- (void)synthComponentSelected:(id)sender
{
	NSData *descData = [sender representedObject];
    
    
	[descData getBytes:&selectedSynth length:20];  // this passes the data into the selectedSynth --
    
	switch (tag) {
		case 0: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY]; break;
		case 1: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_2]; break;
		case 2: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_3]; break;
        case 3: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_4]; break;
        case 4: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_5]; break;
        case 5: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY_6]; break;
		default: [[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY]; break;
	}

// we should have different presets for each audio unit -- or none at all...
	
	
	// create new node
	AUNode newSynthNode;
	AUGraphAddNode(subGraph, [self synthComponentDescription], &newSynthNode);
	
	// rearrange graph
	if (!effect1IsBypassed) AUGraphDisconnectNodeInput(subGraph, effect1Node, 0);
	if (!effectIsBypassed) AUGraphDisconnectNodeInput(subGraph, effectNode, 0);
	AUGraphDisconnectNodeInput(subGraph, outputNode, 0);
	
	if (effectIsBypassed && effect1IsBypassed) {
		AUGraphConnectNodeInput(subGraph, newSynthNode, 0, outputNode, 0);
	}
	else if (effectIsBypassed) {
		AUGraphConnectNodeInput(subGraph, newSynthNode, 0, effect1Node, 0);
		AUGraphConnectNodeInput(subGraph, effect1Node, 0, outputNode, 0);
	}
	else if (effect1IsBypassed) {
		AUGraphConnectNodeInput(subGraph, newSynthNode, 0, effectNode, 0);
		AUGraphConnectNodeInput(subGraph, effectNode, 0, outputNode, 0);
	}
	else {
		AUGraphConnectNodeInput(subGraph, newSynthNode, 0, effectNode, 0);
		AUGraphConnectNodeInput(subGraph, effectNode, 0, effect1Node, 0);
		AUGraphConnectNodeInput(subGraph, effect1Node, 0, outputNode, 0);
	}
	// update midi controller connection to new synth node
	AudioUnit theSynth;
	AUGraphNodeInfo(subGraph, newSynthNode, NULL, &theSynth);
	
	// rebuild graph
	Boolean didUpdateGraph;
	AUGraphUpdate(subGraph, &didUpdateGraph);
	
	// update the editor
	if (synthEditor)
	{
		[synthEditor setAudioUnit:theSynth];
	}
	
	// now get rid of the old effect node
	AUGraphRemoveNode(subGraph, synthNode);
	synthNode = newSynthNode;
	
	// change the preset manager
	synthPresetManager = [[AUPresetManager alloc] initWithGraph:subGraph node:synthNode];
	[synthPresetManager setDelegate:self];
	
	// update patch menu
	[self updatePresetMenu:synthPresetPopup usingPresetManager:synthPresetManager];
	
	// update name
	[self updateSelectedSynthName];
#ifdef DEBUG_NA
	NSLog(@"new SynthComponent was selected\n");
	NSLog(@"new Synthesizer is %@\n", [self getSynthName]);
#endif	
}
/**************************/
- (void)effectComponentSelected:(id)sender
{
	NSData *descData = [sender representedObject];
	[descData getBytes:&selectedEffect length:sizeof selectedEffect];
	
	if (tag == 0) [[NSUserDefaults standardUserDefaults] setObject:descData forKey:EFFECT_COMPONENT_KEY];
	
	// create new node
	AUNode newEffectNode;
	AUGraphAddNode(subGraph, [self effectComponentDescription], &newEffectNode);
	
	// rearrange graph
	if (!effectIsBypassed)
		AUGraphDisconnectNodeInput(subGraph, effectNode, 0);
	if (!effect1IsBypassed) 
		AUGraphDisconnectNodeInput(subGraph, effect1Node, 0);
	AUGraphDisconnectNodeInput(subGraph, outputNode, 0);

	if (effectIsBypassed && effect1IsBypassed) {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, outputNode, 0);
	}
	else if (effectIsBypassed) {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, effect1Node, 0);
		AUGraphConnectNodeInput(subGraph, effect1Node, 0, outputNode, 0);
	}
	else if (effect1IsBypassed) {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, newEffectNode, 0);
		AUGraphConnectNodeInput(subGraph, newEffectNode, 0, outputNode, 0);
	}
	else {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, newEffectNode, 0);
		AUGraphConnectNodeInput(subGraph, newEffectNode, 0, effect1Node, 0);
		AUGraphConnectNodeInput(subGraph, effect1Node, 0, outputNode, 0);
	}
	// rebuild graph
	Boolean didUpdateGraph;
	AUGraphUpdate(subGraph, &didUpdateGraph);
	
	// update the editor
	AudioUnit theEffect;
	AUGraphNodeInfo(subGraph, newEffectNode, NULL, &theEffect);
	if (effectEditor)
	{
		[effectEditor setAudioUnit:theEffect];
	}
	
	// now get rid of the old effect node
	AUGraphRemoveNode(subGraph, effectNode);
	effectNode = newEffectNode;
	
	effectPresetManager = [[AUPresetManager alloc] initWithGraph:subGraph node:effectNode];
	[effectPresetManager setDelegate:self];
	
	// update patch menu
	[self updatePresetMenu:effectPresetPopup usingPresetManager:effectPresetManager];
	
	// update name
	[self updateSelectedEffectName];
}
/***********************************/
- (void)effect1ComponentSelected:(id)sender
{
	NSData *descData = [sender representedObject];
	[descData getBytes:&selectedEffect1 length:sizeof selectedEffect1];

	if (tag == 0) [[NSUserDefaults standardUserDefaults] setObject:descData forKey:EFFECT1_COMPONENT_KEY];
	
	// create new node
	AUNode newEffectNode;
	AUGraphAddNode(subGraph, [self effect1ComponentDescription], &newEffectNode);
	
	// rearrange graph
	if (!effectIsBypassed)
		AUGraphDisconnectNodeInput(subGraph, effectNode, 0);
	if (!effect1IsBypassed)
		AUGraphDisconnectNodeInput(subGraph, effect1Node, 0);
	AUGraphDisconnectNodeInput(subGraph, outputNode, 0);
	
	if (effectIsBypassed && effect1IsBypassed) {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, outputNode, 0);
	}
	else if (effectIsBypassed) {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, newEffectNode, 0);
		AUGraphConnectNodeInput(subGraph, newEffectNode, 0, outputNode, 0);
	}
	else if (effect1IsBypassed) {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, effectNode, 0);
		AUGraphConnectNodeInput(subGraph, effectNode, 0, outputNode, 0);
	}
	else {
		AUGraphConnectNodeInput(subGraph, synthNode, 0, effectNode, 0);
		AUGraphConnectNodeInput(subGraph, effectNode, 0, newEffectNode, 0);
		AUGraphConnectNodeInput(subGraph, newEffectNode, 0, outputNode, 0);
	}
	// rebuild graph
	Boolean didUpdateGraph;
	AUGraphUpdate(subGraph, &didUpdateGraph);
	
	// update the editor
	AudioUnit theEffect;
	AUGraphNodeInfo(subGraph, newEffectNode, NULL, &theEffect);
	if (effectEditor)
	{
		[effect1Editor setAudioUnit:theEffect];
	}
	
	// now get rid of the old effect node
	AUGraphRemoveNode(subGraph, effect1Node);
	effect1Node = newEffectNode;
	
	// change the preset manager
	effect1PresetManager = [[AUPresetManager alloc] initWithGraph:subGraph node:effect1Node];
	[effect1PresetManager setDelegate:self];
	
	// update patch menu
	[self updatePresetMenu:effect1PresetPopup usingPresetManager:effect1PresetManager];
	
	// update name
	[self updateSelectedEffect1Name];
}
/**************************/
// update the appropriate popup menu
/**************************/
- (void)updatePresetMenuWithManager:(AUPresetManager *)manager
{
	if (manager == synthPresetManager)
		[self updatePresetMenu:synthPresetPopup usingPresetManager:synthPresetManager];
	else if (manager == effectPresetManager)
		[self updatePresetMenu:effectPresetPopup usingPresetManager:effectPresetManager];
	else if (manager == effect1PresetManager)
		[self updatePresetMenu:effect1PresetPopup usingPresetManager:effect1PresetManager];
}
/**************************/
// update the preset popup menu when the load is done
/**************************/
- (IBAction)synthSelected:(id)sender
{
#ifdef DEBUG_NA
	NSLog(@"synthSelected");
#endif
}
/******************************/
- (IBAction)effectSelected:(id)sender
{
#ifdef DEBUG_NA
	NSLog(@"effectSelected");
#endif
}
/******************************/
- (IBAction)effect1Selected:(id)sender
{
#ifdef DEBUG_NA
	NSLog(@"effect1Selected\n");
#endif
}	
/******************************/
- (void)presetDidChangeForAudioUnit:(AudioUnit)unit manager:(AUPresetManager *)manager
{
#ifdef DEBUG_NA
	NSLog(@"PRESET DID CHANGE\n");
#endif
	if (manager == synthPresetManager)
		[self updatePresetMenu:synthPresetPopup usingPresetManager:synthPresetManager];
	else if (manager == effectPresetManager)
		[self updatePresetMenu:effectPresetPopup usingPresetManager:effectPresetManager];
	else if (manager == effect1PresetManager)
		[self updatePresetMenu:effect1PresetPopup usingPresetManager:effect1PresetManager];
}
/******************************/
- (IBAction)synthPresetSelected:(id)sender
{
//     if (![sender conformsToProtocol:@protocol(NSMenuItem)])
//		return;
    if (![sender isKindOfClass:[NSMenuItem class]]) return;
	
	BOOL loaded = NO;
	id obj = [sender representedObject];
	if (obj == nil)
	{
		// set the audio unit to a user preset with the menu item's name
		[synthPresetManager setPresetName:[sender title]];
	}
	else if ([obj isKindOfClass:[NSNumber class]])
	{
		// factory preset
		loaded = [synthPresetManager loadFactoryPresetWithNumber:[obj integerValue]];
	}
	else if ([obj isKindOfClass:[NSString class]])
	{
		// user preset
		loaded = [synthPresetManager loadPresetWithPath:obj];
	}
	
	if (loaded && synthEditor)
		[synthEditor reloadEditorView];
}
/******************************/
- (IBAction)effectPresetSelected:(id)sender
{
//	if (![sender conformsToProtocol:@protocol(NSMenuItem)])
//		return;
    if (![sender isKindOfClass:[NSMenuItem class]]) return;
	BOOL loaded = NO;
	id obj = [sender representedObject];
	if (obj == nil)
	{
		// set the audio unit to a user preset with the menu item's name
		[effectPresetManager setPresetName:[sender title]];
	}
	else if ([obj isKindOfClass:[NSNumber class]])
	{
		// factory preset
		loaded = [effectPresetManager loadFactoryPresetWithNumber:[obj integerValue]];
	}
	else if ([obj isKindOfClass:[NSString class]])
	{
		// user preset
		loaded = [effectPresetManager loadPresetWithPath:obj];
	}
	
	if (loaded && effectEditor)
		[effectEditor reloadEditorView];
}
/******************************/
- (IBAction)effect1PresetSelected:(id)sender
{
//	if (![sender conformsToProtocol:@protocol(NSMenuItem)])
//		return;
    if (![sender isKindOfClass:[NSMenuItem class]]) return;
	
	BOOL loaded = NO;
	id obj = [sender representedObject];
	if (obj == nil)
	{
		// set the audio unit to a user preset with the menu item's name
		[effect1PresetManager setPresetName:[sender title]];
	}
	else if ([obj isKindOfClass:[NSNumber class]])
	{
		// factory preset
		loaded = [effect1PresetManager loadFactoryPresetWithNumber:[obj integerValue]];
	}
	else if ([obj isKindOfClass:[NSString class]])
	{
		// user preset
		loaded = [effect1PresetManager loadPresetWithPath:obj];
	}
	
	if (loaded && effect1Editor)
		[effect1Editor reloadEditorView];
}
/******************************/

- (IBAction)saveSynthPreset:(id)sender
{
	[synthPresetManager setParentWindow:[synthPopup window]];
    if ([[NSApp currentEvent] modifierFlags] & NSEventModifierFlagOption)
		[synthPresetManager savePresetAnywhere];
	else
		[synthPresetManager savePreset];
}
/******************************/
- (IBAction)loadSynthPreset:(id)sender
{
	[synthPresetManager setParentWindow:[synthPopup window]];
	[synthPresetManager loadPreset];
}
/******************************/
- (IBAction)saveEffectPreset:(id)sender
{
	[effectPresetManager setParentWindow:[synthPopup window]];
    if ([[NSApp currentEvent] modifierFlags] & NSEventModifierFlagOption)
		[effectPresetManager savePresetAnywhere];
	else
		[effectPresetManager savePreset];
}
/******************************/
- (IBAction)saveAsSynthPreset:(id)sender
{
	[synthPresetManager forceSave];
}
/******************************/
- (IBAction)saveAsEffectPreset:(id)sender
{
	[effectPresetManager forceSave];
}
/******************************/
- (IBAction)saveAsEffect1Preset:(id)sender
{
	[effect1PresetManager forceSave];
}
/******************************/
- (IBAction)loadEffectPreset:(id)sender
{
	[effectPresetManager setParentWindow:[synthPopup window]];
	[effectPresetManager loadPreset];
}
/******************************/
- (IBAction)saveEffect1Preset:(id)sender
{
	[effect1PresetManager setParentWindow:[synthPopup window]];
    if ([[NSApp currentEvent] modifierFlags] & NSEventModifierFlagOption)
		[effect1PresetManager savePresetAnywhere];
	else
		[effect1PresetManager savePreset];
}
/******************************/
- (IBAction)loadEffect1Preset:(id)sender
{
	[effect1PresetManager setParentWindow:[synthPopup window]];
	[effect1PresetManager loadPreset];
	
}

/******************************/
/******************************/

/******************************/
- (void)resetThisAudioUnit
{
	NSData *componentDescData;
	[self tearDownAudio];
	
	effectIsSelected = YES;
	componentDescData = [NSData dataWithBytes:effectsBuffer length:20];
	[componentDescData getBytes:&selectedEffect length:20];
	effect1IsSelected = YES;
	componentDescData = [NSData dataWithBytes:effects1Buffer length:20];
	[componentDescData getBytes:&selectedEffect1 length:20];
	synthIsSelected = YES;
	componentDescData = [NSData dataWithBytes:synthBuffer length:20];
	[componentDescData getBytes:&selectedSynth length:20];
	[bypassEffectCheckbox setState:NO];
	[bypassEffect1Checkbox setState:YES];	
	effectIsBypassed = YES;
	effect1IsBypassed = YES;
	[self updateMenus];
	
// THIS NEEDS TO BE FIXED.......	
//	[self setupAudio];
//	[self updateSelectedSynthName];
//	[self updateSelectedEffectName];
//	[self updateSelectedEffect1Name];

}
/******************************/
- (IBAction)editSynthClicked:(id)sender
{
	if (!synthEditor || ![synthEditor window])
	{
		AudioUnit theSynth;
		AUGraphNodeInfo(subGraph, synthNode, NULL, &theSynth);

		synthEditor = [AUEditController editorForAudioUnit:theSynth];
        
        [synthEditor setTitle:[self getSynthName]];


	}
}
/******************************/
- (IBAction)editEffectClicked:(id)sender
{
	if (!effectEditor || ![effectEditor window])
	{
		AudioUnit theEffect;
		AUGraphNodeInfo(subGraph, effectNode, NULL, &theEffect);
		effectEditor = [AUEditController editorForAudioUnit:theEffect];
	      
        [self updateSelectedEffectName];
	
		
	}
}
/******************************/
- (IBAction)editEffect1Clicked:(id)sender
{
	if (!effect1Editor || ![effect1Editor window])
	{
		AudioUnit theEffect;
		AUGraphNodeInfo(subGraph, effect1Node, NULL, &theEffect);
		effect1Editor = [AUEditController editorForAudioUnit:theEffect];
		
	}
}
/******************************/
- (IBAction)bypassEffect1Clicked:(id)sender
{
	BOOL effect1WasBypassed = effect1IsBypassed;
	effect1IsBypassed = !effect1IsBypassed;
	[bypassEffect1Checkbox setIntValue:effect1IsBypassed];
	
	if (effect1WasBypassed)
	{
		// add effect back into graph chain
		if (effectIsBypassed) {
			AUGraphDisconnectNodeInput(subGraph, outputNode, 0);
			AUGraphConnectNodeInput(subGraph, synthNode, 0, effect1Node, 0);
			AUGraphConnectNodeInput(subGraph, effect1Node, 0, outputNode, 0);
		}
		else {
			AUGraphDisconnectNodeInput(subGraph, outputNode, 0);
			AUGraphConnectNodeInput(subGraph, effectNode, 0, effect1Node, 0);
			AUGraphConnectNodeInput(subGraph, effect1Node, 0, outputNode, 0);
		}
	}
	if (effect1IsBypassed)
	{
		// remove effect from graph chain
		if (effectIsBypassed) {
			AUGraphDisconnectNodeInput(subGraph, outputNode, 0);
			AUGraphDisconnectNodeInput(subGraph, effect1Node, 0);
			AUGraphConnectNodeInput(subGraph, synthNode, 0, outputNode, 0);
		}
		else {
			AUGraphDisconnectNodeInput(subGraph, outputNode, 0);
			AUGraphDisconnectNodeInput(subGraph, effect1Node, 0);
			AUGraphDisconnectNodeInput(subGraph, effectNode, 0);
			AUGraphConnectNodeInput(subGraph, synthNode, 0, effectNode, 0);
			AUGraphConnectNodeInput(subGraph, effectNode, 0, outputNode, 0);
		}
	}	
	// now update the graph
	Boolean didUpdateGraph;
	AUGraphUpdate(subGraph, &didUpdateGraph);
}
/********************************/
// this actually removes the effect unit from the graph, instead of
// toggling the bypass audio unit property
- (IBAction)bypassEffectClicked:(id)sender
{
	BOOL effectWasBypassed = effectIsBypassed;
	effectIsBypassed = !effectIsBypassed;
	[bypassEffectCheckbox setIntValue:effectIsBypassed];
	
	if (effectWasBypassed)
	{
		// add effect back into graph chain
		if (effect1IsBypassed) {
			AUGraphDisconnectNodeInput(subGraph, outputNode, 0);
			AUGraphConnectNodeInput(subGraph, synthNode, 0, effectNode, 0);
			AUGraphConnectNodeInput(subGraph, effectNode, 0, outputNode, 0);
		}
		else {
			AUGraphDisconnectNodeInput(subGraph, effect1Node, 0);
			AUGraphConnectNodeInput(subGraph, synthNode, 0, effectNode, 0);
			AUGraphConnectNodeInput(subGraph, effectNode, 0, effect1Node, 0);
		}
	}
	if (effectIsBypassed)
	{
		// remove effect from graph chain
		if (effect1IsBypassed) {
			AUGraphDisconnectNodeInput(subGraph, outputNode, 0);
			AUGraphDisconnectNodeInput(subGraph, effectNode, 0);
			AUGraphConnectNodeInput(subGraph, synthNode, 0, outputNode, 0);
		}
		else {
			AUGraphDisconnectNodeInput(subGraph, effect1Node, 0);
			AUGraphDisconnectNodeInput(subGraph, effectNode, 0);
			AUGraphConnectNodeInput(subGraph, synthNode, 0, effect1Node, 0);
			AUGraphConnectNodeInput(subGraph, effect1Node, 0, outputNode, 0);
		}
	}	
	// now update the graph
	Boolean didUpdateGraph;
	AUGraphUpdate(subGraph, &didUpdateGraph);
}

/*******************************/
#pragma mark SETTING INSTRUMENTS
/*******************************/
- (UInt32)instrumentCount
{
    OSErr		result;
    AudioUnit   synthUnit;
    UInt32		count;
    UInt32		size = sizeof (count);

    result = AUGraphNodeInfo (subGraph, synthNode, NULL, &synthUnit);
    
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
/*******************************/
- (MusicDeviceInstrumentID)instrumentIDAtIndex:(UInt32)index
{
    OSErr 						result;
    AudioUnit					synthUnit;
    MusicDeviceInstrumentID 	instrumentID;
    UInt32						size = sizeof (instrumentID);
#ifdef DEBUG_NA
	NSLog(@"instrumentAtIndex\n");
#endif	
    result = AUGraphNodeInfo (subGraph, synthNode, NULL, &synthUnit);    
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
#ifdef DEBUG_NA
	NSLog(@"nameOfInstrument\n");
#endif	
    AUGraphNodeInfo (subGraph, synthNode, NULL, &synthUnit);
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
/*******************************/
+ (MIDIInstrument)instrumentIDToInstrument:(MusicDeviceInstrumentID)instrumentID
{
    MIDIInstrument instrument;    
    instrument.bankSelectMSB = (instrumentID >> 16) & 0x7F;
    instrument.bankSelectLSB = (instrumentID >> 8)  & 0x7F;
    instrument.programChange = instrumentID         & 0x7F;    
    return instrument;
}
/*******************************/
/*******************************/
+ (MIDIInstrumentKH)instrumentIDToInstrumentKH:(MusicDeviceInstrumentID)instrumentID
{
    MIDIInstrumentKH instrument;    
    instrument.bankData = (instrumentID >> 8) & 0x7FFF;
    instrument.programChange = instrumentID         & 0x7F;    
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
/*******************************/
- (void)setInstrument:(MusicDeviceInstrumentID)instrumentID forChannel:(int)channel
{
    AudioUnit		synthUnit;
    MIDIInstrument	instrument;
    AUGraphNodeInfo (subGraph, synthNode, NULL, &synthUnit);
#ifdef DEBUG_NA
	NSLog(@"newInstrument %d on channel %d\n", instrumentID, channel);
	NSLog(@"Synthesizer is %@\n", [self getSynthName]);
#endif		
		instrument = [AudioSystem instrumentIDToInstrument:instrumentID];
		MusicDeviceMIDIEvent (synthUnit, 0xB0 | channel, 0x00, instrument.bankSelectMSB, 0);
		MusicDeviceMIDIEvent (synthUnit, 0xB0 | channel, 0x20, instrument.bankSelectLSB, 0);
		MusicDeviceMIDIEvent (synthUnit, 0xC0 | channel, instrument.programChange, 0, 0);
		channelInstrument[channel] = instrumentID;
		[[NSNotificationCenter defaultCenter] postNotificationName:@"instrumentChanged" object:self];
}
/*******************************/
#pragma mark EFFECTS CONTROLS
/*******************************/
/*******************************/
- (void)setPanningLocation:(int)location
{
//    AudioUnit mixerUnit;
//    AUGraphGetNodeInfo (subGraph, mixerNode, NULL, NULL, NULL, &mixerUnit);
//	AudioUnitSetParameter (mixerUnit, kAudioUnitParameterUnit_Pan, kAudioUnitScope_Global, 0, location, 0);
#ifdef DEBUG_NA
	NSLog(@"setPanningLocation\n");
#endif
    AudioUnit outputUnit;
    AUGraphNodeInfo (subGraph, outputNode, NULL, &outputUnit);
	AudioUnitSetParameter (outputUnit, kAudioUnitParameterUnit_Pan, kAudioUnitScope_Global, 0, location, 0);
}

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
		if (supportsQuarterTones) {
			AUGraphNodeInfo (subGraph, synthNode, NULL, &synthUnit);    
			if (index % 4 == 2) {
				[self pitchBend:&synthUnit :channel :80];
			}
			else if (index % 4 == 1) {
				[self pitchBend:&synthUnit :channel :72];
			}
			else if (index % 4 == 3) {
				[self pitchBend:&synthUnit :channel :88];
			}
			err = MusicDeviceMIDIEvent(synthUnit, message[0], message[1], message[2], 0);
		}
		else {
			[self handleMIDIMessage:message ofSize:3];
		}
		microtoneArray[index][channel] = midiPitch;
	}
}
/*******************************/
- (void)pitchBend:(AudioUnit *)sUnit :(int)channel :(short)value
{
	ComponentResult err;
	UInt32 pitchChange = kAUGroupParameterID_PitchBend | channel;
	err = MusicDeviceMIDIEvent(*sUnit, pitchChange, 0, value, 0);
}
/*******************************/
- (void)centrePitchBend:(AudioUnit *)sUnit :(int)channel
{
	ComponentResult err;
	UInt32 pitchChange = kAUGroupParameterID_PitchBend | channel;
	err = MusicDeviceMIDIEvent(*sUnit, pitchChange, 0, 64, 0);
}
/*******************************/
#define PITCHBEND 0xe0
/*******************************/
- (void)auChangePitchBend:(int)midiValue :(int)channel
{
    AudioUnit		synthUnit;
	ComponentResult err;
	UInt32 pitchChange = PITCHBEND | (channel - 1);
//	int OSValue = ( midiValue << 7 );
	AUGraphNodeInfo (subGraph, synthNode, NULL, &synthUnit);    
	err = MusicDeviceMIDIEvent(synthUnit, pitchChange, 0, midiValue, 0);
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
	microtoneArray[index][channel] = 0;
	if (supportsQuarterTones) {
		AUGraphNodeInfo (subGraph, synthNode, NULL, &synthUnit);    
		if (index % 4 != 0) {
			[self centrePitchBend:&synthUnit :channel];
		}
		err = MusicDeviceMIDIEvent (synthUnit, message[0], message[1], message[2], 0);
	}
	else {
		[self handleMIDIMessage:message ofSize:3];
	}
	microtoneArray[index][channel] = 0;
}

/*******************************/
- (void)handleMIDIMessage:(Byte*)message ofSize:(int)size
{
    AudioUnit		synthUnit;
    BOOL			instrumentChanged = NO;
	ComponentResult err;
	err = AUGraphNodeInfo (subGraph, synthNode, NULL, &synthUnit);
	
#ifdef DEBUG_NA
	NSLog(@"AU handleMIDIMessage %d \n", err);
#endif
	
	MusicDeviceMIDIEvent (synthUnit, message[0], message[1], message[2], 0);
    if ((message[0] & 0xF0) == 0xC0) {
        int channel = message[0] & 0x0F;
		if ([self allowsPatchChanges]) {
			MIDIInstrument instrument = [AudioSystem instrumentIDToInstrument:channelInstrument[channel]];
			instrument.programChange = message[1];
			channelInstrument[channel] = [AudioSystem instrumentToInstrumentID:instrument];
			instrumentChanged = YES;			
		}
    }
    else if ((message[0] & 0xF0) == 0xB0) {
        int channel = message[0] & 0x0F;        
		if ([self allowsPatchChanges]) {
			if (message[1] == 0x00) {
				MIDIInstrument instrument = [AudioSystem instrumentIDToInstrument:channelInstrument[channel]];
				instrument.bankSelectMSB = message[2];
				channelInstrument[channel] = [AudioSystem instrumentToInstrumentID:instrument];
				instrumentChanged = YES;
			}
			else if (message[1] == 0x20) {
				MIDIInstrument instrument = [AudioSystem instrumentIDToInstrument:channelInstrument[channel]];
				instrument.bankSelectLSB = message[2];
				channelInstrument[channel] = [AudioSystem instrumentToInstrumentID:instrument];
				instrumentChanged = YES;
			}
		}
    }
    if (instrumentChanged)
        [[NSNotificationCenter defaultCenter] postNotificationName:@"instrumentChanged" object:self];
}
/*******************************/
UInt8 midiChannelInUse = 0;
- (void)playATune
{
	register int i;
	OSStatus result;
    AudioUnit		synthUnit;
    AUGraphNodeInfo (subGraph, synthNode, NULL, &synthUnit);
	for ( i = 0; i < 13; i++) {
		UInt32 noteNum = i + 60;
		UInt32 onVelocity = 100;
		UInt32 noteOnCommand = 	MIDI_NOTEON | midiChannelInUse;
				
		result = MusicDeviceMIDIEvent(synthUnit, noteOnCommand, noteNum, onVelocity, 0);
		// sleep for a second
		usleep (0.1 * 1000 * 1000);		
		result = MusicDeviceMIDIEvent(synthUnit, noteOnCommand, noteNum, 0, 0);
	}
home:
		NSLog(@"playback Error...\n");
}
/*******************************/
- (BOOL)allowsPatchChanges
{
	const AudioComponentDescription *description = [self synthComponentDescription];
	if (description) {
		if  ((description->componentManufacturer == 'appl') || (description->componentManufacturer == 'Synf')){
			return YES;
		}
	}
	return YES;  // FOR NOW -- ALWAYS RETURN YES...
}
/*******************************/
- (void)getAUSynth:(AudioUnit *)theSynth
{
	AUGraphNodeInfo(subGraph, synthNode, NULL, theSynth);
}

/*******************************/
- (DLSController *)dlsController { return dlsController; }
/*******************************/
- (void)halt
{
/*
	Boolean test1 = YES;
	Boolean test2 = YES;
	if (subGraph) {
		AUGraphIsInitialized(subGraph, &test1);
		AUGraphIsRunning(subGraph, &test2);
		if (test1 && test2) AUGraphStop(subGraph);
	}
*/
}
/*******************************/
- (void)resume 
{
/*
    Boolean test1 = YES;
	Boolean test2 = YES;
	if (subGraph) {
		AUGraphIsInitialized(subGraph, &test1);
		AUGraphIsRunning(subGraph, &test2);
		if (test1 && !test2) AUGraphStart(subGraph);
	}
*/
}
/*******************************/
/**************************/
/******* AU ROUTINES ******/
/**************************/
/*******************************/
- (NSString *)auInstrumentNameOnChannel:(int)channel
{
	return [self nameOfInstrument:[self currentInstrumentOnChannel:channel-1]];
}
/**************************/
- (void)auSelectInstrumentWithPatchNum:(int)patch :(int)bank onChannel:(int)channel
{	
	MusicDeviceInstrumentID instrumentID = patch-1;
	int count = [self instrumentCount];
	if (patch > count) instrumentID = 0;
	if (bank > 0) instrumentID += (bank << 8);
	[self setInstrument:instrumentID forChannel:channel-1];
}
/**************************/
- (void)auPlayScreenNote:(int)pitch :(int)vel :(int)channel
{
	Byte message[3];
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = vel;
	auLastNoteOn = pitch;
	[self handleMIDIMessage:message ofSize:3];
}
/**************************/
- (void)auTurnChannelNoteOn:(int)pitch :(int)vel :(int)channel
{
	Byte message[3];
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = vel;
	[self handleMIDIMessage:message ofSize:3];
}
/**************************/
- (void)auTurnChannelNoteOff:(int)pitch :(int)channel
{
	Byte message[3];
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = 0;
	[self handleMIDIMessage:message ofSize:3];
}
/**************************/
- (void)auTurnChannelNoteOnFrac:(int)pitch :(int)vel :(int)channel :(float)fraction
{
	Byte message[3];
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = vel;
	[self startNote:message ofSize:3 withFraction:fraction];
}
/**************************/
- (void)auTurnChannelNoteOffFrac:(int)pitch :(int)channel :(float)fraction
{
	Byte message[3];
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = pitch;
	message[2] = 0;
	[self stopNote:message ofSize:3 withFraction:fraction];
}
/**************************/
- (void)auChangePatch:(int)patch :(int)channel
{
	Byte message[3];
	if ([self allowsPatchChanges]) {
		message[0] = MIDI_PROGRAM + (channel-1);
		message[1] = patch-1;
		[self handleMIDIMessage:message ofSize:2];
	}
}
/*******************************/
- (void)auChangeBank:(int)bank forChannel:(int)channel
{
	Byte message[3];
	if ([self allowsPatchChanges]) {
		message[0] = MIDI_CONTROL + (channel-1);
		message[1] = 0x00;
		message[2] = bank;  // this is reversed from DLS -- uses MSB rather than LSB
		[self handleMIDIMessage:message ofSize:3];
		message[1] = 0x20;
		message[2] = 0;
		[self handleMIDIMessage:message ofSize:3];
	}
}
/**************************/
- (void)auChangePanLocation:(int)bearing :(int)channel
{
	Byte message[3];
	message[0] = MIDI_CONTROL + (channel-1);
	message[1] = PAN_CODE;
	message[2] = bearing;
	[self handleMIDIMessage:message ofSize:3];	
}
/**************************/
- (void)auChangeController:(int)whichController :(int)value :(int)channel
{
	Byte message[3];
	message[0] = MIDI_CONTROL + (channel-1);
	message[1] = whichController;
	message[2] = value;
	[self handleMIDIMessage:message ofSize:3];	
}
/**************************/
- (void)auChangeVolume:(int)volume :(int)channel
{
	Byte message[3];
	message[0] = MIDI_CONTROL + (channel-1);
	message[1] = VOLUME_CONTROL;
	message[2] = volume;
	[self handleMIDIMessage:message ofSize:3];	
}
/**************************/
- (void)auChangePedal:(int)value :(int)channel
{

	Byte message[3];
	message[0] = MIDI_CONTROL + (channel-1);
	message[1] = SUSTAIN_PEDAL;
	message[2] = value;
	[self handleMIDIMessage:message ofSize:3];	
}
/**************************/
- (void)auAllNotesOff
{
	Byte message[2];
	message[0] = MIDI_ALLNOTESOFF;
	message[1] = 0;
	[self handleMIDIMessage:message ofSize:2];	
}
/**************************/

- (void)auPlayNote:(int)keyNum :(int)vel :(int)channel for:(float)dur
{
	NSNumber *aNum = [NSNumber numberWithInt:keyNum];
	NSTimer *timer;
	Byte message[3];
	auLastChannel = channel;
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = keyNum;
	message[2] = DEFAULT_DLS_VEL;
	[self handleMIDIMessage:message ofSize:3];
	timer = [NSTimer scheduledTimerWithTimeInterval:(NSTimeInterval)dur target:self 
										   selector:@selector(auDonePlayNoteFor:) userInfo:aNum repeats:NO];	
}
/**************************/
- (void)auDonePlayNoteFor:(NSTimer *)timer
{
	NSNumber *aNumber = [timer userInfo];
	Byte message[3];
	message[0] = MIDI_NOTEON | (auLastChannel-1);
	message[1] = [aNumber intValue];
	message[2] = 0;
	[self handleMIDIMessage:message ofSize:3];
}
/**************************/
- (void)auPlayPercussion:(int)pitch :(int)kit :(int)onChannel
{
#ifdef DEBUG_NA
	NSLog(@"AU playPercussion %d - Not implemented...\n", pitch);
#endif
	[self auPlayNote:pitch :80 :onChannel for:0.5];

}
/**************************/
- (BOOL)auAllowsPatchChanges
{
	return [self allowsPatchChanges];
}
/**************************/
- (void)auLastNoteOff:(int)channel
{
	Byte message[3];
	message[0] = MIDI_NOTEON | (channel-1);
	message[1] = auLastNoteOn;
	message[2] = 0;	
	[self handleMIDIMessage:message ofSize:3];
}
/**************************/
@end

