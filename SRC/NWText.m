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
extern char guidoString[];
extern NSRect updateRect;
extern NSColor *ltYellowColor;
/*******************************/
/*******************************/
#define TEXT_RIGHT_EDGE (pointSize * .24)
#define TEXT_MIN_WIDTH (pointSize / 3)
#define TEXT_MIN_HEIGHT (pointSize / 2)
#define ADD_WIDTH (pointSize * .25)
#define INSET -.25 
#define BOXLINEWIDTH (pointSize / 18) 
#define BOX_INSET (pointSize / -12.0)
#define BOX_INSET2 (pointSize / -6.0)

/*******************************/
static	NSSize maxTextSize = {10000.0,10000.0};
static	NSSize startTextSize = {400.0,10000.0};
static 	NSSize minTextSize = {20.0, 10.0};
/*******************************/
@implementation NWText

/*******************************/
- (id)initTextFrame:(NSRect)theFrame inView:(NSView *)pageView
{
    self = [super init];
    if (self) {
        lastFont = [[NSFontManager sharedFontManager] selectedFont];
        if (lastFont == nil) lastFont = [[CONTROLLER textFont] copy];
        pointSize = [lastFont pointSize] * 2;
        theFrame.size.height = [lastFont pointSize] + 24.0;
        theFrame.origin.x -= 6.0;
        theFrame.origin.y -= 36.0;
        text = [[KHTextView alloc] initWithFrame:theFrame];
        inView = pageView;
        [pageView addSubview:text];
        [text setString:@""];
        [text setAlignment:NSTextAlignmentLeft];
        [text setBackgroundColor:ltYellowColor];
        [text setDrawsBackground:NO];
        [[text textContainer] setWidthTracksTextView:NO];
        [[text textContainer] setHeightTracksTextView:NO];
        [[text textContainer] setContainerSize:startTextSize]; //was max
        [text setVerticallyResizable:YES];
        [text setHorizontallyResizable:YES];
        [text setDelegate:self];
        [text setImportsGraphics:YES];
        [text setRichText:YES];
        [text setFont:lastFont];
        [text setMaxSize:maxTextSize];
        [text setMinSize:minTextSize];
        [text setFrame:theFrame];
        [text setSelectedRange:(NSRange){0,0}];
        textFillColor = [[CONTROLLER getTextColor] copy];
        [text setTextColor:textFillColor];
        numCP = 2;
        isGlobal = NO;
        hasBox = NO;
        hasCircle = NO;
        isAnnotation = NO;
    }
    return self;
}
/*******************************/
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        if (!text) {
            text = [[KHTextView alloc] init];
            [text setAlignment:NSTextAlignmentLeft];
            [text setBackgroundColor:ltYellowColor];
            [text setDrawsBackground:NO];
            [[text textContainer] setWidthTracksTextView:NO];
            [[text textContainer] setHeightTracksTextView:NO];
            [[text textContainer] setContainerSize:startTextSize]; //was max
            [text setVerticallyResizable:YES];
            [text setHorizontallyResizable:YES];
            [text setRichText:YES];
            [text setImportsGraphics:YES];
            [text setDelegate:self];
            [text setMaxSize:maxTextSize];
            [text setMinSize:minTextSize];
        }
        numCP = 2;
        hidden = NO;
    }
    return self;
}
/*******************************/
- (void)initialize:(NSRect)withFrame
{
    NSSize cSize = withFrame.size;
    cSize.height = 10000.0;
	cSize.width = 400.0;
	if (cSize.width < withFrame.size.width) cSize.width = withFrame.size.width;
    if (!text) {
        text = [[KHTextView alloc] init];
        [text setAlignment:NSTextAlignmentLeft];
        [text setBackgroundColor:ltYellowColor];
        [text setDrawsBackground:NO];
        [[text textContainer] setWidthTracksTextView:NO];
        [[text textContainer] setHeightTracksTextView:NO];
        [[text textContainer] setContainerSize:cSize];
        [text setVerticallyResizable:YES];
        [text setHorizontallyResizable:YES];
        [text setHorizontallyResizable:YES];
        [text setRichText:YES];
        [text setImportsGraphics:YES];
        [text setVerticallyResizable:YES];
        [text setHorizontallyResizable:YES];
        [text setDelegate:self];
        [text setMaxSize:maxTextSize];
        [text setMinSize:minTextSize];
    }
    numCP = 2;
    hidden = NO;
}
/*******************************/
- (BOOL)isFlipped
{
    return YES;
}
/*******************************/
- (void)setNewText:(KHTextView *)newText
{
	text = newText;
}
/*******************************/
- (void)display
{
	[text display];
}
- (NSRect)getTextArea
{
	NSData *richTextData = [text RTFDFromRange:(NSRange){0, [[text string] length]}];
	NSAttributedString *str = [[NSAttributedString alloc] initWithRTFD:richTextData documentAttributes:NULL];
	NSRect bounds = [text frame];
	bounds.origin.x += 5.0;
	int nLines = [self numLines];				
	NSSize test = {1000.0, 1000.0};
	NSRect boundingRect = [str boundingRectWithSize:test options:NSStringDrawingUsesLineFragmentOrigin];
	if (nLines <= 1 && boundingRect.size.height < 20.0) bounds.origin.y += 4.0;
	else if (nLines > 1) bounds.origin.y -= 3.0;
	return boundingRect;
}

/***********************************/
- (int)numLines
{
	NSString *string = [text string];
	int numberOfLines = 0;
	NSInteger index = 0;
	NSInteger stringLength = [string length];
	for (index = 0, numberOfLines = 0; index < stringLength; numberOfLines++) {
    	index = NSMaxRange([string lineRangeForRange:NSMakeRange(index, 0)]);
	}
	return numberOfLines;
}
/*******************************/
/*******************************/
- (void)drawImage
{
	if (NSIntersectsRect(imageBounds, updateRect)) {
        if ([NSGraphicsContext currentContextDrawingToScreen]) {
            if ([text superview] == inView) {
                [text display];
            }
            else {
                if ([text superview]) {  // was in a different superview...
                    [text removeFromSuperviewWithoutNeedingDisplay];
                }
                [inView addSubview:text];
                 [text display];
            }
            if (isGlobal && [NSGraphicsContext currentContextDrawingToScreen]) [self frameText];
            if (hasBox) [self drawTextBox];
            if (hasCircle) [self drawTextCircle];
            [self drawCP];
        }
    }
}
/*******************************/
- (void)printText:(NSView *)printView
{
	if (!isAnnotation) {
		if ([text superview] == printView) {
			if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) [text display];
		}
		else {
			if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) {
				[printView addSubview:text];
				[text display];
			}
			else if (NSAppKitVersionNumber < NSAppKitVersionNumber10_8) {
				[printView addSubview:text];
				[text display];
			}
			else {
				[printView addSubview:text];
                [text display];
           
                
			}
		}
		if (hasBox) [self drawTextBox];
		if (hasCircle) [self drawTextCircle];
	}
}
/***********************************/
/***********************************/
/*******************************/
- (void)undrawImage
{
	// this should do nothing since the image cannot be undrawn...
}

/***********************************/
- (void)convertToAnnotation:(BOOL)yesOrNo
{
	[self setIsAnnotation:yesOrNo];
	if (yesOrNo) [text setTextColor:[NSColor grayColor]];
	else [text setTextColor:textFillColor];
}
/***********************************/
- (void)setIsAnnotation:(BOOL)yesOrNo
{
	isAnnotation = yesOrNo;	
}
/***********************************/
- (BOOL)isAnnotation
{
	return isAnnotation;
}
/***********************************/
- (void)setHidden:(BOOL)yesOrNo
{
	hidden = yesOrNo;	
}
/***********************************/
- (BOOL)hidden
{
	return hidden;
}
/*******************************/
- (BOOL)hasBox { return hasBox; }
- (BOOL)hasCircle { return hasCircle; }
/*******************************/
- (float)midY
{
	return NSMidY([text frame]);
}
/*******************************/
- (void)frameText
{
	NSRect theRect;
	theRect = [text frame];
	[[NSColor greenColor] set];
	NSFrameRectWithWidth(theRect, 1.0);
	[[NSColor blackColor] set];
}
/*******************************/
- (void)drawTextBox // FIX FOR RIGHT AND CENTRE JUSTIFIED
{
	NSRect theRect;
//	float inset = [[text font] pointSize] * INSET;
	theRect = [text frame];
//	theRect.size.width -= [[text font] pointSize];
	[textFillColor set];
	theRect = NSInsetRect(theRect, BOX_INSET, BOX_INSET);
	NSFrameRectWithWidth(theRect , BOXLINEWIDTH);
}
/*******************************/
- (void)drawTextCircle 
{
	NSRect theRect = [text frame];
	float width = theRect.size.width;
	float height = theRect.size.height;
	float yCentre = NSMidY([text frame]) + (height * .1);
	float xCentre = NSMidX([text frame]);// - [lastFont pointSize] * .20;
	[textFillColor set];
	if (width > height) theRect = NSMakeRect(xCentre - (width / 2.0), yCentre - (width / 2.0), width, width);
	else theRect = NSMakeRect(xCentre - (height / 2.0), yCentre - (height / 2.0), height, height);
    [DRAWER PSFrameOval:theRect.origin.x : theRect.origin.y : theRect.size.width : theRect.size.height : BOXLINEWIDTH];
}
/*******************************/
- (void)addTextWithString:(NSString *)theString andFont:(NSFont *)theFont
{
	NSMutableString *newString = [NSMutableString stringWithFormat:@"%@%@", [text string], theString];
	[self setLastFont:theFont];
	NSInteger length = [theString length];
	NSInteger sLength = [[text string] length];
	[text setString:newString];
	[text setFont:theFont range:NSMakeRange(sLength, length)];
}
/*******************************/
- (void)setGrayScale:(float)gScale
{
	grayScale = gScale;
}
/*******************************/
- (float)textGray
{
	return grayScale;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = [text frame];
    return NSInsetRect(theRect, pointSize*-.2, pointSize * -.2);
}
/*******************************/
- (BOOL)textShouldBeginEditing:(NSText *)textObject
{
    [self resetCoords];
    return YES;
}
/*******************************/
- (void)textDidBeginEditing:(NSNotification *)notification
{

//    [text setDrawsBackground:YES];

}

- (BOOL)textShouldEndEditing:(NSText *)textObject;
{
    if ([self routineCode] == TEMPO_TEXT) {
        [self insertNewTempo];
    }
    return YES; 
}
/*
- (void)textViewDidEndEditing:(NSText *)textObject
{
    [text setSelectedRange:(NSRange){0,0}];
    [inView setNeedsDisplayInRect:CGRectInset([text frame], -4.0, -4.0)];
    [score endEditingInText];
}
*/
/*******************************/
- (void)insertNewTempo
{
    
}
/*******************************/
- (id)textDidEnd:(id)sender :(unsigned short)whyEnd
{
   return sender;
}
/*******************************/
// - (void)textWillResize:(NSCStringText *)sender
// {
//	 NSLog(@"textDidEndEditing");
//}
/*******************************/
//- (void)textDidEndEditing:(NSNotification *)aNotification
//{
//}
#define CONTAINER_INCREMENT 48.0
/*******************************/
- (void)textDidChange:(NSNotification *)aNotification
{
    NSRect frame1, frame2;
    NSSize cSize;
    frame1.origin.x = x1 - (pointSize / 2);
    frame1.origin.y = y1 - (pointSize / 2);
    frame1.size.width = (x2 - x1) + pointSize;
    frame1.size.height = (y2 - y1) + pointSize;
    if (![text drawsBackground]) [text setDrawsBackground:YES];
    cSize = [[text textContainer] containerSize];
    if (cSize.width > frame1.size.width+300.0) {
        [self sizeToFit];
        cSize.width = frame1.size.width;
		[[text textContainer] setContainerSize:cSize];
    }
    else if (cSize.width + 30.0 == frame1.size.width) {
    }
    else if (cSize.width-10.0 < frame1.size.width) {
         cSize.width += CONTAINER_INCREMENT;
        [[text textContainer] setContainerSize:cSize];
    }
    [self sizeToFit];
    frame2 = [text frame];
    if (NSMaxY(frame2) != y2 || frame2.origin.y != y1 || NSMaxX(frame2) < x2) {
	[self adjustRect];
    }
    else [self setCoords];
    if ([self routineCode] == TEMPO_TEXT) {
        [self insertNewTempo];
    }
    [inView setNeedsDisplayInRect:NSUnionRect(frame1, frame2)]; 
	
}
/*******************************/
- (BOOL)textView:(NSTextView *)textView shouldChangeTextInRange:(NSRange)affectedCharRange replacementString:(NSString *)replacementString
{
    float addition = 0.0;
    NSSize cSize = [[text textContainer] containerSize];
    NSRect fRect = [text frame];
    if ([replacementString length] > 3 && 
        affectedCharRange.length < [replacementString length]) {
        addition = [replacementString length] * [lastFont pointSize] * .75;
        if ([text alignment] == NSTextAlignmentLeft) {
            cSize.width += addition;
            [[text textContainer] setContainerSize:cSize];
            fRect.size.width = cSize.width;
            [text setFrame:fRect];
            [self setCoords];
        }
        else if ([text alignment] == NSTextAlignmentRight) {
             cSize.width += addition;
            [[text textContainer] setContainerSize:cSize];
            fRect.size.width = cSize.width;
            fRect.origin.x -= addition;
            [text setFrame:fRect];
            [self setCoords];
        }
        else { // CENTRE OR FULL...
            cSize.width += addition;
            [[text textContainer] setContainerSize:cSize];
            fRect.size.width = cSize.width;
            [text setFrame:fRect];
            [self setCoords];
        }
    }
	NSTextStorage *storage = [textView textStorage];

    NSDictionary *attributes;
	if ([[text string] length]) {
    	attributes = [storage attributesAtIndex:0 effectiveRange: nil];
		NSColor *col = [attributes objectForKey:NSForegroundColorAttributeName];
		if (col) [text setTextColor:col];
	}
   return YES;
}
/*******************************/
- (void)setFontSizeTo:(float)pSize
{
    NSString *name = [lastFont fontName];
//    [lastFont release];
    lastFont = [NSFont fontWithName:name size:pSize];
    [text setFont:lastFont];
    [self adjustRect];
	
}
/*******************************/
- (void)setFont:(NSFont *)newFont
{
//    [lastFont release];
    lastFont = newFont;
    [text setFont:lastFont];
    [self adjustRect];	
}
/*******************************/
- (void)changeFont:(NSFont *)newFont onRange:(NSRange)range
{
	[text setFont:newFont range:range];
}
/*******************************/
- (void)makeLarger
{	
    float fSize = [lastFont pointSize];
    NSString *name = [lastFont fontName];
//    [lastFont release];
    lastFont = [NSFont fontWithName:name size:fSize + 1.0];
    [text setFont:lastFont];
    [self adjustRect];
}
/*******************************/
- (void)makeSmaller
{
    float fSize = [lastFont pointSize];
    NSString *name = [lastFont fontName];
    if (fSize > 4.0) {
//        [lastFont release];
        lastFont = [NSFont fontWithName:name size:fSize - 1.0];
        [text setFont:lastFont];
        [self adjustRect];

    }    
}
/*******************************/
- (id)textWillConvert:sender fromFont:(NSFont *)from toFont:(NSFont *)to
{
	lastFont = to;
	pointSize = [to pointSize] * 2;
	return to;
}
/*******************************/
- (void)setPointSize:(float)newSize
{
	pointSize = newSize;
	[self resetCoords];
}
/*******************************/
- (void)adjustRect
{
	NSRect bounds;
//	[text sizeToFit];
	[self sizeToFit];
	bounds = [text frame];
	[text setFrameOrigin:NSMakePoint(bounds.origin.x, y2 - bounds.size.height)];
	[self setCoords];
}
/*******************************/
- (float)width
{
	NSRect bounds;
	bounds = [text frame];
	return bounds.size.width;
}
/*******************************/
- (float)height
{
	NSRect bounds;
	bounds = [text frame];
	return bounds.size.height;
}
/*******************************/
- (void)setCoords
{
    NSRect bounds = [text frame];
    x1 = bounds.origin.x;
    y1 = bounds.origin.y;
    x2 = NSMaxX(bounds);
    y2 = NSMaxY(bounds);
    imageBounds = [self getExtendedEraseRect];
}
/*******************************/
- (NSRect)bounds
{
	return [text frame];
}
/*******************************/
- (KHTextView *)text
{
	return text;
}
/*******************************/
- (int)onPage
{
	return onPage;
}
/*******************************/
- (void)setPageNum:(int)whichPage
{
	onPage = whichPage;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    NSRect frame = [text frame];
    if (hasBox || isGlobal || hasCircle) {
        frame.origin.x -= (pointSize / 2);
        frame.origin.y -= (pointSize / 2);
        frame.size.width += pointSize;
        frame.size.height += pointSize;
    }
    [text setFrameOrigin:pos];
    [self setCoords];	// Added KH 
	[inView setNeedsDisplayInRect:frame];
}
/*******************************/
- (void)resetCoords
{
	[self sizeToFit];
	[self setCoords];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
	NSRect bRect;
	float height;
	bRect = [text frame];
	height = NSMaxY(bRect) - pos.y;	
	[self limitSize:&bRect :&pos];
	if (height < TEXT_MIN_HEIGHT) height = TEXT_MIN_HEIGHT;
	[text setFrameSize:NSMakeSize(pos.x - bRect.origin.x, bRect.size.height)];
	[self resetCoords];
}
/*******************************/
- (void)limitSize:(NSRect *)frame :(NSPoint *)pos
{
	if (pos->x <= frame->origin.x + TEXT_MIN_WIDTH)
		pos->x = frame->origin.x + TEXT_MIN_WIDTH;
}
/*******************************/
- (void)calcOffsets
{
	if (routineCode != TEXT) {
        [score checkInSameMeasure:self];
        beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    //	[self setStaffAssoc:[score closestStaff:[self midY]]];
        [self countSteps];
    }
}
/*******************************/
- (void)calcPosition
{
	beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
	[self setStaffAssoc:[score closestStaff: [self midY]]];
	[self countSteps];
}
/*******************************/
- (void)adjustNewText
{	
	MSpine *spine = [score spineFromMeasure:measureNum];
	NSRect bounds;
	Page *thePage = [score findPageOfMeasure:measureNum];
	if ([thePage pageNumber] != onPage) {
		onPage = [thePage pageNumber];
		[self setPageView:[[score pageViewList] objectAtIndex:onPage]];
	}
	y1 = [staffAssoc y1] + (steps * [staffAssoc staffSpace]);
	x1 = [spine getBeatPos:[self beatPos]] + [staffAssoc x1];
	bounds = [text frame];
	[text setFrameOrigin:NSMakePoint(x1, y1)];
	[self setCoords];
}
/*******************************/
- (void)sizeToFit
{
    [text sizeToFit];
}
/*******************************/
- (void)adjustToStaff
{
}
/*******************************/
- (void)adjustToSpine
{
}

/*******************************/
- (void)calcValuesInMove
{
    [self setCoords];
    [self calcOffsets];
}
/*******************************/
- (void)setPageView:(id)newView
{
    int wFlag = [score whatFlag];
    [text removeFromSuperview];
    inView = newView;
    if (wFlag == INSERT_TEXT || wFlag == INSERT_DIM || wFlag == INSERT_MAX || wFlag >= INSERT_FWD)
        [inView addSubview:text];
}
/*******************************/
#define TOP_LINE_MULT 0.25
- (NSRect)getControlRect1;
{
	NSRect theRect = [text frame];
	float pSize = [[text font] pointSize];
	float descender = - [[text font] descender];
	theRect.origin.y += descender;
	theRect.size.height -= (descender + (pSize * TOP_LINE_MULT));
	theRect.origin.x += (pSize * .25);
	theRect.size.width -= (pSize * .5);
	return theRect;
}
/*******************************/
- (NSRect)getControlRect2;
{	
	NSRect theRect = [text frame];
	float pSize = [[text font] pointSize];
	float descender = - [[text font] descender];
	theRect.origin.y += descender;
	theRect.size.height -= (descender + (pSize * TOP_LINE_MULT));
	theRect.origin.x += (pSize * .25);
	theRect.size.width -= (pSize * .5);
	return theRect;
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
- (BOOL)validQList
{
	return ([[text string] length] ? YES : NO);
}

/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    char* delims = ";\n";
    char* token;
    const char* string;
    if ([[text string] length] > 0) {
        if ([[score controller] activity] == SAVING_FILE) {
            string = [[text string] UTF8String];
            token = strtok((char *)string, delims);
            while (token != NULL) {
                [stream appendFormat:@"\"#X\", \"insert\", \"%s\", \";\", \";\"", token];
                token = strtok(NULL, delims);
                if (token) [stream appendFormat:@"\"#X\", \"insert\", \"%s\", \";\", \";\", ", token];
            }
        }
        else {
            [stream appendFormat:@"\"#X\", \"insert\", \"%s\", \";\", \";\"", [[text string] UTF8String]];
        }
        return YES;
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
	NSLog(@"DEALLOC NWText\n");
#endif	
	//	[text release];

}
/*******************************/
- (id)freeExceptText
{
    return self;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
	const char *textStream;
//	char buf[NW_MAXTEXT];
	if ([[text string] length]) {
		short y1Pos = (short)[CONVERTER nWYCoord:y2];
		short y2Pos = (short)[CONVERTER nWYCoord:y1];
		short x1Pos = (short)(nWXCoord(x1));
		short x2Pos = (short)(nWXCoord(x2));
		int tSize = (int)([lastFont pointSize] * NW_TEXT / NA_TEXT);
		int tLength = (int)[[text string] length];
		short tFont = (short)[CONVERTER getNWFont:lastFont];
		short tFace = (short)[CONVERTER getNWFace:lastFont];
		short tJust = (short)[CONVERTER getNWJust:text];
		textStream = [[text string] UTF8String];
		writeNWText(x1Pos, y1Pos, x2Pos, y2Pos,(short)tSize, (short)tLength,
			tFont,tFace,tJust, outStream);
		writeTextData(outStream, (char *)textStream, tLength);
	}
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	score = theScore;
	if (onPage >= [[score pageViewList] count]) 
		onPage = (int)[[score pageViewList] count] - 1;
	inView = [[score pageViewList] objectAtIndex:onPage];
	[inView addSubview:text];
	if (routineCode == TEXT) [score addTitleText:self];
    else [score addText:self];
}
/*******************************/
- (void)toggleHasBox
{
	if (hasBox) hasBox = NO;
	else hasBox = YES;
}
/*******************************/
- (void)toggleHasCircle
{
	if (hasCircle) hasCircle = NO;
	else hasCircle = YES;
}
/*******************************/
- (void)checkForTempoMarking:(NSCoder *)aCoder
{
	NSTextStorage *textStorage = [text textStorage];
	NSRange range;
	NSFont *oldFont, *newFont;
	NSString *theString = [text string];
	BOOL shouldConvert = NO;
	if ([theString length]) {
//	NSLog(@"theString is %@", theString);
		NSDictionary *attributes = [textStorage attributesAtIndex:0 effectiveRange:&range];
		oldFont = [attributes objectForKey:NSFontAttributeName];
		attributes = [textStorage attributesAtIndex:[theString length] - 1 effectiveRange:&range];
		newFont = [attributes objectForKey:NSFontAttributeName];
		NSArray *listItems = [theString componentsSeparatedByString:@"="];
		if ([listItems count] > 1 && ![[oldFont fontName] isEqualToString:[newFont fontName]]) {
			if ([[oldFont fontName] isEqualToString:@"Scriabin"] || [[oldFont fontName] isEqualToString:@"Scriabin6"] ||
				[[oldFont fontName] isEqualToString:@"Sonata"]) {
//				[lastFont release];
				lastFont = newFont;
//				[lastFont retain];
				shouldConvert = YES;
				[aCoder encodeBool:shouldConvert forKey:@"tempoText"];
			}
			else [aCoder encodeBool:shouldConvert forKey:@"tempoText"];
		}
		else [aCoder encodeBool:shouldConvert forKey:@"tempoText"];
	}
	else [aCoder encodeBool:shouldConvert forKey:@"tempoText"];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    const char *fName;
    float pSize;
    NSRect bounds;
    int length;
    NSData *richTextData;
//    [self sizeToFit];  //KAH MAY 8
//    [self setCoords];  //KAH MAY 8

    if (lastFont == nil) lastFont = [[NSFontManager sharedFontManager] selectedFont];
    if (lastFont == nil) lastFont = [CONTROLLER textFont];
    fName = [[lastFont fontName] UTF8String];
    pSize = [lastFont pointSize];
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		
		lastFont = [text font];  // there can only be one font in the UITextView...
		[aCoder encodeInt:onPage forKey:@"onPage"];
		[aCoder encodeFloat:grayScale forKey:@"grayScale"];
		bounds = [text frame];
		bounds.size.width = ceil(bounds.size.width);
		bounds.origin.x += 3.0;
		int nLines = [self numLines];		
		if (nLines == 1 && [lastFont pointSize] < 12.0) {
			NSMakeRect(bounds.origin.x, NSMaxY(bounds) - [lastFont pointSize],
				bounds.size.width, [lastFont pointSize]);
//			bounds.size.height = [lastFont pointSize];
//			bounds.origin.y += 4.0;
		}		
		// deal with single lines of small text...
		[self checkForTempoMarking:aCoder];
		
		
		[aCoder encodeFloat:bounds.origin.x forKey:@"bounds.x"];
		[aCoder encodeFloat:bounds.origin.y forKey:@"bounds.y"];
		[aCoder encodeFloat:bounds.size.width forKey:@"bounds.w"];
		[aCoder encodeFloat:bounds.size.height forKey:@"bounds.h"];
		NSString *str = [text string];
		NSString *name = [lastFont fontName];
		float fSize = [lastFont pointSize];
		[aCoder encodeObject:str forKey:@"text"];
		[aCoder encodeObject:name forKey:@"fName"];
		[aCoder encodeFloat:fSize forKey:@"pSize"];
		[aCoder encodeBool:isGlobal forKey:@"isGlobal"];
		[aCoder encodeBool:hasBox forKey:@"hasBox"];
		[aCoder encodeBool:hidden forKey:@"hidden"];
		[aCoder encodeBool:isAnnotation forKey:@"isAnnotation"];
    	[aCoder encodeBool:hasCircle forKey:@"hasCircle"];
		NSColor *tColor = [text textColor];  		
		CGFloat r, g, b, a;
        [[tColor colorUsingColorSpace: [NSColorSpace sRGBColorSpace]] getRed:&r green:&g blue:&b alpha:&a];
		[aCoder encodeFloat:(float)r forKey:@"textColor.r"];
		[aCoder encodeFloat:(float)g forKey:@"textColor.g"];
		[aCoder encodeFloat:(float)b forKey:@"textColor.b"];
		[aCoder encodeFloat:(float)a forKey:@"textColor.a"];
    	int just = (int)[text alignment];
		if (just == 1) just = NSTextAlignmentCenter;
		else if (just == 2) just = NSTextAlignmentRight;
    	[aCoder encodeInt:just forKey:@"textJust"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"if",&onPage,&grayScale];
		bounds = [text frame];
		bounds.size.width = ceil(bounds.size.width);
		[aCoder encodeRect:bounds];
		richTextData = [text RTFDFromRange:(NSRange){0, [[text string] length]}];
		length = (int)[richTextData length];
		[aCoder encodeValuesOfObjCTypes:"i", &length];
		[aCoder encodeArrayOfObjCType:"c" count:length at:[richTextData bytes]];
		
		[aCoder encodeValuesOfObjCTypes:"*f", &fName, &pSize];
		[aCoder encodeValueOfObjCType:"c" at:&isGlobal];
		[aCoder encodeValueOfObjCType:"c" at:&hasBox];
		[aCoder encodeValueOfObjCType:"c" at:&hidden];
		[aCoder encodeValueOfObjCType:"c" at:&isAnnotation];
		[aCoder encodeValueOfObjCType:"c" at:&hasCircle];
		NSColor *tColor = [text textColor];
		[aCoder encodeObject:tColor];  // save the current textColor in KHTextView
	}
}
/*******************************/
/* WE HAVE A PROBLEM HERE WITH EXTRACTION SINCE THE MODE IS SET TO EXACT PASTE, BUT
THE PAGE ASSOCIATIONS HAVE NOT BEEN CHECKED YET */

- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    NSRect theFrame;
    int length;
    char *unarchivedText;
    NSData *richTextData;
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
    char fName[256];
    float pSize;
 	if ([CONTROLLER importFromIPad] == YES) {
		onPage = [aDecoder decodeIntForKey:@"onPage"];
		grayScale = [aDecoder decodeFloatForKey:@"grayScale"];
		theFrame.origin.x = [aDecoder decodeFloatForKey:@"bounds.x"];	//WAS IOS_MULT
		theFrame.origin.y = [aDecoder decodeFloatForKey:@"bounds.y"];	//WAS IOS_MULT
		theFrame.size.width = [aDecoder decodeFloatForKey:@"bounds.w"];	//WAS IOS_MULT
		theFrame.size.height = [aDecoder decodeFloatForKey:@"bounds.h"];	//WAS IOS_MULT
		[self initialize:theFrame];
		[text setFrame:theFrame];
		NSString *str = [aDecoder decodeObjectForKey:@"text"];
		[text setString:str];
		[text setSelectedRange:(NSRange){0,0}];
		NSString *name = [aDecoder decodeObjectForKey:@"fName"];
		pSize = [aDecoder decodeFloatForKey:@"pSize"];	//WAS IOS_MULT
		if (pSize < 4.0 || pSize > 256.0) {
			pSize = 12.0;
			pointSize = 24.0;
		}
		lastFont = [NSFont fontWithName:name size:pSize];
		if (lastFont == nil) lastFont = [CONTROLLER textFont];
		if (lastFont == nil) lastFont = [NSFont fontWithName:@"Helvetica" size:16.0];
		[text setFont:lastFont];
		if (activity == OPENING_FILE && rVersion < 64) isGlobal = NO;
		else isGlobal = [aDecoder decodeBoolForKey:@"isGlobal"];
		if (activity == OPENING_FILE && rVersion < 83) hasBox = NO;
		else hasBox = [aDecoder decodeBoolForKey:@"hasBox"];
		if (activity == OPENING_FILE && rVersion < 94) hidden = NO;
		else hidden = [aDecoder decodeBoolForKey:@"hidden"];
		if (activity == OPENING_FILE && rVersion < 119) {
		}
		if (activity == OPENING_FILE && rVersion < 217) isAnnotation = NO;
		else isAnnotation = [aDecoder decodeBoolForKey:@"isAnnotation"];
		if (activity == OPENING_FILE && rVersion < 283) hasCircle = NO;
		else hasCircle = [aDecoder decodeBoolForKey:@"hasCircle"];
        float r, g, b, a;
        r = [aDecoder decodeFloatForKey:@"textColor.r"];
        g = [aDecoder decodeFloatForKey:@"textColor.g"];
        b = [aDecoder decodeFloatForKey:@"textColor.b"];
        a = [aDecoder decodeFloatForKey:@"textColor.a"];
        [self setTextFillColor:[NSColor colorWithCalibratedRed:r green:g blue:b alpha:a]];
		[text setTextColor:textFillColor];
    	int just = [aDecoder decodeIntForKey:@"textJust"];
		if (just == 1) just = NSTextAlignmentCenter;
		else if (just == 2) just = NSTextAlignmentRight;
    	[text setAlignment:just];
	}
	else {
	   [aDecoder decodeValuesOfObjCTypes:"if",&onPage,&grayScale]; 
		theFrame = [aDecoder decodeRect];
		[self initialize:theFrame];
		[text setFrame:theFrame];
		[aDecoder decodeValuesOfObjCTypes:"i", &length];
		
		unarchivedText = (char *)malloc(length*sizeof(char));
		[aDecoder decodeArrayOfObjCType:"c" count:length at:unarchivedText];
		richTextData = [NSData dataWithBytesNoCopy:unarchivedText length:length];
		[text replaceCharactersInRange:(NSRange){0, 0} withRTFD:richTextData];
		[text setSelectedRange:(NSRange){0,0}];
		[aDecoder decodeValuesOfObjCTypes:"*f", &fName, &pSize];
		if (pSize < 4.0 || pSize > 256.0) {
				pSize = 12.0;
				pointSize = 24.0;
		}
		lastFont = [[NSFontManager sharedFontManager] selectedFont];
		if (lastFont == nil) lastFont = [CONTROLLER textFont];
		if (activity == OPENING_FILE && rVersion < 64) isGlobal = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&isGlobal];
		if (activity == OPENING_FILE && rVersion < 83) hasBox = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&hasBox];
		if (activity == OPENING_FILE && rVersion < 94) hidden = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&hidden];
		if (activity == OPENING_FILE && rVersion < 119) {
		}
		if (activity == OPENING_FILE && rVersion < 217) isAnnotation = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&isAnnotation];
		if (activity == OPENING_FILE && rVersion < 283) hasCircle = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&hasCircle];
		if (activity == OPENING_FILE && rVersion < 305) { }
		else {
			textFillColor = [aDecoder decodeObject];
			if (textFillColor) [text setTextColor:textFillColor];
		}
	}
    if (activity == PASTING || activity == EXACT_PASTING || activity == UNDO) {
        score = SCORE;
        if (onPage >= [[score pageViewList] count]) onPage = (int)[[score pageViewList] count] - 1;
        inView = [[score pageViewList] objectAtIndex:onPage];
		if (routineCode == TEXT) [score addTitleText:self];
		else [score addText:self];
        if ([score whatFlag] == INSERT_TEXT || [score whatFlag] == INSERT_DIM ||
            [score whatFlag] == INSERT_MAX || [score whatFlag] >= INSERT_FWD) {
            [inView addSubview:text];
        }
        else {
            [[self text] removeFromSuperview];
            [[self text] setDrawsBackground:NO];
            [[self text] makeSelectable:NO];
        }
    }
    [self sizeToFit]; 
    [self setCoords];
    NSLog(@"text length is %ld", [[[self text] string] length]);
    NSLog(@"text is %@", [[self text] string]);
    
    theFrame = [text frame];
    return self;
}
/*******************************/  
- (void)attachToScore:(id)theScore
{
	score = theScore;
	if (onPage >= [[score pageViewList] count]) onPage = (int)[[score pageViewList] count] - 1;
	inView = [[score pageViewList] objectAtIndex:onPage];
	if (routineCode == TEXT) [score addTitleText:self];
    else [score addText:self];
	if ([score whatFlag] == INSERT_TEXT || [score whatFlag] == INSERT_DIM ||
		[score whatFlag] == INSERT_MAX || [score whatFlag] >= INSERT_FWD) {
		[inView addSubview:text];
	}
}	
/*******************************/
- (void)setTextFillColor:(NSColor *)color
{
	textFillColor = [color copy];
}
/*******************************/
- (NSColor *)textColor
{
	return textFillColor;
}
/*******************************/
- (NSView *)inView
{
	return inView;
}
/*******************************/
- (void)copyToHeader:(NWText *)hText
{
	[hText setImageID:imageID];
	[hText setMeasureNum:measureNum];
	[hText setVoiceNum:voiceNum];
	[hText setSteps:steps];
	[hText setPointSize:pointSize];
	[hText setx1:x1];
	[hText setx2:x2];
	[hText sety1:y1];
	[hText sety2:y2];
	[hText setBeatPos:beatPos];
	[hText setPageNum:onPage];
	[hText setStaffAssoc:staffAssoc];
	[hText setNAScore:score];
	if (hasBox) [hText toggleHasBox];
	if (hasCircle) [hText toggleHasCircle];
	[hText setHidden:hidden];
	[hText setIsAnnotation:isAnnotation];
	[hText setTextFillColor:textFillColor];
	[hText setNewText:text];
	[text setDelegate:hText];
}
/*******************************/
- (void)copyToText:(NWText *)hText
{
	[hText setImageID:imageID];
	[hText setMeasureNum:measureNum];
	[hText setVoiceNum:voiceNum];
	[hText setSteps:steps];
	[hText setPointSize:pointSize];
	[hText setx1:x1];
	[hText setx2:x2];
	[hText sety1:y1];
	[hText sety2:y2];
	[hText setBeatPos:beatPos];
	[hText setPageNum:onPage];
	[hText setStaffAssoc:staffAssoc];
	[hText setNAScore:score];
	if (hasBox) [hText toggleHasBox];
	if (hasCircle) [hText toggleHasCircle];
	[hText setHidden:hidden];
	[hText setTextFillColor:textFillColor];
	[hText setIsAnnotation:isAnnotation];
	[hText setNewText:text];
	[text setDelegate:hText];
}
/*******************************/
- (void)setLastFont:(NSFont *)lF { lastFont = lF; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];	
    [newObj setNewText:text];
    [newObj setPageView:inView];
    [newObj setLastFont:lastFont];
    [newObj setPageNum:onPage];
    [newObj setGrayScale:grayScale];
    if (hasBox) [newObj toggleHasBox];
    if (hasCircle) [newObj toggleHasCircle];
    [newObj setHidden:hidden];
	[newObj setIsAnnotation:isAnnotation];
    [newObj setTextFillColor:textFillColor];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWText *newObj = [[NWText allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)textViewDidChangeSelection:(NSNotification *)aNotification
{
}
/*******************************/
- (NSFont *)lastFont
{
    return lastFont;
}
/*******************************/
- (void)setAlignment:(NSTextAlignment)align
{
	if ([text alignment] == NSTextAlignmentLeft != align) {
		[text setAlignment:align];
	}
}		
/*******************************/
- (float)textWidth
{
	NSRect bounds = [text frame];
//	if ([text alignment] == NSTextAlignmentLeft || [text alignment] == NSTextAlignmentRight)
//		return bounds.size.width - ([[text font] pointSize] * 2);
//	else 
		return bounds.size.width;
}
/*******************************/
- (void)setHasBox:(BOOL)yesOrNo { hasBox = yesOrNo; }
- (void)setHasCircle:(BOOL)yesOrNo { hasCircle = yesOrNo; }


- (void)resetAfterUndo
{
	[text setFrameOrigin:NSMakePoint(x1, y1)];
	[self setCoords];
}

@end
