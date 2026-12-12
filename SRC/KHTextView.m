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

/************
CONTENTS OF FILE:
implementation of KHTextView (subClass of NSTextView)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "GFWDController.h"
#import "NWGFwdText.h"
/*********************************************************************/

@implementation KHTextView

#define ADD_WIDTH ([font pointSize] * .5)
/*********************************************************************/
/*******************************/
- (BOOL)isOpaque
{
    return NO;
}

- (BOOL)clipToBounds
{
    return NO;
}


// WE SHOULD COPY THE LOCAL COLOR AS WELL....  

/*******************************/
- (void)setTextColor:(NSColor *)tColor // NSTextView
{	
	localColor = [tColor copy];
	[super setTextColor:tColor];
	NSTextStorage *storage = [self textStorage];
	NSInteger length = [[self string] length];
	NSRange range = NSMakeRange(0, length);
	[storage addAttribute:NSForegroundColorAttributeName value:tColor range:range];
}
/*******************************/
- (void)setFont:(NSFont *)font
{
	NSTextStorage *storage = [self textStorage];
	[super setFont:font];
	NSInteger length = [[self string] length];
	NSRange range = NSMakeRange(0, length);
	[storage addAttribute:NSFontAttributeName value:font range:range];
}
/*******************************/
- (NSColor *)textColor 
{ 
	if (localColor) return localColor;
	else return [NSColor blackColor];
}
/*******************************/
- (void)interpretKeyEvents:(id)sender 
{
	unsigned int code;
	int whatFlag;
	if ([self isKindOfClass:[KHTextView class]]) {
		if([(NSArray*)sender count] == 1) {
			code = [[(NSArray*)sender objectAtIndex:0] keyCode];
			whatFlag = [SCORE whatFlag]; 
			if (whatFlag == INSERT_GFWD || whatFlag == INSERT_LFWD) {
				if (code == 36 || code == 72) {
					[SCORE lockThisObject:self];
					if (whatFlag == INSERT_GFWD) 
						[[CONTROLLER gfwdController] loadNewGFWDWith:[self string]];
					else if (whatFlag == INSERT_LFWD) 						
						[[CONTROLLER gfwdController] loadNewLFWDWith:[self string]];
					[SCORE changeMode:SELECT];
					return;
				}
				else if (code == 49) return;
			}
		}
	}
	[super interpretKeyEvents:sender];
}


/*******************************/
- (void)drawFromBackground:(NSView *)inView	
{
//	NSRect bounds = [self frame];
//	NSString *aString = [self string];
//	[aString drawInRect:bounds withAttributes:NULL];
}
/*******************************/
- (void)prepareForPrinting
{
//    NSRect frame = [self frame];
    [self sizeToFit];
//    [self setFrame:frame];
}
/*******************************/
- (void)sizeToFit
{
//    NSRect bRect;
//    float width;
    [super sizeToFit];
//    bRect = [self frame];
//    width = bRect.size.width + ([[self font] pointSize] * 2);
//    [self setFrameSize:NSMakeSize(width, bRect.size.height)];  // NSTextView
}
/*******************************/
- (BOOL)resignFirstResponder
{    
    BOOL result;
    [self setSelectedRange:(NSRange){0,0}];
    result = [super resignFirstResponder];
	[self setDrawsBackground:NO];
    [[self superview] setNeedsDisplayInRect:[self frame]];
    return result;
}
/*******************************/
- (BOOL)becomeFirstResponder;
{
    BOOL result;
	if ([self superview]) [((PageView *)[self superview]) checkRulerGuides];
	result = [super becomeFirstResponder];
    [self setDrawsBackground:YES];
    if ([self superview]) [[self superview] setNeedsDisplayInRect:[self frame]];
    return result;
}
/*********************************************************************/
- (void)makeSelectable:(BOOL)yesOrNo
{
	[self setEditable:yesOrNo];   // this makes it moveable - but the cursor sel cursor appears...
	[self setSelectable:yesOrNo];  // this stops it from being available...
}
/*******************************/
- (void)mouseDown:(NSEvent *)event
{
	if ([self isSelectable]) [super mouseDown:event];
	else if ([self superview]) [[self superview] mouseDown:event];
}
/*******************************/
- (void)dealloc
{
}
/*******************************/

@end
