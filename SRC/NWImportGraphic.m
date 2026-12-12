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
#import "RenderingView.h"
extern char guidoString[];
//else if (floor(NSAppKitVersionNumber) <= NSAppKitVersionNumber10_1) {

#define GRAPH_MIN 5.0
/*******************************/
@implementation NWImportGraphic : NWImage

/*******************************/
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pboard
{
    return [NSImage canInitWithPasteboard:pboard];
}
/*******************************/
static BOOL checkImage(NSImage *anImage)
{
    if ([anImage isValid]) {
        return YES;
    }
    return NO;
}
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        originalSize.width = originalSize.height = 1.0;
        bounds.size = originalSize;
        xOffset = 0.0;
    }
    return self;
}
/*******************************/

- (NSData *)PDFRepresentationForImage:(NSImage *)theImage :(NSRect)iBounds :(NSRect)pageBounds
 {
    RenderingView *view = [[RenderingView alloc] initWithFrame:NSMakeRect(0.0, 0.0, pageBounds.size.width, pageBounds.size.height) image:theImage at:NSMakePoint(0.0,0.0)];
     NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0.0, 0.0, pageBounds.size.width, pageBounds.size.height) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
    NSPrintInfo *printInfo = [SCORE printInfo];
    NSMutableData *pdfData = [[NSMutableData alloc] init];
    NSPrintOperation *printOp;
    [[window contentView] addSubview:view];
	iBounds.origin.x = iBounds.origin.x - pageBounds.origin.x;
	iBounds.origin.y = iBounds.origin.y - pageBounds.origin.y;
    printOp = [NSPrintOperation PDFOperationWithView:view insideRect:iBounds toData:pdfData printInfo:printInfo];
    [printOp setShowsPrintPanel:NO];

    if ([printOp runOperation]) {
    }
    else {
        pdfData = nil;
    }
    return pdfData;
}
/*******************************/
- (NSRect)findEPSBoundingBoxOf:(NSData *)data
{
	NSRange theRange, endRange;
	NSString *string, *subString, *subString2;
	NSArray *array;
	float newBounds[4]= {0, 0, 0, 0};
	register int i;
	int len = (int)[data length];
	NSRect theRect = {{0.0, 0.0}, {0.0, 0.0}};
	char buffer[2000];
	int counter = 0;
	float iValue;
	if (len > 2000) len = 2000;
	[data getBytes:(void *)buffer length:len];
	buffer[len] = 0;
	string = [NSString stringWithCString:(char *)buffer encoding:NSUTF8StringEncoding];
	theRange = [string rangeOfString:@"%%BoundingBox:"];
	if (theRange.location == NSNotFound) theRange = [string rangeOfString:@"%%BoundingBox:"];
	if (theRange.location != NSNotFound) {
		subString = [string substringWithRange:NSMakeRange(theRange.location + theRange.length, 100)];
		endRange = [subString rangeOfString:@"%"];
		if (endRange.location != NSNotFound) {
			subString2 = [subString substringWithRange:NSMakeRange(0, endRange.location-1)];
			array = [subString2 componentsSeparatedByString:@" "];
			counter = 0;
			for (i = 0; i < [array count]; i++) {
				subString = [array objectAtIndex:i];
				if ([subString length] >= 1) {
					iValue = [subString intValue];
					newBounds[counter++] = iValue;
				}
			}
			theRect.origin.x = newBounds[0];
			theRect.origin.y = newBounds[1];
			theRect.size.width = newBounds[2] - newBounds[0];
			theRect.size.height = newBounds[3] - newBounds[1];			
		}
	}
	return theRect;
}
/*******************************/
- (NSRect)findBoundingBoxOf:(NSData *)data
{
	NSRange theRange, endRange;
	NSString *string, *subString, *subString2;
	NSArray *array;
	float newBounds[4]= {0.0, 0.0, 0.0, 0.0};
	register int i;
	int len = (int)[data length];
	NSRect theRect = {{0.0, 0.0}, {0.0, 0.0}};
	char buffer[2000];
	int counter = 0;
	float fValue;
	if (len > 2000) len = 2000;
	[data getBytes:(void *)buffer length:len];
	buffer[len] = 0;
	string = [NSString stringWithCString:(char *)buffer encoding:NSUTF8StringEncoding];
	theRange = [string rangeOfString:@"/ArtBox [ "];
	if (theRange.location == NSNotFound) theRange = [string rangeOfString:@"/ArtBox ["];
	if (theRange.location != NSNotFound) {
		subString = [string substringWithRange:NSMakeRange(theRange.location + theRange.length, 100)];
		endRange = [subString rangeOfString:@"]"];
		if (endRange.location != NSNotFound) {
			subString2 = [subString substringWithRange:NSMakeRange(0, endRange.location-1)];
			array = [subString2 componentsSeparatedByString:@" "];
			counter = 0;
			for (i = 0; i < [array count]; i++) {
				subString = [array objectAtIndex:i];
				if ([subString length] > 1) {
					fValue = atof([subString UTF8String]);
					newBounds[counter++] = fValue;
				}
			}
			theRect.origin.x = newBounds[0];
			theRect.origin.y = newBounds[1];
			theRect.size.width = newBounds[2] - newBounds[0];
			theRect.size.height = newBounds[3] - newBounds[1];			
		}
	}
	return theRect;
}
/*******************************/
- (id)initWithPasteboard:(NSPasteboard *)pboard;
{
    self = [super init];
    if (self) {
        [self setVars];
        if (!pboard) {
            originalSize.width = originalSize.height = 1.0;
            bounds.size = originalSize;
            return self;
        }
        else {
            image = [[NSImage alloc] initWithPasteboard:pboard];
 //           [image setDataRetained:YES];
            if (checkImage(image)) {
                originalSize = [image size];
//                [image setScalesWhenResized:YES];
                bounds.size = originalSize;
                atFront = NO;
                return self;
            }
        }
    }
    return nil;
}
/*******************************/
- (id)initWithContentsOfURL:(NSURL *)file
{
    self = [super init];
    if (self) {
        [self setVars];
        image = [[NSImage alloc] init];
        [image addRepresentations:[NSImageRep imageRepsWithContentsOfURL:file]];
        if (checkImage(image)) {
            originalSize = [image size];
            bounds.size = originalSize;
            atFront = NO;
            return self;
        }
    }
    return nil;
}

/*******************************/
- (id)initWithContentsOfFile:(NSString *)file
{
    self = [super init];
    if (self) {
        [self setVars];
        image = [[NSImage alloc] init];
        [image addRepresentations:[NSImageRep imageRepsWithContentsOfFile:file]];
        if (checkImage(image)) {
            originalSize = [image size];
            bounds.size = originalSize;
            atFront = NO;
            return self;
        }
    }
    return nil;
}
/*******************************/
- (id)doInitFromImage:(NSImage *)anImage
{
    if (anImage) {
        image = [anImage copy];
		[image setName:[anImage name]];
        originalSize = [image size];
//        [image setScalesWhenResized:YES];
//        [image setDataRetained:YES];
        bounds.size = originalSize;
		atFront = NO;
    }
    else {
    }
    return self;
}
/*******************************/
- (id)initWithImage:(NSImage *)anImage
{
    self = [super init];
    if (self) {
        [self setVars];
        return [self doInitFromImage:anImage];
    }
    return self;
}
/*******************************/
/*******************************/
- (NSRect)bounds
{
    NSRect theRect;
    theRect = bounds;
    return theRect;
}
/*******************************/
- (void)setBounds:(NSRect)aRect
{
    bounds = aRect;
    x1 = bounds.origin.x;
    y1 = bounds.origin.y;
    x2 = NSMaxX(bounds);
    y2 = NSMaxY(bounds);
    [image setSize:bounds.size];  // try this...
}

/*******************************/
- (float)imageWidth
{
    return bounds.size.width;
}
/*******************************/
- (float)imageHeight
{
    return bounds.size.height;
}
/*******************************/
- (BOOL)isOpaque
{
    return [[[image representations] objectAtIndex:0] isOpaque];
}
/*******************************/
/*******************************/
- (void)undrawImage
{
}
/*******************************/

// I THINK the image needs to be added to the pageView
- (void)drawImage
{
    NSRect r;
    float pScale;
	NSGraphicsContext *currentContext = [NSGraphicsContext currentContext];
	BOOL drawing = [currentContext isDrawingToScreen];
    NSSize currentSize;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        if (image) {
            if (isHidden && drawing) {
                [[NSColor cyanColor] set];
                NSFrameRectWithWidth(NSMakeRect(bounds.origin.x, bounds.origin.y,
                                                bounds.size.width, bounds.size.height), 2.0);
            }
            else if (drawing && [[[image representations] objectAtIndex:0] 
                respondsToSelector:@selector(EPSRepresentation)] && (NSAppKitVersionNumber <= OSX_10_3)) {
                [[NSColor lightGrayColor] set];
                NSFrameRectWithWidth(NSMakeRect(bounds.origin.x, bounds.origin.y,
                                                bounds.size.width, bounds.size.height), 1.0);
                [DRAWER drawRLineWithWidth:bounds.origin.x :bounds.origin.y :bounds.size.width :bounds.size.height :1.0];
                [DRAWER drawRLineWithWidth:bounds.origin.x :NSMaxY(bounds) :bounds.size.width :-bounds.size.height :1.0];
                [DRAWER placeCharAt:"EPS Image" :bounds.origin.x :NSMaxY(bounds)- 12.0 :[NSFont fontWithName:@"Helvetica" size:12.0]];
            }
            else {
                if (drawing) {
                    pScale = [score pageScale];
                    r = bounds;
                    r.size.height *= pScale;
                    r.size.width *= pScale;
                    currentSize = [image size];
                    if (currentSize.width != r.size.width ||
                        currentSize.height != r.size.height) {
                        [image setSize:r.size];
                    }
                }
                else {
                    pScale = 1.;
                    r = bounds;
                    r.size.height *= pScale;
                    r.size.width *= pScale;
                    currentSize = [image size];
                    if (currentSize.width != r.size.width ||
                        currentSize.height != r.size.height) {
                        [image setSize:r.size];
                    }
                }
				if ([[[image representations] objectAtIndex:0] respondsToSelector:@selector(PDFRepresentation)]) {
                    
                    if ([NSGraphicsContext currentContext]) {
//					[NSGraphicsContext saveGraphicsState];
//					[NSBezierPath clipRect:bounds];
//                  [image drawInRect:bounds];
					 [(NSImageRep *)[[image representations] objectAtIndex:0] drawInRect:bounds];
                    
//                   [image drawRepresentation:(NSImageRep *)[[image representations] objectAtIndex:0] inRect:bounds];
                    
//					[NSGraphicsContext restoreGraphicsState];
                    }
 				}
				else if ([[[image representations] objectAtIndex:0] respondsToSelector:@selector(EPSRepresentation)]) {
                    if ([NSGraphicsContext currentContext]) {
                        [(NSImageRep *)[[image representations] objectAtIndex:0] drawInRect:bounds];
                    }
				}
				else {
                    if ([NSGraphicsContext currentContext]) {
                        [image drawInRect:bounds];
                    }
					
				}
				if (drawing && isGlobal) {
                    [[NSColor greenColor] set];
                    NSFrameRectWithWidth(NSMakeRect(bounds.origin.x, bounds.origin.y,
                                                bounds.size.width, bounds.size.height), 1.0);
                }
            }
            [self drawCP];
        }
    }
}
/*******************************/
- (BOOL)canEmitEPS
{
    NSArray *reps = [image representations];
    int i = (int)[reps count];
    if (originalSize.width == bounds.size.width &&
        originalSize.height == bounds.size.height) {
        while (i--) {
            if ([[reps objectAtIndex:i] respondsToSelector:@selector(EPSRepresentation)]) {
                return YES;
            }
        }
    }
    return NO;
}
/*******************************/
/*******************************/
/*** NEED TO BE FIXED - DOES IT WRITE???? *****/
/*
 - (void)writeEPSToStream:(NSData *)stream
 {
     NSArray *reps = [image representations];
     int i = [reps count];
     NSData *data;
     while (i--) {
         if ([[reps objectAtIndex:i] respondsToSelector:@selector(EPSRepresentation)]) {
             data = [[reps objectAtIndex:i] EPSRepresentation];
             //NXWrite(stream, data, length);
             return;
         }
     }
 }
 */
/*******************************/
- (BOOL)canEmitTIFF
{
    return (originalSize.width == bounds.size.width &&
            originalSize.height == bounds.size.height);
}
/*******************************/
/*
 - (void)writeTIFFToStream:(NSData *)stream
 {
     stream = [image TIFFRepresentation];
 }
 */
/*******************************/
/*******************************/
/*******************************/
- (void)setVars
{
    routineCode = IMPORT_GRAPHIC;
    numCP = 2;
    atFront = YES;
    isHidden = NO;
    isGlobal = NO;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
	
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2:pos.x];
    [self sety2:pos.y];
}
/*******************************/
- (void)setCoordsFromBounds
{
    x1 = bounds.origin.x;
    y1 = bounds.origin.y;
    x2 = NSMaxX(bounds);
    y2 = NSMaxY(bounds);
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];

}
/*******************************/
- (void)calcOffsets
{
    [self setCoordsFromBounds];
    [score checkInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self countSteps];
	xOffset = y1 - ([staffAssoc y1] + (steps * [staffAssoc staffSpace]));
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y1Pos;
    bounds.origin.y = y1Pos;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x1Pos;
    bounds.origin.x = x1Pos;
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    float height = y2Pos - y1;
    if (height < GRAPH_MIN){
        height = GRAPH_MIN;
        y2 = y1 + GRAPH_MIN;
    }
    y2 = y2Pos;
    bounds.size.height = height;
}
/*******************************/
- (void)setx2:(float)x2Pos
{
    float width = x2Pos - x1;
    if (width < GRAPH_MIN){
        width = GRAPH_MIN;
        x2 = x1 + GRAPH_MIN;
    }
    else x2 = x2Pos;
    bounds.size.width = width; // change original size now????
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace]) + xOffset];
    [self setY2FromHeight];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToSpine
{
    id spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    [self setX2FromWidth];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setY2FromHeight
{
    y2 = y1 + bounds.size.height;
}
/*******************************/
- (void)setX2FromWidth
{
    x2 = x1 + bounds.size.width;
}
/*******************************/
- (void)setAtFront:(BOOL)yesOrNo
{
    atFront = yesOrNo;
}
/*******************************/
- (BOOL)atFront
{
    return atFront;
}
/*******************************/
- (void)toggleIsHidden
{
    isHidden = (isHidden == YES ? NO : YES);
}
/*******************************/
- (BOOL)isHidden
{
    return isHidden;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(bounds.origin.x, bounds.origin.y, bounds.size.width, bounds.size.height);
    return NSInsetRect(theRect, -4.0, -4.0);
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
	return NO;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
}
/*******************************/
- (NSData *)PNGRepresentationOfImage:(NSImage *) theImage
{
	if (theImage.size.width > 0 && theImage.size.height > 0) {
//    	[theImage lockFocus];
        
//		NSBitmapImageRep *bitmapRep = [[NSBitmapImageRep alloc] initWithFocusedViewRect:NSMakeRect(0, 0, theImage.size.width, theImage.size.height)];
        NSBitmapImageRep *bitmapRep = [NSBitmapImageRep alloc];
        PageView *p = [score findPageViewOfMeasure:measureNum];
        [p cacheDisplayInRect:NSMakeRect(0, 0, theImage.size.width, theImage.size.height) toBitmapImageRep:bitmapRep] ;
//        [theImage unlockFocus];
        if (bitmapRep) return [bitmapRep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    	else return nil;
	}
	return nil;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {  
		if ([[[image representations] objectAtIndex:0] respondsToSelector:@selector(PDFRepresentation)]) {
			NSPDFImageRep *pdfData = (NSPDFImageRep *)[[image representations] objectAtIndex:0];
			NSData *theData = [pdfData PDFRepresentation];
			[aCoder encodeObject:theData forKey:@"pdfData"];
		}
	  	NSData *pngRepOfImage = [self PNGRepresentationOfImage:image];
        
		[aCoder encodeObject:pngRepOfImage forKey:@"image"];
		[aCoder encodeFloat:originalSize.width forKey:@"originalSize.w"];
		[aCoder encodeFloat:originalSize.height forKey:@"originalSize.h"];
		[aCoder encodeFloat:bounds.origin.x forKey:@"bounds.x"];
		[aCoder encodeFloat:bounds.origin.y forKey:@"bounds.y"];
		[aCoder encodeFloat:bounds.size.width forKey:@"bounds.w"];
		[aCoder encodeFloat:bounds.size.height forKey:@"bounds.h"];		
		[aCoder encodeBool:atFront forKey:@"atFront"];
		[aCoder encodeBool:isHidden forKey:@"isHidden"];
		[aCoder encodeBool:isGlobal forKey:@"isGlobal"];
	}
	else {
        // new for version 353
        int imageType = -1;
        if ([[[image representations] objectAtIndex:0] respondsToSelector:@selector(PDFRepresentation)]) {
            NSPDFImageRep *pdfData = (NSPDFImageRep *)[[image representations] objectAtIndex:0];
            NSData *theData = [pdfData PDFRepresentation];
            imageType = 0;
            [aCoder encodeValueOfObjCType:"i" at:&imageType];
            [aCoder encodeObject:theData];
        }
        else if ([[[image representations] objectAtIndex:0] respondsToSelector:@selector(PICTRepresentation)]) {
            NSPICTImageRep *jpgData = (NSPICTImageRep *)[[image representations] objectAtIndex:0];
            NSData *theData = [jpgData PICTRepresentation];
            imageType = 1;
            [aCoder encodeValueOfObjCType:"i" at:&imageType];
            [aCoder encodeObject:theData];
        }
        else if ([[[image representations] objectAtIndex:0] respondsToSelector:@selector(EPSRepresentation)]) {
            NSEPSImageRep *epsData = (NSEPSImageRep *)[[image representations] objectAtIndex:0];
            NSData *theData = [epsData EPSRepresentation];
            imageType = 2;
            [aCoder encodeValueOfObjCType:"i" at:&imageType];
            [aCoder encodeObject:theData];
        }
        else if ([[[image representations] objectAtIndex:0] respondsToSelector:@selector(TIFFRepresentation)]) {
            NSBitmapImageRep *bmData = (NSBitmapImageRep *)[[image representations] objectAtIndex:0];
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
//        [aCoder encodeObject:image];
		[aCoder encodeSize:originalSize];
		[aCoder encodeRect:bounds];
		[aCoder encodeValueOfObjCType:"c" at:&atFront];
		[aCoder encodeValueOfObjCType:"c" at:&isHidden];
		[aCoder encodeValueOfObjCType:"c" at:&isGlobal];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		originalSize.width = [aDecoder decodeFloatForKey:@"originalSize.w"];
		originalSize.height = [aDecoder decodeFloatForKey:@"originalSize.h"];
		bounds.origin.x = [aDecoder decodeFloatForKey:@"bounds.x"];
		bounds.origin.y = [aDecoder decodeFloatForKey:@"bounds.y"];
		bounds.size.width = [aDecoder decodeFloatForKey:@"bounds.w"];
		bounds.size.height = [aDecoder decodeFloatForKey:@"bounds.h"];	
        
		NSData *theData = [aDecoder decodeObjectForKey:@"pdfData"];
		if (theData) {
			NSPDFImageRep *pdfRep = [NSPDFImageRep imageRepWithData:theData];
			image = [[NSImage alloc] initWithSize: originalSize];
			[image addRepresentation:pdfRep];
		}
		else {	
			NSData *pngData = [aDecoder decodeObjectForKey:@"image"];
			NSBitmapImageRep *bitmapRep = [NSBitmapImageRep imageRepWithData:pngData];
			image = [[NSImage alloc] initWithSize: originalSize];
			[image addRepresentation:bitmapRep];
		}
		atFront = [aDecoder decodeBoolForKey:@"atFront"] ;
		if (activity == OPENING_FILE && rVersion < 112) isHidden = NO;
		else  isHidden = [aDecoder decodeBoolForKey:@"isHidden"] ;
		if (activity == OPENING_FILE && rVersion < 194) isGlobal = NO;
		else isGlobal = [aDecoder decodeBoolForKey:@"isGlobal"] ;
	}
    else {
        if (rVersion <= 352) image = [aDecoder decodeObject];

        else {
            int imageType;
            [aDecoder decodeValueOfObjCType:"i" at:&imageType];
            image = [[NSImage alloc] init];
            NSData *theData = [aDecoder decodeObject];
            if (imageType == 0) {
                NSPDFImageRep *pdfRep = [NSPDFImageRep imageRepWithData:theData];
                [image addRepresentation:pdfRep];
            }
            else if (imageType == 1) {
                NSPICTImageRep *pictRep = [NSPICTImageRep imageRepWithData:theData];
                [image addRepresentation:pictRep];
            }
            else if (imageType == 2) {
                NSEPSImageRep *epsRep = [NSEPSImageRep imageRepWithData:theData];
                [image addRepresentation:epsRep];
            }
            else if (imageType == 3) {
                NSBitmapImageRep *tiffRep = [NSBitmapImageRep imageRepWithData:theData];
                [image addRepresentation:tiffRep];
            }
            else if (imageType == -1) {
                // do nothing - there will just be a blank image
            }
        }
		originalSize = [aDecoder decodeSize];
		bounds = [aDecoder decodeRect];
		[aDecoder decodeValueOfObjCType:"c" at:&atFront];
		if (activity == OPENING_FILE && rVersion < 112) isHidden = NO;
		else  [aDecoder decodeValuesOfObjCTypes:"c",&isHidden];
		if (activity == OPENING_FILE && rVersion < 194) isGlobal = NO;
		else  [aDecoder decodeValuesOfObjCTypes:"c",&isGlobal];
		if ([[[image representations] objectAtIndex:0] respondsToSelector:@selector(EPSRepresentation)]) [self fixEPSFile];
	}
    return self;
}
/*******************************/
- (void)fixEPSFile
{
	NSData *data = [(NSEPSImageRep *)[[image representations] objectAtIndex:0] EPSRepresentation];
	NSEPSImageRep *theRep = [NSEPSImageRep imageRepWithData:data];
	image = [[NSImage alloc] init];
	[image addRepresentation:theRep];

}

/*******************************/
- (void)setOriginalSize:(NSSize)oS { originalSize= oS; }
/*******************************/
- (void)setImportImage:(NSImage *)im { image = im; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    NSImage *newImage = [image copy];
    [super copyDataTo:newObj];
    if (isHidden) [newObj toggleIsHidden];
    if (isGlobal) [newObj toggleGlobal];
    [newObj setAtFront:atFront];
    [newObj setBounds:bounds];
    [newObj setOriginalSize:originalSize];
    [newObj setImportImage:newImage];	// should duplicate the image - not for UNDO

}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWImportGraphic *newObj = [[NWImportGraphic allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/************ SPECIAL CASE *************/
- (BOOL)gotSecondCP
{
    if (selectedCP & SELECT_SECOND) {
            if (!(selectedCP & SELECT_FIRST)) return YES;
    }
    return NO;
}
/*******************************/
- (void)preRelease
{
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWImportGraphic\n");
#endif
}
/*******************************/
- (id) freeExceptImage
{
    return self;
}
/*******************************/
- (void)toggleGlobal
{
	if (isGlobal) isGlobal = NO;
	else isGlobal = YES;
}
/*******************************/
- (BOOL)isGlobal
{
	return isGlobal;
}
/*******************************/
@end
