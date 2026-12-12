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

#import <math.h>
#import "NWAll.h"
#import "ascii.h"

/*******************************/

@implementation NWDimText

/*******************************/
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pboard
{
    return IncludesType([pboard types], NSPasteboardTypeRTF) ||
            IncludesType([pboard types], NSPasteboardTypeRTFD) ||
	    IncludesType([pboard types], NSPasteboardTypeString);
}
/*******************************/
- (id)init		/* used to create a blank text object */
{
    self = [super init];
    return self;    
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    NSRect bounds;
    x1 = x1Pos;
    bounds = [text frame];
    [text setFrameOrigin:NSMakePoint(x1Pos, bounds.origin.y)];
    [self setCoords];
}
/*******************************/
- (void)setx2:(float)x2Pos
{
    x2 = x2Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    NSRect bounds;
    y1 = y1Pos;
    bounds = [text frame];
    [text setFrameOrigin:NSMakePoint(bounds.origin.x, y1Pos)];
    [self setCoords];
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    y2 = y2Pos;
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    [super writeNWImage:outStream];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    return self;
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
	NSFont *font = [text font];
	if (!font) font = lastFont; 
	float pSize = [font pointSize];
	NSString *fName = [font fontName];
	NSString *family = [font familyName];
	BOOL isBold = NO;
	BOOL isItalic = NO;
	int dy = steps;
	char *align = "left";
    if ([text alignment] == NSTextAlignmentCenter) align = "center";
	else if ([text alignment] == NSTextAlignmentRight) align = "right";
	NSRange range = [fName rangeOfString:@"Bold"];
	if (range.length > 0) isBold = YES;
	range = [fName rangeOfString:@"bold"];
	if (range.length > 0) isBold = YES;
	range = [fName rangeOfString:@"Italic"];
	if (range.length > 0) isItalic = YES;
	range = [fName rangeOfString:@"Oblique"];
	if (range.length > 0) isItalic = YES;
	if ([[text string] length] > 0) {
		if (isBold && isItalic) {
			[stream appendFormat:@"\\text <\"%s\", size=%f, family=\"%@\", justify=\"%s\", weight=\"bold\", style=\"italic\", dy=\"%dhs\"> ", [[text string] UTF8String], pSize, family, align, dy];
		}
		else if (isBold) {
			[stream appendFormat:@"\\text <\"%s\", size=%f, family=\"%@\", justify=\"%s\", weight=\"bold\", dy=\"%dhs\"> ", [[text string] UTF8String], pSize, family, align, dy];
		}
		else if (isItalic) {
			[stream appendFormat:@"\\text <\"%s\", size=%f, family=\"%@\", justify=\"%s\", style=\"italic\", dy=\"%dhs\"> ", [[text string] UTF8String], pSize, family, align, dy];
		}
		else {
			[stream appendFormat:@"\\text <\"%s\", size=%f, family=\"%@\", justify=\"%s\", dy=\"%dhs\"> ", [[text string] UTF8String], pSize, family, align, dy];			
		}
	}
}
/*******************************/
/**** MAY NEED TO COPY THE DATA HERE *****/
/*******************************/
- (void)doInitFromData:(NSData *)data
{
    if (data) {
        if (!strncmp([data bytes], "{\\rtf", 5)) {
            [text replaceCharactersInRange:NSMakeRange(0, [[text string] length]) withRTF:data];
        }
        else {
            [text setString:[NSString stringWithCString:[data bytes] encoding:NSUTF8StringEncoding]];
            [text RTFFromRange:NSMakeRange(0, [[text string] length])];
        }
        [text setSelectedRange:(NSRange){0,0}];
        lastFont = [text font];
    }
}
/*******************************/
#define LARGE_SIZE 10000.0
- (id)initFromRTFDData:(NSData *)data
{
    self = [super init];
    if (self) {
        if (data) {
        NSRect bounds;
        [text replaceCharactersInRange:NSMakeRange(0, [[text string] length]) withRTFD:data];
        [text setSelectedRange:(NSRange){0,0}];
            lastFont = [text font];
            [text setHorizontallyResizable:YES];
            [text setVerticallyResizable:YES];
            bounds.size.width = bounds.size.height = LARGE_SIZE;
            [text setMaxSize:bounds.size];
            bounds.origin.x = bounds.origin.y = 0.0;
            [self setCoords];
        }
    }
    return self;
}
/*******************************/
- (id)initFromData:(NSData *)data
{
    self = [super init];
    if (self) {
        NSRect bounds;
        if (data) {
            [self doInitFromData:data];
            [text setHorizontallyResizable:YES];
            [text setVerticallyResizable:YES];
            bounds.size.width = bounds.size.height = LARGE_SIZE;
            [text setMaxSize:bounds.size];
            bounds.origin.x = bounds.origin.y = 0.0;
            [self setCoords];
        }
    }
    return self;
}
/*******************************/
- (id)initWithContentsOfFile:(NSString *)file
{
    NSFileWrapper *tempRTFDData;
    NSData *sData;
    NSError *error;
    NSString *extension = [file pathExtension];
    if ([extension isEqual:@"rtfd"]) {
        tempRTFDData = [[NSFileWrapper alloc] initWithURL:[NSURL URLWithString:file] options:NSFileWrapperReadingImmediate error:&error];
        sData = [tempRTFDData serializedRepresentation];
 	return [self initFromRTFDData:sData];
    }
    else return [self initFromData:[NSData dataWithContentsOfURL:[NSURL URLWithString:file] options:NSDataReadingMappedIfSafe error:&error]];
}
/*******************************/
- (id)initWithContentsOfURL:(NSURL *)file
{
    NSFileWrapper *tempRTFDData;
    NSData *sData;
    NSError *error;
    NSString *extension = [file pathExtension];
    if ([extension isEqual:@"rtfd"]) {
        tempRTFDData = [[NSFileWrapper alloc] initWithURL:file options:NSFileWrapperReadingImmediate error:&error];
        sData = [tempRTFDData serializedRepresentation];
     return [self initFromRTFDData:sData];
    }
    else return [self initFromData:[NSData dataWithContentsOfURL:file options:NSDataReadingMappedIfSafe error:&error]];
}

/*******************************/
- (id)initWithPasteboard:(NSPasteboard *)pboard
{
    if (IncludesType([pboard types], NSPasteboardTypeRTFD)){
        return [self initFromRTFDData:[pboard dataForType:NSPasteboardTypeRTFD]];
    }
    else if (IncludesType([pboard types], NSPasteboardTypeRTF)){
        return [self initFromData:[pboard dataForType:NSPasteboardTypeRTF]];
    }
    else if (IncludesType([pboard types], NSPasteboardTypeString)) {
        return [self initFromData:[pboard dataForType:NSPasteboardTypeString]];
    }
    else {
        return nil;
    }
    return self;
}
/*******************************/
extern int tabCount;

/*
- (BOOL)isATempo
{
	NSString *str = [text string];
	if ([str length] > 8) return NO;
}
*/
- (void)writeXML:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
	int xOff; 
	int yOff; 
	float bDif;
	//		font = [tImage lastFont];
	NSRange range; 
	NSFont *font;
	int staffInPart = ([staffAssoc gStaffNum] - staff) + 1;
	if ([[text string] length]) {
		bDif = beatPos - bStart;
		xOff = iRound([[[score mInfoList] objectAtIndex:measureNum] beatMultiplier] * bDif * QUARTER_DIVISION);
		range = NSMakeRange(0, 0);
		font = [[[self text] textStorage] attribute:NSFontAttributeName atIndex:0 effectiveRange:&range];
		yOff = iRound((y1 - [staffAssoc top] + ([font pointSize] * .75)) * TENTHS);
		if (steps > 4) [score append:@"<direction placement=\"above\">\n" to:stream];
		else [score append:@"<direction placement=\"below\">\n" to:stream];;
		tabCount++;
		[score append:@"<direction-type>\n" to:stream];
		tabCount++;
		
		if (hasBox) {
			[score append:[NSString stringWithFormat:@"<rehearsal default-y=\"%d\" font-family=\"%@\" font-size=\"%f\" enclosure=\"square\">%@</rehearsal>\n", 
				yOff, [font familyName], [font pointSize],  [text string]] to:stream];
		}
		else if (hasCircle) {
			[score append:[NSString stringWithFormat:@"<rehearsal default-y=\"%d\" font-family=\"%@\" font-size=\"%f\"enclosure=\"circle\">%@</rehearsal>\n", 
				yOff, [font familyName], [font pointSize],  [text string]] to:stream];
		}
		else {
			if ([text alignment] == NSTextAlignmentRight)
				[score append:[NSString stringWithFormat:@"<words default-y=\"%d\" font-family=\"%@\" font-size=\"%f\" valign=\"bottom\" halign=\"right\" >%@</words>\n", 
					yOff, [font familyName], [font pointSize],  [text string]] to:stream];
			else if ([text alignment] == NSTextAlignmentCenter)
				[score append:[NSString stringWithFormat:@"<words default-y=\"%d\" font-family=\"%@\" font-size=\"%f\" valign=\"bottom\" halign=\"center\"  >%@</words>\n", 
					yOff, [font familyName], [font pointSize],  [text string]] to:stream];
			else
				[score append:[NSString stringWithFormat:@"<words default-y=\"%d\" font-family=\"%@\" font-size=\"%f\" valign=\"bottom\" halign=\"left\">%@</words>\n", 
					yOff, [font familyName], [font pointSize],  [text string]] to:stream];
		}
		tabCount--;
		[score append:@"</direction-type>\n" to:stream];
		tabCount--;
		[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff] to:stream];
		[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];	
		[score append:@"</direction>\n" to:stream];
	}
}

/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*********************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWDimText *newObj = [[NWDimText allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWDimText\n");
#endif	

}
/*******************************/
/*******************************/
- (void)adjustToSpine
{
    id spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    [self getExtendedEraseRect];
}
/*******************************/

@end
