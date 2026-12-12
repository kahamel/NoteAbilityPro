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
#import "TempoView.h"
#import "TempoData.h"

@implementation TempoView
#define FRAME_WIDTH 2000.0
#define FRAME_HEIGHT 240.0
#define GRID_LEFT 20.0
#define GRID_RIGHT 2000.0
#define GRID_TOP 240.0
#define GRID_BOTTOM 10.0
#define TEXT_OFF 3.0
#define TEXT_SIZE 8.0
#define GRID_DISTANCE_Y 20.0
#define GRID_START GRID_BOTTOM+GRID_DISTANCE_Y
#define NUM_LINES 10
#define GRID_TEMPO 30
#define START_TEXT2 5.0
#define START_TEXT 9.0
/*************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
	if (self) font = [NSFont fontWithName:@"Helvetica" size:TEXT_SIZE];
    return self;
}
/*************************/
- (void)awakeFromNib
{
	[self setFrameSize:NSMakeSize(FRAME_WIDTH, FRAME_HEIGHT)];
}
/*************************/
- (void)setTempoData:(NSMutableArray *)data
{
	tempoData = data;
}
/*************************/
/*************************/
- (void)drawRect:(NSRect)rects
{
    int i;
	float xPos, yPos, tempo, time;
	NSEnumerator *enum1;
	TempoData *tempoElement;
	char string[32];
    NSBezierPath *path, *path2;
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRect([self bounds]);
    [[NSColor blueColor] set];
	path = [NSBezierPath bezierPath];
	[path setLineWidth:0.5];
	[path moveToPoint:NSMakePoint(GRID_LEFT, GRID_TOP)];
	[path lineToPoint:NSMakePoint(GRID_LEFT, GRID_BOTTOM)];
	[path lineToPoint:NSMakePoint(GRID_RIGHT, GRID_BOTTOM)];
    [path stroke];
    [[NSColor grayColor] set];
	for (i = 0; i < NUM_LINES; i++) {
		[path moveToPoint:NSMakePoint(GRID_LEFT, i * GRID_DISTANCE_Y + GRID_START)];
		[path relativeLineToPoint:NSMakePoint(GRID_RIGHT, 0.0)];
		sprintf((char *)string, "%d", i * GRID_TEMPO + GRID_TEMPO);
		if (i * GRID_TEMPO + GRID_TEMPO < 100)
            [DRAWER placeCharAt:(char *)string :START_TEXT :(i * GRID_DISTANCE_Y) + GRID_START - TEXT_OFF :font];
		else 
            [DRAWER placeCharAt:(char *)string :START_TEXT2 :(i * GRID_DISTANCE_Y) + GRID_START - TEXT_OFF :font];

	}
	[path stroke];
	if (tempoData) {
		enum1 = [tempoData objectEnumerator];
		xPos = GRID_LEFT+2.0;
		path2 = [NSBezierPath bezierPath];
		[[NSColor redColor] set];
		[path2 setLineWidth:0.5];
		[path2 moveToPoint:NSMakePoint(xPos, (60.0 * (GRID_DISTANCE_Y/(float)GRID_TEMPO)) + GRID_BOTTOM)];
		while ((tempoElement = [enum1 nextObject])) {
			tempo = [tempoElement tempo];
			time = [tempoElement clockTime];
			xPos = (time * 4.0);
			yPos = (tempo * (GRID_DISTANCE_Y/(float)GRID_TEMPO)) + GRID_BOTTOM;
			[path2 lineToPoint:NSMakePoint(xPos, yPos)];
            [DRAWER PSFillOval:xPos-1.0 :yPos-1.0 :2.0 :2.0];
		}
		[path2 stroke];
	}
}
/*************************/
@end
