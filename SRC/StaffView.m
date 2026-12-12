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
#import "CustomStaff.h"

@implementation StaffView

extern NSColor *soundColor;
/*************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) staffType = 1;
    return self;
}
/*************************/
- (IBAction)setStaff:(id)sender
{
    staffType = [sender intValue];
    [self display];
}

/*************************/
- (void)drawRect:(NSRect)rects
{
    register int i;
	BOOL isOn;
    NSRect drawRect;
	CustomStaff *cStaff = nil;
	CustomLines *lineArray;
	int customCounter = 0;
    float startX, midY, midX, endX, startY, yPos;
    float height = 6.0;
	float halfHeight = 3.0;
    int sl[20] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
    int bl[3] = {0,0,0};
    NSBezierPath *path;
	ScoreView *score = SCORE;
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRect([self bounds]);
    path = [NSBezierPath bezierPath];
    midY = (float)(int)NSMidY([self bounds]);
    midX = NSMidX([self bounds]);
    startX = NSMinX([self bounds]) + 10.0;
    endX = NSMaxX([self bounds]) - 10.0;
    switch (staffType) {
        case 0: sl[0]=6; sl[1]=8; sl[2]=10; sl[3]=12; sl[4]=14; sl[5]=16; 	bl[0]=6; bl[1]=16;break; // 6 line
        case 1: sl[0]=6; sl[1]=8; sl[2]=10; sl[3]=12; sl[4]=14; 	bl[0]=6; bl[1]=14;break; // 5 line
        case 2: sl[0]=6; sl[1]=8; sl[2]=10; sl[3]=12; 	bl[0]=6; bl[1]=12;break; // 4 line
        case 3: sl[0]=8; sl[1]=10; sl[2]=12;	 bl[0]=6; bl[1]=14; break; // 3 line
        case 4: sl[0]=8; sl[1]=10; 	bl[0]=6; bl[1]=12; break; // 2 line
        case 5: sl[0]=10; 	bl[0]=8; bl[1]=12;break; // 1 line
        case 6: break; // 0 line
        case 7: sl[0]=6; sl[1]=16; bl[0]=6; bl[1]=16;break;// 1-6
        case 8: sl[0]=6; sl[1]=14; bl[0]=6; bl[1]=14;break;// 1-5
        case 9: sl[0]=6; sl[1]=12; bl[0]=6; bl[1]=13;break;// 1-4
        case 10: sl[0]=8; sl[1]=12; bl[0]=6; bl[1]=14;break;// 2-4
        case 11: sl[0]=6; sl[1]=10; sl[2]=14; bl[0]=6; bl[1]=14; break;// 1-3-5 line
        case 12: sl[0]=6; sl[1]=8; sl[2]=14; bl[0]=6; bl[1]=14; break;// 1-2-5 line
        case 13: sl[0]=6; sl[1]=12; sl[2]=14; bl[0]=6; bl[1]=14; break;// 1-4-5 line
        case 14: sl[0]=6; sl[1]=8; sl[2]=10; sl[3]=14; bl[0]=6; bl[1]=14; break;// 1-2-3-5 line
        case 15: sl[0]=6; sl[1]=8; sl[2]=12; sl[3]=14; bl[0]=6; bl[1]=14; break;// 1-2-4-5 line
        case 16: sl[0]=6; sl[1]=10; sl[2]=12; sl[3]=14; bl[0]=6; bl[1]=14; break;// 1-3-4-5 line
        case 17: sl[0]=6; sl[1]=10; sl[2]=14; sl[3]=18; bl[0]=6; bl[1]=18; break;// 1-3-5-7 line
	
		case 18: sl[0]=6; sl[1]=18; bl[0]=6; bl[1]=18; break; // sound staff..
		case 19: 
			if (score) {
				cStaff = [score customStaff1];
				if (cStaff) {
					lineArray = [cStaff getLineArray];			
					for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
						isOn = (*lineArray)[i];
						if (isOn) { 
							if (bl[0] == 0) bl[0] = i+1;
							else bl[1] = i+1;
							sl[customCounter++] =  i+1;
						}
					}
				}
			}
			break;
		case 20: 			
			if (score) {
				cStaff = [score customStaff2];
				if (cStaff) {
					lineArray = [cStaff getLineArray];			
					for (i = 0; i< NUM_CUSTOM_STAFF_LINES; ++i) {
						isOn = (*lineArray)[i];
						if (isOn) { 
							if (bl[0] == 0) bl[0] = i+1;
							else bl[1] = i+1;
							sl[customCounter++] =  i+1;
						}
					}
				}
			}
			break;
		case 21: 			
			if (score) {
				cStaff = [score customStaff3];
				if (cStaff) {
					lineArray = [cStaff getLineArray];			
					for (i = 0; i< NUM_CUSTOM_STAFF_LINES; ++i) {
						isOn = (*lineArray)[i];
						if (isOn) { 
							if (bl[0] == 0) bl[0] = i+1;
							else bl[1] = i+1;
							sl[customCounter++] =  i+1;
						}
					}
				}
			}
			break;
		case 22: 			
			if (score) {
				cStaff = [score customStaff4];
				if (cStaff) {
					lineArray = [cStaff getLineArray];			
					for (i = 0; i< NUM_CUSTOM_STAFF_LINES; ++i) {
						isOn = (*lineArray)[i];
						if (isOn) { 
							if (bl[0] == 0) bl[0] = i+1;
							else bl[1] = i+1;
							sl[customCounter++] =  i+1;
						}
					}
				}
			}
			break;
        case 23:
        	drawRect = NSMakeRect(startX, midY - height * 2.0, endX - startX, height * 4.0);
        	[[NSColor colorWithCalibratedRed:.9 green:.9 blue:1.0 alpha:1.0] set];
			NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
            [DRAWER placeColouredCharAt:"JIANPU" :startX :midY-height*.75 :[NSFont fontWithName:@"Helvetica" size:10.0] :[NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:1.0]];
			[[NSColor blackColor] set];
			bl[0]=6; bl[1]=14;
			break;
        case 24:
            drawRect = NSMakeRect(startX, midY - height * 2.0, endX - startX, height * 4.0);
            [[NSColor colorWithCalibratedRed:1.0 green:.9 blue:.9 alpha:1.0] set];
            NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
            [DRAWER placeColouredCharAt:"SCRIPT" :startX :midY-height*.75 :[NSFont fontWithName:@"Helvetica" size:10.0] :[NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:1.0]];
            [[NSColor blackColor] set];
            bl[0]=10; bl[1]=10;
            break;
			
        default: sl[0]=6; sl[1]=8; sl[2]=10; sl[3]=12; sl[4]=14; 	bl[0]=6; bl[1]=14; break; 
    }
	startY =  (float)(int)(midY - (5 * height));  // - 1.5
	if (staffType == 18) {
		[soundColor set];
		NSRectFillUsingOperation(NSMakeRect(startX, startY + (halfHeight * 5.5), endX-startX, halfHeight * 12.0), NSCompositingOperationSourceOver);
		[[NSColor blackColor] set];
	}
	if (staffType == 19 || staffType == 20 || staffType == 21 || staffType == 22) {
		[[cStaff backgroundColor] set];
		NSRectFillUsingOperation(NSMakeRect(startX, startY + (halfHeight * bl[0]-1), endX-startX, halfHeight * (bl[1] - bl[0])), NSCompositingOperationSourceOver);
		[[cStaff lineColor] set];
	}
	CGContextSetShouldAntialias(ctx, 0);
    i = 0;
    while (i < 20 && sl[i] != 0) {
        yPos = startY + (halfHeight * sl[i]-1);
        [path moveToPoint:NSMakePoint(startX, yPos)];
        [path lineToPoint:NSMakePoint(endX, yPos)];
        i++;                 
    }
    if (bl[0] && bl[1]) {
        [path moveToPoint:NSMakePoint(midX, startY + halfHeight * bl[0]-1)];
        [path lineToPoint:NSMakePoint(midX, startY + halfHeight * bl[1]-1)];
    }   
    [path setLineWidth:0.1];
    [path stroke];
    CGContextSetShouldAntialias(ctx, 1);
}
/*************************/
- (int)staffType
{
    return staffType;
}
/*************************/
@end
