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

#import "GFWD.h"
#import "GFWDController.h"
#import "KHTableTextView.h"
#import "NWTypes.h"
#import "ScoreView.h"
@implementation GFWDController

extern NSMutableString *gString;

#define NO_ROW -1
#define GFWDTYPE_VERSION_1 'GFWD'
#define GFWDTYPE_VERSION_2 'GFW2'
#define MIN_LINES 4
#define MIN_LINES2 5
#define FIELDX 8.0			// NOT QUITE
#define FIELDY 52.0
#define FIELDW 106.0
#define FIELDH 32.0

#define SCROLLX 122.0		// NOT QUITE
#define SCROLLY 2.0
#define SCROLLW 234.0
#define SCROLLH 84.0

#define DOCW 214.0
#define DOCH 84.0

#define TEXTX 8.0
#define TEXTY 32.0
#define TEXTW 100.0
#define TEXTH 20.0
#define GFWD_FONT_SIZE 11.0
#define DOC_ADDITION 90.0


/****************************************/
/****************************************/
- (id)init
{
	self = [super init];
    if (self) {
        lastRow = 0;
        editorFont = [NSFont fontWithName:@"Helvetica" size:GFWD_FONT_SIZE];
    }
	return self;
}
/****************************************/
- (NSPanel *)gfwdEditorPanel { return gfwdEditorPanel; }
/****************************************/
- (void)close:(id)sender
{
	[gfwdEditorPanel orderOut:self];
	if (SCORE) [SCORE updateGFWDsThisPage];
}
/****************************************/
- (void)windowWillClose:(NSNotification *)notification
{
    NSWindow *theWindow = [notification object];
	if (gfwdEditorPanel== theWindow) {
		if (SCORE) [SCORE updateGFWDsThisPage];
	}
}
/****************************************/
- (void)clear:(id)sender
{
	NSTextField *nameField;
	NSScrollView *scv;
	NSEnumerator *enum1 = [gfwdNameFields objectEnumerator];
	NSEnumerator *enum2 = [gfwdCodeFields objectEnumerator];
	while ((nameField = [enum1 nextObject])) {
		scv = [enum2 nextObject];
		[nameField setStringValue:@""];
		[[scv documentView] setString:@""];
	}
	lastRow = 0;
}
/****************************************/
- (void)addFunction:(id)sender
{
	NSRect frame;
	NSPoint scrollPoint;
	if (lastRow >= [gfwdNameFields count]) {
		[self insertNewModule:FUNC_TYPE];
	}
	[fwdTypeArray replaceObjectAtIndex:lastRow withObject:[NSNumber numberWithInt:FUNC_TYPE]];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
	[[gfwdScrollView documentView] scrollPoint:NSMakePoint(0.0,0.0)];		
	frame = [[gfwdScrollView documentView] frame];
	scrollPoint = NSMakePoint(0.0, frame.size.height - ((lastRow + 3) * DOC_ADDITION));
	[[gfwdScrollView documentView] scrollPoint:scrollPoint];	
	[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor redColor]];
	[[gfwdNameFields objectAtIndex:lastRow] setStringValue:@"func"];
	[gfwdEditorPanel makeFirstResponder:[gfwdNameFields objectAtIndex:lastRow]];		
	[[gfwdNameFields objectAtIndex:lastRow] selectText:self];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor redColor]];
	lastRow++;
}

/****************************************/
- (void)addMacro:(id)sender
{
	NSRect frame;
	NSPoint scrollPoint;
	if (lastRow >= [gfwdNameFields count]) {
		[self insertNewModule:MACRO_TYPE];
	}
	[fwdTypeArray replaceObjectAtIndex:lastRow withObject:[NSNumber numberWithInt:MACRO_TYPE]];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
	[[gfwdScrollView documentView] scrollPoint:NSMakePoint(0.0,0.0)];		
	frame = [[gfwdScrollView documentView] frame];
	scrollPoint = NSMakePoint(0.0, frame.size.height - ((lastRow + 3) * DOC_ADDITION));
	[[gfwdScrollView documentView] scrollPoint:scrollPoint];	
	[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor blueColor]];
	[[gfwdNameFields objectAtIndex:lastRow] setStringValue:@"macro"];
	[gfwdEditorPanel makeFirstResponder:[gfwdNameFields objectAtIndex:lastRow]];		
	[[gfwdNameFields objectAtIndex:lastRow] selectText:self];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor blueColor]];
	lastRow++;
}
/****************************************/
- (int)alreadyExists:(NSString *)newString
{	
	int i;
	for (i = 0; i < lastRow; ++i) {  // could be lastRow
		if ([newString isEqualToString:[[gfwdNameFields objectAtIndex:i] stringValue]]) {
			return i;
		}
	}
	return NO_ROW;
}
/****************************************/
- (void)insertNewModule:(int)type
{
	NSRect frame = [[gfwdScrollView documentView] frame];
	NSInteger tag = [gfwdNameFields count]; // this is the next elment
	float neededHeight = DOC_ADDITION * (tag + 1);
	float yPos;
	NSColor *textColor;
	switch (type) {
		case GFWD_TYPE: textColor = [NSColor blackColor]; break;
		case LFWD_TYPE: textColor = [NSColor brownColor]; break;
		case MACRO_TYPE: textColor = [NSColor blueColor]; break;
		case FUNC_TYPE: textColor = [NSColor redColor]; break;
		default: textColor = [NSColor blackColor];
	}
	NSRect fieldRect = {{FIELDX, FIELDY}, {FIELDW, FIELDH}};
	NSRect scrollRect = {{SCROLLX, SCROLLY}, {SCROLLW, SCROLLH}};
	NSRect docRect = {{0.0, 0.0}, {DOCW, DOCH}};
	NSRect textRect = {{TEXTX, TEXTY}, {TEXTW, TEXTH}};

	NSScrollView *scv = [[NSScrollView alloc] initWithFrame:scrollRect];	
	NSTextView *docv = [[NSTextView alloc] initWithFrame:docRect];
	NSTextField *field = [[NSTextField alloc] initWithFrame:fieldRect];
	NSTextField *label = [[NSTextField alloc] initWithFrame:textRect];
	
	[fwdTypeArray addObject:[NSNumber numberWithInt:type]];
	
	if (frame.size.height < neededHeight) {
		frame.size.height = neededHeight;		
		[[gfwdScrollView documentView] setFrame:frame];
	}
	else {
		yPos = frame.size.height - neededHeight;
		fieldRect.origin.y += yPos;
		scrollRect.origin.y += yPos;
		textRect.origin.y += yPos;
		[field setFrame:fieldRect];
		[label setFrame:textRect];
		[scv setFrame:scrollRect];
	}
	[field setFont:editorFont];
	[field setTag:tag];
	[field setBordered:YES];
	[field setDrawsBackground:YES];
	[field setAutoresizingMask:NSViewMinYMargin];
	[field setTextColor:textColor];
	
	[gfwdNameFields addObject:field];
	[[gfwdScrollView documentView] addSubview:field];	
	
	[[gfwdCodeFields lastObject] setNextKeyView:field];

	[scv setBorderType:NSBezelBorder];
	[scv setHasVerticalScroller:YES];
	[scv setHasHorizontalScroller:NO];
    [[scv verticalScroller] setControlSize:NSControlSizeSmall];
	[scv setDrawsBackground:YES];
	[docv setTextColor:textColor];
	[docv setFont:editorFont];
	[scv setDocumentView:docv];
	[scv setAutoresizingMask:NSViewMinYMargin];
	[[gfwdScrollView documentView] addSubview:scv];
	[gfwdCodeFields addObject:scv];	
	
	[field setNextKeyView:scv];	
	
	[label setFont:[NSFont fontWithName:@"Helvetica" size:14.0]];
	[label setIntValue:(int)(tag+1)];
	[label setDrawsBackground:NO];
	[label setEditable:NO];
	[label setSelectable:NO];
	[label setBordered:NO];
	[label setAutoresizingMask:NSViewMinYMargin];
	[label setTextColor:[NSColor darkGrayColor]];
	
	[[gfwdScrollView documentView] addSubview:label];
	
	[gfwdScrollView display];
}
/******************************/
- (void)loadNewLFWDWith:(NSString *)newString
{
	NSPoint scrollPoint;
	NSRect frame = [[gfwdScrollView documentView] frame];
	int whichRow = NO_ROW;
	NSInteger len;
	[gfwdEditorPanel makeKeyAndOrderFront:self];
	whichRow = [self alreadyExists:newString];
	if (whichRow == NO_ROW) {
		[self findLastRow];
		if (lastRow >= [gfwdNameFields count]) {
			[self insertNewModule:LFWD_TYPE];
		}
		[fwdTypeArray replaceObjectAtIndex:lastRow withObject:[NSNumber numberWithInt:LFWD_TYPE]];
		[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setSelectedRange:NSMakeRange(0,0)];
		[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
		[gfwdEditorPanel makeFirstResponder:[[gfwdCodeFields objectAtIndex:lastRow] documentView]];		
		[[gfwdNameFields objectAtIndex:lastRow] setStringValue:newString];
		[[gfwdScrollView documentView] scrollPoint:NSMakePoint(0.0,0.0)];		
		frame = [[gfwdScrollView documentView] frame];
		scrollPoint = NSMakePoint(0.0, frame.size.height - ((lastRow + 3) * DOC_ADDITION));
		[[gfwdScrollView documentView] scrollPoint:scrollPoint];	
		[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor brownColor]];
		[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor brownColor]];
		lastRow++;
	}
	else {
		frame = [[gfwdScrollView documentView] frame];
		scrollPoint = NSMakePoint(0.0, frame.size.height - ((whichRow + 3) * DOC_ADDITION));
		[[gfwdScrollView documentView] scrollPoint:scrollPoint];	
		len = [[[[gfwdCodeFields objectAtIndex:whichRow] documentView] string] length];
		[[[gfwdCodeFields objectAtIndex:whichRow] documentView] setSelectedRange:NSMakeRange(len,0)];
		
		NSPoint newScrollOrigin=NSMakePoint(0.0,NSMaxY([[[gfwdCodeFields objectAtIndex:whichRow] documentView] frame])
											- NSHeight([[[gfwdCodeFields objectAtIndex:whichRow] contentView] bounds]));
		
		[[[gfwdCodeFields objectAtIndex:whichRow] documentView] scrollPoint:newScrollOrigin];
		[[[gfwdCodeFields objectAtIndex:whichRow] documentView] setFont:editorFont];
		[gfwdEditorPanel makeFirstResponder:[[gfwdCodeFields objectAtIndex:whichRow] documentView]];
		[[gfwdNameFields objectAtIndex:whichRow] setTextColor:[NSColor brownColor]];
		[[[gfwdCodeFields objectAtIndex:whichRow] documentView] setTextColor:[NSColor brownColor]];
		
	}
}
/******************************/
- (void)loadNewGFWDWith:(NSString *)newString
{
	NSPoint scrollPoint;
	NSRect frame = [[gfwdScrollView documentView] frame];
	int whichRow = NO_ROW;
	NSInteger len;
	[gfwdEditorPanel makeKeyAndOrderFront:self];
	whichRow = [self alreadyExists:newString];
	if (whichRow == NO_ROW) {
		[self findLastRow];
		if (lastRow >= [gfwdNameFields count]) {
			[self insertNewModule:GFWD_TYPE];
		}
		[fwdTypeArray replaceObjectAtIndex:lastRow withObject:[NSNumber numberWithInt:GFWD_TYPE]];
		[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setSelectedRange:NSMakeRange(0,0)];
		[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
		[gfwdEditorPanel makeFirstResponder:[[gfwdCodeFields objectAtIndex:lastRow] documentView]];		
		[[gfwdNameFields objectAtIndex:lastRow] setStringValue:newString];
		[[gfwdScrollView documentView] scrollPoint:NSMakePoint(0.0,0.0)];		
		frame = [[gfwdScrollView documentView] frame];
		scrollPoint = NSMakePoint(0.0, frame.size.height - ((lastRow + 3) * DOC_ADDITION));
		[[gfwdScrollView documentView] scrollPoint:scrollPoint];		
		[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor blackColor]];
		[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor blackColor]];
		lastRow++;
	}
	else {
		frame = [[gfwdScrollView documentView] frame];
		scrollPoint = NSMakePoint(0.0, frame.size.height - ((whichRow + 3) * DOC_ADDITION));
		[[gfwdScrollView documentView] scrollPoint:scrollPoint];	
		len = [[[[gfwdCodeFields objectAtIndex:whichRow] documentView] string] length];
		[[[gfwdCodeFields objectAtIndex:whichRow] documentView] setSelectedRange:NSMakeRange(len,0)];
		
		NSPoint newScrollOrigin=NSMakePoint(0.0,NSMaxY([[[gfwdCodeFields objectAtIndex:whichRow] documentView] frame])
			- NSHeight([[[gfwdCodeFields objectAtIndex:whichRow] contentView] bounds]));
		
		[[[gfwdCodeFields objectAtIndex:whichRow] documentView] scrollPoint:newScrollOrigin];
		[[[gfwdCodeFields objectAtIndex:whichRow] documentView] setFont:editorFont];
		[gfwdEditorPanel makeFirstResponder:[[gfwdCodeFields objectAtIndex:whichRow] documentView]];		
		[[gfwdNameFields objectAtIndex:whichRow] setTextColor:[NSColor blackColor]];
		[[[gfwdCodeFields objectAtIndex:whichRow] documentView] setTextColor:[NSColor blackColor]];
	}
}
/****************************************/
- (void)appendNewGFWD:(NSString *)name :(NSString *)code :(int)type
{
	int whichRow = NO_ROW;
	whichRow = [self alreadyExists:name];
	if (whichRow == NO_ROW) {
		[self findLastRow];
		if (lastRow >= [gfwdNameFields count]) {
			[self insertNewModule:type];
		}
		[fwdTypeArray replaceObjectAtIndex:lastRow withObject:[NSNumber numberWithInt:type]];
		switch (type) {
			case GFWD_TYPE: 
				[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor blackColor]];
				[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor blackColor]];
				break;
			case LFWD_TYPE: 
				[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor brownColor]];
				[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor brownColor]];
				break;
			case MACRO_TYPE: 
				[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor blueColor]];
				[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor blueColor]];
				break;
			case FUNC_TYPE: 
				[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor redColor]];
				[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor redColor]];
				break;
		}
		[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
		[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setString:code];
		[[gfwdNameFields objectAtIndex:lastRow] setStringValue:name];
		lastRow++;
	}
}
/****************************************/
- (void)findLastRow
{
/*
	int counter = [gfwdNameFields count] - 1;
	lastRow = [gfwdNameFields count];
	while (counter >= 0) {
		if ([[[gfwdNameFields objectAtIndex:counter] stringValue] isEqualToString:@""]) {
			lastRow = counter;
			counter--;
		}
		else return;
	}
*/
}
/****************************************/
- (void)updateCodeWithName:(NSString *)str with:(NSString *)data
{
	NSString *name;
	int i;
	for (i = 0 ; i < lastRow; ++i) {
		name =  [[gfwdNameFields objectAtIndex:i] stringValue];
		if ([name isEqualToString:str]) {
			[[[gfwdCodeFields objectAtIndex:i] documentView] setString:data];
			return;
		}
	}
}

/****************************************/
- (NSString *)findCodeWithName:(NSString *)str
{
	NSString *name;
	int i;
	for (i = 0 ; i < [gfwdNameFields count]; ++i) {
		name =  [[gfwdNameFields objectAtIndex:i] stringValue];
		if ([name isEqualToString:str]) {
			return [[[gfwdCodeFields objectAtIndex:i] documentView] string];
		}
	}
	return nil;
}
/****************************************/
- (float)calculateDurationOf:(NSString *)str
{
	int i;
	NSString *name;
	for (i = 0 ; i < [gfwdNameFields count]; ++i) {
		name =  [[gfwdNameFields objectAtIndex:i] stringValue];
		if ([name isEqualToString:str]) {
			return [self durationOf:[[[gfwdCodeFields objectAtIndex:i] documentView] string]];
		}
	}
	return 0.0;
}
/****************************************/
- (float)durationOf:(NSString *)code
{	
	NSInteger i, len;
	float duration = 0.0;
	float dur;
	NSString *line;
	NSScanner *scan;
	NSArray *strings = [code componentsSeparatedByString:@"\n"];
	for (i = 0; i < [strings count]; ++i) {
		line = [strings objectAtIndex:i];
		len = [line length];
		if (len > 0) {
			dur = 0.0;
			scan = [NSScanner scannerWithString:line];
			[scan setCharactersToBeSkipped:[NSCharacterSet whitespaceCharacterSet]];
			[scan scanFloat:&dur];
			duration += dur;
		}
	}
	return duration;	
}
/****************************************/
- (int)dataCount
{
	return lastRow;
}
/****************************************/
- (void)setDataCount:(int)dc
{
	lastRow = dc;
}
/****************************************/
- (NSString *)nameAt:(int)index
{
	if (index < [gfwdNameFields count]) {
		return [[gfwdNameFields objectAtIndex:index] stringValue];
	}
	return nil;
}
/****************************************/
- (NSString *)codeAt:(int)index
{
	if (index < [gfwdCodeFields count]) {
		return [[[gfwdCodeFields objectAtIndex:index] documentView] string];
	}
	return nil;
}
/****************************************/
- (int)typeAt:(int)index
{
	if (index < [fwdTypeArray count]) 
		return [[fwdTypeArray objectAtIndex:index] intValue];
	return 0;
}
/****************************************/
- (void) syncWithScore:(GFWDStruct)gfwdData
{
	int i;
	lastRow = 0;
	int type;
	for (i = 0; i < gfwdData.dataCount; ++i) {
		type = [[gfwdData.typeList objectAtIndex:i] intValue];
		if (i >= [gfwdNameFields count]) {
			[self insertNewModule:type];
		}
		else [fwdTypeArray replaceObjectAtIndex:i withObject:[NSNumber numberWithInt:type]];
		lastRow++;
		[[gfwdNameFields objectAtIndex:i] setStringValue:[gfwdData.nameList objectAtIndex:i]];
		[[[gfwdCodeFields objectAtIndex:i] documentView] setString:[gfwdData.codeList objectAtIndex:i]];
		switch (type) {
			case GFWD_TYPE:
				[[gfwdNameFields objectAtIndex:i] setTextColor:[NSColor blackColor]];
				[[[gfwdCodeFields objectAtIndex:i] documentView] setTextColor:[NSColor blackColor]];
				break;
			case MACRO_TYPE:
				[[gfwdNameFields objectAtIndex:i] setTextColor:[NSColor blueColor]];
				[[[gfwdCodeFields objectAtIndex:i] documentView] setTextColor:[NSColor blueColor]];
				break;
			case LFWD_TYPE:
				[[gfwdNameFields objectAtIndex:i] setTextColor:[NSColor brownColor]];
				[[[gfwdCodeFields objectAtIndex:i] documentView] setTextColor:[NSColor brownColor]];
				break;
			case FUNC_TYPE:
				[[gfwdNameFields objectAtIndex:i] setTextColor:[NSColor redColor]];
				[[[gfwdCodeFields objectAtIndex:i] documentView] setTextColor:[NSColor redColor]];
				break;
			default:
				[[gfwdNameFields objectAtIndex:i] setTextColor:[NSColor blackColor]];
				[[[gfwdCodeFields objectAtIndex:i] documentView] setTextColor:[NSColor blackColor]];
		}
	}	
	lastRow = gfwdData.dataCount;
	if (lastRow <= [gfwdNameFields count]) {
		for (i = lastRow; i < [gfwdNameFields count]; ++i) {
			[[gfwdNameFields objectAtIndex:i] setStringValue:@""];
			[[[gfwdCodeFields objectAtIndex:i] documentView] setString:@""];
			[[gfwdNameFields objectAtIndex:i] setTextColor:[NSColor blackColor]];
			[[[gfwdCodeFields objectAtIndex:i] documentView] setTextColor:[NSColor blackColor]];			
		}
	}
}
/****************************************/
- (void)showEditor
{
	if ([gfwdEditorPanel isVisible]) [gfwdEditorPanel orderOut:self];
	else [gfwdEditorPanel orderFront:self];
}
/****************************************/
- (void)addGFWD:(id)sender
{
	NSRect frame;
	NSPoint scrollPoint;
	if (lastRow >= [gfwdNameFields count]) {
		[self insertNewModule:GFWD_TYPE];
	}
	[fwdTypeArray replaceObjectAtIndex:lastRow withObject:[NSNumber numberWithInt:GFWD_TYPE]];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
	[[gfwdScrollView documentView] scrollPoint:NSMakePoint(0.0,0.0)];		
	frame = [[gfwdScrollView documentView] frame];
	scrollPoint = NSMakePoint(0.0, frame.size.height - ((lastRow + 3) * DOC_ADDITION));
	[[gfwdScrollView documentView] scrollPoint:scrollPoint];	
	[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor blackColor]];
	[[gfwdNameFields objectAtIndex:lastRow] setStringValue:@"newGFWD"];
	[gfwdEditorPanel makeFirstResponder:[gfwdNameFields objectAtIndex:lastRow]];		
	[[gfwdNameFields objectAtIndex:lastRow] selectText:self];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor blackColor]];
	lastRow++;
}
/****************************************/
- (void)addLFWD:(id)sender
{
	NSRect frame;
	NSPoint scrollPoint;
	if (lastRow >= [gfwdNameFields count]) {
		[self insertNewModule:LFWD_TYPE];
	}
	[fwdTypeArray replaceObjectAtIndex:lastRow withObject:[NSNumber numberWithInt:LFWD_TYPE]];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
	[[gfwdScrollView documentView] scrollPoint:NSMakePoint(0.0,0.0)];		
	frame = [[gfwdScrollView documentView] frame];
	scrollPoint = NSMakePoint(0.0, frame.size.height - ((lastRow + 3) * DOC_ADDITION));
	[[gfwdScrollView documentView] scrollPoint:scrollPoint];	
	[[gfwdNameFields objectAtIndex:lastRow] setTextColor:[NSColor brownColor]];
	[[gfwdNameFields objectAtIndex:lastRow] setStringValue:@"newLFWD"];
	[gfwdEditorPanel makeFirstResponder:[gfwdNameFields objectAtIndex:lastRow]];		
	[[gfwdNameFields objectAtIndex:lastRow] selectText:self];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setFont:editorFont];
	[[[gfwdCodeFields objectAtIndex:lastRow] documentView] setTextColor:[NSColor brownColor]];
	lastRow++;
}
/****************************************/
/****************************************/
- (void)load:(id)sender
{
	NSArray *gfwdTypes = [[NSArray alloc] initWithObjects:@"txt", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
	[openReq setAllowedFileTypes:gfwdTypes];
	[openReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
	[openReq setAllowsMultipleSelection:NO];

    //- (void)beginSheetModalForWindow:(NSWindow *)window completionHandler:(void (^)(NSModalResponse result))handler NS_AVAILABLE_MAC(10_6);

    [openReq beginSheetModalForWindow:gfwdEditorPanel completionHandler:^(NSInteger result) {
        if (result == NSModalResponseOK) {
            [self readGFWDLibrary: [[[openReq URLs] objectAtIndex:0] path]];
        }
        else {
            [openReq close];
        }
    }];
    
}


/****************************************/
- (void)readGFWDLibrary:(NSString *)fileName
{
    int lineCounter;
    BOOL success = NO;
	int version = 0;
	int type = GFWD_TYPE;
	NSString *name, *openP, *closeP, *typeName;
	NSMutableString *code;
	NSString *readString = [NSString stringWithContentsOfFile:fileName encoding:NSASCIIStringEncoding error:NULL];
	NSArray *stringArray = [readString componentsSeparatedByString:@"\n"];
	if ([stringArray count] == 0) version = 0;
	else if ([[stringArray objectAtIndex:0] isEqualToString:@"GFWD"]) version = 1;
	else if ([[stringArray objectAtIndex:0] isEqualToString:@"GFW2"]) version = 2;
	if (version == 1) {
		lineCounter = 1;
		while(lineCounter < [stringArray count] - MIN_LINES) {
			name = [stringArray objectAtIndex:lineCounter++];
			openP = [stringArray objectAtIndex:lineCounter++];
			while (![openP isEqualToString:@"{"]) openP = [stringArray objectAtIndex:lineCounter++];
			code = [NSMutableString stringWithString:[stringArray objectAtIndex:lineCounter++]];	
			closeP = [stringArray objectAtIndex:lineCounter++];
			while (![closeP isEqualToString:@"}"]) {
				[code appendString:[NSString stringWithFormat:@"\n%@", closeP]];
				closeP = [stringArray objectAtIndex:lineCounter++];			
			}
			[self appendNewGFWD:name :code :GFWD_TYPE]; // all the version 1 segments are GFWD....
		}
		success = YES;
	}
	else if (version == 2) {
		lineCounter = 1;
		while(lineCounter < [stringArray count] - MIN_LINES2) {
			typeName = [stringArray objectAtIndex:lineCounter++];
			if ([typeName isEqualToString:@"MACRO"]) type = MACRO_TYPE;
			else if ([typeName isEqualToString:@"LFWD"]) type = LFWD_TYPE;
			else if ([typeName isEqualToString:@"FUN"]) type = FUNC_TYPE;
			else type = GFWD_TYPE;
			name = [stringArray objectAtIndex:lineCounter++];
			openP = [stringArray objectAtIndex:lineCounter++];
			while (![openP isEqualToString:@"{"]) openP = [stringArray objectAtIndex:lineCounter++];
			code = [NSMutableString stringWithString:[stringArray objectAtIndex:lineCounter++]];	
			closeP = [stringArray objectAtIndex:lineCounter++];
			while (![closeP isEqualToString:@"}"]) {
				[code appendString:[NSString stringWithFormat:@"\n%@", closeP]];
				closeP = [stringArray objectAtIndex:lineCounter++];			
			}
			[self appendNewGFWD:name :code :type]; // all the version 1 segments are GFWD....
		}
	}
    else {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Alert"];
        [alert setInformativeText: @"Unable to Read GFWD File"];
        [alert addButtonWithTitle:@"OK"];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertFirstButtonReturn) {}
    }
}
/****************************************/
- (void)save:(id)sender
{
    NSString *fileName;
    NSInteger type, maxCount;
    NSArray *types = [[NSArray alloc] initWithObjects:@"txt", nil];
	NSEnumerator *enum1, *enum2, *enum3;
	NSMutableString *gString = [NSMutableString stringWithCapacity:4096];
	maxCount = [gfwdNameFields count];
	NSTextField *name;
	NSScrollView *code;
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setTitle:@"NoteAbility Save GFWD Data"];
    [saveReq setAllowedFileTypes:types];
    [saveReq setAccessoryView:nil];
    [saveReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
	enum1 = [gfwdNameFields objectEnumerator];
	enum2 = [gfwdCodeFields objectEnumerator];
	enum3 = [fwdTypeArray objectEnumerator];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        fileName = [[saveReq URL] path];
		[gString appendString:[NSString stringWithFormat:@"%c%c%c%c\n",'G', 'F', 'W', '2']];
		while ((name = [enum1 nextObject])) {
			code = [enum2 nextObject];
			type = [[enum3 nextObject] intValue];
			switch (type) {
				case GFWD_TYPE:[gString appendString:@"GFWD\n"]; break;
				case LFWD_TYPE:[gString appendString:@"LFWD\n"]; break;
				case MACRO_TYPE:[gString appendString:@"MACRO\n"]; break;
				case FUNC_TYPE:[gString appendString:@"FUN\n"]; break;
            }	
			[gString appendString:[NSString stringWithFormat:@"%@\n{\n%@\n}\n", [name stringValue], [[code documentView] string]]];
		}
		[gString writeToFile:fileName atomically:YES encoding:NSUTF8StringEncoding error:NULL];
	}
}
/****************************************/
- (void)awakeFromNib
{
	[gfwdEditorPanel setDelegate:self];
	[gfwdEditorPanel setFrameAutosaveName:@"gfwdEditorPanel"];
	[gfwdEditorPanel setFloatingPanel:YES];
	[[gfwdScrollView documentView] scrollPoint:NSMakePoint(0.0, 0.0)];
	gfwdNameFields = [[NSMutableArray alloc] initWithCapacity:4];
	gfwdCodeFields = [[NSMutableArray alloc] initWithCapacity:4];
	fwdTypeArray = [[NSMutableArray alloc] initWithCapacity:4];
}

/****************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC GFWDController\n");
#endif
	if (gfwdNameFields) {
		[gfwdNameFields removeAllObjects];
	}
	if (gfwdCodeFields) {
		[gfwdCodeFields removeAllObjects];
	}
}
/****************************************/
@end
