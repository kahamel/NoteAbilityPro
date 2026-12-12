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
#import "CustomNoteHead.h"
/*********************************************************************/
/*********************************************************************/

@implementation CustomNoteHead


/*********************************************************************/
- (id)init
{
	self = [super init];
	percentage = 100.0;
	headImage = nil;
	[self setUpStemData:0 :0];
	[self setDownStemData:0 :0];
    return self;
}
/*********************************************************************/
- (void)setPercentage:(float)per { percentage = per; }
/*********************************************************************/
- (void)setUpStem:(StemOffset)us 
{ 
	upStem.horizontal = us.horizontal; 
	upStem.vertical = us.vertical; 	
}
/*********************************************************************/
- (void)setDownStem:(StemOffset)ds 
{ 
	downStem.horizontal = ds.horizontal; 
	downStem.vertical = ds.vertical; 	
}
/*********************************************************************/
- (void)setUpStemData:(int)h :(int)v
{
	upStem.horizontal = h;
	upStem.vertical = v;
}
/*********************************************************************/
- (void)setDownStemData:(int)h :(int)v
{
	downStem.horizontal = h;
	downStem.vertical = v;
}
/*********************************************************************/
- (void)setHeadImage:(NSImage *)newImage
{
	headImage =  [newImage copy];
}
/*********************************************************************/

- (NSImage *)headImage { return headImage; }
- (float)percentage { return percentage; }
- (StemOffset)upStem { return upStem; }
- (StemOffset)downStem { return downStem; }
- (BOOL)downLedgerShift { return downLedgerShift; }
- (BOOL)upLedgerShift { return upLedgerShift; }
- (void)setUpLedgerShift:(BOOL)yesOrNo { upLedgerShift = yesOrNo; }
- (void)setDownLedgerShift:(BOOL)yesOrNo { downLedgerShift = yesOrNo; }
/*********************************************************************/
- (id)copyWithZone:(NSZone *)zone
{
    CustomNoteHead *newObj = [[CustomNoteHead allocWithZone:zone] init];
	[newObj setUpStem:upStem];
	[newObj setDownStem:downStem];
	[newObj setPercentage:percentage];
	[newObj setHeadImage:headImage];
	[newObj setUpLedgerShift:upLedgerShift];
	[newObj setDownLedgerShift:downLedgerShift];	
	return newObj;
}
/*******************************/
- (NSData *) PNGRepresentationOfImage:(NSImage *) theImage // not really sure if this works or not
{
    NSBitmapImageRep *bitmapRep = [NSBitmapImageRep alloc];
    PageView *p = [[CONTROLLER scoreView] cPageView];
    [p cacheDisplayInRect:NSMakeRect(0, 0, theImage.size.width, theImage.size.height) toBitmapImageRep:bitmapRep];
    if (bitmapRep) return [bitmapRep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    else return nil;
}
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		NSData *theData = [aDecoder decodeObjectForKey:@"pdfData"];
		if (theData) {
			NSPDFImageRep *pdfRep = [NSPDFImageRep imageRepWithData:theData];
			NSSize originalSize = [pdfRep size];
			headImage = [[NSImage alloc] initWithSize:originalSize];
			[headImage addRepresentation:pdfRep];
		}
		else {	
			NSData *pngData = [aDecoder decodeObjectForKey:@"headImage"];
			NSBitmapImageRep *bitmapRep = [NSBitmapImageRep imageRepWithData:pngData];
			NSSize originalSize = [bitmapRep size];
			headImage = [[NSImage alloc] initWithSize: originalSize];
			[headImage addRepresentation:bitmapRep];
		}
		percentage = [aDecoder decodeFloatForKey:@"percentage"];
		upStem.horizontal = [aDecoder decodeIntForKey:@"upStem.h"];
		upStem.vertical = [aDecoder decodeIntForKey:@"upStem.v"];
		downStem.horizontal = [aDecoder decodeIntForKey:@"downStem.h"];
		downStem.vertical = [aDecoder decodeIntForKey:@"downStem.v"];
		downLedgerShift = [aDecoder decodeBoolForKey:@"downLedgerShift"];
		upLedgerShift = [aDecoder decodeBoolForKey:@"upLedgerShift"];
	}
    else {
        if (rVersion <= 352) {
            headImage = [aDecoder decodeObject];
            [headImage setResizingMode:NSImageResizingModeStretch];
        }
        else {
            int imageType;
            [aDecoder decodeValueOfObjCType:"i" at:&imageType];
            headImage = [[NSImage alloc] init];
            NSData *theData = [aDecoder decodeObject];
            if (imageType == 0) {
                NSPDFImageRep *pdfRep = [NSPDFImageRep imageRepWithData:theData];
                [headImage addRepresentation:pdfRep];
                [headImage setResizingMode:NSImageResizingModeStretch];
            }
            else if (imageType == 1) {
                NSPICTImageRep *pictRep = [NSPICTImageRep imageRepWithData:theData];
                [headImage addRepresentation:pictRep];
                [headImage setResizingMode:NSImageResizingModeStretch];
            }
            else if (imageType == 2) {
                NSEPSImageRep *epsRep = [NSEPSImageRep imageRepWithData:theData];
                [headImage addRepresentation:epsRep];
                [headImage setResizingMode:NSImageResizingModeStretch];
            }
            else if (imageType == 3) {
                NSBitmapImageRep *tiffRep = [NSBitmapImageRep imageRepWithData:theData];
                [headImage addRepresentation:tiffRep];
                [headImage setResizingMode:NSImageResizingModeStretch];
            }
            else if (imageType == -1) {
                // do nothing - there will just be a blank image
            }
        }
		[aDecoder decodeValuesOfObjCTypes:"fiiiicc", &percentage, &upStem.horizontal, &upStem.vertical, &downStem.horizontal, &downStem.vertical, &upLedgerShift, &downLedgerShift];
	}
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
 	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		if ([[[headImage representations] objectAtIndex:0] respondsToSelector:@selector(PDFRepresentation)]) {
			NSPDFImageRep *pdfData = (NSPDFImageRep *)[[headImage representations] objectAtIndex:0];
			NSData *theData = [pdfData PDFRepresentation];
			[aCoder encodeObject:theData forKey:@"pdfData"];
		}
	  	NSData *pngRepOfImage = [self PNGRepresentationOfImage:headImage];
		[aCoder encodeObject:pngRepOfImage forKey:@"headImage"];
		[aCoder encodeFloat:percentage forKey:@"percentage"];
		[aCoder encodeInt:upStem.horizontal forKey:@"upStem.h"];
		[aCoder encodeInt:upStem.vertical forKey:@"upStem.v"];
		[aCoder encodeInt:downStem.horizontal forKey:@"downStem.h"];
		[aCoder encodeInt:downStem.vertical forKey:@"downStem.v"];
		[aCoder encodeBool:downLedgerShift forKey:@"downLedgerShift"];
		[aCoder encodeBool:upLedgerShift forKey:@"upLedgerShift"];
		
	}
	else {
//		[aCoder encodeObject:headImage];  // altered for version 353
        int imageType = -1;
        if ([[[headImage representations] objectAtIndex:0] respondsToSelector:@selector(PDFRepresentation)]) {
            NSPDFImageRep *pdfData = (NSPDFImageRep *)[[headImage representations] objectAtIndex:0];
            NSData *theData = [pdfData PDFRepresentation];
            imageType = 0;
            [aCoder encodeValueOfObjCType:"i" at:&imageType];
            [aCoder encodeObject:theData];
        }
        else if ([[[headImage representations] objectAtIndex:0] respondsToSelector:@selector(PICTRepresentation)]) {
            NSPICTImageRep *jpgData = (NSPICTImageRep *)[[headImage representations] objectAtIndex:0];
            NSData *theData = [jpgData PICTRepresentation];
            imageType = 1;
            [aCoder encodeValueOfObjCType:"i" at:&imageType];
            [aCoder encodeObject:theData];
        }
        else if ([[[headImage representations] objectAtIndex:0] respondsToSelector:@selector(EPSRepresentation)]) {
            NSEPSImageRep *epsData = (NSEPSImageRep *)[[headImage representations] objectAtIndex:0];
            NSData *theData = [epsData EPSRepresentation];
            imageType = 2;
            [aCoder encodeValueOfObjCType:"i" at:&imageType];
            [aCoder encodeObject:theData];
        }
        else if ([[[headImage representations] objectAtIndex:0] respondsToSelector:@selector(TIFFRepresentation)]) {
            NSBitmapImageRep *bmData = (NSBitmapImageRep *)[[headImage representations] objectAtIndex:0];
            NSData *theData = [bmData TIFFRepresentation];
            imageType = 3;
            [aCoder encodeValueOfObjCType:"i" at:&imageType];
            [aCoder encodeObject:theData];
        }
        else {
            imageType = -1;
            NSData *theData = nil;
            [aCoder encodeValueOfObjCType:"i" at:&imageType];
            [aCoder encodeObject:theData];
        }
		[aCoder encodeValuesOfObjCTypes:"fiiiicc", &percentage, &upStem.horizontal, &upStem.vertical, &downStem.horizontal, &downStem.vertical, &upLedgerShift, &downLedgerShift];
	}
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC CustomNoteHead\n");
#endif	
}
/*********************************************************************/
@end
