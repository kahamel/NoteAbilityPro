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

//  Copyright (c) 2003, Apple Computer, Inc. All rights reserved.

// See legal notice below.

#import "PDFImageView.h"
#import "DraggableScrollView.h"
#import "ImageLibraryController.h"
#import "UniformTypeIdentifiers/UniformTypeIdentifiers.h"

@implementation PDFImageView

#pragma mark PRIVATE INSTANCE METHODS

//	pdfRep -- Return the image-representation used for PDFs. This
//	representation can tell us things like the PDF's page count.
- (NSImageRep *)pdfRep
{
    //	Assume our sole representation is the PDF representation.
    return [[[self image] representations] lastObject];
//	return [[self image] NSPDFImageRep];
}



#pragma mark PUBLIC INSTANCE METHODS

- (void)makeSelected:(BOOL)yesOrNo
{
	isSelected = yesOrNo;
}
- (BOOL)isSelected
{
	return isSelected;
}
- (void)setImageController:(id)controller
{
	imageController = controller;
}
//	loadFromPath: -- Load the PDF at the specified path into the view.
//	This automatically resizes the view to fit all pages of the document.
#define MIN_WIDTH 100.0
#define MIN_HEIGHT 60.0

- (void) loadFromPath: (NSString *) path
{
//    NSPDFImageRep	*pdfRep;
    NSImageRep		*pdfRep;
    NSImage			*pdfImage;
    NSRect			frame;
    pdfImage = [[NSImage alloc] init];
	pdfRep = [NSImageRep imageRepWithContentsOfFile:path];
    [pdfImage addRepresentation:pdfRep];
	frame.origin = NSMakePoint(0.0,0.0);
	frame.size = [pdfImage size];
    [self setImage: pdfImage];
	if (frame.size.width < MIN_WIDTH) frame.size.width = MIN_WIDTH;
	if (frame.size.height < MIN_HEIGHT) frame.size.height = MIN_HEIGHT;
	
    [super setFrame: frame];

	[pdfImage setName:[path lastPathComponent]];
    if ([self isFlipped])
        [self scrollPoint: NSMakePoint (0, 0)];
    else
        [self scrollPoint: NSMakePoint (0, frame.size.height)];
}

- (void)calcFrame:(NSImage *)theImage
{
    NSRect			frame;
	if (theImage) {
		frame.origin = NSMakePoint(0.0,0.0);
		frame.size = [theImage size];
		if (frame.size.width < MIN_WIDTH) frame.size.width = MIN_WIDTH;
		if (frame.size.height < MIN_HEIGHT) frame.size.height = MIN_HEIGHT;
		
		[super setFrame: frame];
		if ([self isFlipped])
			[self scrollPoint: NSMakePoint (0, 0)];
		else
			[self scrollPoint: NSMakePoint (0, frame.size.height)];
	}
}

#pragma mark PUBLIC INSTANCE METHODS -- NSView OVERRIDES

- (void) drawRect: (NSRect) rect
{
	NSRect visibleRect = [[self enclosingScrollView] documentVisibleRect];
	NSImageRep *rep = [self pdfRep];

	
    [[self image] drawRepresentation:rep inRect:NSZeroRect];
    
    
	if (isSelected) {
		[[NSColor redColor] set];
		visibleRect.size.height -= 1.0;
		NSFrameRectWithWidth(visibleRect, 1.0);		
	}
}
/****************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent
{
	return YES;
}
/****************************/
- (void) mouseDown:(NSEvent *) theEvent
{
    NSScrollView	*scrollView;
    scrollView = [self enclosingScrollView];
	if (imageController) [imageController changeSelectionTo:self];
    if ([scrollView respondsToSelector: @selector(dragDocumentWithMouseDown:)]) {
        [(DraggableScrollView*)scrollView dragDocumentWithMouseDown: theEvent];
	}
    else
        [super mouseDown: theEvent];
}
/****************************/
- (void) setFrameSize: (NSSize) newSize
{
    [super setFrameSize: newSize];
}
/****************************/

#pragma mark PUBLIC INSTANCE METHODS -- NSView OVERRIDES FOR PRINTING

/*********************************/
BOOL includesType(NSArray *types, NSString *type)
{
    return types ? ([types indexOfObject:type] != NSNotFound) : NO;
}
/*********************************/
- (void)registerForDragging
{
    NSMutableArray *dragTypes = [NSMutableArray arrayWithObjects:NSPasteboardTypeColor, NSPasteboardTypeFileURL, nil];
    [dragTypes addObjectsFromArray:[NSImage imageTypes]];
    [self registerForDraggedTypes:dragTypes];
}
/*********************************/
- (NSDragOperation)dragOperationForDraggingInfo:(id <NSDraggingInfo>)sender
{
    NSPasteboard *pboard = [sender draggingPasteboard];
    NSString *type = [pboard availableTypeFromArray:[NSArray arrayWithObjects: NSPasteboardTypeFileURL, NSPasteboardTypeRTF, NSPasteboardTypeString, nil]];
	if ([type isEqualToString:NSPasteboardTypeFileURL]) {
		return NSDragOperationCopy;
	}
	type = [pboard availableTypeFromArray:[NSImage imageTypes]];
    if (type) {
        return NSDragOperationCopy;
    }
    return NSDragOperationNone;
}
/*********************************/
- (NSDragOperation)draggingEntered:(id <NSDraggingInfo>)sender {
    return [self dragOperationForDraggingInfo:sender];
}
/*********************************/
- (NSDragOperation)draggingUpdated:(id <NSDraggingInfo>)sender {
    return [self dragOperationForDraggingInfo:sender];
}
/*********************************/
- (void)draggingExited:(id <NSDraggingInfo>)sender {
    return;
}
/*********************************/
- (BOOL)prepareForDragOperation:(id <NSDraggingInfo>)sender {
    return YES;
}
/*********************************/
- (BOOL)performDragOperation:(id <NSDraggingInfo>)sender {
    return YES;
}
/*********************************/
static BOOL isNSImageFile(NSString *file)
{
//    NSString * extension = [file pathExtension];
    UTType *type = [UTType typeWithFilenameExtension:[file pathExtension]];
    NSString *UTI = type.identifier;
    
//    NSString *UTI = (__bridge NSString *)UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension,(__bridge CFStringRef)[file pathExtension],NULL);
    return ([NSImageRep imageRepClassForType:UTI]) ? YES : NO;
}
/*********************************/
- (void)concludeDragOperation:(id <NSDraggingInfo>)sender
{
    NSPasteboard *pboard;
//    NSArray *filenameArray;
    int foundOne = NO;
    pboard = [sender draggingPasteboard];
    if (includesType([pboard types], NSPasteboardTypeFileURL)) {
 //       NSInteger nameCount;
 //       NSInteger index = 0;
        
        NSArray<Class> *classes = @[[NSURL class]];
        NSDictionary *options = @{};
        NSArray<NSURL*> *files = [pboard readObjectsForClasses:classes options:options];

        for (NSURL *url in files) {
            NSString *str = [url path];
            if (isNSImageFile(str)) {
                [self loadFromPath:str];
                foundOne = YES;
            }
 //           ++index;
        }
        
         
//        filenameArray = [pboard propertyListForType:NSPasteboardTypeFileURL];
//        nameCount = [filenameArray count];
//        while (index < nameCount) {
//            NSString *currFile = [filenameArray objectAtIndex:index];
        if (foundOne > 0) {
            [NSApp activateIgnoringOtherApps:YES];
            [[self window] makeKeyAndOrderFront:self];
            [NSApp updateWindows];
        }
    }
}
/*********************************/
@end
