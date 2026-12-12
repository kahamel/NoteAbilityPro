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

#import "VelocityData.h"



@implementation VelocityData

@synthesize note, xLoc, tempVel, originalVel, saveVel, measureNum, selected;

/******************************/
- (id)initWithNote:(NWNote *)n :(int)mNum :(float)bPos
{
    self = [super init];
    if (self) {
        note = n;
        tempVel = [note velocity];
        saveVel = originalVel = tempVel;
        measureNum = [note measureNum];
        [self calcXLocFromScore:mNum :bPos];
        selected = YES;
    }
    return self;
}
/******************************/
// the xLoc is basically the deltaBeat position from the firstNote
- (void)calcXLocFromScore:(int)mNum :(float)sBeat
{
    if (note) {
        xLoc = [[CONTROLLER editor] countDurFrom:mNum :sBeat to:note inScore:[note score]];
    }
}
/******************************/
- (void)swapVelocities
{
    saveVel = [note velocity];
    [note setNoteVelocity:tempVel];
}
/******************************/
- (void)unswapVelocities
{
    [note setNoteVelocity:saveVel];
}

/******************************/
- (void)dealloc
{
}
@end
