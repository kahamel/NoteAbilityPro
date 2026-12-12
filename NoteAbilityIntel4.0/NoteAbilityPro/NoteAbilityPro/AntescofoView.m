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

#import "AntescofoView.h"
#import "NWAll.h"
#import "NWSimpleNote.h"
#import "AnteScrollingView.h"


@implementation AntescofoView

enum {SINGLE_STAFF, TWO_STAVES};

#define STAFF_MARGIN 12.0
#define STAFF_YPOS 100.0
#define PT_SIZE 24.0
#define STAFF_SPACE (PT_SIZE / 4.0)
#define CLEF_INSET 4.0
#define BL_WIDTH PT_SIZE / 48.0
#define RIGHT_HORIZON 8.0
#define LEFT_HORIZON 100.0
#define HIGH_TOP 1000.0
#define TIME_Y 16.0
#define TEXT_Y 6.0
#define TEXT_OFF 4.0
#define DEFAULT_SCALE 120.0   // THIS IS THE DISTANCE OF A SECOND...
#define TICK (DEFAULT_SCALE / 4)
#define BOTTOM_OFFSET 11.0
#define NOT_STARTED -1000.0
/****************************/
- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
        layout = SINGLE_STAFF;
        scale = DEFAULT_SCALE;
        asKey = C_MAJOR;
        startingTime = NOT_STARTED;
        isRunning = NO;
     }
    return self;
}
/****************************/
- (IBAction)setKeySig:(id)sender
{
    asKey = [sender intValue];
    [self display];
}
/****************************/
- (void)setKeyTo:(int)value;
{
    if (value >= Cb_MAJOR && value <= Cs_MAJOR) {
        asKey = value;
        [keySlider setIntValue:value];
        [self display];
    }
}
/****************************/
- (void)startAnimation
{
    if (isRunning) {}
    else {
        isRunning = YES;
        if (!scroller || ![scroller isValid]) {
            scroller = [NSTimer scheduledTimerWithTimeInterval:0.25 target:self selector:@selector(update:) userInfo:nil repeats:YES] ;
            [animationButton setState:YES];
            [musicView setStartFrame];
            [musicView clearNotes];
            [musicView setIsRunning:YES];
        }
    }
}
/****************************/
- (void)stopAnimation
{
    isRunning = NO;
    if (scroller) {
        [scroller invalidate];
        scroller = nil;
    }
    [musicView setIsRunning:NO];
    [animationButton setState:NO];
    startingTime = NOT_STARTED;
}
/****************************/
- (void)update:(NSTimer *)timer
{
    [musicView doScroll];
//    NSDate *now = [NSDate date];
//    if (lastEventTime) {
//        NSTimeInterval ti = [now timeIntervalSinceDate:lastEventTime];
//        if (ti > 15.0) [self stopAnimation];
        
//    }
}
/****************************/
#define LEFT_START 62.0
- (void)drawRect:(NSRect)dirtyRect
{
    float keySigWidth = fabs(asKey * PT_SIZE *.3);
    NSRect bounds = [self bounds];
    [[NSColor whiteColor] set];
    NSRectFill(bounds);
    [DRAWER setMusicFont:PT_SIZE];
    [[NSColor blackColor] set];
    float leftStaff = LEFT_START - keySigWidth;
    if (layout == SINGLE_STAFF) {
        float yPos1 = [[musicView staff1] y1] + BOTTOM_OFFSET;
        [DRAWER PSStaff:leftStaff : yPos1 : 100.0 : PT_SIZE];
        [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : leftStaff + CLEF_INSET : yPos1 : PT_SIZE];
    }
    else {
        float yPos1 = [[musicView staff1] y1]  + BOTTOM_OFFSET;
        [DRAWER PSStaff:leftStaff : yPos1 : 100.0 : PT_SIZE];
        [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : leftStaff + CLEF_INSET : yPos1 : PT_SIZE];
        float yPos2 = [[musicView staff2] y1]  + BOTTOM_OFFSET;
        [DRAWER PSStaff:leftStaff : yPos2 : 100.0 : PT_SIZE];
        [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : leftStaff + CLEF_INSET : yPos2 : PT_SIZE];
        [DRAWER drawLineWithWidth:leftStaff :  yPos1 + PT_SIZE : leftStaff :  yPos2 : BL_WIDTH];
        [DRAWER PSPianoBrace:leftStaff : yPos1 + PT_SIZE : leftStaff : yPos2 : PT_SIZE];
        
    }
    [self drawKeySig:leftStaff];
    [self drawDividerButton];
}
- (void)drawDividerButton
{
    NSRect bounds = [self bounds];
    float dividerPos = NSMaxY(bounds) - [musicView divider];
    [DRAWER PSFillOval:LEFT_START + 23.0 : dividerPos - 4.0 : 8.0 : 8.0];
    
    
}
/****************************/
#define KEY_START 24.0
- (void)drawKeySig:(float)leftStaff
{
    if (layout == 0) {
        float yPos1 = [[musicView staff1] y1]  + BOTTOM_OFFSET;
        [DRAWER PSDrawKeySig:asKey : leftStaff+KEY_START : yPos1 + (PT_SIZE * .5) :  TREBLECLEF : PT_SIZE];
    }
    else {
        float yPos1 = [[musicView staff1] y1]  + BOTTOM_OFFSET;
        [DRAWER PSDrawKeySig:asKey : leftStaff+KEY_START : yPos1 + (PT_SIZE * .5) :  TREBLECLEF : PT_SIZE];
        float yPos2 = [[musicView staff2] y1]  + BOTTOM_OFFSET;
        [DRAWER PSDrawKeySig:asKey : leftStaff+KEY_START : yPos2 + (PT_SIZE * .5) :  BASSCLEF : PT_SIZE];
    }
}
/****************************/
- (void)drawTime
{
    int counter = 0;
    char string[6] = {0,0,0,0,0,0};
    NSRect bounds = [self bounds];
    [[NSColor redColor] set];
    [DRAWER drawLineWithWidth:LEFT_HORIZON : TIME_Y : NSMaxX(bounds) - RIGHT_HORIZON : TIME_Y : 1.0];
    float xPos = NSMaxX(bounds) - RIGHT_HORIZON;
    [DRAWER drawLineWithWidth:xPos : TIME_Y : 0.0 : 1000.0 : 2.0];
    while (xPos > LEFT_HORIZON) {
        if (counter % 4 == 0) {
             [DRAWER drawLineWithWidth:xPos : TIME_Y : 0.0 : 25.0 : 0.5];
            sprintf((char *)string, "-%d", counter / 4);
              [DRAWER placeCharAt:(char *)string : xPos-TEXT_OFF : TEXT_Y : [NSFont fontWithName:@"Helvetica" size:10.0]];
        }
        else {
            [DRAWER drawLineWithWidth:xPos : TIME_Y : 0.0 : 10.0 : 0.5];
        }
        xPos -= scale / 4.0;
        counter++;
    }
}
/****************************/
- (void)addNoteOnOff:(int)pitch :(int)vel withTime:(float)time
{
    if (!isRunning) {
        [self startAnimation];
    }
    if (pitch > 200) pitch = pitch / 100;
    [musicView addNoteToList:pitch :vel :asKey withTime:time andDuration:0.01];
//    if (lastEventTime) [lastEventTime release];
//    lastEventTime = [[NSDate date] retain];
}

/****************************/
- (void)addNoteToList:(int)pitch :(int)vel
{
    if (!isRunning) {
        [self startAnimation];
    }
    if (pitch > 200) pitch = pitch / 100;
    [musicView addNoteToList:pitch :vel :asKey];
//    if (lastEventTime) [lastEventTime release];
//    lastEventTime = [[NSDate date] retain];
}
/****************************/
- (void)addNoteToList:(int)pitch :(int)vel withTime:(float)time
{
    
    if (!isRunning) {
        [self startAnimation];
    }
    if (pitch > 200) pitch = pitch / 100;
    [musicView addNoteToList:pitch :vel :asKey withTime:time];
//    if (lastEventTime) [lastEventTime release];
//    lastEventTime = [[NSDate date] retain];
}

/****************************/
- (void)addMissedNoteToList:(NSArray *)array
{
    int pitch;
    if (!isRunning) {
        [self startAnimation];
    }
    int event = [[array objectAtIndex:0] intValue];
    for (int i = 1; i < [array count]; ++i) {
        pitch = [[array objectAtIndex:i] intValue];
        if (pitch > 200) pitch = pitch / 100;
        if (i > 1) event = -1;                              // only draw a line to the first event
        [musicView addMissedNoteToList:event :pitch :asKey];
    }
//    if (lastEventTime) [lastEventTime release];
//    lastEventTime = [[NSDate date] retain];
}
/****************************/
- (void)addMissedNoteToListWithTime:(NSArray *)array
{
    int pitch;
    float time = [[array objectAtIndex:0] floatValue];
    if (!isRunning) {
        [self startAnimation];
    }
     int event = [[array objectAtIndex:1] intValue];
    for (int i = 2; i < [array count]; ++i) {
        pitch = [[array objectAtIndex:i] intValue];
        if (pitch > 200) pitch = pitch / 100;
        if (i > 2) event = -1;                              // only draw a line to the first event
        [musicView addMissedNoteToList:event :pitch :asKey withTime:time];
    }
//    if (lastEventTime) [lastEventTime release];
//    lastEventTime = [[NSDate date] retain];
}
/****************************/
- (void)addActionToList:(NSMutableArray *)dataList
{
    if (!isRunning) {
        [self startAnimation];
    }
    if ([dataList count] != 5) return;
    float time = [[dataList objectAtIndex:2] floatValue];
    if (startingTime == NOT_STARTED) startingTime = time;  // use this as the starting time...

    if ([[dataList objectAtIndex:4] length] > 1)
        [musicView addGroupToList:[dataList objectAtIndex:0] :[dataList objectAtIndex:1] :[dataList objectAtIndex:4] withTime:time - startingTime];

}
/****************************/
- (void)addActionDirectToList:(NSMutableArray *)dataList
{
    if (!isRunning) {
        [self startAnimation];
    }
    if ([dataList count] != 4) return;
    float time = [[dataList objectAtIndex:2] floatValue];
    if (startingTime == NOT_STARTED) startingTime = time;  // use this as the starting time...
    
    if ([[dataList objectAtIndex:3] length] > 1)
        [musicView addGroupToList:[dataList objectAtIndex:0] :[dataList objectAtIndex:1] :[dataList objectAtIndex:3] withTime:time - startingTime];
}
/****************************/
- (void)addEventToList:(NSMutableArray *)dataList
{
    if (!isRunning) {
        [self startAnimation];
    }
    if ([dataList count] == 6) {
        float time = [[dataList objectAtIndex:2] floatValue];
        if (startingTime == NOT_STARTED) startingTime = time;  // use this as the starting time...
        int pitch = [[dataList objectAtIndex:4] intValue];
        int vel = [[dataList objectAtIndex:5] intValue];
        if (vel) {
           [musicView addNoteToList:pitch :vel :asKey withTime:time - startingTime];
        }
        else [musicView addNoteOff:pitch];
    }
}
/****************************/
- (void)addNoteOff:(int)pitch :(int)vel
{
    [musicView addNoteOff:pitch];
}
/****************************/
- (void)addNoteOff:(int)pitch :(int)vel withTime:(float)time
{
    [musicView addNoteOff:pitch withTime:time];
}

/****************************/
- (void)endBang
{
    if (isRunning) {
        [NSTimer scheduledTimerWithTimeInterval:2.0 target:self selector:@selector(stopAnimation) userInfo:nil repeats:NO];
        [musicView closeNoteOffs];
    }
}
/****************************/
- (int)asKey { return asKey; }
/****************************/
- (void)addLabelToList:(NSString *)s
{
    if (!isRunning) {
        [self startAnimation];
    }
    [musicView addLabelToList:s];
 }
/****************************/
- (void)addLabelToList:(NSString *)s withTime:(float)time
{
    [musicView addLabelToList:s withTime:time];
}
/****************************/
- (void)addGFWDToList:(NSString *)s withTime:(float)time
{
    [musicView addGFWDToList:s withTime:time];
}
/****************************/
- (void) addGroupToList:(NSString *)name :(NSString *)fName :(NSString *)data withTime:(float)time
{
    [musicView addGroupToList:name :fName :data withTime:time];
}

/****************************/
- (IBAction)changeLayout:(id)sender
{
    NSInteger value = [sender selectedTag];
    if (value != layout) {
        layout = (int)value;
        [musicView setLayout:layout];
    
    }
    [self display];
}
/****************************/
- (IBAction)changeScale:(id)sender
{
    NSInteger tag = [(NSButton *)sender tag];
    if (tag == 1 && scale < 2000.0) {
        scale = (float)iRound(scale * 1.5);
        [musicView setScale:scale];
    }
    else if (tag == -1 && scale > 4.0){
        scale = (float)iRound(scale / 1.5);
        [musicView setScale:scale];
    }
    [self display];
    [musicView display];
}
/****************************/
- (IBAction)increaseStaves:(id)sender
{
    [musicView increaseGFWDStaves:4];
}
/****************************/
- (IBAction)stopScroll:(id)sender
{
	if (isRunning) {
        [self stopAnimation];
	}
	else [sender setState:NO];
}
/****************************/
- (void)dealloc
{
    if (scroller) {
        [scroller invalidate];
        scroller = nil;
    }
}
/****************************/
- (IBAction)nextLabel:(id)sender
{
    [[CONTROLLER player] sendImmediateMessage:@"as nextlabel" :SCORE];
}
/****************************/
- (IBAction)prevLabel:(id)sender
{
    [[CONTROLLER player] sendImmediateMessage:@"as previouslabel" :SCORE];
  
}
/****************************/
- (IBAction)nextEvent:(id)sender
{
    [[CONTROLLER player] sendImmediateMessage:@"as nextevent" :SCORE];
    
}
/****************************/
- (IBAction)prevEvent:(id)sender
{
    [[CONTROLLER player] sendImmediateMessage:@"as previousevent" :SCORE];
}
/****************************/
- (IBAction)suiviOnOff:(id)sender
{
    if ([(NSButton *)sender state])
        [[CONTROLLER player] sendImmediateMessage:@"as suivi 1" :SCORE];
    else 
        [[CONTROLLER player] sendImmediateMessage:@"as suivi 0" :SCORE];
    
}
/****************************/
- (IBAction)naProLink:(id)sender
{
    if ([(NSButton *)sender state])
        [[CONTROLLER player] sendImmediateMessage:@"naProLink 1" :SCORE];
    else
        [[CONTROLLER player] sendImmediateMessage:@"naProLink 0" :SCORE];
}
/****************************/
- (void)startMonitor
{
    [self startAnimation];
}
/****************************/
- (IBAction)restoreTempo:(id)sender
{
    [[CONTROLLER player] restoreTempo];
}
/****************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent { return YES; }

/****************************/
- (void)mouseDown:(NSEvent *)theEvent
{
    BOOL waiting = YES;
    NSPoint newPos, prevPos;
    NSRect bounds = [self bounds];
    float dividerPos = NSMaxY(bounds) - [musicView divider];
    NSRect check = NSMakeRect(LEFT_START + 23.0, dividerPos - 4.0, 8.0, 8.0);
    int checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp | NSEventMaskLeftMouseDown);
    [super mouseDown:theEvent];
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    float min = 80.0;
    float max = NSMaxY(bounds) - 40.0;
    if (NSPointInRect(currentPos, check)) {
        while (waiting) {
            theEvent = [[self window] nextEventMatchingMask:checkMask];
            newPos = [theEvent locationInWindow];
            newPos = [self convertPoint:newPos fromView:nil];
            if (newPos.y != prevPos.y) {
                dividerPos = NSMaxY(bounds) - newPos.y;
                if (dividerPos > min && dividerPos < max) {
                    [musicView setDivider:dividerPos];
                    [self display];
                }
            }
            prevPos = newPos;
            waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
        }
    }
}
/****************************/
- (IBAction)showDrawer:(id)sender
{
/*    if ([dataDrawer state] == NSDrawerOpenState) {
        [dataDrawer close];
    }
    else {
      [dataDrawer openOnEdge:NSMinXEdge];
    }
 */
}
/****************************/
@end
