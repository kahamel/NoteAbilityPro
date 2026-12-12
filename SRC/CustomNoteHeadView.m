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


#import "NWAll.h"
#import "CustomNoteHeadView.h"
#import "localStrings.h"
#import "CustomStaff.h"

#define MULTIPLIER 4.0
#define POINT_SIZE 96.0
#define FLAT_WIDTH (POINT_SIZE * .3)
#define HIGHEST_LINE 153.0
#define START_X 0.0
#define END_X 200.0
#define MID_LINE 9
#define DEFAULT_TOP 13
#define DEFAULT_BOTTOM 5


#define HALFWIDTH (.15 * POINT_SIZE)
/*****************************/
@implementation CustomNoteHeadView
/*****************************/
static NSTimer *updateTimer = NULL;
/*****************************/
- (void)windowWillClose:(NSNotification *)notification
{
	if (updateTimer) {
		[updateTimer invalidate];
		updateTimer = NULL;
	}	
}

/*****************************/
- (void)windowDidBecomeKey:(NSNotification *)notification
{
//	ScoreView *score = SCORE;
//	if (score) [self updateFromScore:self];
	if (!updateTimer) {
		updateTimer = [NSTimer scheduledTimerWithTimeInterval: 0.5 target: self selector: @selector(updateDisplay:) userInfo: nil repeats: YES];	
		[[NSRunLoop currentRunLoop] addTimer:updateTimer forMode: NSModalPanelRunLoopMode];		
	}
}
/*****************************/
- (BOOL)isOpaque { return NO; }
/*****************************/
- (id)initWithFrame:(NSRect)frame
{
	self = [super initWithFrame:frame];
	upStem.horizontal = 0;
	upStem.vertical = 0;
	downStem.horizontal = 0;
	downStem.vertical = 0;
	percentage = 50.0;
	return self;
}
/*****************************/
/*****************************/
- (void)loadData:(int)whichHead
{
	StemOffset stem;
	CustomNoteHead *cHead;
	ScoreView *score = SCORE;
	[numberDisplay setIntValue:whichHead + 1];
	[currentMatrix selectCellWithTag:whichHead];
	if (score) {
		cHead = [score getNoteHeadAt:whichHead];
		if (cHead && [cHead headImage]) {
			[imageWell setImage:[cHead headImage]];
			percentage = [cHead percentage];
			stem = [cHead upStem];
			upStem.horizontal = stem.horizontal;
			upStem.vertical = stem.vertical;
			stem = [cHead downStem];
			downStem.horizontal = stem.horizontal;
			downStem.vertical = stem.vertical;
			[centreDownOutlet setState:[cHead downLedgerShift]];
			[centreUpOutlet setState:[cHead upLedgerShift]];
			[percentageSlider setFloatValue:percentage];
			[percentageOutlet setFloatValue:percentage / 100.0];
		}
		else {
			[imageWell setImage:nil];
			[centreDownOutlet setState:NO];
			[centreUpOutlet setState:NO];
			[self display];
		}
	}
}
/*****************************/

- (IBAction)changePercentage:(NSSlider *)slider
{
	percentage = [slider floatValue];
	[percentageOutlet setFloatValue:percentage / 100.0];
	[self display];
}
/*****************************/
enum {LEFT_OFF, TOP_OFF, RIGHT_OFF, BOTTOM_OFF};

- (IBAction)shiftUpStem:(NSButton *)theButton
{
	NSInteger tag = [theButton tag];
	switch (tag) {	
		case LEFT_OFF: upStem.horizontal--; break;
		case RIGHT_OFF: upStem.horizontal++; break;
		case TOP_OFF: upStem.vertical++; break;
		case BOTTOM_OFF: upStem.vertical--; break;
	}
	[self display];
}
/*****************************/
- (IBAction)shiftDownStem:(NSButton *)theButton
{
	NSInteger tag = [theButton tag];
	switch (tag) {	
		case LEFT_OFF: downStem.horizontal--; break;
		case RIGHT_OFF: downStem.horizontal++; break;
		case TOP_OFF: downStem.vertical++; break;
		case BOTTOM_OFF: downStem.vertical--; break;
	}
	[self display];
}
/*****************************/
- (void)updateDisplay:(id)sender
{
	[self display];
}
/*****************************/
#define BASELINE 50.0
#define BASE_WIDTH 10.0
#define QNOTE_POS 40.0
#define NOTE1_CENTRE 100.0
#define NOTE2_CENTRE 160.0
#define NOTE3_CENTRE 240.0
#define NOTE4_CENTRE 300.0

#define LEDGER_WIDTH (.5 * POINT_SIZE)
#define LEDGER_LINE_WIDTH (.03125 * POINT_SIZE)


- (void)drawRect:(NSRect)rects
{
	float staffStart = BASELINE;
	float staffSpace = POINT_SIZE / 4.0;
	int i;
	NSRect bounds = [self bounds];
    [[NSColor whiteColor] set];
    NSRectFill(bounds);
    [DRAWER setMusicFont:POINT_SIZE];
	[[NSColor blackColor] set];
	for (i = 0; i < 5; ++i) {
        [DRAWER drawLineWithWidth:BASE_WIDTH : staffStart + i * staffSpace : bounds.size.width - BASE_WIDTH : staffStart + i * staffSpace :POINT_SIZE / 48.0];
	}
    [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTE :1 :QNOTE_POS - HALFWIDTH :staffStart + (1.5 * staffSpace) :POINT_SIZE];
	NSImage *mainImage = [imageWell image];
	NSPoint centre1 = NSMakePoint(NOTE1_CENTRE, staffStart + (1.5 * staffSpace));
	NSPoint centre2 = NSMakePoint(NOTE2_CENTRE, staffStart + (-1 * staffSpace));
	NSPoint centre3 = NSMakePoint(NOTE3_CENTRE, staffStart + (3.5 * staffSpace));
	NSPoint centre4 = NSMakePoint(NOTE4_CENTRE, staffStart + (5.0 * staffSpace));
	if (mainImage) {

        [DRAWER drawRLineWithWidth:centre1.x + HALFWIDTH : centre1.y : 0.0 : POINT_SIZE : POINT_SIZE / 48.0];
		[DRAWER drawRLineWithWidth:centre2.x + HALFWIDTH : centre2.y : 0.0 : POINT_SIZE : POINT_SIZE / 48.0];
		[DRAWER drawRLineWithWidth:centre3.x - HALFWIDTH : centre3.y : 0.0 : -POINT_SIZE : POINT_SIZE / 48.0];
		[DRAWER drawRLineWithWidth:centre4.x - HALFWIDTH : centre4.y : 0.0 : -POINT_SIZE : POINT_SIZE / 48.0];
		
        if ([centreDownOutlet state]) [DRAWER drawRLineWithWidth:centre2.x + HALFWIDTH - (LEDGER_WIDTH / 2.0) : centre2.y : LEDGER_WIDTH : 0.0 : LEDGER_LINE_WIDTH];
		else [DRAWER drawRLineWithWidth:centre2.x - (LEDGER_WIDTH / 2.0) : centre2.y : LEDGER_WIDTH : 0.0 : LEDGER_LINE_WIDTH];
		if ([centreUpOutlet state]) [DRAWER drawRLineWithWidth:centre4.x - HALFWIDTH - (LEDGER_WIDTH / 2.0) : centre4.y : LEDGER_WIDTH : 0.0 : LEDGER_LINE_WIDTH];
		else [DRAWER drawRLineWithWidth:centre4.x - (LEDGER_WIDTH / 2.0) : centre4.y : LEDGER_WIDTH : 0.0 : LEDGER_LINE_WIDTH];

		centre1.x += upStem.horizontal * POINT_SIZE / 48.0;  // equivalent to 0.5 pixels
		centre1.y += upStem.vertical * POINT_SIZE / 48.0;
		centre2.x += upStem.horizontal * POINT_SIZE / 48.0;  // equivalent to 0.5 pixels
		centre2.y += upStem.vertical * POINT_SIZE / 48.0;
		centre3.x += downStem.horizontal * POINT_SIZE / 48.0;
		centre3.y += downStem.vertical * POINT_SIZE / 48.0;
		centre4.x += downStem.horizontal * POINT_SIZE / 48.0;
		centre4.y += downStem.vertical * POINT_SIZE / 48.0;

		NSSize imageSize = [mainImage size];
		imageSize.width *= MULTIPLIER * (percentage / 100.0);
		imageSize.height *= MULTIPLIER * (percentage / 100.0);		
		NSRect display1 = NSMakeRect(centre1.x - imageSize.width / 2.0, 
			centre1.y - imageSize.height / 2.0, imageSize.width, imageSize.height); 
		[mainImage drawInRect:display1];
		NSRect display2 = NSMakeRect(centre2.x - imageSize.width / 2.0, 
			centre2.y - imageSize.height / 2.0, imageSize.width, imageSize.height); 
		[mainImage drawInRect:display2];
		NSRect display3 = NSMakeRect(centre3.x - imageSize.width / 2.0, 
			centre3.y - imageSize.height / 2.0, imageSize.width, imageSize.height); 
		[mainImage drawInRect:display3];
		NSRect display4 = NSMakeRect(centre4.x - imageSize.width / 2.0, 
			centre4.y - imageSize.height / 2.0, imageSize.width, imageSize.height); 
		[mainImage drawInRect:display4];
	}
}
/*****************************/
- (void)setInScore:(id)sender
{
	CustomNoteHead *cHead;
    int tag = [saveWhichDisplay intValue] - 1;
    NSLog(@"Set in score %d", tag);
	ScoreView *score = SCORE;
	if (score) {
		cHead = [[CustomNoteHead alloc] init];
		[cHead setHeadImage:[imageWell image]];
		[cHead setUpStem:upStem];
		[cHead setDownStem:downStem];
		[cHead setPercentage:percentage];
		[cHead setUpLedgerShift:[centreUpOutlet state]];
		[cHead setDownLedgerShift:[centreDownOutlet state]];
		[score setCustomNoteHead:cHead :tag];
	}
    NSInteger row = tag / 12;
    NSInteger col = tag % 12;
    NSCell *cell = [buttonMatrix cellAtRow:row column:col];
	[cell setImage:[imageWell image]];
}
/*****************************/
- (void)loadCustomNoteheads:(id)sender
{
    NSArray *stTypes = [[NSArray alloc] initWithObjects:@"nch", nil];
	ScoreView *score = SCORE;
	if (score) {
        NSOpenPanel *openReq = [NSOpenPanel openPanel];
		[openReq setAllowsMultipleSelection:NO];
        [openReq setAllowedFileTypes:stTypes];
        [openReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
        NSInteger result = [openReq runModal];
        if (result == NSModalResponseOK) {
			[self readNoteheadFile:[[[openReq URLs] objectAtIndex:0] path]];
		}
	}
	else {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Alert"];
        [alert setInformativeText:@"You must first open the score you want to load the custom noteheads into"];
        [alert addButtonWithTitle:OK_STRING];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertFirstButtonReturn) {}
	}
}
/*****************************/
- (void)readNoteheadFile:(NSString *)fileName
{
	BOOL success = NO;
	int i;
	ScoreView *score = SCORE;
	id cHead;
    if (score) {
        
        NSMutableArray *local = [NSUnarchiver unarchiveObjectWithFile:fileName];
        success = YES;
        
        for (i = 0; i < [local count]; ++i) {
            cHead = [local objectAtIndex:i];
            if ([cHead isKindOfClass:[NSString class]]) [score setCustomNoteHead:nil :i];
            else [score setCustomNoteHead:cHead :i];
        }
        [local removeAllObjects];
        if (!success) {
            NSAlert *alert = [[NSAlert alloc] init];
             [alert setMessageText:@""];
             [alert setInformativeText:CANTOPENHEAD_STRING];
             [alert addButtonWithTitle:OK_STRING];
            [alert setAlertStyle:NSAlertStyleWarning];
             NSModalResponse returnCode = [alert runModal];
             if (returnCode == NSAlertFirstButtonReturn) {}
        }
        [self updateFromScore:self];
    }
	[self display];
}
/*******************************/
- (void)saveCustomNoteheads:(id)sender
{
    NSString *fileName;
	int i;
	CustomNoteHead *cHead;	
    NSArray *headTypes = [[NSArray alloc] initWithObjects:@"nch", nil];
	NSMutableArray *localArray = [NSMutableArray arrayWithCapacity:NEW_NUM_CUSTOM_HEADS];
    [CONTROLLER setActivity:SAVING_FILE];
	ScoreView *score = SCORE;
	if (score) {
		for (i = 0; i < NEW_NUM_CUSTOM_HEADS; ++i) {
			cHead = [score getNoteHeadAt:i];
            if (cHead) [localArray addObject:cHead];
            else [localArray addObject:@""];
		}
        NSSavePanel *saveReq = [NSSavePanel savePanel];
		[saveReq setTitle:@"NoteAbility Save Custom Noteheads"];
        [saveReq setAllowedFileTypes: headTypes];
 //       [saveReq setAllowedFileTypes:headTypes];
		[saveReq setAccessoryView:nil];
        NSInteger result = [saveReq runModal];
        if (result == NSModalResponseOK) {
            fileName = [[saveReq URL] path];
			[NSArchiver archiveRootObject:localArray toFile:fileName];
		}
	}
	else {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Alert"];
        [alert setInformativeText:@"No Open Score"];
        [alert addButtonWithTitle:OK_STRING];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertFirstButtonReturn) {}
 	}
	[CONTROLLER setActivity:NULL_ACTIVITY];    
}

/*****************************/
- (IBAction)changeNotehead:(NSMatrix *)sender
{
//	int tag = (int)[sender selectedTag];
    NSInteger row = [sender selectedRow];
    NSInteger col = [sender selectedColumn];
    NSInteger tag = (row * 12) + col;
 	ScoreView *score = SCORE;
	if (score) {
		[score changeCustomNoteHeadTo:(int)tag];
	}
}
/*****************************/

- (IBAction)chooseInput:(NSSlider *)slider
{
    int value = [slider intValue];
    [numberDisplay setIntValue:value];
    [saveWhichDisplay setIntValue:value];
    [self loadData:value-1];
    [self display];
}
/*****************************/
- (IBAction)updateImageNumber:(NSTextField *)sender
{
    [saveWhichDisplay setIntValue:[sender intValue]];
    [numberSlider setIntValue:[sender intValue]];
    [self loadData:[sender intValue]-1];
    [self display];
}
/*****************************/
- (IBAction)updateFromScore:(id)sender
{
	int i;
	NSCell *cell;
	CustomNoteHead *cHead;
	ScoreView *score = SCORE;
	if (score) {
		for (i = 0; i < NEW_NUM_CUSTOM_HEADS; ++i) {
			cHead = [score getNoteHeadAt:i];
			if (cHead && [cHead headImage]) {
                NSInteger row = i / 12;
                NSInteger col = i % 12;
				cell = [buttonMatrix cellAtRow:row column:col];
				[cell setImage:[cHead headImage]];
			}
			else {
                NSInteger row = i / 12;
                NSInteger col = i % 12;
                cell = [buttonMatrix cellAtRow:row column:col];
				[cell setImage:nil];
			
			}
		}
        int val = [numberDisplay intValue] - 1;
        if (val < 0) val = 0;
        if (val >= NEW_NUM_CUSTOM_HEADS) val = NEW_NUM_CUSTOM_HEADS - 1;
        [self loadData:val];
	}
	[self display];

	
}
/*****************************/
- (void)awakeFromNib
{
  [[scrollView documentView] scrollPoint:NSMakePoint(0.0, 400.0)];

}
/*****************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC StaffCustomView\n");
#endif
	if (updateTimer) {
		[updateTimer invalidate];
		updateTimer = NULL;
	}
}
/*****************************/
@end
