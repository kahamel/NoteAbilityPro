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

#import "StaffView2.h"
#import "NWAll.h"

extern NSColor *soundColor;

#define START_Y 18.0
#define STAFF_HEIGHT 32.0
#define HALF_STAFF_HEIGHT 16.0

#define PERC_START 35
#define PERC_END 87

static int prevPatch = 71;
static NSString *percNames[53] = {
@"Acoustic Bass Drum",
@"Bass Drum 1",
@"Side Stick",
@"Acoustic Snare",
@"Hand Clap",
@"Electric Snare",
@"Lo Floor Tom",
@"Closed Hi Hat",
@"Hi Floor Tom",
@"Pedal Hi Hat",
@"Lo Tom Tom",
@"Open Hi Hat",
@"Low -Mid Tom Tom",
@"Hi Mid Tom Tom",
@"Crash Cymbal 1",
@"Hi Tom Tom",
@"Ride Cymbal 1",
@"Chinese Cymbal",
@"Ride Bell",
@"Tambourine",
@"Splash Cymbal",
@"Cowbell",
@"Crash Cymbal 2",
@"Vibraslap",
@"Cymbal 2",
@"Hi Bongo",
@"Low Bongo",
@"Mute Hi Conga",
@"Open Hi Conga",
@"Low Conga",
@"Hi Timbale",
@"Lo Timbale",
@"High Agogo",
@"Low Agogo",
@"Cabasa",
@"Maracas",
@"Short Whistle",
@"Long Whistle",
@"Short Guiro",
@"Long Guiro",
@"Claves",
@"Hi Wood Block",
@"Low Wood Block",
@"Mute Cuica",
@"Open Cuica",
@"Mute Triangle",
@"Open Triangle",
@"Shaker",
@"Sleigh Bells",
@"Bell Tree",
@"Wood Block",
@"Tom tom damped",
@"Tom tom open"
};

@implementation StaffView2

/*************************/
- (void)drawRect:(NSRect)rects
{
    register int i;
    float startX, midY, midX, endX, startY, yPos;
    float height = STAFF_HEIGHT;
//    float width = 3.0;
    int sl[7] = {0,0,0,0,0,0,0};
    int bl[3] = {0,0,0};
    NSBezierPath *path;
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRect([self bounds]);
    path = [NSBezierPath bezierPath];
    midY = (float)(int)NSMidY([self bounds]);
    midX = NSMidX([self bounds]);
    startX = NSMinX([self bounds]) + 10.0;
    endX = NSMaxX([self bounds]) - 30.0;
    switch (staffType) {
        case 0: sl[0]=1; sl[1]=2; sl[2]=3; sl[3]=4; sl[4]=5; sl[5]=6; bl[0]=1; bl[1]=6;break; // 6 line
        case 1: sl[0]=1; sl[1]=2; sl[2]=3; sl[3]=4; sl[4]=5; bl[0]=1; bl[1]=5;break; // 5 line
        case 2: sl[0]=1; sl[1]=2; sl[2]=3; sl[3]=4; bl[0]=1; bl[1]=4;break; // 4 line
        case 3: sl[0]=2; sl[1]=3; sl[2]=4; bl[0]=1; bl[1]=5; break; // 3 line
        case 4: sl[0]=2; sl[1]=3; bl[0]=1; bl[1]=4; break; // 2 line
        case 5: sl[0]=3; bl[0]=2; bl[1]=4;break; // 1 line
        case 6: break; // 0 line
        case 7: sl[0]=1; sl[1]=6; bl[0]=1; bl[1]=6;break;// 1-6
        case 8: sl[0]=1; sl[1]=5; bl[0]=1; bl[1]=5;break;// 1-5
        case 9: sl[0]=1; sl[1]=4; bl[0]=1; bl[1]=4;break;// 1-4
        case 10: sl[0]=2; sl[1]=4; bl[0]=1; bl[1]=5;break;// 2-4
        case 11: sl[0]=1; sl[1]=3; sl[2]=5; bl[0]=1; bl[1]=5; break;// 1-3-5 line
        case 12: sl[0]=1; sl[1]=2; sl[2]=5; bl[0]=1; bl[1]=5; break;// 1-2-5 line
        case 13: sl[0]=1; sl[1]=4; sl[2]=5; bl[0]=1; bl[1]=5; break;// 1-4-5 line
        case 14: sl[0]=1; sl[1]=2; sl[2]=3; sl[3]=5; bl[0]=1; bl[1]=5; break;// 1-2-3-5 line
        case 15: sl[0]=1; sl[1]=2; sl[2]=4; sl[3]=5; bl[0]=1; bl[1]=5; break;// 1-2-4-5 line
        case 16: sl[0]=1; sl[1]=3; sl[2]=4; sl[3]=5; bl[0]=1; bl[1]=5; break;// 1-3-4-5 line
        case 17: sl[0]=1; sl[1]=3; sl[2]=5; sl[3]=7; bl[0]=1; bl[1]=7; break;// 1-3-5-7 line
		case 18: sl[0]=1; sl[1]=7; bl[0]=1; bl[1]=7; break; // sound staff..
		case 19: break;
		case 20: break;
        default: sl[0]=1; sl[1]=2; sl[2]=3; sl[3]=4; sl[4]=5; bl[0]=1; bl[1]=5; break; // 5 line
    }
	startY =  START_Y;
	if (staffType == 18) {
		[soundColor set];
		NSRectFill(NSMakeRect(startX, startY, endX-startX, height * 6));
		[[NSColor blackColor] set];
	}
    i = 0;
    while (i < 6 && sl[i] != 0) {
        yPos = startY + (height * sl[i]-1);
        [path moveToPoint:NSMakePoint(startX, yPos)];
        [path lineToPoint:NSMakePoint(endX, yPos)];
        i++;                 
    }
    if (bl[0] && bl[1]) {
        [path moveToPoint:NSMakePoint(startX, startY + height * bl[0]-1)];
        [path lineToPoint:NSMakePoint(startX, startY + height * bl[1]-1)];
    }   
    [path setLineWidth:1.0];
    [path stroke];
	if (staffType == 18) {
		[soundColor set];
		NSRectFill(NSMakeRect(startX, startY, endX-startX, height * 4));
		[[NSColor blackColor] set];
	}
	
//    CGContextSetShouldAntialias(ctx, 1);
    [self drawLedgers];
    [self drawPitches];
    [self drawNoteHead];
}
/***************************/
- (void)changePitch:sender
{
    prevPatch = 0;
    int tag = (int)[sender selectedTag];
    prevPatch = [[percussionData cellAtRow:tag column:0] intValue];
    [percSlider setIntValue:prevPatch];
    if (prevPatch >= PERC_START && prevPatch <= PERC_END)
        [patchDisplay setStringValue:percNames[prevPatch-PERC_START]];
    else [patchDisplay setStringValue:@"undefined..."];
    [self display];
}
/***************************/
- (void)drawNoteHead
{
    int level = (int)[checkMatrix selectedTag];
    float yPos = ((12 - level) * HALF_STAFF_HEIGHT) + START_Y;
    [[NSColor blueColor] set];
    [DRAWER setMusicFont:128.0];
    [DRAWER placeMusicCharCodeAt:CG_QUARTERHEAD : 1 : 20.0 : yPos : 128.0];
}
/***************************/
-(void)drawPitches
{
    float xPos = NSMaxX([self bounds]) - 20.0;
    float yPos = START_Y- 6.0;
    id font = [NSFont fontWithName:@"Lucida Grande" size:12.0];
    [DRAWER placeCharAt:"60" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"62" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"64" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"65" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"67" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"69" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"71" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"72" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"74" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"76" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"77" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"79" : xPos : yPos : font];
    yPos += HALF_STAFF_HEIGHT;
    [DRAWER placeCharAt:"81" : xPos : yPos : font];
}
/***************************/
- (void)drawLedgers
{
    int i;
    float xPos = NSMaxX([self bounds]) - 30.0;
    float yPos = START_Y - STAFF_HEIGHT - 1.0;
    NSBezierPath *path= [NSBezierPath bezierPath];
    [[NSColor redColor] set];
    for (i = 0; i < 8; i++) {
        [path moveToPoint:NSMakePoint(xPos, yPos)];
        [path lineToPoint:NSMakePoint(xPos + 10.0, yPos)];
        yPos += STAFF_HEIGHT;
    }
    [path setLineWidth:1.0];
    [path stroke];
}
/***************************/
- (void)passPatch:sender
{
    
    NSInteger tag = [checkMatrix selectedTag];
    int value = [sender intValue];
    int bank = (int)[bankMatrix selectedTag];
    int onChannel = [channelOutlet intValue];
	NSInteger device = [deviceOutlet indexOfSelectedItem];
	if (device >= QT_OUT) device += 1;
    if ([sender isKindOfClass:[NSMatrix class]]) {
        tag = [sender selectedTag];
        [checkMatrix selectCellAtRow:tag column:0];
        [self display];
    }
    if (value != prevPatch) {
        [[percussionData cellAtRow:tag column:0] setIntValue:value];
        if (value >= PERC_START && value <= PERC_END)
            [patchDisplay setStringValue:percNames[value-PERC_START]];
        else [patchDisplay setStringValue:@"undefined..."];
        [[CONTROLLER player] playPercussionAt:value :bank :onChannel onDevice:(int)device];
        prevPatch = value;
    }
}
/***************************/
/***************************/
- (IBAction)passNumber:sender
{
    
    NSInteger tag = [(NSButton *)sender tag];
    int value = [sender intValue];
    NSInteger bank = [bankMatrix selectedTag];
    int onChannel = [channelOutlet intValue];
    NSInteger device = [deviceOutlet indexOfSelectedItem];
    if (device >= QT_OUT) device += 1;
    if ([sender isKindOfClass:[NSMatrix class]]) {
        tag = [sender selectedTag];
        [checkMatrix selectCellAtRow:tag column:0];
        [self display];
    }
    if (value != prevPatch) {
        [[percussionData cellAtRow:tag column:0] setIntValue:value];
        if (value >= PERC_START && value <= PERC_END)
            [patchDisplay setStringValue:percNames[value-PERC_START]];
        else [patchDisplay setStringValue:@"undefined..."];
        [[CONTROLLER player] playPercussionAt:value :(int)bank :onChannel onDevice:(int)device];
        prevPatch = value;
    }
}
/***************************/

@end
