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
CONTENTS OF FILE:
implementation of TupletView (subClass of View)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "TupletView.h"
#import "restDefs.h"
/*********************************************************************/

@implementation TupletView

/*********************************************************************/

	#define START_X 19.0
	#define BETWEEN 21.0				
	
	#define START_Y 20.0
	#define MAXBUTTONS 20
	#define NUM_BUTTON_ROWS 6
	#define BASE_TUPLET_Y 68.0
	#define NESTED_TUPLET_Y 58.0

/*********************************************************************/
static int maxNotes;
/*******************************************/
#define PSBRACK_END (pSize * .15)
#define PSTUPLET_LINE_WIDTH (pSize / 48.0)
#define ANTIALIAS_WIDTH 0.25


static void tupletBracket(float x1, float y1, float x2, float y2, float pSize, float nWidth, int dir)
{
    float centreX = x1 + ((x2 - x1) / 2);
    float centreY = y1 + ((y2 - y1) / 2);
	CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    NSBezierPath *path = [NSBezierPath bezierPath];
	CGContextSetShouldAntialias(ctx, 0); 
	x1 = ((float)(int)x1) + 0.5;
	x2 = ((float)(int)x2) + 0.5;
	y1 = ((float)(int)y1) + 0.5;
	y2 = ((float)(int)y2) + 0.5;
	[path moveToPoint:NSMakePoint(x1, y1 + (PSBRACK_END * (dir * -1)))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(centreX-nWidth,centreY)];
    [path moveToPoint:NSMakePoint(centreX+nWidth,centreY)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x2, y2 + (PSBRACK_END * (dir * -1)))];
	[path setLineWidth:ANTIALIAS_WIDTH];
	[path stroke];  
	CGContextSetShouldAntialias(ctx, 1);
  
}

- (BOOL)acceptsFirstResponder {return NO;}

/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        eList = [[NSMutableArray alloc] initWithCapacity:4];
        [[self window] setBackgroundColor:[NSColor colorWithCalibratedWhite:NSWhite alpha:1.0]];
    }
    return self;
}
/***************************************/
- (void)doIncrementWith:(id)sender
{
	switch ([(NSControl *)sender tag]) {
		case 1: [value1 setIntValue:[sender intValue]]; [self updateInTime:1 :[sender intValue]]; break;
		case 2: [value2 setIntValue:[sender intValue]]; [self updateInTime:2 :[sender intValue]]; break;
		case 3: [value3 setIntValue:[sender intValue]]; [self updateInTime:3 :[sender intValue]]; break;
		case 4: [value4 setIntValue:[sender intValue]]; [self updateInTime:4 :[sender intValue]]; break;
		case 5: [value5 setIntValue:[sender intValue]]; [self updateInTime:5 :[sender intValue]]; break;
		case 6: [value6 setIntValue:[sender intValue]]; [self updateInTime:6 :[sender intValue]]; break;
		case 7: [mainTuplet setIntValue:[sender intValue]]; break;
		case 8: [mainInTimeOf setIntValue:[sender intValue]]; break;
		case 11: [inTime1 setIntValue:[sender intValue]]; break;
		case 12: [inTime2 setIntValue:[sender intValue]]; break;
		case 13: [inTime3 setIntValue:[sender intValue]]; break;
		case 14: [inTime4 setIntValue:[sender intValue]]; break;
		case 15: [inTime5 setIntValue:[sender intValue]]; break;
		case 16: [inTime6 setIntValue:[sender intValue]]; break;
	}
	[self display];
}
/***************************************/
- (void)updateInTime:(int)tag :(int)value
{
	int inTime = 2;
	if (value == 2) inTime = 3;
	else if (value == 3) inTime = 2;
	else if (value == 4) inTime = 3;
	else if (value <= 7) inTime = 4;
	else if (value == 8) inTime = 6;
	else if (value <= 15) inTime = 8;
	else if (value == 16) inTime = 12;
	else if (value <= 31) inTime = 16;
	else if (value == 32) inTime = 24;
	switch (tag) {
		case 1: [inTime1 setIntValue:inTime]; [stepper11 setIntValue:inTime]; break;
		case 2: [inTime2 setIntValue:inTime]; [stepper12 setIntValue:inTime]; break;
		case 3: [inTime3 setIntValue:inTime]; [stepper13 setIntValue:inTime]; break;
		case 4: [inTime4 setIntValue:inTime]; [stepper14 setIntValue:inTime]; break;
		case 5: [inTime5 setIntValue:inTime]; [stepper15 setIntValue:inTime]; break;
		case 6: [inTime6 setIntValue:inTime]; [stepper16 setIntValue:inTime]; break;
	}
}
/***************************************/
/*******************************/
- (void)makeTuplet:(int)tValue :(int)inTime
{
    NWTuplet *theImage, *prevTuplet;
    NSEnumerator *enum1 = [eList objectEnumerator];
    NWNote *note;
    if ([eList count] < 2) return;
	note = [eList objectAtIndex:0];

    theImage = [[NWTuplet alloc] init];
    [theImage setRoutineCode:TUPLET];
    [theImage setPointSize :[note pointSize]];
    [theImage setStartNote:note];
    [theImage setEndNote:[eList lastObject]];
    [theImage setNAScore:[note score]];
    [theImage setImageID:[[note score] nextID]];
    while ((note = [enum1 nextObject])) {
        if ([note tupletImage] && [note drawsTuplet]) {
            prevTuplet = [note tupletImage];
            [prevTuplet removeTuplet];
        }
        [note setTupletImage:theImage];
		[note setTupletValue:tValue];
		[note setInTimeOf:inTime];
        [theImage insertNoteInList:note];
    }
    [theImage setTupletValues:tValue :inTime];
    [theImage setVoiceNum:[note voiceNum]];
    [theImage setMeasureNum:[note measureNum]];
    [theImage setBeatPos:[note beatPos]];
    [theImage setStaffAssoc:[note staffAssoc]];
    [[eList objectAtIndex:0] setDrawsTuplet:YES];
}
/***************************************/
- (void)changeTuplet:(id)sender
{
	int i;
	int rowCounter = 0;
	int startT = -1;
	int endT = -1;
	if ([eList count]) {
		[self makeTuplet:[mainTuplet intValue] :[mainInTimeOf intValue]];
		for (i = 0; i < MAXBUTTONS; ++i) {
			if (startT == -1) {
				if ([(NSButton *)[buttons cellAtRow:rowCounter column:i] state]) startT = i;
			}
			else {
				if (![(NSButton *)[buttons cellAtRow:rowCounter column:i] state]) {
					endT = i-1;
					[self buildNestedTupletFrom:startT toEnd:endT with:rowCounter];
					rowCounter++;
					startT = -1;
					if ([(NSButton *)[buttons cellAtRow:rowCounter column:i] state]) startT = i;
				}
			}
		}
		if ([[eList objectAtIndex:0] tupletImage]) [[[eList objectAtIndex:0] tupletImage] adjustForNestedTuplets];
		[controller updateNestedTuplet];
	}
	[self clearTuplet:self];
}
- (void)transferMainTuplet:(id)sender
{
	NSInteger tag = [sender selectedTag];
	switch (tag) {
		case 0: 
			[tupletIncrement setIntValue:3];
			[inTimeOfIncrement setIntValue:2];
			[mainTuplet setIntValue:3];
			[mainInTimeOf setIntValue:2];
			break;
		case 1: [tupletIncrement setIntValue:5];
			[inTimeOfIncrement setIntValue:4];
			[mainTuplet setIntValue:5];
			[mainInTimeOf setIntValue:4];
			break;
		case 2: [tupletIncrement setIntValue:7];
			[inTimeOfIncrement setIntValue:4];
			[mainTuplet setIntValue:7];
			[mainInTimeOf setIntValue:4];
			break;
		case 3: [tupletIncrement setIntValue:9];
			[inTimeOfIncrement setIntValue:8];
			[mainTuplet setIntValue:9];
			[mainInTimeOf setIntValue:8];
			break;
		case 4: [tupletIncrement setIntValue:11];
			[inTimeOfIncrement setIntValue:8];
			[mainTuplet setIntValue:11];
			[mainInTimeOf setIntValue:8];
			break;
		case 5: [tupletIncrement setIntValue:13];
			[inTimeOfIncrement setIntValue:8];
			[mainTuplet setIntValue:13];
			[mainInTimeOf setIntValue:8];
			break;
		case 6: [tupletIncrement setIntValue:15];
			[inTimeOfIncrement setIntValue:8];
			[mainTuplet setIntValue:15];
			[mainInTimeOf setIntValue:8];
			break;
	}
	[self display];
			
}
/***************************************/
- (void)buildNestedTupletFrom:(int)start toEnd:(int)end with:(int)row
{
	NWTuplet *theImage;
	int i;
	ScoreView *score;
	NWNote *note, *firstNote;
	int tValue = [self valueFromRow:row];
	int iValue = [self inTimeFromRow:row];
	theImage = [[NWTuplet alloc] init];
	[theImage setRoutineCode:TUPLET];
	firstNote = [eList objectAtIndex:start];
	score = [firstNote score];
	[theImage setPointSize:[firstNote pointSize]];
	[theImage setStartNote:firstNote];
	[theImage setEndNote:[eList objectAtIndex:end]];
	[theImage setNAScore:score];
	[theImage setImageID:[score nextID]];
	[theImage setTupletValues:tValue :iValue];
	[theImage setIsNested:YES];
	[theImage setVoiceNum:[firstNote voiceNum]];
	[theImage setMeasureNum:[firstNote measureNum]];
	[theImage setBeatPos:[firstNote beatPos]];
	[theImage setStaffAssoc:[firstNote staffAssoc]];
	[firstNote setDrawsTuplet2:YES];
	[theImage setInnerTupletLocation];		
	for (i = start; i <= end; ++i) {
		note = [eList objectAtIndex:i];
		[note setTupletImage2:theImage];
//		[note setDrawsTuplet2:(i == start ? YES : NO)];
		[theImage insertNoteInList:note];
	}
}
/***************************************/
- (void)loadNextTuplet:(id)sender
{	
	NSEnumerator *enum1 = [[controller editList] objectEnumerator];
	[eList removeAllObjects];
	id image;
	id tupletImage = nil;
	while ((image = [enum1 nextObject])) {
		if (isAnyNoteOrRest([image routineCode])) {
			if ([image chord]) image = [image chord];
			if (tupletImage == nil) tupletImage = [image tupletImage];
			if ([eList indexOfObject:image] == NSNotFound) {
				[ eList addObject:image];
			}
		}
	}
	enum1 = [eList objectEnumerator];
	[self enableButtons];
	[self gatherData];
	[self display];
}
/***************************************/
- (void)updateButton:(id)sender
{
	int i;
	int tag = (int)[sender selectedTag];
	int row = tag / MAXBUTTONS;
	int col = tag % MAXBUTTONS;
	if ([(NSButton *)[buttons cellAtRow:row column:col] state]) {
		for (i = 0; i < NUM_BUTTON_ROWS; ++i) {
			if (i != row) {
				[[buttons cellAtRow:i column:col] setState:NO];
			}		
		}
	}
	[self display];
}
/***************************************/
- (void)gatherData
{
	int tValue = 1;
	int inTime = 1;
	id image;
	int rowCounter = -1;
	int i;
	id cTuplet = nil;
	if ([eList count]) {
		image = [eList objectAtIndex:0];
		if ([image drawsTuplet]) {
			tValue = [[image tupletImage] tupletValue];
			inTime = [[image tupletImage] inTimeOf];
			[mainTuplet setIntValue:tValue];
			[mainInTimeOf setIntValue:inTime];
			[tupletIncrement setIntValue:tValue];
			[inTimeOfIncrement setIntValue:inTime];
			for (i = 0; i < [eList count]; ++i) {
				image = [eList objectAtIndex:i];
				if ([image drawsTuplet2]) {
					rowCounter++;
					cTuplet = [image tupletImage2];
					[[buttons cellAtRow:rowCounter column:i] setState:YES];
					[self setNestedValue:[cTuplet tupletValue] inRow:rowCounter];
				}
					else if ([image tupletImage2] && [image tupletImage2] == cTuplet) {
					[[buttons cellAtRow:rowCounter column:i] setState:YES];
				}			
			}
		}
	}
}
/***************************************/
- (void)setNestedValue:(int)tValue inRow:(int)whichRow
{
	switch (whichRow) {
		case 0: [value1 setIntValue:tValue];
				[stepper1 setIntValue:tValue];
				break;
		case 1: [value2 setIntValue:tValue];
			[stepper2 setIntValue:tValue];
			break;
		case 2: [value3 setIntValue:tValue];
			[stepper3 setIntValue:tValue];
			break;			
		case 3: [value4 setIntValue:tValue];
			[stepper4 setIntValue:tValue];
			break;
		case 4: [value5 setIntValue:tValue];
			[stepper5 setIntValue:tValue];
			break;
		case 5: [value6 setIntValue:tValue];
			[stepper6 setIntValue:tValue];
			break;
	}
}
/***************************************/
- (void)enableButtons
{
	int i, j;
	maxNotes = (int)[eList count];
	for (i = 0; i < NUM_BUTTON_ROWS; ++i) {
		for (j = 0; j < MAXBUTTONS; ++j) {
			[[buttons cellAtRow:i column:j] setState:NO];
			if (j <= maxNotes - 1) [[buttons cellAtRow:i column:j] setEnabled:YES];
			else [[buttons cellAtRow:i column:j] setEnabled:NO];
		}
	}
}
/****************************/
- (void)disableButtons
{
 	int i,j;
	for (i = 0; i < NUM_BUTTON_ROWS; ++i) {
		for (j = 0; j < MAXBUTTONS; ++j) {
			[[buttons cellAtRow:i column:j] setState:NO];
		}
	}	
}
/****************************/
- (void)clearTupletNumbers
{
	int tValue = 3;
	int inTime = 2;
	
	[mainTuplet setIntValue:tValue];
	[mainInTimeOf setIntValue:inTime];
	[tupletIncrement setIntValue:tValue];
	[inTimeOfIncrement setIntValue:inTime];
	
	[value1 setIntValue:tValue];
	[stepper1 setIntValue:tValue];
	[value2 setIntValue:tValue];
	[stepper2 setIntValue:tValue];
	[value3 setIntValue:tValue];
	[stepper3 setIntValue:tValue];
	[value4 setIntValue:tValue];
	[stepper4 setIntValue:tValue];
	[value5 setIntValue:tValue];
	[stepper5 setIntValue:tValue];
	[value6 setIntValue:tValue];
	[stepper6 setIntValue:tValue];
	
	[inTime1 setIntValue:inTime];
	[stepper11 setIntValue:inTime];
	[inTime2 setIntValue:inTime];
	[stepper12 setIntValue:inTime];
	[inTime3 setIntValue:inTime];
	[stepper13 setIntValue:inTime];
	[inTime4 setIntValue:inTime];
	[stepper14 setIntValue:inTime];
	[inTime5 setIntValue:inTime];
	[stepper15 setIntValue:inTime];
	[inTime6 setIntValue:inTime];
	[stepper16 setIntValue:inTime];
}	
/****************************/
- (void)clearTuplet:sender
{
	if ([eList count]) {
		[eList removeAllObjects];
		[self disableButtons];
		[self clearTupletNumbers];
		[self display];
	}
}
/****************************/
- (void)updateTuplet:sender
{
    [self display];
}
/****************************/
#define pointSize 24.0

#define STEMWIDTH (.02  * pointSize)
#define NOTEWIDTH (.3 * pointSize)
#define NOTEHALFWIDTH (.15 * pointSize)
#define WHOLENOTEHALFWIDTH (pointSize * .2)

#define TUPLET_EFLAG_OFFSET (pointSize / 1.25)
#define TUPLET_UP_EXT_FLAG (pointSize / 2.2)
#define TUPLET_UP_EXT_FLAG2 (pointSize / 1.5)
#define TUPLET_UP_EXT_FLAG333 (pointSize * 0.8)

- (void)drawRect:(NSRect)rects
{
	id image;
	int dots = 0;
    float xPos = START_X;
	NSEnumerator *enum1 = [eList objectEnumerator];
	NSRect bounds = [self bounds];
	[DRAWER setMusicFont:pointSize];
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
	
    [DRAWER drawLineWithWidth:0.0 :START_Y :bounds.size.width :START_Y :0.5];
	
	
    xPos = START_X;
   while ((image = [enum1 nextObject])) {
		dots = [image dotted];
		switch([image routineCode]) {
			case CHORD:
			case GRACECHORD: [self drawChordWith:image :xPos :START_Y]; break;
			case DOUBLEWHOLENOTE: 
			case GRACEDOUBLEWHOLENOTE: [self drawDoubleWhole:xPos :START_Y :dots]; break;
			case WHOLENOTE:
			case GRACEWHOLENOTE: [self drawWhole:xPos :START_Y :dots]; break;
			case HALFNOTE:
			case GRACEHALFNOTE: [self drawHalf:xPos :START_Y :dots]; break;
			case QUARTERNOTE:
			case GRACEQUARTERNOTE: [self drawQuarter:xPos :START_Y :dots]; break;
			case EIGHTHNOTE:
			case GRACEEIGHTHNOTE: [self drawEighth:xPos :START_Y :dots]; break;
			case SIXTEENNOTE:
			case GRACESIXTEENNOTE: [self drawSixteen:xPos :START_Y :dots]; break;
			case THIRTYNOTE:
			case GRACETHIRTYNOTE: [self drawThirty:xPos :START_Y :dots]; break;
			case SIXTYNOTE:
			case GRACESIXTYNOTE: [self drawSixty:xPos :START_Y :dots]; break;
			case ONETWENTYNOTE:
			case GRACEONETWENTYNOTE: [self drawOneTwenty:xPos :START_Y :dots]; break;	
			case WHOLEREST:
			case GRACEWHOLEREST: [self drawWholeRest:xPos :START_Y :dots]; break;	
			case HALFREST:
			case GRACEHALFREST: [self drawHalfRest:xPos :START_Y :dots]; break;	
			case QUARTERREST:
			case GRACEQUARTERREST: [self drawQuarterRest:xPos :START_Y :dots]; break;	
			case EIGHTHREST:
			case GRACEEIGHTHREST: [self drawEighthRest:xPos :START_Y :dots]; break;	
			case SIXTEENREST:
			case GRACESIXTEENREST: [self drawSixteenRest:xPos :START_Y :dots]; break;	
			case THIRTYREST:
			case GRACETHIRTYREST: [self drawThirtyRest:xPos :START_Y :dots]; break;	
			case SIXTYREST:
			case GRACESIXTYREST: [self drawSixtyRest:xPos :START_Y :dots]; break;	
			case ONETWENTYREST:
			case GRACEONETWENTYREST: [self drawOneTwentyRest:xPos :START_Y :dots]; break;	
		}	
        xPos += BETWEEN;
		[self drawBaseTuplet];
		[self drawNestedTuplets];
    }
}

#define TUPLET_OFFSET 8.0
/*********************************************/
- (void)drawBaseTuplet
{
	int tupletValue = [mainTuplet intValue];
	float numberWidth = (tupletValue < DOUBLE_DIGITS ? SINGLE_NUM : DOUBLE_NUM);
	float x1 = START_X ;
	float x2 = START_X + ((maxNotes-1) * BETWEEN) + TUPLET_OFFSET ;
	if (maxNotes) {
	
		[[NSColor blackColor] set];
        tupletBracket(x1, BASE_TUPLET_Y, x2, BASE_TUPLET_Y, pointSize, numberWidth,  UP);
        [DRAWER PSDrawTuplet:x1 + ((x2-x1) /2.0) :BASE_TUPLET_Y :pointSize :tupletValue];
	}
}
/*********************************************/
- (void)drawNestedTuplets
{
	int i;
	int rowCounter = 0;
	int startT = -1;
	int endT = -1;
	for (i = 0; i < MAXBUTTONS; ++i) {
		if (startT == -1) {
			if ([(NSButton *)[buttons cellAtRow:rowCounter column:i] state]) startT = i;
		}
		else {
			if (![(NSButton *)[buttons cellAtRow:rowCounter column:i] state]) {
				endT = i-1;
				[self drawNestFrom:startT to:endT with:rowCounter];
				rowCounter++;
				startT = -1;
				if ([(NSButton *)[buttons cellAtRow:rowCounter column:i] state]) startT = i;
			}
		}
	}
}
/*********************************************/
- (int)valueFromRow:(int)row
{
	switch (row) {
		case 0: return [value1 intValue]; 
		case 1: return [value2 intValue];
		case 2: return [value3 intValue];
		case 3: return [value4 intValue]; 
		case 4: return [value5 intValue];
		case 5: return [value6 intValue]; 
	}
	return 3;	
}
/*********************************************/
- (int)inTimeFromRow:(int)row
{
	switch (row) {
		case 0: return [inTime1 intValue]; 
		case 1: return [inTime2 intValue];
		case 2: return [inTime3 intValue];
		case 3: return [inTime4 intValue]; 
		case 4: return [inTime5 intValue];
		case 5: return [inTime6 intValue]; 
	}
	return 2;	
}

/*********************************************/
- (void)drawNestFrom:(int)start to:(int)end with:(int)row
{
	float x1 = START_X  + (start * BETWEEN) ;
	float x2 = START_X  + (end * BETWEEN) + TUPLET_OFFSET;
	float numberWidth;
	int tupletValue = [self valueFromRow:row];	
	numberWidth = (tupletValue < DOUBLE_DIGITS ? SINGLE_NUM : DOUBLE_NUM);
	tupletBracket(x1, NESTED_TUPLET_Y, x2, NESTED_TUPLET_Y, pointSize, numberWidth, UP);
    [DRAWER PSDrawTuplet:x1 + ((x2-x1) /2.0) :NESTED_TUPLET_Y :pointSize :tupletValue];
}	

/*********************************************/
- (BOOL)isOpaque{ return YES; }
#define CHORD_OFFSET (pointSize / 4.0)
#define LEDGER_LEFT (pointSize / 4.0)

/*********************************************/
- (void)drawChordWith:(id)image :(float)x1Pos :(float)y1Pos
{
	id mainNote = [image mainNote];
	int dots = [mainNote dotted];
	[self drawHead:x1Pos :y1Pos - CHORD_OFFSET];
	[self drawStem:x1Pos :y1Pos - CHORD_OFFSET :pointSize];	
    [DRAWER drawLineWithWidth:x1Pos - LEDGER_LEFT :START_Y - CHORD_OFFSET :x1Pos + LEDGER_LEFT :START_Y - CHORD_OFFSET :0.5];
	[self drawDots:x1Pos :y1Pos - CHORD_OFFSET :dots];	

	switch ([mainNote routineCode]) {
		case DOUBLEWHOLENOTE: 
		case GRACEDOUBLEWHOLENOTE: [self drawDoubleWhole:x1Pos :START_Y :dots]; break;
		case WHOLENOTE:
		case GRACEWHOLENOTE: [self drawWhole:x1Pos :START_Y :dots]; break;
		case HALFNOTE:
		case GRACEHALFNOTE: [self drawHalf:x1Pos :START_Y :dots]; break;
		case QUARTERNOTE:
		case GRACEQUARTERNOTE: [self drawQuarter:x1Pos :START_Y :dots]; break;
		case EIGHTHNOTE:
		case GRACEEIGHTHNOTE: [self drawEighth:x1Pos :START_Y :dots]; break;
		case SIXTEENNOTE:
		case GRACESIXTEENNOTE: [self drawSixteen:x1Pos :START_Y :dots]; break;
		case THIRTYNOTE:
		case GRACETHIRTYNOTE: [self drawThirty:x1Pos :START_Y :dots]; break;
		case SIXTYNOTE:
		case GRACESIXTYNOTE: [self drawSixty:x1Pos :START_Y :dots]; break;
		case ONETWENTYNOTE:
		case GRACEONETWENTYNOTE: [self drawOneTwenty:x1Pos :START_Y :dots]; break;	
	}			
}
/*********************************************/
- (void)drawDoubleWhole:(float)x1Pos :(float)y1Pos :(int)dots
{
	if (dots) [self drawDots:x1Pos :y1Pos :dots];
	[DRAWER placeMusicCharCodeAt:CG_DOUBLEWHOLENOTE : 1 : x1Pos - WHOLENOTEHALFWIDTH : y1Pos : pointSize];
}
/*********************************************/
- (void)drawWhole:(float)x1Pos :(float)y1Pos :(int)dots
{
	if (dots) [self drawDots:x1Pos :y1Pos :dots];
	[DRAWER placeMusicCharCodeAt:CG_WHOLENOTE : 1 : x1Pos - WHOLENOTEHALFWIDTH : y1Pos : pointSize];
}
/*********************************************/
- (void)drawHalf:(float)x1Pos :(float)y1Pos :(int)dots
{
	if (dots) [self drawDots:x1Pos :y1Pos :dots];
	[DRAWER placeMusicCharCodeAt:CG_HALFHEAD : 1 : x1Pos - NOTEHALFWIDTH : y1Pos : pointSize];
	[self drawStem:x1Pos :y1Pos :pointSize];
}
/*********************************************/
- (void)drawQuarter:(float)x1Pos :(float)y1Pos :(int)dots
{
	if (dots) [self drawDots:x1Pos :y1Pos :dots];
	[self drawHead:x1Pos :y1Pos];
	[self drawStem:x1Pos :y1Pos :pointSize];
}
/*********************************************/
- (void)drawEighth:(float)x1Pos :(float)y1Pos :(int)dots
{
	float y2Pos = y1Pos+pointSize;
	if (dots) [self drawDots:x1Pos :y1Pos :dots];
	[self drawHead:x1Pos :y1Pos];
	[self drawStem:x1Pos :y1Pos :pointSize];
	[DRAWER placeMusicCharCodeAt:CG_EFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - TUPLET_EFLAG_OFFSET : pointSize];
}
/*********************************************/
- (void)drawSixteen:(float)x1Pos :(float)y1Pos :(int)dots
{
	float y2Pos = y1Pos+pointSize;
	if (dots) [self drawDots:x1Pos :y1Pos :dots];
	[self drawHead:x1Pos :y1Pos];
	[self drawStem:x1Pos :y1Pos :pointSize];
	[DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - EFLAG_OFFSET : pointSize];
}
/*********************************************/
- (void)drawThirty:(float)x1Pos :(float)y1Pos :(int)dots
{
    [DRAWER setMusicFont:pointSize];
    int wFont = [DRAWER musicFont];
	float y2Pos = y1Pos+pointSize;
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0); 
	if (dots) [self drawDots:x1Pos :y1Pos :dots];
	[self drawHead:x1Pos :y1Pos];
	[self drawStem:x1Pos :y1Pos :pointSize];
	[DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - EFLAG_OFFSET : pointSize];
	[DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - (TUPLET_UP_EXT_FLAG + yOffsetAbove) : pointSize];
}
/*********************************************/
- (void)drawSixty:(float)x1Pos :(float)y1Pos :(int)dots
{
    [DRAWER setMusicFont:pointSize];
    int wFont = [DRAWER musicFont];
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0);
	float y2Pos = y1Pos+pointSize;
	if (dots) [self drawDots:x1Pos :y1Pos :dots];
	[self drawHead:x1Pos :y1Pos];
	[self drawStem:x1Pos :y1Pos :pointSize];
	[DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - EFLAG_OFFSET : pointSize];
	[DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - (TUPLET_UP_EXT_FLAG + yOffsetAbove) : pointSize];
	[DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - (TUPLET_UP_EXT_FLAG2 + yOffsetAbove) : pointSize];
}
/*********************************************/
- (void)drawOneTwenty:(float)x1Pos :(float)y1Pos :(int)dots
{
    [DRAWER setMusicFont:pointSize];
    int wFont = [DRAWER musicFont];
	float yOffsetAbove = (wFont == SONATA_FONT || wFont == SONATASTD_FONT ?  pointSize * .08 : 0.0); 
	float y2Pos = y1Pos+pointSize;
	if (dots) [self drawDots:x1Pos :y1Pos :dots];
	[self drawHead:x1Pos :y1Pos];
	[self drawStem:x1Pos :y1Pos :pointSize];
	
	[DRAWER placeMusicCharCodeAt:CG_SFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - EFLAG_OFFSET : pointSize];
	[DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - (TUPLET_UP_EXT_FLAG + yOffsetAbove) : pointSize];
	[DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - (TUPLET_UP_EXT_FLAG2 + yOffsetAbove) : pointSize];
	[DRAWER placeMusicCharCodeAt:CG_EXTFLAGUP : 1 : x1Pos - NOTEHALFWIDTH : y2Pos - (TUPLET_UP_EXT_FLAG333 + yOffsetAbove) : pointSize];
}
/*********************************************/
- (void)drawStem:(float)x1Pos :(float)y1Pos :(float)height
{
    [DRAWER drawRLineWithWidth:x1Pos + NOTEHALFWIDTH : y1Pos : 0.0 : height : STEMWIDTH];
}
/*********************************************/
#define DOT_OFF (pointSize * .25)

- (void)drawDots:(float)x1Pos :(float)y1Pos :(int)dots
{
	int i;
    float yDot = y1Pos + 2.0;
	float xDot = x1Pos + DOT_OFF;
    for (i = 0; i < dots; i++) {
        [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : xDot : yDot : pointSize];
        xDot += DOT_ADD_X;
    }
}
/*********************************************/
- (void)drawHead:(float)xPos :(float)yPos
{
	[DRAWER placeMusicCharCodeAt:CG_QUARTERHEAD : 1 : xPos - NOTEHALFWIDTH : yPos : pointSize];
}
/*******************************/
- (void)drawWholeRest:(float)x1 :(float)y1 :(int)dots
{
	if (dots) [self drawDots:x1 :y1 :dots];
	[DRAWER placeMusicCharCodeAt:CG_WHOLEREST : 1 : x1- WR_SHIFTX : y1 : pointSize];
}
/*******************************/
- (void)drawHalfRest:(float)x1 :(float)y1 :(int)dots
{
	if (dots) [self drawDots:x1 :y1 :dots];
	[DRAWER placeMusicCharCodeAt:CG_WHOLEREST : 1 : x1- HR_SHIFTX : y1 + HR_YOFFSET : pointSize];
}
/*******************************/
- (void)drawQuarterRest:(float)x1 :(float)y1 :(int)dots
{
	if (dots) [self drawDots:x1 :y1 :dots];
	[DRAWER placeMusicCharCodeAt:CG_QUARTERREST : 1 : x1 - QR_SHIFTX : y1 : pointSize];
}
/*******************************/
- (void)drawEighthRest:(float)x1 :(float)y1 :(int)dots
{
	if (dots) [self drawDots:x1 :y1 :dots];
	[DRAWER placeMusicCharCodeAt:CG_EIGHTHREST : 1 : x1 - ER_SHIFTX :y1 + ER_YOFFSET : pointSize];
}
/*******************************/
- (void)drawSixteenRest:(float)x1 :(float)y1 :(int)dots
{
	if (dots) [self drawDots:x1 :y1 :dots];
	[DRAWER placeMusicCharCodeAt:CG_SIXTEENREST : 1 :  x1 - SR_SHIFTX :y1 + SR_YOFFSET : pointSize];
}
/*******************************/
- (void)drawThirtyRest:(float)x1 :(float)y1 :(int)dots
{
	if (dots) [self drawDots:x1 :y1 :dots];
	[DRAWER placeMusicCharCodeAt:CG_THIRTYREST : 1 : x1 - TR_SHIFTX : y1 + TR_YOFFSET : pointSize];
}
/*******************************/
- (void)drawSixtyRest:(float)x1 :(float)y1 :(int)dots
{
	if (dots) [self drawDots:x1 :y1 :dots];
	[DRAWER placeMusicCharCodeAt:CG_SIXTYREST : 1 : x1 - SFR_SHIFTX : y1 + SFR_YOFFSET : pointSize];
}
/*******************************/
- (void)drawOneTwentyRest:(float)x1 :(float)y1 :(int)dots
{
	if (dots) [self drawDots:x1 :y1 :dots];
	[DRAWER placeMusicCharCodeAt:CG_128REST : 1 :  x1 - OTR_SHIFTX : y1 + OTR_YOFFSET : pointSize];
}
/****************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/****************************/
@end
