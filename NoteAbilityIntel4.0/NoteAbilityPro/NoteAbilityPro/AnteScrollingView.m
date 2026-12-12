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
#import "AnteScrollingView.h"
#import "NWSimpleNote.h"
#import "CircleTextFieldCell.h"
#import "AntescofoView.h"

@implementation AnteScrollingView


enum {SINGLE_STAFF, TWO_STAVES};

#define DEFAULT_GFWD_STAVES 6
#define STAFF_MARGIN 30.0
#define STAFF_YPOS 100.0
#define PT_SIZE 24.0
#define STAFF_SPACE (PT_SIZE / 4.0)
#define CLEF_INSET 4.0
#define BL_WIDTH PT_SIZE / 48.0
#define RIGHT_HORIZON 200.0
#define LEFT_HORIZON 100.0
#define HIGH_TOP 1000.0
#define DEFAULT_SCALE 120.0   // THIS IS THE DISTANCE OF A SECOND...
#define TICK (DEFAULT_SCALE / 4)
#define TIMEGRID_HEIGHT 16.0

/********************/
- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        layout = SINGLE_STAFF;
        noteList = [[NSMutableArray alloc] initWithCapacity:8];
        staffList = [[NSMutableArray alloc] initWithCapacity:2];
        [self createSingleStaff];
        divider = 140.0;
        gfwdList = [[NSMutableArray alloc] initWithCapacity:8];
        gfwdStaves = DEFAULT_GFWD_STAVES;
        fatherNames = [[NSMutableArray alloc] initWithCapacity:8];
        [fatherNames addObject:@"TopLevel"];
    }    
    return self;
}
/********************/
- (void)awakeFromNib
{
    layout = SINGLE_STAFF;
    noteList = [[NSMutableArray alloc] initWithCapacity:8];
    staffList = [[NSMutableArray alloc] initWithCapacity:2];
    scale = DEFAULT_SCALE;
    [self createSingleStaff];
    divider = 140.0;
    gfwdList = [[NSMutableArray alloc] initWithCapacity:8];
    gfwdStaves = 6;
    [[self window] setAcceptsMouseMovedEvents:YES];  // turn it off when we are running...
     fatherNames = [[NSMutableArray alloc] initWithCapacity:8];
    [fatherNames addObject:@"TopLevel"];

}
/********************/
- (float)divider { return divider; }
/********************/
- (void)setDivider:(float)div
{
    divider = div;
    NSRect bounds = [self bounds];
    float midY = NSMidY(bounds);
    float x2 = NSMaxX(bounds) - STAFF_MARGIN;
    float maxY =  NSMaxY(bounds);
    if (midY < maxY - (divider / 2.0)) midY = maxY - (divider / 2.0);
    
    
    for (int i = 0; i < [staffList count]; ++i) {
        [[staffList objectAtIndex:i] setx2:x2];
    }
    if (layout == SINGLE_STAFF) {
        [[staffList objectAtIndex:0] sety1:midY - (PT_SIZE * .5)];
    }
    else {
        [[staffList objectAtIndex:0] sety1:midY + (STAFF_SPACE * 2)];
        [[staffList objectAtIndex:1] sety1:midY - (STAFF_SPACE * 6)];
    }
}
/****************************/
- (void)createSingleStaff
{
    NSRect bounds = [self bounds];
    float midY = NSMidY(bounds);
    float maxY =  NSMaxY(bounds);
    if (midY < maxY - (divider / 2.0)) midY = maxY - (divider / 2.0);
    if ([staffList count]) [staffList removeAllObjects];
    NWStaff *staff = [[NWStaff alloc] init];
    [staff setRoutineCode:STAFF];
    [staff setPointSize:PT_SIZE];
    [staff setx1:0.0];
    [staff sety1:midY - (PT_SIZE * .5)];
    [staff setx2:500.0];
    [staff sety2:midY - (PT_SIZE * .5)];
    [staff setNAScore:nil];
    [staff setImageID:0];
    [staff setStaffAssoc:staff];
    [staffList addObject:staff];
}
/****************************/
- (void)createDoubleStaff
{
    NSRect bounds = [self bounds];
    float midY = NSMidY(bounds);
    float maxY =  NSMaxY(bounds);
    if (midY < maxY - (divider / 2.0)) midY = maxY - (divider / 2.0);
    if ([staffList count]) [staffList removeAllObjects];
    NWStaff *staff = [[NWStaff alloc] init];
    [staff setRoutineCode:STAFF];
    [staff setPointSize:PT_SIZE];
    [staff setx1:0.0];
    [staff sety1:midY + (STAFF_SPACE * 2)];
    [staff setx2:500.0];
    [staff sety2:midY + (STAFF_SPACE * 2)];
    [staff setNAScore:nil];
    [staff setImageID:0];
    [staff setStaffAssoc:staff];
    [staffList addObject:staff];
    staff = [[NWStaff alloc] init];
    [staff setRoutineCode:STAFF];
    [staff setPointSize:PT_SIZE];
    [staff setx1:0.0];
    [staff sety1:midY - (STAFF_SPACE * 6)];
    [staff setx2:500.0];
    [staff sety2:midY - (STAFF_SPACE * 6)];
    [staff setNAScore:nil];
    [staff setImageID:1];
    [staff setStaffAssoc:staff];
    [staffList addObject:staff];
    
}
/****************************/
- (void)doScroll
{
    if (isRunning) {
        float width = [[NSDate date] timeIntervalSinceDate:startDate] * scale;
        [NSAnimationContext beginGrouping];
        NSClipView* clipView = [[self enclosingScrollView] contentView];
        NSPoint newOrigin = [clipView bounds].origin;
        NSRect myFrame = self.frame;
        width += [clipView bounds].size.width + (scale * .25);
        myFrame.size.width = width;
        [self setFrame:myFrame];
        newOrigin.x = myFrame.size.width - [clipView bounds].size.width;
        [[clipView animator] setBoundsOrigin:newOrigin];
        [NSAnimationContext endGrouping];

    }

}
/****************************/
- (void)setStartFrame
{
   	NSClipView* clipView = [[self enclosingScrollView] contentView];
    NSRect cBounds = [clipView bounds];
    NSRect myFrame = self.frame;
    myFrame.size.width = cBounds.size.width;
    myFrame.size.height = cBounds.size.height;
    [self setFrame:myFrame]; 
}
/****************************/
- (void)drawRect:(NSRect)dirtyRect
{
    NWStaff *staff;
    NSRect bounds = [self frame];
    NSRect drawBounds = [[[self enclosingScrollView] contentView] bounds];
    [[NSColor whiteColor] set];
    NSRectFill(bounds);
    
    [[NSColor blueColor] set];
    [DRAWER drawLineWithWidth:NSMinX(drawBounds) :NSMaxY(drawBounds) - divider :NSMaxX(drawBounds) :NSMaxY(drawBounds) - divider :2.0];
    [[NSColor blackColor] set];
    
    if (isRunning) {
       float origin = NSMaxX(drawBounds) - RIGHT_HORIZON;
        [DRAWER drawLineWithWidth:origin :TIMEGRID_HEIGHT :origin :NSMaxY(drawBounds) - TIMEGRID_HEIGHT :2.0];
    }
    [DRAWER setMusicFont:PT_SIZE];
    if (layout == SINGLE_STAFF) {
        if ([staffList count]) {
            staff = [staffList objectAtIndex:0];
            [DRAWER PSStaff:NSMinX(drawBounds) : [staff y1] : NSMaxX(drawBounds) : [staff pointSize]];
        }
    }
    else {
        staff = [staffList objectAtIndex:0];
        float yPos1 = [staff y1];
        [DRAWER PSStaff:NSMinX(drawBounds) : yPos1 :  NSMaxX(drawBounds) : [staff pointSize]];
        staff = [staffList objectAtIndex:1];
        float yPos2 = [staff y1];
        [DRAWER PSStaff:NSMinX(drawBounds) : yPos2 : NSMaxX(drawBounds) : [staff pointSize]];
    }
    [self drawTime:drawBounds];
    [self drawGFWDStaves:drawBounds];
    [self drawNoteList];
    [self drawGFWDList];
}
#define TIME_GRID 18.0
#define TIME_Y 4.0
#define TEXT_OFF 1.0

/**************/
- (void)increaseGFWDStaves:(int)add
{
    gfwdStaves += add;
    [self setNeedsDisplay:YES];
}
/**************/
- (void)drawTime:(NSRect)drawBounds
{
    int counter = 0;
    char string[6] = {0,0,0,0,0,0};
    [[NSColor redColor] set];
    NSRect enclosingFrame = [[self enclosingScrollView] bounds];
   
    float startX = NSMinX(drawBounds);
    float endX = NSMaxX(drawBounds);    
   
    [DRAWER drawLineWithWidth:startX : TIME_Y : endX : TIME_Y : 1.0];
    float xPos = 0.0;
    float origin = NSMaxX(enclosingFrame) - RIGHT_HORIZON;
    while (xPos < endX) {
        counter = floor(xPos / scale);
        [DRAWER drawRLineWithWidth:xPos + origin : TIME_Y : 0.0 : 12.0 : 0.5];
        if (scale > 50)
         [DRAWER drawRLineWithWidth:xPos + origin + (scale *.25) : TIME_Y : 0.0 : 6.0 : 0.5];
        if (scale > 20)
             [DRAWER drawRLineWithWidth:xPos + origin + (scale *.5) : TIME_Y : 0.0 : 9.0 : 0.5];
        if (scale > 50)
             [DRAWER drawRLineWithWidth:xPos + origin + (scale *.75) : TIME_Y : 0.0 : 6.0 : 0.5];
        if (scale < 20) {
            if (counter % 5 == 0) {
                sprintf((char *)string, "%d", counter);
                [DRAWER placeCharAt:(char *)string : xPos+ origin +TEXT_OFF : TIME_Y : [NSFont fontWithName:@"Helvetica" size:10.0]];
               
            }
        }
        else if (scale > 50 || counter % 2 == 0) {
            sprintf((char *)string, "%d", counter);
             [DRAWER placeCharAt:(char *)string :xPos+ origin +TEXT_OFF :TIME_Y :[NSFont fontWithName:@"Helvetica" size:10.0]];
        }
        xPos += scale;
        counter++;
    }
}

/****************************/
- (void)drawGFWDStaves:(NSRect)drawBounds
{
    float divLine = NSMaxY(drawBounds) - divider;
    float staffSpacing = (divLine-TIMEGRID_HEIGHT) / gfwdStaves;
    float x1 = NSMinX(drawBounds);
    float x2 = NSMaxX(drawBounds);
    float yPos = divLine - staffSpacing;
    [[NSColor colorWithCalibratedRed:0.6 green:0.6 blue:1.0 alpha:0.25] set];
    NSRect staff2 = NSMakeRect(NSMinX(drawBounds), TIMEGRID_HEIGHT, drawBounds.size.width, divLine - TIMEGRID_HEIGHT);
    NSRectFillUsingOperation(staff2, NSCompositingOperationSourceOver);
    [[NSColor grayColor] set];
    for (int i = 1; i < gfwdStaves; ++i) {
        [DRAWER drawLineWithWidth:x1 :yPos :x2 : yPos :1.0];
        yPos -= staffSpacing;
    }
}
/****************************/
- (void)addMissedNoteToList:(int)event :(int)pitch :(int)key
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    NSTimeInterval time = [[NSDate date] timeIntervalSinceDate:startDate];
    [note setPitch:pitch andVel:64 inKey:(int)key :time];
    [note setStaffNum:0];
    [note setMissedEvent:event];
    [noteList insertObject:note atIndex:0];
    [self display];
}
/****************************/
- (void)addMissedNoteToList:(int)event :(int)pitch :(int)key withTime:(float)time
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    [note setPitch:pitch andVel:64 inKey:(int)key :time];
    [note setStaffNum:0];
    [note setMissedEvent:event];
    [noteList insertObject:note atIndex:0];
    [self display];
}
/****************************/
- (void)addNoteToList:(int)pitch :(int)vel :(int)key
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    NSTimeInterval time = [[NSDate date] timeIntervalSinceDate:startDate];
    [note setPitch:pitch andVel:vel inKey:key :time];
    [note setStaffNum:0];
    [noteList insertObject:note atIndex:0];
    [self display];
}
/****************************/
- (void)addNoteToList:(int)pitch :(int)vel :(int)key withDuration:(float)dur
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    NSTimeInterval time = [[NSDate date] timeIntervalSinceDate:startDate];
    [note setPitch:pitch andVel:vel inKey:key :time];
    [note setDuration:dur];
    [note setStaffNum:0];
    [noteList insertObject:note atIndex:0];
    [self display];
}
/****************************/
- (void)addNoteToList:(int)pitch :(int)vel :(int)key withTime:(float)time
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    [note setPitch:pitch andVel:vel inKey:key atTime:time];
    [note setStaffNum:0];
    [noteList insertObject:note atIndex:0];
    [self display];
}

/****************************/
- (void)addNoteToList:(int)pitch :(int)vel :(int)key withTime:(float)time andDuration:(float)dur
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    [note setPitch:pitch andVel:vel inKey:key atTime:time];
    [note setStaffNum:0];
    [note setDuration:dur];
    [noteList insertObject:note atIndex:0];
    [self display];
}
/****************************/
- (void)addNoteOff:(int)pitch
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NWSimpleNote *note;
    NSTimeInterval time = [[NSDate date] timeIntervalSinceDate:startDate];
    while ((note = [enum1 nextObject])) {
        if ([note pitch] == pitch && [note regularNote] && [note duration] == 0.0) {
            [note doNoteOff:time];
            return;
        }
    }
}
/****************************/
- (void)addNoteOff:(int)pitch withTime:(float)time
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NWSimpleNote *note;
    while ((note = [enum1 nextObject])) {
        if ([note pitch] == pitch && [note regularNote] && [note duration] == 0.0) {
            [note doNoteOff:time];
            return;
        }
    }
}

/****************************/
- (void)closeNoteOffs
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NWSimpleNote *note;
    NSTimeInterval time = [[NSDate date] timeIntervalSinceDate:startDate];
    while ((note = [enum1 nextObject])) {
        if ([note regularNote] && [note duration] == 0.0) {
            [note doNoteOff:time];

        }
    }
}
/****************************/
- (void)addLabelToList:(NSString *)s
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    NSTimeInterval time = [[NSDate date] timeIntervalSinceDate:startDate];
    [note setLabel:s :time];
    [note setStaffNum:0];
    [noteList insertObject:note atIndex:0];
    [self display];
}
/****************************/
- (void)addLabelToList:(NSString *)s withTime:(float)time
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    [note setLabel:s :time];
    [note setStaffNum:0];
    [noteList insertObject:note atIndex:0];
    [self display];
}
/****************************/
- (void)addGFWDToList:(NSString *)s withTime:(float)time
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    [note setGFWD:s :time];
    [note setStaffNum:1];
    [gfwdList insertObject:note atIndex:0];
    [self display];
    [gfwdTable reloadData];
}
/****************************/
- (void) addGroupToList:(NSString *)name :(NSString *)fName :(NSString *)data withTime:(float)time
{
    NWSimpleNote *note = [[NWSimpleNote alloc] init];
    [note setGFWD:data :time];
    int staffNum = [self staffNumberFromFather:fName];
    [note setStaffNum:staffNum];
    [gfwdList insertObject:note atIndex:0];
    [self display];
    [gfwdTable reloadData];
}
/****************************/
- (int)staffNumberFromFather:fName
{
    int counter = 1;
    if ([fName length] > 8) {
        if ([[fName substringToIndex:8] isEqualToString:@"top_gfwd"]) return 1;
    }
    
    for (NSString *fatherName in fatherNames) {
        if ([fName isEqualToString:fatherName]) return counter;
        counter++;
    }
    [fatherNames addObject:fName];
    if (counter > gfwdStaves) {
        gfwdStaves += 2;
        [self setNeedsDisplay:YES];
    }
    return counter;
}


/****************************/
- (void)drawNoteList
{
    NWSimpleNote *note;
    NSRect enclosingFrame = [[self enclosingScrollView] bounds];
    int key = [(AntescofoView *)asView asKey];
    float origin = NSMaxX(enclosingFrame) - RIGHT_HORIZON;
    NSRect drawBounds = [[[self enclosingScrollView] contentView] bounds];
    float minVisible = NSMinX(drawBounds) / scale;
    minVisible -= 2.0; // add a couple seconds...
    minVisible -= origin / scale;
    NSRect myFrame = self.frame;
    float roof = NSMaxY(myFrame);
//    float leftMin = (myFrame.size.width / scale);
    for (note in noteList) {
        if ([note xAbsolute] > minVisible) 
 //       if ([note xAbsolute] < leftMin)
            [note drawImage:scale :origin :roof :(NSMaxY(enclosingFrame) - divider) with:staffList inKey:key];
        else break;
    }
}
/****************************/
- (void)drawGFWDList
{
    NWSimpleNote *note;
    NSRect enclosingFrame = [[self enclosingScrollView] bounds];
    NSRect drawBounds = [[[self enclosingScrollView] contentView] bounds];
    float divLine = NSMaxY(drawBounds) - divider;
    float staffSpacing = (divLine-TIMEGRID_HEIGHT) / gfwdStaves;
    float origin = NSMaxX(enclosingFrame) - RIGHT_HORIZON;
    float minVisible = NSMinX(drawBounds) / scale;
    minVisible -= 2.0; // add a couple seconds...
    minVisible -= origin / scale;
    NSRect myFrame = self.frame;
    float roof = NSMaxY(myFrame) - divider;
//    float leftMin = (myFrame.size.width / scale);
    for (note in gfwdList) {
        if ([note xAbsolute] > minVisible)
//        if ([note xAbsolute] < leftMin)
            [note drawGFWD:scale :origin :roof :staffSpacing];
        else break;
    }
}

/****************************/
- (void)setLayout:(int)l {
    layout = l;
    if (layout == SINGLE_STAFF) [self  createSingleStaff];
    else [self  createDoubleStaff];

}
/****************************/
- (void)setScale:(float)s
{
    NSRect enclosingFrame = [[self enclosingScrollView] bounds];
    float origin = NSMaxX(enclosingFrame) - RIGHT_HORIZON;

    float oldWidth = self.frame.size.width - origin;
    float oldScale = scale;
    scale = s;
    NSClipView* clipView = [[self enclosingScrollView] contentView];
    NSPoint newOrigin = [clipView bounds].origin;
    NSRect frame = [self frame];
    frame.size.width = oldWidth * scale / oldScale + origin;
    newOrigin.x = frame.size.width - [clipView bounds].size.width;
//    if (isRunning) [[self enclosingScrollView] scrollRectToVisible:[clipView bounds]];
//    else
    [self setFrame:frame];
}
/****************************/
- (NWStaff *)staff1
{
    if ([staffList count]) return [staffList objectAtIndex:0];
    else return nil;
}
/****************************/
- (NWStaff *)staff2
{
    if ([staffList count] > 1) return [staffList objectAtIndex:1];
    else return nil;
}
/****************************/
- (void)setIsRunning:(BOOL)yesOrNo
{
    isRunning = yesOrNo; 
    if (yesOrNo) {
        gfwdStaves = DEFAULT_GFWD_STAVES;
        if (startDate) startDate = nil;
        startDate = [NSDate date];
        [[self window] setAcceptsMouseMovedEvents:NO];
    }
    else {
        NSRect myFrame = self.frame;
        myFrame.size.width += (scale * .5);
        [self setFrame:myFrame];
        [[self window] setAcceptsMouseMovedEvents:YES];
 
    }
}

- (void)clearNotes
{
    if ([noteList count]) [noteList removeAllObjects];
    if ([gfwdList count]) [gfwdList removeAllObjects];
    if ([fatherNames count]) [fatherNames removeAllObjects];
    [fatherNames addObject:@"TopLevel"];
    [gfwdTable reloadData];
}
/****************************/
- (void)windowDidResize:(NSNotification *)notification
{
    NSRect bounds = [self bounds];
    float midY = NSMidY(bounds);
    float x2 = NSMaxX(bounds) - STAFF_MARGIN;
    float maxY =  NSMaxY(bounds);
    if (midY < maxY - (divider / 2.0)) midY = maxY - (divider / 2.0);
    
    
    for (int i = 0; i < [staffList count]; ++i) {
        [[staffList objectAtIndex:i] setx2:x2];
    }
    if (layout == SINGLE_STAFF) {
        [[staffList objectAtIndex:0] sety1:midY - (PT_SIZE * .5)];
    }
    else {
        [[staffList objectAtIndex:0] sety1:midY + (STAFF_SPACE * 2)];
        [[staffList objectAtIndex:1] sety1:midY - (STAFF_SPACE * 6)];
    }
}
/****************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent { return YES; }
- (BOOL)acceptsFirstResponder { return YES; }

/****************************/
- (void)mouseMoved:(NSEvent *)theEvent
{
    NWSimpleNote *note;
    NSRect enclosingFrame = [[self enclosingScrollView] bounds];
    float origin = NSMaxX(enclosingFrame) - RIGHT_HORIZON;
//    NSRect myFrame = self.frame;
//    float topStaff = NSMaxY(myFrame) - divider;
//    float divLine = NSMaxY(enclosingFrame) - divider;
//    float staffSpacing = (divLine-TIMEGRID_HEIGHT) / gfwdStaves;
    
    NSRect drawBounds = [[[self enclosingScrollView] contentView] bounds];
    float divLine = NSMaxY(drawBounds) - divider;
    float staffSpacing = (divLine-TIMEGRID_HEIGHT) / gfwdStaves;
   
    
    
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    NSRect check;
    int counter = 0;
    for (note in gfwdList) {
        int staffNum =[note staffNum];
        float xPos = ([note xAbsolute] * scale) + origin;
        float yPos = divLine - (staffNum * staffSpacing) + (staffSpacing / 2.0);
        check = NSMakeRect(xPos - 4.0, yPos - 4.0, 8.0, 8.0);
        if (NSPointInRect(currentPos, check)) {
            [text1Outlet setStringValue:@"Group"];
            [text2Outlet setFloatValue:[note xAbsolute]];
            [text3Outlet setStringValue:[note label]];
            int staffNum = [note staffNum];
            if (staffNum < [fatherNames count]) 
                [fatherOutlet setStringValue:[fatherNames objectAtIndex:staffNum-1]];
            [self selectARow:counter];
       }
        counter++;
    }
}
/****************************/
- (void)mouseDown:(NSEvent *)theEvent
{
 }
static BOOL wasAcceptingMouseEvents;
/****************************/
- (void)mouseEntered:(NSEvent *)theEvent
{
   wasAcceptingMouseEvents = [[self window] acceptsMouseMovedEvents];
   [[self window] setAcceptsMouseMovedEvents:YES];
   [[self window] makeFirstResponder:self];
}
/****************************/
- (void)mouseExited:(NSEvent *)theEvent
{
    [[self window] setAcceptsMouseMovedEvents:wasAcceptingMouseEvents];}

/****************************/
- (void)dealloc
{
    [noteList removeAllObjects];
    [staffList removeAllObjects];
    [gfwdList removeAllObjects];
    return;
}
/***************************************/
- (void)tableView:(NSTableView *)tableView setObjectValue:(id)object forTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row;
{
}
/***************************************/
- (NSInteger)numberOfRowsInTableView:(NSTableView*)tableView
{
	return [gfwdList count];
}
/***************************************/
- (id)tableView:(NSTableView*)tableView objectValueForTableColumn:(NSTableColumn*)column row:(NSInteger)rowIndex
{
    NWSimpleNote *note;
	if (rowIndex < [gfwdList count]) {
		note = [gfwdList objectAtIndex:rowIndex];
		return [self getValueUsing:note fromTableColumn:column];
	}
	return @"";
}
/***************************************/
- (NSString *)getValueUsing:(NWSimpleNote *)data fromTableColumn:(NSTableColumn*)column
{
	if ([[column identifier] isEqualToString:@"Time"]) return [NSString stringWithFormat:@"%.3f", [data xAbsolute]];
	else if ([[column identifier] isEqualToString:@"G"]) return @"G";
	else if ([[column identifier] isEqualToString:@"o"]) return @"";
	else if ([[column identifier] isEqualToString:@"Data"]) return [data label];
    else if ([[column identifier] isEqualToString:@"Father"]) {
        if ([data staffNum] <= [fatherNames count]) return [fatherNames objectAtIndex:[data staffNum] - 1];
    }
	return @"";
}
/***************************************/
- (void)selectARow:(int)row
{
    [gfwdTable selectRowIndexes:[NSIndexSet indexSetWithIndex:row] byExtendingSelection:NO];
    [gfwdTable scrollRowToVisible:row];
}
/***************************************/
- (void)tableView:(NSTableView *)aTableView willDisplayCell:(id)aCell forTableColumn:(NSTableColumn *)aTableColumn row:(NSInteger)rowIndex
{
    if ([[aTableColumn identifier] isEqualToString:@"o"]) {
        if ([gfwdList count] > rowIndex) {
            NWSimpleNote *note = [gfwdList objectAtIndex:rowIndex];
            [(CircleTextFieldCell *)aCell setTag:[note staffNum]];
        }
     }
 
}
#define GFWDDATA_VERSION_1 'GFD1'

/***************************************/
- (IBAction)loadData:(id)sender
{
    NSArray *types = [[NSArray alloc] initWithObjects:@"asd", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:types];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
        NSString *path = [[[openReq URLs] objectAtIndex:0] path];
        NSUnarchiver *ts = NULL;
        NSData *dataStream = [[NSData alloc] initWithContentsOfFile:path];
        if (dataStream) {
            ts = [[NSUnarchiver alloc] initForReadingWithData:dataStream ];
            if (ts) {
                [self readData:ts];
            }
        }
    }
    [gfwdTable reloadData];
}
/***************************************/
- (IBAction)saveData:(id)sender
{
    NSArray *types = [[NSArray alloc] initWithObjects:@"asd", nil];
    NSArchiver *ts = NULL;
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    NSMutableData *data = [[NSMutableData alloc] initWithCapacity:1024];
    [saveReq setTitle:@"NoteAbility Save Antescofo Monitor"];
    [saveReq setAllowedFileTypes:types];
    [saveReq setAccessoryView:nil];
    [saveReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
    [saveReq setNameFieldStringValue:@""];
    [CONTROLLER setActivity:SAVING_FILE];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        NSString *fileName = [[saveReq URL] path];
        ts = [[NSArchiver alloc] initForWritingWithMutableData:data];
        if (ts) {
            [self writeData:ts];
            [data writeToFile:fileName atomically:YES];
        }
     }
    [CONTROLLER setActivity:NULL_ACTIVITY];
}
/***************************************/
- (void)writeData:(NSArchiver *)aCoder // this no longer works, but it is not needed
{
    int version = GFWDDATA_VERSION_1;
    [aCoder encodeValuesOfObjCTypes:"i", &version];
    [aCoder encodeObject:noteList];
    [aCoder encodeObject:gfwdList];
    [aCoder encodeObject:fatherNames];
}
/***************************************/

- (void)readData:(NSUnarchiver *)aDecoder // this no longer works, but it is not needed
{
    int version;
    [aDecoder decodeValuesOfObjCTypes:"i", &version];
    noteList = [aDecoder decodeObject];
    gfwdList = [aDecoder decodeObject];
    fatherNames = [aDecoder decodeObject];
    float lastTime = [[noteList objectAtIndex:0] xAbsolute] + 5.0;
    NSRect bounds = [self frame];
    bounds.size.width = lastTime * scale;
    [self setFrame:bounds];
    gfwdStaves = (int)[fatherNames count];
   
}
/************************************/
- (NSString *)fatherNameAt:(int)index
{
    if (index <= [fatherNames count]) return [fatherNames objectAtIndex:index - 1];
    else return @"";
}
/************************************/
- (IBAction)printData:(id)sender
{
    NSMutableString *string;
    NSArray *types = [[NSArray alloc] initWithObjects:@"txt", nil];
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setTitle:@"NoteAbility Save Antescofo Monitor"];
    [saveReq setAllowedFileTypes:types];
    [saveReq setAccessoryView:nil];
    [saveReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
    [saveReq setNameFieldStringValue:@""];
    [CONTROLLER setActivity:SAVING_FILE];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        NSString *fileName = [[saveReq URL] path];
        string = [NSMutableString stringWithCapacity:4096];
        NWSimpleNote *note;
        NSEnumerator *enum1 = [noteList reverseObjectEnumerator];
        while ((note = [enum1 nextObject])) {
            [string appendString:[note printData:self]];            
        }         
        enum1 = [gfwdList reverseObjectEnumerator];
        while ((note = [enum1 nextObject])) {
            [string appendString:[note printData:self]];
        }
        [string writeToFile:fileName atomically:YES encoding:NSUTF8StringEncoding error:NULL];
    }
}

@end
