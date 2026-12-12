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
CONTENTS OF FILE:	implementation of SlurData (subClass of Object)
*************/
/*********************************************************************/
#import "SlurData.h"
#import "RoutineCodes.h"
/******************************/

@implementation SlurData

/******************************/
- (id)init
{
    self = [super init];
    if (self) {
        aboveOrBelow = SLUR_UNDEFINED;
        x1Offset = y1Offset = x2Offset = y2Offset = 0.0;
    }
    return self;
}
/******************************/
- (id)initWithData:(int)place :(float)x1 :(float)y1 :(float)x2 :(float)y2 
{
	self = [super init];
    if (self) {
        [self setValues:place :x1 :y1 :x2 :y2];
    }
	return self;
}
/******************************/
- (void)setValues:(int)place :(float)x1 :(float)y1 :(float)x2 :(float)y2
{
	aboveOrBelow = place;
	x1Offset = x1;
	y1Offset = y1;
	x2Offset = x2;
	y2Offset = y2;
}
- (int)aboveOrBelow { return aboveOrBelow; }
- (float)x1Offset { return x1Offset; }
- (float)y1Offset { return y1Offset; }
- (float)x2Offset { return x2Offset; }
- (float)y2Offset { return y2Offset; }

/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC SlurData\n");
#endif	

}
/******************************/



@end
