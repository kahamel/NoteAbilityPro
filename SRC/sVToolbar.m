/********************************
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
********************************/

#import "NWAll.h"
#ifdef NA_VERSION_3
#import "ToolButtonView.h"
#import "RollingButtonCell.h"
#endif
/*******************************/
/*******************************/

@implementation ScoreView(Toolbar)

static NSString* 	NoteAbilityToolbarIdentifier 	= @"NoteAbilityPro Toolbar Identifier";
static NSString*	CommandIdentifier 		= @"Command Item Identifier";
static NSString*	AllToolsIdentifier 		= @"All Tools Item Identifier";
static NSString*	MeasureControlsIdentifier	= @"Measure Controls Item Indentifier";
static NSString*	PageControlsIdentifier	= @"Page Controls Item Indentifier";

static NSString*	PlaybackIdentifier		= @"Playback Tools Item Identifier";
static NSString*	PageSetupItemIdentifier		= @"Page Setup Item Identifier";
static NSString*	LastCounterIdentifier		= @"Last Counter Item Identifier";
static NSString*	ScoreFollowingIndentifer = @"Score Following Tempo Indentifier";
static NSString*	OpenMusicIndentifer = @"Open Music Indentifier";

#define TOOLBAR_HEIGHT 48

//int modeList[NUM_TOOLS] = {0,1,2,3,6,10,11,16,5,9,21,23,12,7,15,14,8,13,4,17,18,19};
static int order0[NUM_TOOLS] = {0,1,2,3,6,10,11,16,5,4,12,7,15,14,8,13,17,18,19,9,21,23,24,25,26,27,28};
static int order1[NUM_TOOLS] = {0,1,2,3,6,10,11,16,5,9,21,23,24,25,12,7,15,14,8,13,4,17,18,19,26,27,28};
static int order2[NUM_TOOLS] = {0,1,2,3,6,9,21,23,24,25,10,11,16,5,12,7,15,14,8,13,4,17,18,19,26,27,28};
/********************************************/
- (void) setupToolbar
{
    
    /// this is the new
//   NSToolbar *toolbar = [[NSToolbar alloc] initWithIdentifier: NoteAbilityToolbarIdentifier];
//    [toolbar setAllowsUserCustomization: YES];
//    [toolbar setAutosavesConfiguration: YES];

// [toolbar setDisplayMode: NSToolbarDisplayModeIconOnly];
//	[toolbar setSizeMode:NSToolbarSizeModeRegular];
//    [toolbar setDelegate:self];
//    [[self window] setToolbar: toolbar];
    
 
}
/* 
 0	target.tiff
 1	placeCursor.tiff
 2	arrow.tiff
 3	selectScore.tiff
 6	dim.tiff
 10	slur.tiff
 11	cresc.tiff
 16  line.tiff
 5	letterL.tiff
 9	max.tiff
 21  fwd.tiff
 23	gfwd.tiff
 12	trill.tiff
 7 	arp.tiff
 15  tuplet.tiff
 14 	octava.tiff
 8	beamExt.tiff
 13 	mRest.tiff
 4	text.tiff
 17  rect.tiff
 18  circle.tiff
 19 	curve.tiff
 26  slur5.tiff
 */
/********************************************/
- (void)reorderPalette
{
	int i;
	int order = [[controller getPreferences] toolOrder];
	if (order == 1) {
		for (i = 0; i < NUM_TOOLS; ++i) modeList[i] = order1[i];
	}
	else if (order == 2) {
		for (i = 0; i < NUM_TOOLS; ++i) modeList[i] = order2[i];
	}
	else {
		 for (i = 0; i < NUM_TOOLS; ++i) modeList[i] = order0[i];
	}
	for (i = 0; i < NUM_TOOLS; ++i) {
		[self setToolImageAt:i with:modeList[i]];
	}
}
/********************************************/
- (void)setToolImageAt:(int)index with:(int)whichImage
{
	NSButtonCell *cell = [allTools cellAtRow:0 column:index];
	[cell setTag:whichImage];
	switch (whichImage) {
		case 0: [cell setImage:[NSImage imageNamed:@"target.tiff"]]; break;
		case 1: [cell setImage:[NSImage imageNamed:@"placeCursor.tiff"]]; break;
		case 2: [cell setImage:[NSImage imageNamed:@"arrow.tiff"]]; break;
		case 3: [cell setImage:[NSImage imageNamed:@"selectScore.tiff"]]; break;
		case 4: [cell setImage:[NSImage imageNamed:@"text.tiff"]];  break;
		case 5: [cell setImage:[NSImage imageNamed:@"letterL.tiff"]]; break;
		case 6: [cell setImage:[NSImage imageNamed:@"dim.tiff"]]; break;		
		case 7: [cell setImage:[NSImage imageNamed:@"arp.tiff"]]; break;
		case 8: [cell setImage:[NSImage imageNamed:@"beamExt.tiff"]]; break;
		case 9: [cell setImage:[NSImage imageNamed:@"max.tiff"]]; break;
		case 10: [cell setImage:[NSImage imageNamed:@"slur.tiff"]]; break;
		case 11: [cell setImage:[NSImage imageNamed:@"cresc.tiff"]]; break;
		case 12: [cell setImage:[NSImage imageNamed:@"trill.tiff"]]; break;
		case 13: [cell setImage:[NSImage imageNamed:@"mRest.tiff"]]; break;
		case 14: [cell setImage:[NSImage imageNamed:@"octava.tiff"]]; break;
		case 15: [cell setImage:[NSImage imageNamed:@"tuplet.tiff"]]; break;
		case 16: [cell setImage:[NSImage imageNamed:@"line.tiff"]]; break;
		case 17: [cell setImage:[NSImage imageNamed:@"rect.tiff"]]; break;
		case 18: [cell setImage:[NSImage imageNamed:@"circle.tiff"]]; break;		
		case 19: [cell setImage:[NSImage imageNamed:@"curve.tiff"]]; break;
		case 21: [cell setImage:[NSImage imageNamed:@"fwd.tiff"]]; break;
		case 22: [cell setImage:[NSImage imageNamed:@"pfwd.tiff"]]; break;
		case 23: [cell setImage:[NSImage imageNamed:@"gfwd.tiff"]]; break;
		case 24: [cell setImage:[NSImage imageNamed:@"lfwd.tiff"]]; break;
		case 25: [cell setImage:[NSImage imageNamed:@"kill.tiff"]]; break;
		case 26: [cell setImage:[NSImage imageNamed:@"slur5.tiff"]]; break;
		case 27: [cell setImage:[NSImage imageNamed:@"pencilTool.tiff"]]; break;
		case 28: [cell setImage:[NSImage imageNamed:@"pencilTool2.tiff"]]; break;
	}
}
/********************************************/
- (NSToolbarItem *) toolbar: (NSToolbar *)toolbar itemForItemIdentifier: (NSString *) itemIdent willBeInsertedIntoToolbar:(BOOL) willBeInserted {
    NSMenu *submenu = nil;
    NSMenuItem *submenuItem = nil, *menuFormRep = nil;
    NSToolbarItem *toolbarItem = [[NSToolbarItem alloc] initWithItemIdentifier: itemIdent];
    if ([itemIdent isEqual: CommandIdentifier]) {
		[toolbarItem setLabel: @"Command"];
		[toolbarItem setPaletteLabel: @"Command"];
		[toolbarItem setView:commandBox];
		submenu = [[NSMenu alloc] init];
		[toolbarItem setMinSize:NSMakeSize(66, TOOLBAR_HEIGHT)];
		[toolbarItem setMaxSize:NSMakeSize(66, TOOLBAR_HEIGHT)];
	}
    else if ([itemIdent isEqual: AllToolsIdentifier]) {
		[toolbarItem setLabel: @"Tools"];
		[toolbarItem setPaletteLabel: @"NoteAbility Tools"];
        [toolbarItem setView:toolsView];
		[toolbarItem setMinSize:NSMakeSize(120, TOOLBAR_HEIGHT)];
		[toolbarItem setMaxSize:NSMakeSize(480, TOOLBAR_HEIGHT)];
        [toolbarItem setTarget: self];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Insertion" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
		[submenuItem setTag:0];
		[submenu addItem: submenuItem];       
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Place Cursor" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
		[submenuItem setTag:1];
		[submenu addItem: submenuItem]; 
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Selection" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
		[submenuItem setTag:2];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Select Score" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:3];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Page Text" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:4];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Lyrics" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:5];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Measure Text" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:6];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Slur" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:10];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Crescendo" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:11];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Arpeggio" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:7];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Trill" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:12];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Measure Rest" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:13];
		[submenu addItem: submenuItem];        
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Octava" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:14];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Tuplet" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:15];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Graphic Beam" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:8];
		[submenu addItem: submenuItem];        
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Line" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:16];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Rectangle" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:17];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Oval" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:18];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Curve" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:19];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Max Text" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:9];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"FWD Text" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:21];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"GFWD Text" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:23];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"LFWD Text" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:24];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"KILLFWD Text" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:25];
		[submenu addItem: submenuItem];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Double Slur" action: @selector(setTool:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:26];
		[submenu addItem: submenuItem];
		menuFormRep = [[NSMenuItem alloc] init];
		[menuFormRep setSubmenu: submenu];
		[menuFormRep setTitle: [toolbarItem label]];
		[toolbarItem setMenuFormRepresentation: menuFormRep];
    }
	else if ([itemIdent isEqual: PageControlsIdentifier]) {
		[toolbarItem setLabel: @"Page Controls"];
		[toolbarItem setPaletteLabel: @"Page Controls"];
		[toolbarItem setView:pageControlView];
		[toolbarItem setMinSize:NSMakeSize(172, TOOLBAR_HEIGHT)];
		[toolbarItem setMaxSize:NSMakeSize(172, TOOLBAR_HEIGHT)];
		submenu = [[NSMenu alloc] init];
		
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Previous Page" action: @selector(nextPage:) keyEquivalent: @""];
		[submenuItem setTarget: self];
			[submenuItem setTag:1];
		[submenu addItem: submenuItem];       
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Next Page" action: @selector(nextPage:) keyEquivalent: @""];
		[submenuItem setTarget: self];
			[submenuItem setTag:-1];
		[submenu addItem: submenuItem]; 

		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Play/Stop Score" action: @selector(toolbarPlay:) keyEquivalent: @""];
		[submenuItem setTarget: self];
		[submenuItem setTag:-1];
		[submenu addItem: submenuItem];       
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Play From Cursor" action: @selector(toolbarPlayFrom:) keyEquivalent: @""];
		[submenuItem setTarget: self];
		[submenuItem setTag:-1];
		[submenu addItem: submenuItem];       	
		menuFormRep = [[NSMenuItem alloc] init];
		[menuFormRep setSubmenu: submenu];
		[menuFormRep setTitle: [toolbarItem label]];
		[toolbarItem setMenuFormRepresentation: menuFormRep];    
	
	}
    else if ([itemIdent isEqual: MeasureControlsIdentifier]) {
		[toolbarItem setLabel: @"Measure Controls"];
		[toolbarItem setPaletteLabel: @"Measure Controls"];
		[toolbarItem setView:measureControlView];
		[toolbarItem setMinSize:NSMakeSize(144, TOOLBAR_HEIGHT)];
		[toolbarItem setMaxSize:NSMakeSize(144, TOOLBAR_HEIGHT)];
		submenu = [[NSMenu alloc] init];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Previous Beat" action: @selector(nextBeat:) keyEquivalent: @""];
		[submenuItem setTarget: self];
			[submenuItem setTag:1];
		[submenu addItem: submenuItem];       
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Next Beat" action: @selector(nextBeat:) keyEquivalent: @""];
		[submenuItem setTarget: self];
			[submenuItem setTag:-1];
		[submenu addItem: submenuItem]; 
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Previous Measure" action: @selector(nextMeasure:) keyEquivalent: @""];
		[submenuItem setTarget: self];
		[submenuItem setTag:1];
		[submenu addItem: submenuItem];       
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Next Measure" action: @selector(nextMeasure:) keyEquivalent: @""];
		[submenuItem setTarget: self];
		[submenuItem setTag:-1];
		[submenu addItem: submenuItem]; 	
		menuFormRep = [[NSMenuItem alloc] init];
		[menuFormRep setSubmenu: submenu];
		[menuFormRep setTitle: [toolbarItem label]];
		[toolbarItem setMenuFormRepresentation: menuFormRep];    
    }
    else if ([itemIdent isEqual: PlaybackIdentifier]) {
		[toolbarItem setLabel: @"Common Functions"];
		[toolbarItem setPaletteLabel: @"Common Functions"];
        [toolbarItem setView:playbackView];
		[toolbarItem setMinSize:NSMakeSize(128, TOOLBAR_HEIGHT)];
		[toolbarItem setMaxSize:NSMakeSize(128, TOOLBAR_HEIGHT)];
        [toolbarItem setTarget: self];        
        submenu = [[NSMenu alloc] init];
		submenuItem = [[NSMenuItem alloc] initWithTitle: @"Insert Rest" action: @selector(insertRest:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:0];
		[submenu addItem: submenuItem];       
        submenuItem = [[NSMenuItem alloc] initWithTitle: @"Step Cursor Back" action: @selector(stepBack:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:0];
		[submenu addItem: submenuItem];       
        submenuItem = [[NSMenuItem alloc] initWithTitle: @"Slur Notes" action: @selector(slurNotes:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:0];
		[submenu addItem: submenuItem];       
        submenuItem = [[NSMenuItem alloc] initWithTitle: @"Tie Notes" action: @selector(tieNotes:) keyEquivalent: @""];
		[submenuItem setTarget: self];
        [submenuItem setTag:0];
		[submenu addItem: submenuItem];       
		menuFormRep = [[NSMenuItem alloc] init];
		[menuFormRep setSubmenu: submenu];
		[menuFormRep setTitle: [toolbarItem label]];
		[toolbarItem setMenuFormRepresentation: menuFormRep];
    }
    else if ([itemIdent isEqual: PageSetupItemIdentifier]) {
		[toolbarItem setLabel: @"Page Setup"];
		[toolbarItem setPaletteLabel: @"Page Setup"];
		[toolbarItem setToolTip: @"Page Setup"];
		[toolbarItem setImage: [NSImage imageNamed: @"pageSetup"]];
		[toolbarItem setTarget: controller];
		[toolbarItem setAction: @selector(pageSetup:)];
    }
    else if ([itemIdent isEqual: LastCounterIdentifier]) {
		[toolbarItem setLabel: @"Playback Counter"];
		[toolbarItem setPaletteLabel: @"Playback Counter"];
         [toolbarItem setView:lastCounterOutlet];
		[toolbarItem setMinSize:NSMakeSize(88,TOOLBAR_HEIGHT)];
		[toolbarItem setMaxSize:NSMakeSize(88,TOOLBAR_HEIGHT)];
		[toolbarItem setTarget: self];
		[toolbarItem setAction: nil];
	}
	else if ([itemIdent isEqual: ScoreFollowingIndentifer]) {
		[toolbarItem setLabel: @"Score Following"];
		[toolbarItem setPaletteLabel: @"Score Following"];
		[toolbarItem setView:scoreFollowingBox];
		[toolbarItem setMinSize:NSMakeSize(100,TOOLBAR_HEIGHT)];
		[toolbarItem setMaxSize:NSMakeSize(100,TOOLBAR_HEIGHT)];
		[toolbarItem setTarget: self];
		[toolbarItem setAction: nil];
	}
    else if ([itemIdent isEqual: OpenMusicIndentifer]) {
        [toolbarItem setLabel: @"Open Music"];
        [toolbarItem setPaletteLabel: @"Open Music"];
        [toolbarItem setView:omToolbarOutlet];
        [toolbarItem setMinSize:NSMakeSize(94,TOOLBAR_HEIGHT)];
        [toolbarItem setMaxSize:NSMakeSize(94,TOOLBAR_HEIGHT)];
        [toolbarItem setTarget: self];
        [toolbarItem setAction: nil];
    }
    else {
		toolbarItem = nil;
    }
    return toolbarItem;
} 
/***************************************/
- (IBAction)setTool:(id)sender
{
    NSInteger tag;
    if ([sender isKindOfClass:[NSMatrix class]]) tag = [sender selectedTag];
    else tag = [(NSButton *)sender tag];
    [self setWhatFlag:(int)tag];
}
/***************************************/
- (IBAction)setWhat:(id)sender
{
    [self setWhatFlag:(int)[sender selectedTag]];
}
/***************************************/
- (void)setWhatFlag:(int)mode
{
    if ((whatFlag == INSERT_TEXT || whatFlag == INSERT_DIM ||
         whatFlag == INSERT_MAX || whatFlag >= INSERT_FWD) &&
        (mode != INSERT_TEXT && mode != INSERT_DIM && mode != INSERT_MAX && mode < INSERT_FWD)) {
        [self removeTextFromView];
    }
    else if (mode == INSERT_TEXT || mode == INSERT_DIM || mode == INSERT_MAX || mode >= INSERT_FWD) {
        [self addTextToView];
    }
    if (whatFlag == SELECT_SCORE || whatFlag == SELECT || mode == SELECT || mode == SELECT_SCORE) {
        [self clearEditList];
        [[self cPageView] clearRects];
		if (multiPageDisplay) [[self documentView] setNeedsDisplay:YES];
		else [[self cPageView] setNeedsDisplay:YES];
        [self setEditMode:NULL_MODE];
    }
    [self hideEditMenu];  // always just hide it...
    whatFlag = mode;
    [self setCursorInMode:mode];
	[self setTempViewInMode:mode];
    if (whatFlag != INSERT_TEXT && whatFlag != INSERT_DIM &&
        whatFlag != INSERT_MAX && whatFlag < INSERT_FWD) [[self window] makeFirstResponder:self];
}
/***************************/
//translates mode to button number...
- (void)changeMode:(int)newMode
{

#ifdef NA_VERSION_2
	NSPoint scrollPos = {0.0,0.0};
#endif
    if (newMode != whatFlag) {
#ifdef NA_VERSION_2
        [[toolsView contentView] setBoundsOrigin:scrollPos];
#else
		[toolButtonView scrollToVisible:modeList[newMode]];
#endif
        [[allTools cellWithTag:newMode] performClick:self];
        [self setWhatFlag:newMode];
    }
}
/***************************/
- (void)changeWhatFlag:(int)newFlag
{
    if (whatFlag != newFlag) {
        [self changeMode:newFlag];
    }
}
/***************************************/
/***************************************/
- (NSArray *) toolbarDefaultItemIdentifiers: (NSToolbar *) toolbar {
    return [NSArray arrayWithObjects:	
        CommandIdentifier, AllToolsIdentifier,  
        PageControlsIdentifier, MeasureControlsIdentifier, PlaybackIdentifier, nil];
}
/***************************************/
- (NSArray *) toolbarAllowedItemIdentifiers: (NSToolbar *) toolbar {
    return [NSArray arrayWithObjects:	
        CommandIdentifier, AllToolsIdentifier, PageControlsIdentifier, MeasureControlsIdentifier,
        NSToolbarSpaceItemIdentifier,
        NSToolbarFlexibleSpaceItemIdentifier,
        PlaybackIdentifier, NSToolbarShowColorsItemIdentifier, NSToolbarShowFontsItemIdentifier,
        NSToolbarPrintItemIdentifier,
        PageSetupItemIdentifier, LastCounterIdentifier,  ScoreFollowingIndentifer, OpenMusicIndentifer, nil];
}
/***************************************/
- (void) toolbarWillAddItem: (NSNotification *) notif 
{
    NSToolbarItem *addedItem = [[notif userInfo] objectForKey: @"item"];
    if ([[addedItem itemIdentifier] isEqual: NSToolbarPrintItemIdentifier]) {
	[addedItem setToolTip: @"Print Score"];
	[addedItem setTarget: controller];
    }
}  
/***************************************/
- (void) toolbarDidRemoveItem: (NSNotification *) notif {
    NSToolbarItem *removedItem = [[notif userInfo] objectForKey: @"item"];
    if ([[removedItem itemIdentifier] isEqual: PlaybackIdentifier]) {
    }
}
/***************************************/
- (BOOL)validateToolbarItem: (NSToolbarItem *) toolbarItem 
{
    BOOL enable = YES;
    return enable;
}
/***************************************/
- (IBAction)setTheMeasure:(id)sender
{
    id page;
    int mNum = [measureOutlet intValue];
 	mNum = mNum - 1;
	if (mNum < 0) mNum = 0;
	if (mNum >= [mInfoList count]) mNum = (int)[mInfoList count] - 1;
	page = [self findPageOfMeasure:mNum];
	[self shiftPage:[page pageNumber]];
	[self setBeatCounter:0.0];
	[self setScoreMeasure:mNum+1];
}
/***************************************/
- (void)jumpMeasure:(int)mNum
{
    id page;
	mNum = mNum - 1;
	if (mNum < 0) mNum = 0;
	if (mNum >= [mInfoList count]) mNum = (int)[mInfoList count] - 1;
	page = [self findPageOfMeasure:mNum];
	[self shiftPage:[page pageNumber]];	
	[self setBeatCounter:0.0];
	[self setScoreMeasure:mNum+1];
}
/***************************/
- (IBAction)setBeat:(id)sender
{
    float beat = [beatOutlet floatValue];
    [self setScoreBeat:beat];
}
/***************************/
- (IBAction)setStaff:(id)sender
{
    int staff = [staffOutlet intValue];
    [self setScoreStaff:staff];
}
/***************************/
- (IBAction)setThePage:(id)sender
{
    int page = [pageOutlet intValue];
    if (page > 0) [self setScorePage:page-1];
}
/***************************/
- (IBAction)nextPage:(id)sender
{
    NSInteger tag;
    if ([sender isKindOfClass:[NSMatrix class]]) tag = [sender selectedTag];
    else tag = [(NSButton *)sender tag];
    [self scoreNextPage:(int)tag];
}
/***************************/
- (IBAction)nextStaff:(id)sender
{
    NSInteger tag;
    if ([sender isKindOfClass:[NSMatrix class]]) tag = [sender selectedTag];
    else tag = [(NSButton *)sender tag];
    [self scoreNextStaff:(int)tag];
}
/***************************/
- (IBAction)nextMeasure:(id)sender
{
    NSInteger tag;
    if ([sender isKindOfClass:[NSMatrix class]]) tag = [sender selectedTag];
    else tag = [(NSButton *)sender tag];
    [self scoreNextMeasure:(int)tag];
}
/***************************/
- (IBAction)nextBeat:(id)sender
{
    NSInteger tag;
    if ([sender isKindOfClass:[NSMatrix class]]) tag = [sender selectedTag];
    else tag = [(NSButton *)sender tag];
    [self scoreNextBeat:(int)tag];
}
/***************************/
- (void)jumpToPage:(int)newPage;
{
    if (newPage != [self cPage] + 1) [self setScorePage:newPage-1];
}
/***************************/
- (IBAction)setStemDir:(id)sender
{
    NSInteger tag;
    if ([sender isKindOfClass:[NSMatrix class]]) tag = [sender selectedTag];
    else tag = [(NSButton *)sender tag];
    [self scoreSetStemDir:(int)tag];
}
/***************************/
- (int)whichStemButton
{
    return (int)[stemDirOutlet selectedTag];
}
/***************************/
- (id)stemDirOutlet
{
    return stemDirOutlet;
}
/***************************/
- (void)toolbarPlayButtons:(int)whichButton
{
//    fprintf(stderr, "playbuttons %d\n", whichButton);
}
/***************************/
- (IBAction)toolbarPlay:(id)sender
{
   [controller hitPlay:toolPlay];
}
/***************************/
- (IBAction)toolbarPlayFrom:(id)sender
{
   [controller hitPlayFrom:toolPlayFrom];
}
/***************************/
- (IBAction)toolbarPause:(id)sender
{
    [controller hitPause:toolPause];
}
/***************************/
- (IBAction)toggleMultiPage:(id)sender
{
	if ([(NSButton *)sender state]) {
		[self makeMultiPageDisplay];
	}
	else {
		[self makeSinglePageDisplay];
	}
}

static float scaleConvert[SCALE_ITEMS] = {0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1.0, 1.125, 1.25, 1.375, 1.5, 1.625, 1.75, 1.875, 2.0, 2.25, 2.5 };

/***************************/
- (void)zoom:(int)direction
{
	NSInteger thisItem = [scaleButton indexOfSelectedItem];
	if (direction == UP) {
		if (thisItem < SCALE_ITEMS - 1) {
			thisItem++;
			[scaleButton selectItemAtIndex:thisItem];
//[[self window] disableFlushWindow];
			[self newScale:scaleConvert[thisItem]];
// 			[[self window] enableFlushWindow];
  			[self flushCache];
            
		}
	}
	else {
		if (thisItem > 0) {
			thisItem--;
			[scaleButton selectItemAtIndex:thisItem];
//			[[self window] disableFlushWindow];
			[self newScale:scaleConvert[thisItem]];
// 			[[self window] enableFlushWindow];
  			[self flushCache];
		}
	}
}
/***************************/
- (IBAction)setScale:(id)sender
{
    NSInteger item = [(NSButton *)sender tag];
    float percent = (item == CUSTOM_ITEM ? [[[controller getPreferences] customViewOutlet] floatValue] / 100.0 : scaleConvert[item]);
    if (percent > DISPLAY_MAX) percent = DISPLAY_MAX;
    [self newScale:percent];
    [controller alterScale:percent];
    

    [[self documentView] setNeedsDisplay:YES];
    
    
}
/***************************/
- (void)alterScale:(float)scaleValue
{
    int roundedScale = (int)(scaleValue * 1000.0);
    switch (roundedScale) {
        case 250:
            [scaleButton selectItemAtIndex: 0]; break;
        case 375:
            [scaleButton selectItemAtIndex: 1]; break;
        case 500:
            [scaleButton selectItemAtIndex: 2]; break;
        case 625:
            [scaleButton selectItemAtIndex: 3]; break;
        case 750:
            [scaleButton selectItemAtIndex: 4]; break;
        case 875:
            [scaleButton selectItemAtIndex: 5]; break;
        case 1000:
            [scaleButton selectItemAtIndex: 6]; break;
        case 1125:
            [scaleButton selectItemAtIndex: 7]; break;
        case 1250:
            [scaleButton selectItemAtIndex: 8]; break;
        case 1375:
            [scaleButton selectItemAtIndex: 9]; break;
        case 1500:
            [scaleButton selectItemAtIndex: 10]; break;
        case 1625:
            [scaleButton selectItemAtIndex: 11]; break;
        case 1750:
            [scaleButton selectItemAtIndex: 12]; break;
        case 1875:
            [scaleButton selectItemAtIndex: 13]; break;
        case 2000:
            [scaleButton selectItemAtIndex: 14]; break;
        case 2250:
            [scaleButton selectItemAtIndex: 15]; break;
        case 2500:
            [scaleButton selectItemAtIndex: 16]; break;
        default:
            [scaleButton selectItemAtIndex: 17]; break;
    }
}
/***************************/
- (NSButtonCell *)toolPlay { return toolPlay; }
- (NSButtonCell *)toolPlayFrom { return toolPlayFrom; }
- (NSButtonCell *)toolPause { return toolPause; }
- (id)scaleButton { return scaleButton; }
- (id)undoOutlet { return undoOutlet; }
- (id)redoOutlet { return redoOutlet; }
- (id)counterOutlet { return counterOutlet;}
- (id)realMeasureOutlet { return realMeasureOutlet; }
/***************************/
- (IBAction)redo:(id)sender
{
    [controller redo:sender];
}
/***************************/
- (IBAction)undo:(id)sender
{
    [controller undo:sender];
}
/***************************/
- (CounterView *)counterView {
	return counterView; 
}
/***************************/
- (IBAction)showAudioUnitPanel:(id)sender
{
	[[controller audioSystem] editSynthClicked: self];
}
/***************************/
#ifdef NA_VERSION_3
- (IBAction)formatSystem:(id)sender { [controller formatSystem:sender]; }
- (IBAction)formatPage:(id)sender { [controller formatPage:sender]; }
- (IBAction)insertRest:(id)sender { [controller insertRest:sender]; }
- (IBAction)stepBack:(id)sender { [controller stepBack:sender]; }
- (IBAction)slurNotes:(id)sender { [controller slurNotes:sender]; }
- (IBAction)tieNotes:(id)sender { [controller tieNotes:sender]; }
- (id)activityText { return activityOutlet; }
- (id)measureBeatOutlet { return measureBeatOutlet; }
- (IBAction)hideAccidental:(id)sender { [controller hideAccidental:sender]; }
- (IBAction)showAccidental:(id)sender { [controller showAccidental:sender]; }
- (IBAction)beamNotes:(id)sender { [controller beamNotes:sender]; }
/***************************/
- (IBAction)passHotButton:(id)sender
{ 

	[controller doHotButton:sender]; 
}
/***************************/
- (void)setHotButton:(int)whichHB
{
	[scoreHB1 setState:NO];
	[scoreHB2 setState:NO];
	[scoreHB3 setState:NO];
	[scoreHB4 setState:NO];
	switch(whichHB) {
		case 0: [scoreHB1 setState:YES]; break;
		case 1: [scoreHB2 setState:YES]; break;
		case 2: [scoreHB3 setState:YES]; break;
		case 3: [scoreHB4 setState:YES]; break;
	}
}
/***************************/

#endif
/***************************/
/*******************************/

@end
