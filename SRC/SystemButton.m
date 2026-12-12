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


@implementation SystemButton

/*******************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) selected = NO;
    return self;
}
/******************************/
- (id)initFrame:(NSRect)frameRect title:(NSString *)title tag:(int)theTag enabled:(BOOL)yesOrNo
{
    self = [super initWithFrame:frameRect];
    if (self) {
        [self setTitle:title];
        [self setTag:theTag];
        [self setEnabled:yesOrNo];
        selected = NO;
    }
    return self;
}
/*******************************/
- (void)setSystem:(System *)theSystem
{
    system = theSystem;
}
/*******************************/
- (void)setButtonRect
{
    buttonRect = [self frame];
}
/*******************************/
//- (void)display
//{
//}
/*******************************/
- (BOOL)acceptsFirstResponder
{
    return NO;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		float midX = NSMidX(buttonRect);
		float midY = NSMidY(buttonRect);
		[aCoder encodeFloat:midX forKey:@"buttonMidX"];
		[aCoder encodeFloat:midY forKey:@"buttonMidY"];
	}
	else {
	    [aCoder encodeRect:buttonRect];
	}
}
/*******************************/
#define SYSTEM_DEFAULT 6.0
#define SYSTEM_HALF 3.0
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
		float midX = [aDecoder decodeFloatForKey:@"buttonMidX"]; 
		float midY = [aDecoder decodeFloatForKey:@"buttonMidY"]; 
		buttonRect = NSMakeRect(midX - SYSTEM_HALF, midY - SYSTEM_HALF, SYSTEM_DEFAULT, SYSTEM_DEFAULT);		
	}
	else {
		buttonRect = [aDecoder decodeRect];
	}
    system = nil;
    return self;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC SystemButton\n");
#endif	

}
/*******************************/

@end
