/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "AudioSystem.h"
#import "AUEditController.h"
#import "AUPresetManager.h"
#import "Controller.h"
#import "DLSController.h"
#import "localStrings.h"

#define QUICKTIME_INSTRUMENT @"Quicktime Music Synthesizer"
#define NAPROGM @"NAProGM"
#define BANK_PATH @"/Audio/Sounds/Banks"
#define PREFERENCES [[NSApp delegate] getPreferences]
#define CONTROLLER [NSApp delegate]
#define DLSAUDIOSYSTEM [dlsController dlsAudioSystem]
/*******************************/

extern NSSavePanel *saveReq;
extern NSOpenPanel *openReq;

//#define DEBUG_NA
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
- (int)indexToInsertItemWithTitle:(NSString *)title sortedInMenu:(NSMenu *)menu;
- (void)updatePopup:thePopup withComponentType:(OSType)componentType selected:(ComponentDescription *)selectedDesc itemAction:(SEL)itemAction resetMenuFirst:(BOOL)resetMenuFirst;
- (void)updatePresetMenu:(NSPopUpButton *)popupMenu usingPresetManager:(AUPresetManager *)manager;
- (void)updateMenus;

- (void)presetDidChangeForAudioUnit:(AudioUnit)unit manager:(AUPresetManager *)manager;

- (NSArray *)nameComponentsForComponentWithDescription:(const ComponentDescription *)scd;
- (void)synthComponentSelected:(id)sender;
- (void)effectComponentSelected:(id)sender;
- (void)effect1ComponentSelected:(id)sender;

- (const ComponentDescription *)synthComponentDescription;
- (const ComponentDescription *)effectComponentDescription;
- (const ComponentDescription *)effect1ComponentDescription;

- (void)updateSelectedSynthName;
- (void)updateSelectedEffectName;
- (void)updateSelectedEffect1Name;

@end
/**************************/
/**************************/

@implementation AudioSystem

/**************************/
/**************************/
static long synthBuffer[5] = { 0x61756d75, 0x646c7320, 0x6170706c, 0x10000000, 0x0001003b};
static long effectsBuffer[5] = {0x61756678, 0x6d726576, 0x6170706c, 0x10000000, 0x0001005a};
static long effects1Buffer[5] = {0x61756678, 0x6d726576, 0x6170706c, 0x10000000, 0x00010047};
#define NOTE_ARRAY_SIZE 512
static NoteInstanceID microtoneArray[NOTE_ARRAY_SIZE][NUMCHANS];


static BOOL supportsQuarterTones = YES;

/*******************************/
#pragma mark INITIALIZATIONS & DEALLOC
/*******************************/
- (id)init
{
	int i, j;
	[NSBundle loadNibNamed:@"AUMain.nib" owner:self];
	for (i = 0; i < NOTE_ARRAY_SIZE; i++) {
		for (j= 0; j < NUMCHANS; j++) {
			microtoneArray[i][j] = 0;
		}
	}	
    return self;
}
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
		[[NSApp delegate] updateAllTracks];
	}
}
/*******************************/
- (void)setDLSController:(DLSController *)c 
{ 
	dlsController = c;
}
/*******************************/
- (void)dealloc
{	

	[synthEditor release];
	[effectEditor release];
	[effect1Editor release];
	[dlsSynthEditor release];
	
	[synthPresetManager release];
	[effectPresetManager release];
	[effect1PresetManager release];
	
	[self tearDownAudio];
	[super dealloc];
}
/*******************************/
- (BOOL)getReverbMode
{
	return [reverbEngaged state]; 
}
/*******************************/
- (void)awakeFromNib
{	
	NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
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
		[componentDescData getBytes:&selectedEffect1 length:sizeof selectedEffect1];
	}
	else {
		effect1IsSelected = YES;
		componentDescData = [NSData dataWithBytes:effects1Buffer length:20];
		[componentDescData getBytes:&selectedEffect1 length:20];
	}
	componentDescData = [defaults dataForKey:SYNTH_COMPONENT_KEY];
	synthIsSelected = NO;
	if (componentDescData)
	{
		synthIsSelected = YES;
		[componentDescData getBytes:&selectedSynth length:sizeof selectedSynth];
	}
	else {
		synthIsSelected = YES;
		componentDescData = [NSData dataWithBytes:synthBuffer length:20];
		[componentDescData getBytes:&selectedSynth length:20];
	}
	effectIsBypassed = [bypassEffectCheckbox state];
	effect1IsBypassed = [bypassEffect1Checkbox state];	
	[self updateMenus];
	[self buildSoundFonts];
	[audioUnitPanel setFrameAutosaveName:@"AudioUnitPanel"];
	[audioUnitPanel setFloatingPanel:YES];
	[audioUnitPanel setDelegate:[NSApp delegate]];
	[[NSNotificationCenter defaultCenter]
	 addObserver:self selector:@selector(audioSystemInstrumentChanged:)
	 name:@"instrumentChanged" object:self];
}
/*******************************/
- (void)showAudioUnitPanel:(id)sender
{
	if ([audioUnitPanel isVisible]) [audioUnitPanel orderOut:self];
	else [audioUnitPanel orderFront:sender];
}
/*******************************/
- (NSPanel *)audioUnitPanel { return audioUnitPanel; }
/*******************************/
#pragma mark SETTING UP AUDIO
/*******************************/
- (AUNode)setupAudioInMainGraph:(AUGraph)graph
{
	int i;
	OSStatus err;
	ComponentDescription desc;
	AUGraphNewNodeSubGraph(graph, &subGraphNode);
	AUGraphGetNodeInfoSubGraph(graph, subGraphNode, &subGraph);  // keep the subGraph around	
#ifdef DEBUG_NA
	NSLog(@"setupAudio (Audio System)\n");
#endif
	NSData *descData;
	if (![self synthComponentDescription])
	{
		descData = [[[[synthPopup itemAtIndex:1] submenu] itemAtIndex:0] representedObject];
		[descData getBytes:&selectedSynth length:sizeof selectedSynth];
		[[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY];
		synthIsSelected = YES;
	}
	if (![self effectComponentDescription])
	{
		descData = [[[[effectPopup itemAtIndex:1] submenu] itemAtIndex:0] representedObject];
		[descData getBytes:&selectedEffect length:sizeof selectedEffect];
		[[NSUserDefaults standardUserDefaults] setObject:descData forKey:EFFECT_COMPONENT_KEY];
		effectIsSelected = YES;
	}
	if (![self effect1ComponentDescription])
	{
		descData = [[[[effect1Popup itemAtIndex:1] submenu] itemAtIndex:0] representedObject];
		[descData getBytes:&selectedEffect1 length:sizeof selectedEffect1];
		[[NSUserDefaults standardUserDefaults] setObject:descData forKey:EFFECT1_COMPONENT_KEY];
		effect1IsSelected = YES;
	}
	err = AUGraphNewNode(subGraph, [self synthComponentDescription], 0, NULL, &synthNode);
	err = AUGraphNewNode(subGraph, [self effectComponentDescription], 0, NULL, &effectNode);
	err = AUGraphNewNode(subGraph, [self effect1ComponentDescription], 0, NULL, &effect1Node);
	desc.componentFlags = 0;        
	desc.componentFlagsMask = 0;   
	desc.componentType = kAudioUnitType_Output;
	desc.componentSubType = kAudioUnitSubType_GenericOutput;  // use a generic output device...
	desc.componentManufacturer = kAudioUnitManufacturer_Apple;
	AUGraphNewNode(subGraph, &desc, 0, NULL, &outputNode);
	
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
//	err = AUGraphOpen(subGraph);
//	if (!err) {
//	err = AUGraphInitialize(subGraph);
	// create the preset managers
	synthPresetManager = [[AUPresetManager alloc] initWithGraph:graph node:synthNode];
	[synthPresetManager setDelegate:self];
	effectPresetManager = [[AUPresetManager alloc] initWithGraph:graph node:effectNode];
	[effectPresetManager setDelegate:self];
	effect1PresetManager = [[AUPresetManager alloc] initWithGraph:graph node:effect1Node];
	[effect1PresetManager setDelegate:self];
	AudioUnit theUnit;
	AUGraphGetNodeInfo(subGraph, synthNode, NULL, NULL, NULL, &theUnit);
	[self updatePresetMenu:synthPresetPopup usingPresetManager:synthPresetManager];
	AUGraphGetNodeInfo(subGraph, effectNode, NULL, NULL, NULL, &theUnit);
	[self updatePresetMenu:effectPresetPopup usingPresetManager:effectPresetManager];
	AUGraphGetNodeInfo(subGraph, effect1Node, NULL, NULL, NULL, &theUnit);
	[self updatePresetMenu:effect1PresetPopup usingPresetManager:effect1PresetManager];
	for (i = 0; i < 16; i++) channelInstrument[i] = 0;
#ifdef DEBUG_NA
	NSLog(@"Synthesizer is %@\n", [self getSynthName]);
#endif
	[self updateSelectedSynthName];
	[self updateSelectedEffectName];
	[self updateSelectedEffect1Name];	
	return subGraphNode;
//	if (subGraph) AUGraphStart(subGraph);
}
/*******************************/
- (void)tearDownAudio
{
/*	if (subGraph)
	{
		AUGraphStop(subGraph);
		AUGraphUninitialize(subGraph);
		AUGraphClose(subGraph);
		DisposeAUGraph(subGraph);
		graph = 0;
	}
*/
}
/*******************************/
#pragma mark MENU CONTROLS
/*******************************/
- (int)indexToInsertItemWithTitle:(NSString *)title sortedInMenu:(NSMenu *)menu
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
	int result = [itemTitleArray indexOfObject:title];
	return result;
}

- (void)updatePopup:thePopup withComponentType:(OSType)componentType selected:(ComponentDescription *)selectedDesc itemAction:(SEL)itemAction resetMenuFirst:(BOOL)resetMenuFirst
{
	Handle nameHandle = NewHandle(0);
	int menuIndex;
	if (resetMenuFirst)
	{
		[thePopup removeAllItems];
	}
	
	ComponentDescription cd;
	cd.componentFlags = 0;        
	cd.componentFlagsMask = 0;     
	cd.componentType = componentType;          
	cd.componentSubType = 0;       	
	cd.componentManufacturer = 0;
	int numComponents = CountComponents(&cd);
	if (numComponents > 0)
	{
		Component comp = FindNextComponent (NULL, &cd);
		while (comp != NULL) {
			ComponentDescription theComp;
			GetComponentInfo(comp, &theComp, nameHandle, NULL, NULL);
			comp = FindNextComponent(comp, &cd);
			
			HLock(nameHandle);
			NSString *compName = [NSString stringWithCString:(*nameHandle)+1 length:GetHandleSize(nameHandle)-1];
			HUnlock(nameHandle);
			NSArray *nameComponents = [compName componentsSeparatedByString:@": "];
			NSString *mfgName;
			if ([nameComponents count]) {
				mfgName = [nameComponents objectAtIndex:0];
				if ([nameComponents count] > 1) compName = [nameComponents objectAtIndex:1];
				
				// look for a menu item with the manufacturer's name
				id<NSMenuItem> mfgItem = [thePopup itemWithTitle:mfgName];
				if (!mfgItem)
				{
					// add a mfg submenu
					menuIndex = [self indexToInsertItemWithTitle:mfgName sortedInMenu:[thePopup menu]];
					if (menuIndex >=0) {
						mfgItem = [[thePopup menu] insertItemWithTitle:mfgName action:NULL keyEquivalent:@"" atIndex:menuIndex];
						NSMenu *newSubmenu = [[NSMenu alloc] initWithTitle:mfgName];
						[mfgItem setSubmenu:newSubmenu];
					}
				}				
				// add an item to the mfg's submenu
				NSMenu *submenu = [mfgItem submenu];
				menuIndex = [self indexToInsertItemWithTitle:compName sortedInMenu:submenu];
				if (menuIndex >= 0) {
					id<NSMenuItem> newItem = [submenu insertItemWithTitle:compName action:itemAction keyEquivalent:@"" atIndex:menuIndex];
					[newItem setRepresentedObject:[NSData dataWithBytes:&theComp length:sizeof theComp]];
					[newItem setTarget:self];
				}
			}
		}
	}
	DisposeHandle(nameHandle);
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
	id<NSMenuItem> newItem;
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
			[newItem setRepresentedObject:[NSNumber numberWithInt:[manager presetNumberForFactoryPresetWithName:presetName]]];
			[newItem setTarget:self];			
		}
	}
	
	// user presets
	NSArray *userPresets = [manager userPresets];
	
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
		id<NSMenuItem> item =[menu itemWithTitle:currentPresetName];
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
- (NSArray *)nameComponentsForComponentWithDescription:(const ComponentDescription *)scd
{
	Handle nameHandle = NewHandle(0);
	ComponentDescription cd;
	cd.componentFlags = 0;        
	cd.componentFlagsMask = 0;     
	cd.componentType = scd->componentType;          
	cd.componentSubType = 0;
	cd.componentManufacturer = 0;
	Component comp = FindNextComponent(NULL, &cd);
	do
	{
		ComponentDescription theComp;
		OSErr err = GetComponentInfo(comp, &theComp, nameHandle, NULL, NULL);
		comp = FindNextComponent(comp, &cd);
		
		// skip bad components
		if (err || GetHandleSize(nameHandle) == 0)
			continue;
		
		// is this the droid we're looking for?
		if (theComp.componentType == scd->componentType && theComp.componentSubType == scd->componentSubType && theComp.componentManufacturer == scd->componentManufacturer)
			break;
	} while (comp);
	
	if (GetHandleSize(nameHandle) == 0)
	{
		DisposeHandle(nameHandle);
		return nil;
	}
	
	HLock(nameHandle);
	NSString *compName = [NSString stringWithCString:(*nameHandle)+1 length:GetHandleSize(nameHandle)-1];
	DisposeHandle(nameHandle);
	return [compName componentsSeparatedByString:@": "];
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
- (const ComponentDescription *)synthComponentDescription
{
	if (synthIsSelected)
		return (const ComponentDescription *)&selectedSynth;
	return nil;
}
/**************************/
- (const ComponentDescription *)effectComponentDescription
{
	if (effectIsSelected)
		return (const ComponentDescription *)&selectedEffect;
	return nil;
}
/**************************/
- (const ComponentDescription *)effect1ComponentDescription
{
	if (effect1IsSelected)
		return (const ComponentDescription *)&selectedEffect1;
	return nil;
}
/**************************/
- (void)synthComponentSelected:(id)sender
{
	NSData *descData = [sender representedObject];
	[descData getBytes:&selectedSynth length:sizeof selectedSynth];
	[[NSUserDefaults standardUserDefaults] setObject:descData forKey:SYNTH_COMPONENT_KEY];
	// create new node
	AUNode newSynthNode;
	AUGraphNewNode(subGraph, [self synthComponentDescription], 0, NULL, &newSynthNode);
	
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
	AUGraphGetNodeInfo(subGraph, newSynthNode, NULL, NULL, NULL, &theSynth);
	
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
	[synthPresetManager release];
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
	[[NSUserDefaults standardUserDefaults] setObject:descData forKey:EFFECT_COMPONENT_KEY];
	
	// create new node
	AUNode newEffectNode;
	AUGraphNewNode(subGraph, [self effectComponentDescription], 0, NULL, &newEffectNode);
	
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
	AUGraphGetNodeInfo(subGraph, newEffectNode, NULL, NULL, NULL, &theEffect);
	if (effectEditor)
	{
		[effectEditor setAudioUnit:theEffect];
	}
	
	// now get rid of the old effect node
	AUGraphRemoveNode(subGraph, effectNode);
	effectNode = newEffectNode;
	
	// change the preset manager
	[effectPresetManager release];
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
	[[NSUserDefaults standardUserDefaults] setObject:descData forKey:EFFECT1_COMPONENT_KEY];
	
	// create new node
	AUNode newEffectNode;
	AUGraphNewNode(subGraph, [self effect1ComponentDescription], 0, NULL, &newEffectNode);
	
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
	AUGraphGetNodeInfo(subGraph, newEffectNode, NULL, NULL, NULL, &theEffect);
	if (effectEditor)
	{
		[effect1Editor setAudioUnit:theEffect];
	}
	
	// now get rid of the old effect node
	AUGraphRemoveNode(subGraph, effect1Node);
	effect1Node = newEffectNode;
	
	// change the preset manager
	[effect1PresetManager release];
	effect1PresetManager = [[AUPresetManager alloc] initWithGraph:subGraph node:effect1Node];
	[effect1PresetManager setDelegate:self];
	
	// update patch menu
	[self updatePresetMenu:effect1PresetPopup usingPresetManager:effect1PresetManager];
	
	// update name
	[self updateSelectedEffect1Name];
}
/**************************/
// update the appropriate popup menu
- (void)savePresetDidFinishWithReturnCode:(int)returnCode manager:(AUPresetManager *)manager
{
	if (returnCode == NSCancelButton)
		return;
	
	if (manager == synthPresetManager)
		[self updatePresetMenu:synthPresetPopup usingPresetManager:synthPresetManager];
	else if (manager == effectPresetManager)
		[self updatePresetMenu:effectPresetPopup usingPresetManager:effectPresetManager];
	else if (manager == effect1PresetManager)
		[self updatePresetMenu:effect1PresetPopup usingPresetManager:effect1PresetManager];
}
/**************************/
// update the preset popup menu when the load is done
- (void)loadPresetDidFinishWithReturnCode:(int)returnCode manager:(AUPresetManager *)manager
{
	if (returnCode == NSCancelButton)
		return;
	
	if (manager == synthPresetManager)
		[self updatePresetMenu:synthPresetPopup usingPresetManager:synthPresetManager];
	else if (manager == effectPresetManager)
		[self updatePresetMenu:effectPresetPopup usingPresetManager:effectPresetManager];
	else if (manager == effect1PresetManager)
		[self updatePresetMenu:effect1PresetPopup usingPresetManager:effect1PresetManager];
}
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
	if (![sender conformsToProtocol:@protocol(NSMenuItem)])
		return;
	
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
		loaded = [synthPresetManager loadFactoryPresetWithNumber:[obj intValue]];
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
	if (![sender conformsToProtocol:@protocol(NSMenuItem)])
		return;
	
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
		loaded = [effectPresetManager loadFactoryPresetWithNumber:[obj intValue]];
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
	if (![sender conformsToProtocol:@protocol(NSMenuItem)])
		return;
	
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
		loaded = [effect1PresetManager loadFactoryPresetWithNumber:[obj intValue]];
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
	if ([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)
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
	if ([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)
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
	if ([[NSApp currentEvent] modifierFlags] & NSAlternateKeyMask)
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
//CREATE SUBMENUS HERE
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
	[allSoundFonts retain];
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
	id<NSMenuItem> newItem;
	while (iterator = [enum1 nextObject]) {
		title = [[iterator lastPathComponent] stringByDeletingPathExtension];
		newItem = [menu addItemWithTitle:title action:action keyEquivalent:@""];
		[newItem setTarget:self];			
		[newItem setTag:whichTag];				
	}
	[sfPopup insertItemWithTitle:@"Choose SoundFont" atIndex:0];
	[sfPopup selectItemWithTitle:QUICKTIME_INSTRUMENT];
//	[[sfPopup itemAtIndex:currentSoundFontItem] setState:YES];
	[[sfPopup itemAtIndex:1] setState:YES];

}
/*******************************/
/******************************/
/******************************/

/******************************/
- (IBAction)soundFontSelected:(id)sender
{
	int tag = [sender tag];
	[dlsController loadSoundFontInModule:tag];
}
/******************************/
- (IBAction)loadDLSOrchestra:(id)sender
{
    NSArray *files;
    NSArray *orchTypes = [[NSArray allocWithZone:[self zone]] initWithObjects:@"norc", nil];
    if (!openReq) {
        openReq = [[NSOpenPanel openPanel] retain];
        [openReq setDirectory:[[[PREFERENCES directoryOutlet] stringValue] stringByStandardizingPath]];
    }
    [openReq setAllowsMultipleSelection:NO];
    if ([openReq runModalForTypes:orchTypes]) {
        files = [openReq filenames];
		[self readOrchestra:[files objectAtIndex:0]];
	}
}
/****************************************/
- (void)readOrchestra:(NSString *)path
{
 	DLSOrchStruct orch;
//	NSString *rString;
    BOOL success = NO;
    NSUnarchiver *ts = NULL;
    NSData *dataStream;
	dataStream = [[NSData allocWithZone:[self zone]] initWithContentsOfFile:path];	
	if (dataStream) {
		ts = [[NSUnarchiver allocWithZone:[self zone]] initForReadingWithData:dataStream];
		if (ts) {
			[ts decodeValueOfObjCType:"i" at:&orch.version];
			if (orch.version == DLS_FILE_VERSION_1) {
			}
			[ts decodeValueOfObjCType:"i" at:&orch.numModules];
			orch.orchArray = [ts decodeObject];
			[orch.orchArray retain];
			[ts release];
			success = YES;
			[dlsController loadDLSUsing:orch];
		}
	}
	if (!success) {
		NSRunAlertPanel(@"", CANTOPENFILE_STRING, OK_STRING, nil, nil);
	}
}	

/******************************/
- (IBAction)saveDLSOrchestra:(id)sender
{	
	int fontItem;
	DLSOrchStruct orch;
	orch.orchArray = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:DLS_DEFAULT_MODULES];
	orch.version = DLS_FILE_VERSION_1;
	orch.numModules = DLS_DEFAULT_MODULES;
	fontItem = [dlsController getFontItemForMenu:0];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup0 itemTitleAtIndex:fontItem]]];
	fontItem = [dlsController getFontItemForMenu:1];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup1 itemTitleAtIndex:fontItem]]];
	fontItem = [dlsController getFontItemForMenu:2];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup2 itemTitleAtIndex:fontItem]]];
	fontItem = [dlsController getFontItemForMenu:3];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup3 itemTitleAtIndex:fontItem]]];
	fontItem = [dlsController getFontItemForMenu:4];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup4 itemTitleAtIndex:fontItem]]];
	fontItem = [dlsController getFontItemForMenu:5];
	[orch.orchArray addObject:[NSString stringWithString:[soundFontPopup5 itemTitleAtIndex:fontItem]]];
	[self saveOrchestraUsing:orch];
}
/******************************/
- (void)saveOrchestraUsing:(DLSOrchStruct)orch
{
	NSArchiver *ts = NULL;
	NSMutableData *data = [[NSMutableData allocWithZone:[self zone]] initWithCapacity:1024];
	NSString *fileName;

	if (!saveReq) {
		saveReq = [[NSSavePanel savePanel] retain];
		[saveReq setDirectory:[[[PREFERENCES directoryOutlet] stringValue] stringByStandardizingPath]];
	}
	[saveReq setTitle:@"NoteAbility Save DLS Orchestra"];
	[saveReq setRequiredFileType:@"norc"];
	[saveReq setAccessoryView:nil];
	if ([saveReq runModalForDirectory:@"" file:@""]) {
		fileName = [saveReq filename];
		ts = [[NSArchiver allocWithZone:[self zone]] initForWritingWithMutableData:data];
		if (ts) {
			[ts encodeValueOfObjCType:"i" at:&orch.version];
			[ts encodeValueOfObjCType:"i" at:&orch.numModules];
			[ts encodeObject:orch.orchArray];
			[data writeToFile:fileName atomically:YES];
			[ts release];
		}
	}
}

/******************************/
- (IBAction)resetAudioUnits:(id)sender
{
	NSData *componentDescData;
	[synthPresetManager release];
	[effectPresetManager release];
	[effect1PresetManager release];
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
	effectIsBypassed = NO;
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
		[synthEditor release];
		
		AudioUnit theSynth;
		AUGraphGetNodeInfo(subGraph, synthNode, NULL, NULL, NULL, &theSynth);
		synthEditor = [[AUEditController editorForAudioUnit:theSynth] retain];
	}
	[synthEditor showWindow:nil];
}
/******************************/
- (IBAction)editEffectClicked:(id)sender
{
	if (!effectEditor || ![effectEditor window])
	{
		[effectEditor release];
		
		AudioUnit theEffect;
		AUGraphGetNodeInfo(subGraph, effectNode, NULL, NULL, NULL, &theEffect);
		effectEditor = [[AUEditController editorForAudioUnit:theEffect] retain];
	}
	[effectEditor showWindow:nil];
}
/******************************/
- (IBAction)editEffect1Clicked:(id)sender
{
	if (!effect1Editor || ![effect1Editor window])
	{
		[effect1Editor release];
		
		AudioUnit theEffect;
		AUGraphGetNodeInfo(subGraph, effect1Node, NULL, NULL, NULL, &theEffect);
		effect1Editor = [[AUEditController editorForAudioUnit:theEffect] retain];
	}
	[effect1Editor showWindow:nil];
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

    result = AUGraphGetNodeInfo (subGraph, synthNode, NULL, NULL, NULL, &synthUnit);
    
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
    result = AUGraphGetNodeInfo (subGraph, synthNode, NULL, NULL, NULL, &synthUnit);    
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
    AUGraphGetNodeInfo (subGraph, synthNode, NULL, NULL, NULL, &synthUnit);
    result = AudioUnitGetProperty (
        synthUnit, kMusicDeviceProperty_InstrumentName,
        kAudioUnitScope_Global, instrumentID, &name, &size
    );
    if (result == noErr)
        return [NSString stringWithCString:name];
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
    AUGraphGetNodeInfo (subGraph, synthNode, NULL, NULL, NULL, &synthUnit);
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
    AUGraphGetNodeInfo (subGraph, outputNode, NULL, NULL, NULL, &outputUnit);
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
			AUGraphGetNodeInfo (subGraph, synthNode, NULL, NULL, NULL, &synthUnit);    
			if (index % 4 == 2) {
				[self pitchBend:&synthUnit :channel :80];
			}
			else if (index % 4 == 1) {
				[self pitchBend:&synthUnit :channel :72];
			}
			else if (index % 4 == 3) {
				[self pitchBend:&synthUnit :channel :88];
			}
			err = MusicDeviceMIDIEvent (synthUnit, message[0], message[1], message[2], 0);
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
	AUGraphGetNodeInfo (subGraph, synthNode, NULL, NULL, NULL, &synthUnit);    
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
		AUGraphGetNodeInfo (subGraph, synthNode, NULL, NULL, NULL, &synthUnit);    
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
    AUGraphGetNodeInfo (subGraph, synthNode, NULL, NULL, NULL, &synthUnit);
#ifdef DEBUG_NA
	NSLog(@"AU handleMIDIMessage\n");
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
    AUGraphGetNodeInfo (subGraph, synthNode, NULL, NULL, NULL, &synthUnit);
	for ( i = 0; i < 13; i++) {
		UInt32 noteNum = i + 60;
		UInt32 onVelocity = 100;
		UInt32 noteOnCommand = 	MIDI_NOTEON | midiChannelInUse;
				
		require_noerr (result = MusicDeviceMIDIEvent(synthUnit, noteOnCommand, noteNum, onVelocity, 0), home);
		
		// sleep for a second
		usleep (0.1 * 1000 * 1000);
		
		require_noerr (result = MusicDeviceMIDIEvent(synthUnit, noteOnCommand, noteNum, 0, 0), home);
	}
home:
		NSLog(@"playback Error...\n");
}
/*******************************/
- (IBAction)updateTracks:(id)sender
{
	[[NSApp delegate] updateAllTracks];
}
/*******************************/
- (IBAction)updateDLSTracks:(id)sender
{
//	NSString *name = [DLSAUDIOSYSTEM nameOfSoundFont];
	[[NSApp delegate] updateAllDLSTracks];
}
/*******************************/
- (BOOL)allowsPatchChanges
{
	const ComponentDescription *description = [self synthComponentDescription];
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
	AUGraphGetNodeInfo(subGraph, synthNode, NULL, NULL, NULL, theSynth);
}
/*******************************/
- (IBAction)cutoffSliderChanged:(id)sender
{
}
/*******************************/
- (IBAction)reverbSliderChanged:(id)sender
{
	[dlsController reverbSliderChanged:sender];
}
/*******************************/
- (IBAction)changeReverbType:(id)sender
{
	[dlsController changeReverbType:sender];
}
/*******************************/
- (NSSlider *)cutoffSlider {return cutoffSlider;}
- (NSMatrix *)reverbTypeMatrix { return reverbTypeMatrix; }
- (NSSlider *)reverbMixSlider { return reverbMixSlider; }
- (NSButton *)reverbEngaged { return reverbEngaged; }
- (NSTextField *)soundFontName0 { return soundFontName0; }
- (DLSController *)dlsController { return dlsController; }
/***************************************/
- (void)engageReverb:(id)sender
{
	BOOL newState = [sender state];
	if ([CONTROLLER playingScore] == nil) {
		[dlsController changeReverbMode:sender];
	}
	else [sender setState:!newState];
}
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
	if (bank > 0) instrumentID += (bank << 8);
	[self setInstrument:instrumentID forChannel:channel-1];
}
/**************************/
static int auLastNoteOn;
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
- (void)auTurnChannelNoteOff:(int)pitch:(int)channel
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
static int auLastChannel = 1;
- (void)auPlayNote:(int)keyNum :(int)vel :(int)channel for:(float)dur
{
	NSNumber *aNum = [[NSNumber numberWithInt:keyNum] retain];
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
	[aNumber release];
}
/**************************/
- (void)auPlayPercussion:(int)pitch :(int)kit :(int)onChannel
{
#ifdef DEBUG_NA
	NSLog(@"AU playPercussion %d - Not implemented...\n", pitch);
#endif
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
- (int)getSelectedReverbMix
{
	return [reverbMixSlider intValue];
}
/**************************/
- (int)getSelectedReverbType
{
	return [[reverbTypeMatrix selectedCell] tag];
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
@end

