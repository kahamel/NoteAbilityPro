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
#import "StaffCustomView.h"
#import "localStrings.h"
#import "CustomStaff.h"

#define POINT_SIZE 64.0
#define STEP 8.0
#define SPACE 16.0
#define FLAT_WIDTH (POINT_SIZE * .3)
#define HIGHEST_LINE 153.0
#define START_X 0.0
#define END_X 200.0
#define MID_LINE 9
#define DEFAULT_TOP 13
#define DEFAULT_BOTTOM 5
/*****************************/
@implementation StaffCustomView
/*****************************/
static float midX,midY;
static NSTimer *updateTimer = NULL;

/*****************************/
- (void)windowDidBecomeKey:(NSNotification *)notification
{
	if (!updateTimer) {
		updateTimer = [NSTimer scheduledTimerWithTimeInterval: 0.5 target: self selector: @selector(updateDisplay:) userInfo: nil repeats: YES];	
		[[NSRunLoop currentRunLoop] addTimer:updateTimer forMode: NSModalPanelRunLoopMode];		
	}
}
/*****************************/
- (void)windowWillClose:(NSNotification *)notification
{
	if (updateTimer) {
		[updateTimer invalidate];
		updateTimer = NULL;
	}	
}
/*****************************/
- (BOOL)isOpaque { return NO; }
/*****************************/
- (id)initWithFrame:(NSRect)frame
{
	topLine = DEFAULT_TOP;
	bottomLine = DEFAULT_BOTTOM;
	return [super initWithFrame:frame];
}
/*****************************/
- (void)clearDisplay:(id)sender
{
	int i;
	for(i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) [[staffLineButtons cellAtRow:0 column:i] setState:NO];
	topLine = MID_LINE;
	bottomLine = MID_LINE;
	[self display];
	
}
/*****************************/
- (void)setBackgroundColor:(NSColor *)theColor { [backgroundColorWell setColor:theColor]; }
- (void)setLineColor:(NSColor *)theColor { [lineColorWell setColor:theColor]; }
- (NSColor *)backgroundColor 
{ 
	return [backgroundColorWell color]; 
}
/*****************************/
- (NSColor *)lineColor { return [lineColorWell color]; }
/*****************************/
- (void)loadFromScore:(id)sender
{
	CustomStaff *cStaff;
	CustomLines *cLines;
	int i;
	ScoreView *score = SCORE;
	int whichStaff = (int)[(NSButton *)sender tag];
	if (score) {
		switch (whichStaff) {
			case 0: cStaff = [score customStaff1]; break;
			case 1: cStaff = [score customStaff2]; break;
			case 2: cStaff = [score customStaff3]; break;
			case 3: cStaff = [score customStaff4]; break;
			default: cStaff = [score customStaff1]; break;
		}
		if (cStaff) {
			[lineColorWell setColor:[cStaff lineColor]];
			[backgroundColorWell setColor:[cStaff backgroundColor]];
			
			cLines = [cStaff getLineArray];
			for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
				[[staffLineButtons cellAtRow:(NUM_CUSTOM_STAFF_LINES-1) - i column:0] setState:(*cLines)[i]];
			}
			[textDisplay setStringValue:[NSString stringWithFormat:@"loading Custom Staff #%d", whichStaff + 1]];
			[self display];
		}			
	}
}
/*****************************/
- (void)updateDisplay:(id)sender
{
	[self display];
}
/*****************************/
- (void)drawRect:(NSRect)rects
{
	float yPos = HIGHEST_LINE;
	int i;
	NSRect back;
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [DRAWER setMusicFont:POINT_SIZE];
    midX = NSMidX([self bounds]);
    midY = NSMidY([self bounds]);
	
	for (i = 0; i < NUM_CUSTOM_STAFF_LINES; i++) {
		if ([(NSButton *)[staffLineButtons cellAtRow:i column:0] state]) {
			topLine = i;
			break;
		}
	}
	for (i = NUM_CUSTOM_STAFF_LINES - 1; i >= 0; i--) {
		if ([(NSButton *)[staffLineButtons cellAtRow:i column:0] state]) {
			bottomLine = i;
			break;
		}
	}
	if (bottomLine > topLine) {
		back = NSMakeRect(START_X, HIGHEST_LINE - (bottomLine * STEP), END_X-START_X, ((bottomLine - topLine) * STEP));
		[[self backgroundColor] set];
		NSRectFillUsingOperation(back, NSCompositingOperationSourceOver);
	}
    [[self lineColor] set];
	for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
		if ([(NSButton *)[staffLineButtons cellAtRow:i column:0] state]) {
            [DRAWER drawThinLine:START_X :yPos :END_X :yPos];
		}
		yPos -= STEP;
	}
	[[NSColor blackColor] set];
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :5.0 :midY-(POINT_SIZE/2) :POINT_SIZE];   
	
}
/*****************************/
- (void)setInScore:(id)sender
{
	ScoreView *score = SCORE;
	if (score) {
		[score setCustomStaff:staffLineButtons :[self lineColor] :[self backgroundColor] :(int)[(NSButton *)sender tag]];
	}
	[textDisplay setStringValue:[NSString stringWithFormat:@"setting Custom Staff #%ld", (long)[(NSButton *)sender tag] + 1]];
}
/*****************************/
- (void)loadCustomStaff:(id)sender
{
    NSArray *stTypes = [[NSArray allocWithZone:nil] initWithObjects:@"nst", nil];
	[textDisplay setStringValue:@"loading Custom Staff from file..."];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:stTypes];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
     NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
		[self readCustomStaff:[[[openReq URLs] objectAtIndex:0] path]];
    }
}
/*****************************/
- (void)readCustomStaff:(NSString *)fileName
{
    int iValue, i;
	NSColor *inColor;
	CustomLines cLines;
    BOOL success = NO;
    NSUnarchiver *ts = NULL;
    NSData *dataStream = [[NSData allocWithZone:nil] initWithContentsOfFile:fileName];
    if (dataStream && [dataStream length] > 0) {
        ts = [[NSUnarchiver allocWithZone:nil] initForReadingWithData:dataStream];
        if (ts) {
            [ts decodeValueOfObjCType:"i" at:&iValue];
            if (iValue == STAFF_VERSION_1) {
				[ts decodeArrayOfObjCType:"c" count:NUM_CUSTOM_STAFF_LINES  at:&cLines];				
				inColor = [ts decodeObject];
				[lineColorWell setColor:inColor];
				inColor = [ts decodeObject];
				[backgroundColorWell setColor:inColor];
				for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
					[[staffLineButtons cellAtRow:(NUM_CUSTOM_STAFF_LINES-1) - i column:0] setState:cLines[i]];
				}
				success = YES;
			}
        }
    }
    if (!success) {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Alert"];
        [alert setInformativeText:@"Could not open custom staff file."];
        [alert addButtonWithTitle:OK_STRING];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertFirstButtonReturn) {}
    }
	[self display];
}
/*******************************/
- (void)saveCustomStaff:(id)sender
{
	NSArchiver *ts = NULL;
    NSString *fileName;
	int iValue, i;
	NSColor *outColor;
	CustomLines cLines;
    NSMutableData *data = [[NSMutableData allocWithZone:nil] init];
    NSArray *stTypes = [[NSArray allocWithZone:nil] initWithObjects:@"nst", nil];
	[textDisplay setStringValue:@"saving Custom Staff to file..."];
    [CONTROLLER setActivity:SAVING_FILE];
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
    [saveReq setTitle:@"NoteAbility Save Custom Staff"];
    [saveReq setAllowedFileTypes:stTypes];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        fileName = [[saveReq URL] path];
        ts = [[NSArchiver allocWithZone:nil] initForWritingWithMutableData:data];
        if (ts) {
            iValue = STAFF_VERSION_1;			
			[ts encodeValueOfObjCType:"i" at:&iValue];
			for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
				cLines[i] = [(NSButton *)[staffLineButtons cellAtRow:(NUM_CUSTOM_STAFF_LINES-1) - i column:0] state];
			}			
			[ts encodeArrayOfObjCType:"c" count:NUM_CUSTOM_STAFF_LINES  at:&cLines];				
			outColor = [lineColorWell color];
			[ts encodeObject:outColor];
			outColor = [backgroundColorWell color];
			[ts encodeObject:outColor];		
            [data writeToFile:fileName atomically:YES];
        }
    }
	[CONTROLLER setActivity:NULL_ACTIVITY];    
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
	
    return;
}
/*****************************/
@end
