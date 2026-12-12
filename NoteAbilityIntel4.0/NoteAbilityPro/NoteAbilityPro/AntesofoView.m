//
//  AntesofoView.m
//  NoteAbilityPro
//
//  Created by Keith Hamel on 4/3/13.
//  Copyright (c) 2013 Keith Hamel. All rights reserved.
//

#import "AntesofoView.h"
#import "NWAll.h"

@implementation AntesofoView

enum {SINGLE_STAFF, TWO_STAVES};

#define STAFF_MARGIN 30.0
#define STAFF_YPOS 100.0
#define PT_SIZE 36.0
#define STAFF_SPACE (PT_SIZE / 4.0)
#define CLEF_INSET 4.0
#define BL_WIDTH PT_SIZE / 48.0
#define RIGHT_HORIZON 150.0
#define LEFT_HORIZON 100.0
#define HIGH_TOP 1000.0
#define TIME_Y 20.0
#define TEXT_Y 10.0
#define TEXT_OFF 4.0
#define DEFAULT_SCALE 200.0   // THIS IS THE DISTANCE OF A SECOND...
#define TICK (DEFAULT_SCALE / 4)

/****************************/
- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
        layout = SINGLE_STAFF;
        noteList = [[NSMutableArray alloc] initWithCapacity:8];
    }
    return self;
}
/****************************/
- (void)drawRect:(NSRect)dirtyRect
{
    
    NSRect bounds = [self bounds];
    [[NSColor whiteColor] set];
    NSRectFill(bounds);
    [[NSColor blackColor] set];
    NSFrameRect(bounds);
    [NSApp setMusicFont:PT_SIZE];
    float midY = NSMidY(bounds);
   if (layout == SINGLE_STAFF) {
        PSStaff(STAFF_MARGIN, midY - (PT_SIZE * .5), NSMaxX(bounds)- STAFF_MARGIN, PT_SIZE);
        placeMusicCharAt(CGTrebleClef, 1, STAFF_MARGIN + CLEF_INSET, midY - (PT_SIZE * .5), PT_SIZE);

    }
   else {
       float yPos1 = midY + (STAFF_SPACE * 3.0);
       PSStaff(STAFF_MARGIN, yPos1, NSMaxX(bounds)- STAFF_MARGIN, PT_SIZE);
       placeMusicCharAt(CGTrebleClef, 1, STAFF_MARGIN + CLEF_INSET, yPos1, PT_SIZE);
       float yPos2 = midY - (STAFF_SPACE * 7.0);
       PSStaff(STAFF_MARGIN, yPos2, NSMaxX(bounds)- STAFF_MARGIN, PT_SIZE);
       placeMusicCharAt(CGBassClef, 1, STAFF_MARGIN + CLEF_INSET, yPos2, PT_SIZE);
       drawLineWithWidth(STAFF_MARGIN,  yPos1 + PT_SIZE, STAFF_MARGIN,  yPos2, BL_WIDTH);
       PSPianoBrace(STAFF_MARGIN, yPos1 + PT_SIZE,STAFF_MARGIN, yPos2, PT_SIZE);      
    }
    [[NSColor darkGrayColor] set];
    float xPos = NSMaxX(bounds) - RIGHT_HORIZON;
    drawLineWithWidth(xPos, TIME_Y, xPos, HIGH_TOP, 1.0);
    drawLineWithWidth(LEFT_HORIZON, TIME_Y, LEFT_HORIZON, HIGH_TOP, 1.0);
    [self drawTime];
    [self drawNoteList];
}
/****************************/
- (void)drawTime
{
    int counter = 0;
    char string[4] = {0,0,0,0};
    NSRect bounds = [self bounds];
    [[NSColor redColor] set];
    drawLineWithWidth(LEFT_HORIZON, TIME_Y, NSMaxX(bounds) - RIGHT_HORIZON, TIME_Y, 1.0);
    float xPos = NSMaxX(bounds) - RIGHT_HORIZON;
    while (xPos > LEFT_HORIZON) {
        if (counter % 4 == 0) {
            drawRLineWithWidth(xPos, TIME_Y, 0.0, 15.0, 0.5);
            sprintf((char *)string, "-%d", counter / 4);
            placeCharAt((char *)string, xPos-TEXT_OFF, TEXT_Y, [NSFont fontWithName:@"Helvetica" size:10.0]);
            
        }
        else {
            drawRLineWithWidth(xPos, TIME_Y, 0.0, 10.0, 0.5);
        }
        xPos -= TICK;
        counter++;
    }
}
/****************************/
- (void)addNoteToList:(int)pitch :(int)vel :(NSDate *)date
{
    
    
}
/****************************/
- (IBAction)drawNoteList:(id)sender
{
    
    
}
/****************************/
- (IBAction)changeLayout:(id)sender
{
    layout = [sender selectedTag];
    [self display];
}
/****************************/

- (void)dealloc
{
    [noteList removeAllObjects];
    [noteList release];
    [super dealloc];
    return;
}


@end
