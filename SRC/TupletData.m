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
CONTENTS OF FILE:	implementation of ClefType (subClass of Object)
*************/
/*********************************************************************/
#import "TupletData.h"
#import "RoutineCodes.h"
/******************************/

@implementation TupletData

/******************************/
- (id)init
{
    self = [super init];
    if (self) {
        tupletValue = 1;
        inTimeOf = 1;
        hasBracket = SHOW_NETURAL;
        hasRatio = SHOW_NETURAL;
        aboveOrBelow = BRACKET_IS_NEUTRAL;
        dy1 = 0.0;
        dy2 = 0.0;
    }
    return self;
}
/******************************/
- (id)initWithData:(int)tv :(int)inTime :(BOOL)hasB :(BOOL)hasR :(int)pos :(float)y1 :(float)y2
{
	self = [super init];
	if (self) [self setValues:tv :inTime :hasB :hasR :pos :y1 :y2];
	return self;
}
/******************************/
- (void)setValues:(int)tv :(int)inTime :(BOOL)hasB :(BOOL)hasR :(int)pos :(float)y1 :(float)y2
{
	tupletValue = tv;
	inTimeOf = inTime;
	hasBracket = hasB;
	hasRatio = hasR;
	aboveOrBelow = pos;
	dy1 = y1;
	dy2 = y2;	
}
- (int)tupletValue { return tupletValue; }
- (int)inTimeOf { return inTimeOf; }
- (int)aboveOrBelow { return aboveOrBelow; }
- (int)hasBracket { return hasBracket; }
- (int)hasRatio { return hasRatio; }
- (float)dy1 { return dy1; }
- (float)dy2 { return dy2; }

/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC TupletData\n");
#endif	

}
/******************************/



@end
