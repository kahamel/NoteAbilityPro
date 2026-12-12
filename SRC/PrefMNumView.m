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
#import "PrefMNumView.h"

@implementation PrefMNumView

/*************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    return self;


}
/*************************/
- (void)drawMNumber:sender
{
    font = [preferences measureNumberFont];
    style = (int)[[preferences prefMNStyle] selectedTag];
    distance = [[preferences prefMNDist] intValue];
    location = (int)[[preferences prefMNBarline] selectedTag];
    [self calcPosition];
    which = (int)[[preferences prefMNWhich] selectedTag];
    hOffset = [[preferences prefMNHorOff] intValue];
	numberType = (int)[[preferences prefMNType] selectedTag];
    [self display];
}
/******************************/
- (void)calcPosition
{
    id matrix = [preferences prefMNLocation];
    above = NO;
    below = NO;
    if ([(NSButton *)[matrix cellAtRow:MNUM_ABOVE column:0] state]) {
        above = YES;
    }
    if ([(NSButton *)[matrix cellAtRow:MNUM_BELOW column:0] state]) {
        below = YES;
    }
    if ([(NSButton *)[matrix cellAtRow:MNUM_ALL column:0] state]) {
        above = YES;
    }
}
/******************************/
- (IBAction)updateDistance:(id)sender
{
    int value = [sender intValue];
    [[preferences prefMNDist] setIntValue:value];
    [self drawMNumber:self];
}
/******************************/
- (IBAction)updateHorOffset:(id)sender
{
    int value = [sender intValue];
    [[preferences prefMNHorOff] setIntValue:value];
    [self drawMNumber:self];
}
/******************************/
@end
