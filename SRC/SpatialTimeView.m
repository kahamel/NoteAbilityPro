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
#import "SpatialTimeView.h"
#import "buttonDefs.h"

@implementation SpatialTimeView
/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    return self;


}


/*********************************************************************/
#define STAFF_PTSIZE 24.0
#define STAFF_YPOS 24.0
#define STAFF_TOP_Y 48.0
#define STAFF_MID_Y 36.0
#define STAFF_XPOS 10.0
#define BARLINE_POS 160.0
#define BL_WIDTH (STAFF_PTSIZE / 48)
#define SPACE_SIZE 6.0
#define HOR_SIZE 3.0
#define B_ABOVE_STAFF 16.0
#define STEMWIDTH2 (.02  * STAFF_PTSIZE)
#define NOTEHALFWIDTH2 (.15 * STAFF_PTSIZE)
#define NACC_OFF2 (STAFF_PTSIZE / 16.0)


- (void)drawRect:(NSRect)rects
{
    float tsX, tsY;
	float endPos = NSMaxX([self bounds]) - STAFF_XPOS;
	float bPos = BARLINE_POS + ([barlineOutlet intValue] * HOR_SIZE);
	NSRect bRect  = NSMakeRect(BARLINE_POS - (SB_WIDTH / 2), STAFF_TOP_Y + (B_ABOVE_STAFF - SB_HEIGHT / 2), SB_WIDTH, BB_HEIGHT);
	NSRect sRect = NSMakeRect( BARLINE_POS - (SB_WIDTH / 2), STAFF_TOP_Y + (B_ABOVE_STAFF - SB_HEIGHT / 2), SB_WIDTH, SB_HEIGHT);
	float accPos = BARLINE_POS - NOTEHALFWIDTH2 - (6.0 + NACC_OFF2);
	tsX = BARLINE_POS + ([offsetXOutlet intValue] * HOR_SIZE);
	tsY = STAFF_MID_Y + ([offsetYOutlet intValue] * SPACE_SIZE);
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
	[[NSColor lightGrayColor] set];
	[DRAWER drawLineWithWidth:BARLINE_POS : 0.0 : BARLINE_POS : NSMaxY([self bounds]) : 1.0];
	
    [DRAWER PSBarlineButton:NSMidX(bRect) : NSMidY(bRect) : NO];
    [DRAWER PSSpineButton:NSMidX(sRect) : NSMidY(sRect) : NO];
    [[NSColor blackColor] set];
	
	[DRAWER PSStaff:STAFF_XPOS : STAFF_YPOS : endPos : STAFF_PTSIZE];
	[DRAWER drawLineWithWidth:bPos : STAFF_YPOS : bPos : STAFF_TOP_Y : BL_WIDTH];
	[DRAWER setMusicFont:24.0];
    [DRAWER placeMusicCharCodeAt:CG_QUARTERHEAD : 1 : BARLINE_POS - NOTEHALFWIDTH2 : STAFF_TOP_Y - SPACE_SIZE : STAFF_PTSIZE];
	[DRAWER drawRLineWithWidth:BARLINE_POS - NOTEHALFWIDTH2 : STAFF_TOP_Y - SPACE_SIZE : 0.0 : -STAFF_PTSIZE : STEMWIDTH2];
    [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : accPos : STAFF_TOP_Y - SPACE_SIZE : STAFF_PTSIZE];
    [DRAWER PSDrawTS:tsX : tsY : 4 : 4 : [fontSizeOutlet floatValue] : [DRAWER musicFont]];
}
/*********************************************************************/
- (void)updateFontSize:(id)sender
{
	[fontSizeOutlet setIntValue:[sender intValue]];
	[self display];
}
/*********************************************************************/
- (void)updateOffsetX:(id)sender
{
	[offsetXOutlet setIntValue:[sender intValue]];
	[self display];

}
/*********************************************************************/
- (void)updateOffsetY:(id)sender
{
	[offsetYOutlet setIntValue:[sender intValue]];
	[self display];

}
/*********************************************************************/
- (void)updateBarlineOffset:(id)sender
{
	[barlineOutlet setIntValue:[sender intValue]];
	[self display];

}
/*********************************************************************/
#define MIDLINE_STEPS 4
- (float)fontSize  { return [fontSizeOutlet floatValue]; }
- (int)stepsAbove { return MIDLINE_STEPS + ([offsetYOutlet intValue] * 2); }
- (float)tsXOffset { return [offsetXOutlet floatValue] * HOR_SIZE; }
- (float)barlineXOffset { return [barlineOutlet floatValue] * HOR_SIZE; }

@end
