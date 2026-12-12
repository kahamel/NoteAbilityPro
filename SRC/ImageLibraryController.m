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

#import "ImageLibraryController.h"
#import "NWAll.h"
#import "localStrings.h"
#import "DraggableScrollView.h"
#import "PDFImageView.h"

@implementation ImageLibraryController
/***************************************/
static 	NSString 		*imageLibraryPath;

/***************************************/
#define NUM_IMAGE_LIBRARY_ELEMENTS 20
#define IMAGE_LIBRARY_VERSION_1 'LIM1'
#define IMAGE_LIBRARY_VERSION_2 'LIM2'
#define IL_RECT_WIDTH 113.0
#define IL_RECT_HEIGHT 74.0
#define IL_RECT_XORIGIN 20.0
#define IL_RECT_YORIGIN 2.0
#define IL_RECT2_XORIGIN 157.0
#define IL_RECT2_YORIGIN 2.0
#define IL_PDF_WIDTH 100.0
#define IL_PDF_HEIGHT 60.0
#define IL_B_WIDTH 20.0
#define IL_B_HEIGHT 21.0
#define IL_B1_XORIGIN 1.0
#define IL_B1_YORIGIN 50.0
#define IL_B2_XORIGIN 138.0
#define IL_B2_YORIGIN 50.0
#define IL_RECT_ADDITION 75.0
#define IL_FONT_PSIZE 11.0
#define START_SCROLL 400.0
#define START_LIB_ARRAY 10
/***************************************/


- (id)init
{
	self = [super init];
    if (self) {
        [[NSBundle mainBundle] loadNibNamed:@"ImageLibrary" owner:self topLevelObjects:nil];
        imageLibraryPath = [[NSBundle mainBundle] pathForResource:@"default" ofType:@"ni"];
    }
	return self;
}
/***************************************/
- (void)awakeFromNib
{
	[imageLibPanel setFrameAutosaveName:@"imageLibraryPanel"];
	[imageLibPanel setFloatingPanel:YES];
	[imageLibPanel setDelegate:self];
	[[imageScrollView documentView] scrollPoint:NSMakePoint(0.0, START_SCROLL)];
	imageArray = [[NSMutableArray alloc] initWithCapacity:START_LIB_ARRAY];
	[imageLib0 setTag:0];
	[imageLib1 setTag:1];
	[imageLib2 setTag:2];
	[imageLib3 setTag:3];
	[imageLib4 setTag:4];
	[imageLib5 setTag:5];
	[imageLib6 setTag:6];
	[imageLib7 setTag:7];
	[imageLib8 setTag:8];
	[imageLib9 setTag:9];
	[imageLib10 setTag:10];
	[imageLib11 setTag:11];
	[imageLib12 setTag:12];
	[imageLib13 setTag:13];
	[imageLib14 setTag:14];
	[imageLib15 setTag:15];
	[imageLib16 setTag:16];
	[imageLib17 setTag:17];
	[imageLib18 setTag:18];
	[imageLib19 setTag:19];
	[imageArray addObject:imageLib0];
	[imageArray addObject:imageLib1];
	[imageArray addObject:imageLib2];
	[imageArray addObject:imageLib3];
	[imageArray addObject:imageLib4];
	[imageArray addObject:imageLib5];
	[imageArray addObject:imageLib6];
	[imageArray addObject:imageLib7];
	[imageArray addObject:imageLib8];
	[imageArray addObject:imageLib9];
	[imageArray addObject:imageLib10];
	[imageArray addObject:imageLib11];
	[imageArray addObject:imageLib12];
	[imageArray addObject:imageLib13];
	[imageArray addObject:imageLib14];
	[imageArray addObject:imageLib15];
	[imageArray addObject:imageLib16];
	[imageArray addObject:imageLib17];
	[imageArray addObject:imageLib18];
	[imageArray addObject:imageLib19];
	[imageLib0 makeSelected:YES];
	selectedImage = 0;	
}

/***************************************/
- (IBAction)increaseImageLibrary:(id)sender
{
	NSRect frame = [[imageScrollView documentView] frame];
	NSInteger tag = [imageArray count];
	NSRect svRect = {{IL_RECT_XORIGIN, IL_RECT_YORIGIN}, {IL_RECT_WIDTH, IL_RECT_HEIGHT}};
	NSRect pdfRect = {{0.0, 0.0}, {IL_PDF_WIDTH, IL_PDF_HEIGHT}};
	NSRect b1Rect = {{IL_B1_XORIGIN, IL_B1_YORIGIN}, {IL_B_WIDTH, IL_B_HEIGHT}};
	NSRect b2Rect = {{IL_B2_XORIGIN, IL_B2_YORIGIN}, {IL_B_WIDTH, IL_B_HEIGHT}};
	DraggableScrollView *dsv = [[DraggableScrollView alloc] initWithFrame:svRect];
	PDFImageView *pdfv = [[PDFImageView alloc] initWithFrame:pdfRect];
	DraggableScrollView *dsv2 = [[DraggableScrollView alloc] initWithFrame:svRect];
	PDFImageView *pdfv2 = [[PDFImageView alloc] initWithFrame:pdfRect];
	NSButton *button1 = [[NSButton alloc] initWithFrame:b1Rect];
	NSButton *button2 = [[NSButton alloc] initWithFrame:b2Rect];
	frame.size.height += IL_RECT_ADDITION;
	[[imageScrollView documentView] setFrame:frame];
	[dsv setBorderType:NSBezelBorder];
	[dsv setHasVerticalScroller:YES];
	[dsv setHasHorizontalScroller:YES];
	[[dsv verticalScroller] setControlSize:NSControlSizeSmall];
	[[dsv horizontalScroller] setControlSize:NSControlSizeSmall];
	[dsv setDrawsBackground:NO];
	[dsv setDocumentView:pdfv];
	[dsv setAutoresizingMask:NSViewMinYMargin];
	[[imageScrollView documentView] addSubview:dsv];
	[imageArray addObject:pdfv];
	[pdfv setTag:tag];
	[pdfv setImageController:self];
    [button1 setButtonType:NSButtonTypeMomentaryPushIn];
	[button1 setFont:[NSFont fontWithName:@"Lucida Grande" size:IL_FONT_PSIZE]];
	[button1 setTitle:@"X"];
	[button1 setTag:tag];
	tag++;
	[button1 setTarget:self];
	[button1 setAction:@selector(clearImage:)];
	[button1 setAutoresizingMask:NSViewMinYMargin];
	[button1 setBordered:YES];
    [button1 setBezelStyle:NSBezelStyleShadowlessSquare];
	[[imageScrollView documentView] addSubview:button1];
	[dsv2 setBorderType:NSBezelBorder];
	[dsv2 setHasVerticalScroller:YES];
	[dsv2 setHasHorizontalScroller:YES];
	[[dsv2 verticalScroller] setControlSize:NSControlSizeSmall];
	[[dsv2 horizontalScroller] setControlSize:NSControlSizeSmall];
	[dsv2 setDrawsBackground:NO];
	[dsv2 setDocumentView:pdfv2];
	[dsv2 setAutoresizingMask:NSViewMinYMargin];
	[dsv2 setFrameOrigin:NSMakePoint(IL_RECT2_XORIGIN,IL_RECT2_YORIGIN)];
	[[imageScrollView documentView] addSubview:dsv2];
	[imageScrollView display];
	[imageArray addObject:pdfv2];
	[pdfv2 setTag:tag];
	[pdfv2 setImageController:self];
    [button2 setButtonType:NSButtonTypeMomentaryPushIn];
	[button2 setFont:[NSFont fontWithName:@"Lucida Grande" size:IL_FONT_PSIZE]];
	[button2 setTitle:@"X"];
	[button2 setTag:tag];
	tag++;
	[button2 setTarget:self];
	[button2 setAction:@selector(clearImage:)];
	[button2 setAutoresizingMask:NSViewMinYMargin];
	[button2 setBordered:YES];
    [button2 setBezelStyle:NSBezelStyleShadowlessSquare];
	[[imageScrollView documentView] addSubview:button2];	
}
/***************************************/
- (void)changeSelectionTo:sender
{
	NSInteger tag = [(PDFImageView *)sender tag];
	int oldTag = selectedImage;
	if (tag < [imageArray count] && oldTag < [imageArray count]) {
		[[imageArray objectAtIndex:selectedImage] makeSelected:NO];
		[[imageArray objectAtIndex:tag] makeSelected:YES];
		[[imageArray objectAtIndex:oldTag] display];
		[[imageArray objectAtIndex:tag] display];
		selectedImage = (int)tag;
	}
}
/***************************************/
- (void)loadImageLibrary:(id)sender
{
    NSArray *libTypes = [[NSArray alloc] initWithObjects:@"ni", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
	[openReq setAllowedFileTypes:libTypes];
	[openReq setDirectoryURL:[NSURL fileURLWithPath:DEF_IMAGE_LIBRARY]];
	[openReq setAllowsMultipleSelection:NO];
    
    
    [openReq beginSheetModalForWindow:imageLibPanel completionHandler:^(NSInteger result) {
        if (result == NSModalResponseOK) {
            [self readImageLibrary: [[[openReq URLs] objectAtIndex:0] path]];
        }
        else {
            [openReq close];
        }
    }];
}
/********************************/
- (void)readImageLibrary:(NSString *)fileName
{
    int iValue, maxCount, i;
    BOOL success = NO;
    NSUnarchiver *ts = NULL;
    NSData *dataStream = [[NSData alloc] initWithContentsOfFile:fileName];
    if (dataStream && [dataStream length] > 0) {
        ts = [[NSUnarchiver alloc] initForReadingWithData:dataStream];
        if (ts) {
            [ts decodeValueOfObjCType:"i" at:&iValue];
            if (iValue == IMAGE_LIBRARY_VERSION_1) {
				for (i = 0; i < NUM_IMAGE_LIBRARY_ELEMENTS; i++) {
					[self readImageLibraryField:ts :[imageArray objectAtIndex:i]];
				}
                success = YES;
				[imageLibraryPathDisplay setStringValue:fileName];				
            }
			else if (iValue == IMAGE_LIBRARY_VERSION_2) {
				[ts decodeValueOfObjCType:"i" at:&maxCount];
				while ([imageArray count] < maxCount) {
					[self increaseImageLibrary:self];
				}
				for (i = 0; i < maxCount; i++) {
					[self readImageLibraryField:ts :[imageArray objectAtIndex:i]];
				}	
                success = YES;
				[imageLibraryPathDisplay setStringValue:fileName];				
			}
        }
    }
    if (!success) {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Alert"];
        [alert setInformativeText:CANTOPENTL_STRING];
        [alert addButtonWithTitle:OK_STRING];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertFirstButtonReturn) {}
    }
}
/***************************/
- (void)readImageLibraryField:(NSUnarchiver *)ts :(PDFImageView *)iv
{
    NSImage *newImage;
    newImage = [ts decodeObject];
    if ([newImage isKindOfClass:[NSImage class]]) {
		[iv setImage:newImage];
		[iv calcFrame:newImage];
	}
	else [iv setImage:nil];
}
/*******************************/
- (void)saveImageLibrary:sender
{
    NSArray *libTypes = [[NSArray alloc] initWithObjects:@"ni", nil];
	NSArchiver *ts = NULL;
    NSString *fileName;
	NSInteger i, maxCount;
    NSMutableData *data = [[NSMutableData alloc] init];
    int iValue;
	NSImage *image;
    [CONTROLLER setActivity:SAVING_FILE];
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setTitle:@"NoteAbility Save Image Library"];
    [saveReq setAllowedFileTypes:libTypes];
    [saveReq setAccessoryView:nil];
    [saveReq setDirectoryURL:[NSURL URLWithString:[[[PREFERENCES directoryOutlet] stringValue] stringByStandardizingPath]]];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        fileName = [[saveReq URL] path];
        ts = [[NSArchiver alloc] initForWritingWithMutableData:data];
        if (ts) {
            iValue = IMAGE_LIBRARY_VERSION_2;			
            [ts encodeValueOfObjCType:"i" at:&iValue];
			maxCount = [imageArray count];
            [ts encodeValueOfObjCType:"i" at:&maxCount];
			for (i = 0; i < maxCount; i++) {
				image = [[imageArray objectAtIndex:i] image];
				if (image) [ts encodeRootObject:image];
				else [ts encodeObject:[NSString stringWithCString:"none" encoding:NSUTF8StringEncoding]];
			}
            [data writeToFile:fileName atomically:YES];
            [imageLibraryPathDisplay setStringValue:fileName];
        }
    }
	[CONTROLLER setActivity:NULL_ACTIVITY];    
}
/*******************************/
- (void)clearImage:sender
{
	NSInteger index = [(NSButton *)sender tag];
	if (index < [imageArray count]) {
		[[imageArray objectAtIndex: index] setImage:nil];
	}
}
/*******************************/
- (void)shiftImageVert:sender
{
	id lastImage;
    float distance;
    NSPoint point;
    NSEvent *lastEvent = [NSApp currentEvent];
	NSMutableArray *editList = [CONTROLLER editList];
	if ([editList count]) {
		lastImage = [editList objectAtIndex:0];
		if (lastImage) {
			distance = [[lastImage staffAssoc] staffLine];
            if ([lastEvent modifierFlags] & NSEventModifierFlagShift) distance = distance * 2;
			point.x = [lastImage x1] ;
			point.y = [lastImage y1] + (distance * [(NSButton *)sender tag]);
			[lastImage adjustToNewPoint:point];	
			[lastImage calcOffsets];	
			[[SCORE findSystemFromMeasure:[lastImage measureNum]] refreshSystem];
		}
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}
}
/*******************************/
- (void)shiftImageHor:sender
{
	id lastImage;
    float distance;
    NSPoint point;
    NSEvent *lastEvent = [NSApp currentEvent];
	NSMutableArray *editList = [CONTROLLER editList];
	if ([editList count]) {
		lastImage = [editList objectAtIndex:0];
		if (lastImage) {
			distance = [[lastImage staffAssoc] staffLine];
            if ([lastEvent modifierFlags] & NSEventModifierFlagShift) distance = distance * 2;
			point.x = [lastImage x1] + (distance * [(NSButton *)sender tag]);
			point.y = [lastImage y1];
			[lastImage adjustToNewPoint:point];	
			[lastImage calcOffsets];	
			[[SCORE findSystemFromMeasure:[lastImage measureNum]] refreshSystem];
		}
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}
}
/*******************************/
enum { IMAGE_ABOVE_STAFF, IMAGE_ON_STAFF, IMAGE_BELOW_STAFF };
- (void)insertImage:sender
{
	NWImportGraphic *importImage;
	NSImage *image = nil;
	NSMutableArray *eList = [CONTROLLER editList];
	ScoreView *score = SCORE;
	float height;
	int index = selectedImage;
	NSPoint newLocation;
    if ([score isKindOfClass:[ScoreView class]]) {
		if (index < [imageArray count]) image = [[imageArray objectAtIndex:index] image];
		if (image) {
			importImage = [[NWImportGraphic alloc] initWithImage:image];
			if (importImage) {
				[CHOOSER locateImportGraphic:importImage];
				newLocation.x = [importImage x1];
				newLocation.y = [importImage y1];
				height = [importImage imageHeight];
				if ([imagePosOutlet selectedTag] == IMAGE_ABOVE_STAFF) {
					newLocation.y += [[importImage staffAssoc] pointSize];
					[importImage adjustToNewPoint:newLocation];
					[importImage calcOffsets];
				}
				else if ([imagePosOutlet selectedTag] == IMAGE_ON_STAFF) {
					newLocation.y += ([[importImage staffAssoc] pointSize] - height) / 2;
					[importImage adjustToNewPoint:newLocation];
					[importImage calcOffsets];
				}
				else if ([imagePosOutlet selectedTag] == IMAGE_BELOW_STAFF) {
					newLocation.y -= height;
					[importImage adjustToNewPoint:newLocation];
					[importImage calcOffsets];
				}				
                [score clearEditListAndUpdate];
                [eList addObject:importImage];
                [EDITOR setRedrawMeasures:eList];
			}
		}
	}
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[score window] makeFirstResponder:score];	
}
/***************************************/
- (void)addImageToAudio:(id)sender
{
 	ScoreView *score = SCORE;
	id note;
	NSImage *image = nil;
	int index = selectedImage;
	NSEnumerator *enum1;
	NSMutableArray *eList = [CONTROLLER editList]; 
	if ([score isKindOfClass:[ScoreView class]]) {
		if (index < [imageArray count]) image = [[imageArray objectAtIndex:index] image];
		if (image) {
			enum1 = [eList objectEnumerator];
			while ((note = [enum1 nextObject])) {
				if ([note routineCode] == IMPORT_SOUND) {
					[note importAudioImage:image];
				}
			}
		}
		[EDITOR setRedrawMeasures:eList];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
		[[score window] makeFirstResponder:score];	
	}			
}
/***************************************/
- (id)imageLibPanel
{
	return imageLibPanel;
}
/***************************************/
- (int)selectedImage
{
	return selectedImage;
}
/***************************************/
- (void)showImageLibraryPanel
{
	if ([imageLibPanel isVisible]) [imageLibPanel orderOut:self];
	else [imageLibPanel orderFront:self];
}
/***************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC imageLibraryController\n");
#endif
	[imageArray removeAllObjects];
}
/***************************************/
@end
