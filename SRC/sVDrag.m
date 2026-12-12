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
#ifdef IIMPE_VERSION_1_0
#import "NWImportSound.h"

#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <UniformTypeIdentifiers/UTDefines.h>
#import <UniformTypeIdentifiers/UTType.h>

#endif
/*********************************/
#define ERROR -1
/*********************************/

@implementation ScoreView(Drag)

/*********************************/
/*********************************/

//static BOOL dragCopyOk = NO;

/*********************************/
/*********************************/
- (void)registerForDragging
{
    NSMutableArray *dragTypes = [NSMutableArray arrayWithObjects:NSPasteboardTypeColor, NSPasteboardTypeFileURL, NSPasteboardTypeRTF, NSPasteboardTypeRTF, NSPasteboardTypeString, nil];
    [dragTypes addObjectsFromArray:[NSImage imageTypes]];
    [self registerForDraggedTypes:dragTypes];
}
/*********************************/
- (NSDragOperation)dragOperationForDraggingInfo:(id <NSDraggingInfo>)sender
{
    NSPoint point;
    NSPasteboard *pboard = [sender draggingPasteboard];
    NSString *type = [pboard availableTypeFromArray:[NSArray arrayWithObjects:NSPasteboardTypeColor, NSPasteboardTypeFileURL, NSPasteboardTypeRTF, NSPasteboardTypeRTF, NSPasteboardTypeString, nil]];
    if (type) {
        if ([type isEqualToString:NSPasteboardTypeColor]) {
            point = [self convertPoint:[sender draggingLocation] fromView:nil];
            if ([[controller editList] count]) {
                return NSDragOperationGeneric;
            }
        }
        if ([type isEqualToString:NSPasteboardTypeFileURL]) {
            return NSDragOperationCopy;
        }
        if ([type isEqualToString:NSPasteboardTypeRTF]) {
            return NSDragOperationCopy;
        }
        if ([type isEqualToString:NSPasteboardTypeRTFD]) {
            return NSDragOperationCopy;
        }
        if ([type isEqualToString:NSPasteboardTypeString]) {
            return NSDragOperationCopy;
        }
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
static BOOL isNSImageFile(NSString * file)
{
    NSString * extension = [file pathExtension];

    return ([NSImageRep imageRepClassForType:extension]) ? YES : NO;
}
/*********************************/
static BOOL isRTFFile(NSString * file)
{
    NSString * extension = [file pathExtension];
    return ([extension isEqual:@"rtf"] || [extension isEqual:@"rtfd"]) ? YES : NO;
}
/*********************************/
static BOOL isNSSoundFile(NSString * file)
{
	NSArray *fTypes = [NSArray arrayWithObjects:
                       @"aiff",
                       @"AIFF",
                       @"\"'AIFF'\"",
                       @"aif",
                       @"AIF",
                       @"aifc",
                       @"AIFC",
                       @"wav",
                       @"WAV",
                       @"\"'WAVE'\"",
                       @"snd",
                       @"SND",
                       @"au",
                       @"AU",
                       @"\"'ULAW'\"",
                       @"\"'ALAW'\"",
                       @"mp3",
                       @"MP3",
                       @"\"'Mp3 '\"",
                       @"ulw",
                       @"ULW",
                       @"m4p",
                       @"m4a", nil];
	if ([fTypes containsObject:[file pathExtension]]) return YES;
	else return NO;
}
/*********************************/
static BOOL isBPFFile(NSString * file)
{
    NSString * extension = [file pathExtension];
    return ([extension isEqual:@"bpf"]) ? YES : NO;
}
/*********************************/
- (int)createGraphicForDraggedFile:(NSURL *)url at:(const NSPoint *)p
{
    NSString *fileType;
    id importImage = nil;
    BOOL isImportable;
    NSString *file = [url absoluteString];
    isImportable = isNSImageFile(file) || isRTFFile(file) || isNSSoundFile(file) || isBPFFile(file);
//    if (!isImportable && [[NSWorkspace sharedWorkspace] getInfoForFile:file application:NULL type:&fileType]) {
        
    if (!isImportable && [[NSWorkspace sharedWorkspace] URLForApplicationToOpenURL:url]) {
        
        if ([fileType isEqualToString:@"txt"] || [fileType isEqualToString:@"TXT"] ||
            [fileType isEqualToString:@"rtf"] || [fileType isEqualToString:@"rtfd"]) isImportable = YES;
        else isImportable = NO;
    }
    if (isImportable) {
        if (isNSImageFile(file)) {
            importImage = [[NWImportGraphic alloc] initWithContentsOfFile:file];
            if (importImage) {
                [[controller chooser] placeImportGraphic:importImage at:*p inScore:self];
            }
        }
		else if (isNSSoundFile(file)) {
			importImage = [[NWImportSound alloc] initWithContentsOfFile:file];
            if (importImage) {
                [[controller chooser] placeImportSound:importImage at:*p inScore:self];
            }			
	   }
		else if (isBPFFile(file)) {
			importImage = [[NWImportBPF alloc] initWithContentsOfFile:file];
            if (importImage) {
                [[controller chooser] placeImportBPF:importImage at:*p inScore:self];
            }			
		}
		else {
            importImage = [[NWDimText alloc] initWithContentsOfFile:file];
            if (importImage) {
                [[controller chooser] placeImportText:importImage at:*p inScore:self];
            }
        }
        if (importImage) return YES;
    }
    return NO;
}
/*********************************/
/*********************************/
- (void)concludeDragOperation:(id <NSDraggingInfo>)sender
{
    NSPoint p;
    NSPasteboard *pboard;
    NSArray *filenameArray;
    id importImage = nil;
    p = [sender draggingLocation];
    p = [[self documentView] convertPoint:p fromView:nil];
    pboard = [sender draggingPasteboard];
    if (IncludesType([pboard types], NSPasteboardTypeColor)) {
        NSColor *color = [[NSColor colorFromPasteboard:pboard] colorWithAlphaComponent:1.0];
        [controller passImageColour:color];
    }
    else if (IncludesType([pboard types], NSPasteboardTypeFileURL)) {


        filenameArray = [pboard readObjectsForClasses:@[[NSURL class]] options:nil];
        NSArray *imageTypes = [NSImage imageUnfilteredTypes];
        UTType *fileUTI;

        for (NSURL *url in filenameArray) {
            NSError *error;
            [url getResourceValue:&fileUTI forKey: NSURLContentTypeKey error:&error];
            
            NSString *string = [fileUTI identifier];
             
             if ([imageTypes containsObject:string]) {
                 
                 importImage = [[NWImportGraphic alloc] initWithContentsOfURL:url];
                 if (importImage) {
                     [[controller chooser] placeImportGraphic:importImage at:p inScore:self];
                 }
             }
             else if ([fileUTI conformsToType:UTTypeText]) {
                 importImage = [[NWDimText alloc] initWithContentsOfURL:url];
                 if (importImage) {
                     [[controller chooser] placeImportText:importImage at:p inScore:self];
                 }

             
            }
            else if ([fileUTI conformsToType:UTTypeAudio]) {
                importImage = [[NWImportSound alloc] initWithContentsOfFile:[url path]];
                if (importImage) {
                    [[controller chooser] placeImportSound:importImage at:p inScore:self];
                }
             }
            else if (isBPFFile([url path])) {
                importImage = [[NWImportBPF alloc] initWithContentsOfURL:url];
                if (importImage) {
                    [[controller chooser] placeImportBPF:importImage at:p inScore:self];
                }
            }

        }
    }
}
        
        //int nameCount;
        //int index = 0;
//        NSDictionary *dict =  @{NSPasteboardURLReadingFileURLsOnlyKey};
    
        
        

 //       NSURL *fileURL = [NSURL URLFromPasteboard: [sender draggingPasteboard]];
    
        
//        NSLog(@"fileURL %@", fileURL);
//        nameCount = (int)[filenameArray count];
    
    
 //       while (index < nameCount) {
 //           NSString *currFile = [filenameArray objectAtIndex:index];
            
 //       foundOne = [self createGraphicForDraggedFile:fileURL at:&p] || foundOne;
//            ++index;
//        }
/*
 if (!foundOne) foundOne = [self pasteForeignDataFromPasteboard:pboard at:p];
        if (foundOne > 0) {
            [NSApp activateIgnoringOtherApps:YES];
            [[self window] makeKeyAndOrderFront:self];
            [NSApp updateWindows];
        }
    }
    else if (IncludesType([pboard types], NSPasteboardTypeRTFD) ||
        IncludesType([pboard types], NSPasteboardTypeRTF) ||
        IncludesType([pboard types], NSPasteboardTypeString)) {
        importImage = [[NWDimText alloc]
            initWithPasteboard:pboard];
        if (importImage) {
            [[controller chooser] placeImportText:importImage at:p inScore:self];
	}

    }
}
*/
/*********************************/
- (BOOL)pasteForeignDataFromPasteboard:(NSPasteboard *)pboard at:(NSPoint)center
{
    id importImage = nil;
    importImage = [[NWImportGraphic alloc] initWithPasteboard:pboard];
    if (importImage) {
        [[controller chooser] placeImportGraphic:importImage at:center inScore:self];
        return YES;
    }
    return NO;
}
/*********************************/
BOOL IncludesType(NSArray *types, NSString *type)
{
    return types ? ([types indexOfObject:type] != NSNotFound) : NO;
}
/*********************************/
@end
