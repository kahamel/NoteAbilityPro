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

#import "SlurView.h"
#import "NWAll.h"

@implementation SlurView
/*********************************************************************/
#define X1 10.0
#define X2 70.0
#define X3 120.0
#define Y1 10.0
#define Y2 40.0
#define Y3 25.0
static float slurTArray[7] = {.066, .083, .1, .117, .133, .15, .166};
// this is altered from the original order 1,2,0,3,4,5,6...
/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
	if ((self = [super initWithFrame:frameRect]) != nil) {
		curve = 0.8;
		thickness = 2;
		type = 0;
	}
	return self;
}
/*********************************************************************/
- (void)drawRect:(NSRect)rect
{
	float t = 24.0 * slurTArray[thickness];
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
	if (type) {
        [DRAWER PSSetDotted:24.0];
        [DRAWER PSNewCurve:X1 : Y1 : X2 : Y2 : X3 : Y3 : 1.0 : curve];
        [DRAWER PSSetSolid:24.0];
	}
	else {
        [DRAWER PSNewSlurCurve:X1 : Y1 : X2 : Y2 : X3 : Y3 : 24.0 : t : curve];
	}
}
/*********************************************************************/
- (IBAction)changeCurve:(id)sender
{
	curve = [sender floatValue];
	[self display];
}
/*********************************************************************/
- (IBAction)changeThickness:(id)sender
{
	thickness = [sender intValue];
	[self display];
}
/*********************************************************************/
- (IBAction)changeType:(id)sender
{
	type = (int)[sender selectedTag];
	[self display];
}
/*********************************************************************/
- (float)slurCurve
{
	return curve;
}
/*********************************************************************/
- (int)slurThicknessIndex
{
	if (thickness == 0) return 1;
	else if (thickness == 1) return 2;
	else if (thickness == 2) return 0;
	else return thickness;
}
/*********************************************************************/
- (void)setSlurThickness:(int)tValue
{
	if (tValue == 0) thickness = 2;
	else if (tValue == 1) thickness = 0;
	else if (tValue == 2) thickness = 1;
	else thickness = tValue;
	[thicknessOutlet setIntValue:thickness];
}
/*********************************************************************/
- (void)setSlurCurve:(float)cValue
{
	curve = cValue;
}
/*********************************************************************/
@end
