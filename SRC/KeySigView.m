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
#import "CustomKeySig.h"

#define POINT_SIZE 24.0
#define STEP 3.0
#define SHARP_UP STEP*4
#define SHARP_DOWN STEP*-3
#define FLAT_UP STEP*3
#define FLAT_DOWN STEP*-4
#define ASHARP 3
#define CLEF_OFFSET POINT_SIZE * 1.75
#define SHARP_WIDTH (POINT_SIZE * .3)
#define FLAT_WIDTH (POINT_SIZE * .3)
/*****************************/
@implementation KeySigView
/*****************************/
static float midX,midY;

/*****************************/
- (id)initWithFrame:(NSRect)frame
{
	keySig = 0;
	return [super initWithFrame:frame];
}
/*****************************/
- (void)drawKeySig:(id)sender
{
    keySig = [sender intValue];
    [self display];
	[[[CONTROLLER setupControl] miniPageViewOutlet] display];

}
/*****************************/
- (void)setKeyTo:(int)newKey
{
	keySig = newKey;
}
/*****************************/
- (void)drawRect:(NSRect)rects
{
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRect([self bounds]);
    [DRAWER setMusicFont:POINT_SIZE];
    midX = NSMidX([self bounds]);
    midY = NSMidY([self bounds]);
    [DRAWER PSStaff:midX-(POINT_SIZE*2) : midY-(POINT_SIZE/2) : midX+(POINT_SIZE*2) : POINT_SIZE];
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : midX-CLEF_OFFSET :midY-(POINT_SIZE/2) : POINT_SIZE];
	if (keySig <= MAX_SHARP)
     [DRAWER PSDrawKeySig:keySig : midX-POINT_SIZE : midY :  TREBLECLEF : POINT_SIZE];
	else {
		[self drawCustomKeySig:keySig - MAX_SHARP];
	}
}
/*****************************/
- (void)drawCustomKeySig:(int)whichCustom
{
	CustomAccArray *accArray;
	ScoreView *score = SCORE;
	if (score) {
		if (whichCustom == 1) {
			accArray = [[score customKeySig1] getAccArray];
		}
		else {
			accArray = [[score customKeySig2] getAccArray];
		}
        [DRAWER PSDrawCustomKeySig:midX-POINT_SIZE : midY-(POINT_SIZE*.625) : TREBLECLEF : POINT_SIZE : accArray];
	}	
}
/*****************************/
- (int)keySig
{
	return keySig;
}
/*****************************/
@end
