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
#import "NWNoteWriterText.h"
/*******************************/
extern NSColor *ltYellowColor;
static	NSSize maxTextSize = {10000.0,10000.0};
//static	NSSize startTextSize = {400.0,10000.0};
//static 	NSSize minTextSize = {20.0, 12.0};
static	NSSize startNWSize = {1000.0,10000.0};
/*******************************/

@implementation NWNoteWriterText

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
/*******************************/
- (id)initTextFrameForNW:(NSRect)theFrame inView:(NSView *)pageView withJust:(int)just string:(char *)str :(int)fNum :(int)tFace :(float)tSize
{
	NSFont *newFont;
    lastFont = [[NSFontManager sharedFontManager] selectedFont];
    if (lastFont == nil) lastFont = [CONTROLLER textFont];
    pointSize = [lastFont pointSize] * 2;

	theFrame.origin.x -= 6.0;
	theFrame.origin.y += 0.0;
    text = [[KHTextView alloc] initWithFrame:theFrame];
    inView = pageView;
    [pageView addSubview:text];
    [text setBackgroundColor:ltYellowColor];
    [text setDrawsBackground:NO];
    [[text textContainer] setWidthTracksTextView:NO];  
    [[text textContainer] setHeightTracksTextView:NO];
    [[text textContainer] setContainerSize:startNWSize];
    [text setVerticallyResizable:YES]; 
    [text setHorizontallyResizable:YES]; 
    [text setMaxSize:maxTextSize];
    [text setMinSize:theFrame.size];
    [text setFrame:theFrame];
	newFont = [self setFontUsing:fNum :tFace :tSize]; 
	[self massageText:str with:newFont];
	[text setString:[NSString stringWithCString:str encoding:NSASCIIStringEncoding]]; //NSUTF8StringEncoding
	[text setFont:newFont];
    [text setSelectedRange:(NSRange){0,0}];
	
	[text setVerticallyResizable:YES];
	[text setHorizontallyResizable:YES];
	
	if (just == 0) [text setAlignment:NSTextAlignmentLeft];
	else if (just == 1) {
		[text setAlignment:NSTextAlignmentCenter];
//		[text setVerticallyResizable:NO];
//		[text setHorizontallyResizable:NO];
		
	}
	else {
		[text setAlignment:NSTextAlignmentRight];
//		[text setVerticallyResizable:NO]; 
//		[text setHorizontallyResizable:NO]; 
	}
	[text setDelegate:self];
    [text setImportsGraphics:YES];
    [text setRichText:YES];
    textFillColor = [[CONTROLLER getTextColor] copy];
    [text setTextColor:textFillColor];
    numCP = 2;
    isGlobal = NO;
    hasBox = NO;
	isAnnotation = NO;
    return self;
}
/*******************************/
- (id)newInitTextFrameForNW:(NSRect)theFrame inView:(NSView *)pageView withJust:(int)just string:(NSString *)str :(int)fNum :(int)tFace :(float)tSize
{
    NSFont *newFont;
    lastFont = [[NSFontManager sharedFontManager] selectedFont];
    if (lastFont == nil) lastFont = [CONTROLLER textFont];
    pointSize = [lastFont pointSize] * 2;

    theFrame.origin.x -= 6.0;
    theFrame.origin.y += 0.0;
    text = [[KHTextView alloc] initWithFrame:theFrame];
    inView = pageView;
    [pageView addSubview:text];
    [text setBackgroundColor:ltYellowColor];
    [text setDrawsBackground:NO];
    [[text textContainer] setWidthTracksTextView:NO];
    [[text textContainer] setHeightTracksTextView:NO];
    [[text textContainer] setContainerSize:startNWSize];
    [text setVerticallyResizable:YES];
    [text setHorizontallyResizable:YES];
    [text setMaxSize:maxTextSize];
    [text setMinSize:theFrame.size];
    [text setFrame:theFrame];
    newFont = [self setFontUsing:fNum :tFace :tSize];
    [self newMassageText:str with:newFont];
    [text setString:str];
    [text setFont:newFont];
    [text setSelectedRange:(NSRange){0,0}];
    
    [text setVerticallyResizable:YES];
    [text setHorizontallyResizable:YES];
    
    if (just == 0) [text setAlignment:NSTextAlignmentLeft];
    else if (just == 1) {
        [text setAlignment:NSTextAlignmentCenter];
//        [text setVerticallyResizable:NO];
//        [text setHorizontallyResizable:NO];
        
    }
    else {
        [text setAlignment:NSTextAlignmentRight];
//        [text setVerticallyResizable:NO];
//        [text setHorizontallyResizable:NO];
    }
    [text setDelegate:self];
    [text setImportsGraphics:YES];
    [text setRichText:YES];
    textFillColor = [[CONTROLLER getTextColor] copy];
    [text setTextColor:textFillColor];
    numCP = 2;
    isGlobal = NO;
    hasBox = NO;
    isAnnotation = NO;
    return self;
}

/*******************************/
- (void)massageText:(char *)string with:(NSFont *)font
{
	float height = [CONTROLLER defaultLineHeightForFont:font];
	NSRect bounds = [text frame];
	int numLines = 1;
	float sWidth = [CONTROLLER widthOfString:font :[NSString stringWithCString:string encoding:NSMacOSRomanStringEncoding]];
	if (bounds.size.width < sWidth) {
		bounds.origin.y = NSMaxY(bounds) - height;
		bounds.size.height = [font pointSize];
		numLines = [self insertCRInText:string :bounds.size.width :font];
		if (numLines > 1) {
			bounds.origin.y -= (height) * (numLines - 1);
			bounds.size.height += (height) * (numLines - 1);
			[text setFrame:bounds];
		}
	}
}
/*******************************/
- (void)newMassageText:(NSString *)string with:(NSFont *)font
{
    float height = [CONTROLLER defaultLineHeightForFont:font];
    NSRect bounds = [text frame];
    int numLines = 1;
    float sWidth = [CONTROLLER widthOfString:font :string];
    if (bounds.size.width < sWidth) {
        bounds.origin.y = NSMaxY(bounds) - height;
        bounds.size.height = [font pointSize];
        numLines = [self newInsertCRInText:string :bounds.size.width :font];
        if (numLines > 1) {
            bounds.origin.y -= (height) * (numLines - 1);
            bounds.size.height += (height) * (numLines - 1);
            [text setFrame:bounds];
        }
    }
}
/*******************************/
- (int)newInsertCRInText:(NSString *)str :(float)frameMax :(NSFont *)font
{
    NSArray *lines = [str componentsSeparatedByCharactersInSet:[NSCharacterSet newlineCharacterSet]];
    NSUInteger lineCount = lines.count;
    return (int)lineCount;
}
/*******************************/
- (int)insertCRInText:(char *)str :(float)frameMax :(NSFont *)font
{
	int count = 1;
	NSInteger i, j;
	int numberOfLines = 1;
	int startCount = 0;
	NSInteger len = strlen(str);
	float sWidth = 0.0;
	int prevSpace = 0;
	char subString[1024];
	while (count <= len) {
		for (i = startCount; i < count; i++) subString[i-startCount] = ((char *)str)[i];
		subString[count-startCount] = 0;
		if (subString[(count-startCount)-1] == 32 || subString[(count-startCount)-1] == ',' || subString[(count-startCount)-1] == '.'
			|| subString[(count-startCount)-1] == '-' || subString[(count-startCount)-1] == '\t') {
			sWidth = [CONTROLLER widthOfString:font :[NSString stringWithCString:(char *)subString encoding:NSASCIIStringEncoding]];
			if (sWidth > frameMax + ([font pointSize] * .1)) {
				if (prevSpace > 0) count = prevSpace;
				for (j = len; j >= count; j--) str[j+1] = str[j];
				str[count] = '\n';
				numberOfLines++;
				startCount = count;
				len = strlen(str);
			}
			prevSpace = count;
		}
		count++;
	}
	return numberOfLines;
}
/***************************/
#define NW_MET_TIMES 9728

- (NSFont *)setFontUsing:(int)fNum :(int)tFace :(float)tSize 
{
	switch(fNum) {
		case NW_TIMES:
			if (tFace == NW_PLAIN)
				return [NSFont fontWithName:@"Times-Roman" size:tSize];
			else if (tFace == NW_BOLD) 
				return [NSFont fontWithName:@"Times-Bold" size:tSize];
			else if (tFace == NW_ITALIC) 
				return [NSFont fontWithName:@"Times-Italic" size:tSize];
			else if (tFace == NW_BOLDITALIC) 
				return [NSFont fontWithName:@"Times-BoldItalic" size:tSize];
				break;
		case NW_HELVETICA:
			if (tFace == NW_PLAIN)
				 return [NSFont fontWithName:@"Helvetica" size:tSize];
			else if (tFace == NW_BOLD) 
				 return [NSFont fontWithName:@"Helvetica-Bold" size:tSize];
			else if (tFace == NW_ITALIC) 
				return [NSFont fontWithName:@"Helvetica-Oblique" size:tSize];
			else if (tFace == NW_BOLDITALIC) 
				return [NSFont fontWithName:@"Helvetica-BoldOblique" size:tSize];
				break;
		case NW_COURIER:
			if (tFace == NW_PLAIN)
				return [NSFont fontWithName:@"Courier" size:tSize];
			else if (tFace == NW_BOLD) 
				return [NSFont fontWithName:@"Courier-Bold" size:tSize];
			else if (tFace == NW_ITALIC) 
				return [NSFont fontWithName:@"Courier-Italic" size:tSize];
			else if (tFace == NW_BOLDITALIC) 
				 return [NSFont fontWithName:@"Courier-BoldItalic" size:tSize];
				break;
		case NW_MET_TIMES:
			if (tFace == NW_PLAIN)
				return [NSFont fontWithName:@"MetTimes" size:tSize];
			else if (tFace == NW_BOLD) 
				return [NSFont fontWithName:@"MetTimes-Bold" size:tSize];
			else if (tFace == NW_ITALIC) 
				return [NSFont fontWithName:@"MetTimes-Italic" size:tSize];
			else if (tFace == NW_BOLDITALIC) 
				return [NSFont fontWithName:@"MetTimes-BoldItalic" size:tSize];
			break;			
		case NW_SONATA:
			 return [NSFont fontWithName:@"Scriabin" size:tSize];
			break;
		default:
			return [NSFont fontWithName:@"LucidaGrande" size:tSize];
			break;
	}
	return [NSFont fontWithName:@"LucidaGrande" size:tSize];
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
	NSLog(@"DEALLOC NWNoteWriterText\n");
#endif	

}
/*******************************/
@end
