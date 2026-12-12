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

#import "ConductorEvent.h"
#import "NWAll.h"
/**************************/
/**************************/
@implementation ConductorEvent
/**************************/

/**************************/
- (id)init
{
    eventCode = NO_EVENT;
    self = [super init];
    return self;    
}
/*******************************/
- (void)setEventInt:(int)eCode :(float)eBeat :(int)eArg
{
    eventCode = eCode;
    eventBeat = eBeat;
    eventArgInt = eArg;
}
/*******************************/
- (void)setEventFloat:(int)eCode :(float)eBeat :(float)eArg
{
    eventCode = eCode;
    eventBeat = eBeat;
    eventArgFloat = eArg;
}
/*******************************/
- (int)eventCode
{
    return eventCode;
}
/*******************************/
- (float)eventBeat
{
    return eventBeat;
}
/*******************************/
/*******************************/
- (int)eventIntArg
{
    return eventArgInt;
}
/*******************************/
- (float)eventFloatArg
{
    return eventArgFloat;
}
/**************************/
- (void)dealloc
{
#ifdef DEBUG_NA
    NSLog(@"DEALLOC ConductorEvent\n");
#endif
    return;
}
/**************************/
@end
