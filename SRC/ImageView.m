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
CONTENTS OF FILE:	implementation of ImageView2 (subClass of ImageView : View)
*************/
/*********************************************************************/
#import "NWAll.h"

/*********************************************************************/
@implementation ImageView
/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) pSize = 24;
    return self;
}
/*********************************************************************/
- (int)pSize
{
    return pSize;
}
/*********************************************************************/
- (void)setPtSize:(int)newSize
{
    pSize = newSize;
}
/*********************************************************************/
- (void)drawImage:(id)sender
{
    pSize = [sender intValue];
    [pointSizeOutlet setIntValue:pSize];
    [pointSizeScrollOutlet setIntValue:pSize];
    [self display];
    [miniPageOutlet fitOnPage:self];
    [controllerOutlet updateView:self];
}
/*********************************************************************/
- (void)drawRect:(NSRect)rects
{
    float midX,midY;
    [DRAWER setMusicFont:pSize];
    int wFont = [DRAWER musicFont];
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
    midX = NSMidX([self bounds]);
    midY = NSMidY([self bounds]);
    if (wFont == ENGRAVER_FONT)
        [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTESTEM : 2 : midX : midY-(pSize/3) : pSize];
    else [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTE :1 : midX : midY-(pSize/3) : pSize];
        [DRAWER PSStaff:midX-(pSize) : midY-(pSize/3) : midX+(pSize) : pSize];
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : midX-(pSize) :midY-(pSize/3) : pSize];
}
/*********************************************************************/
@end
