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
/*********************************/
@implementation SmartSlider
/*********************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];	
    return self;
}
/*********************************/
- (void)initValues
{
    [self setMinValue:1.0];
    [self setMaxValue:1.0];
    [self setIntValue:1];
}
/*********************************/
- (void)setScoreController:(ScoreView *)theController
{
    score = theController;	// this is actually the score now
}
/*********************************/
- (void)setMaxValue:(double)mValue
{
    if (mValue < 1.0) mValue = 1.0;
    [super setMaxValue:mValue];
}
/*********************************/
- (void)mouseDown:(NSEvent *)theEvent
{
    [super mouseDown:theEvent];
    [score jumpToPage:[self intValue]];	// this is now the score
}
/*********************************/
@end
