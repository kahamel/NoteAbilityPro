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
	interface for Tuplet  (subClass of View)
*************/
/*********************************************************************/
#import <AppKit/NSView.h>
@class Controller;
/*********************************************************************/
@interface TupletView:NSView
{
	IBOutlet Controller *controller;
	IBOutlet NSTextField *mainTuplet;
	IBOutlet NSTextField *mainInTimeOf;	
	IBOutlet NSMatrix	*buttons;
	IBOutlet NSTextField *value1;
	IBOutlet NSTextField *value2;
	IBOutlet NSTextField *value3;
	IBOutlet NSTextField *value4;
	IBOutlet NSTextField *value5;
	IBOutlet NSTextField *value6;
	IBOutlet NSTextField *inTime1;
	IBOutlet NSTextField *inTime2;
	IBOutlet NSTextField *inTime3;
	IBOutlet NSTextField *inTime4;
	IBOutlet NSTextField *inTime5;
	IBOutlet NSTextField *inTime6;
	IBOutlet NSStepper *tupletIncrement;
	IBOutlet NSStepper *inTimeOfIncrement;
	IBOutlet NSStepper *stepper1;
	IBOutlet NSStepper *stepper2;
	IBOutlet NSStepper *stepper3;
	IBOutlet NSStepper *stepper4;
	IBOutlet NSStepper *stepper5;
	IBOutlet NSStepper *stepper6;
	IBOutlet NSStepper *stepper11;
	IBOutlet NSStepper *stepper12;
	IBOutlet NSStepper *stepper13;
	IBOutlet NSStepper *stepper14;
	IBOutlet NSStepper *stepper15;
	IBOutlet NSStepper *stepper16;
	NSMutableArray *eList;
}
/*********************************************************************/

- (id)initWithFrame:(NSRect)frameRect;
- (IBAction)doIncrementWith:(id)sender;
- (IBAction)updateTuplet:(id)sender;
- (IBAction)clearTuplet:(id)sender;
- (IBAction)changeTuplet:(id)sender;
- (IBAction)loadNextTuplet:(id)sender;
- (IBAction)updateButton:(id)sender;
- (IBAction)transferMainTuplet:(id)sender;
- (void)enableButtons;
- (void)gatherData;
- (void)setNestedValue:(int)tValue inRow:(int)whichRow;
- (void)drawBaseTuplet;
- (void)drawNestedTuplets;
- (void)drawNestFrom:(int)start to:(int)end with:(int)row;
- (void)drawStem:(float)x1Pos :(float)y1Pos :(float)height;
- (void)drawHead:(float)xPos :(float)yPos;
- (void)drawDots:(float)x1Pos :(float)y1Pos :(int)dots;
- (void)drawChordWith:(id)image :(float)x1Pos :(float)y1Pos;
- (void)drawDoubleWhole:(float)x1Pos :(float)y1Pos :(int)dots;
- (void)drawWhole:(float)x1Pos :(float)y1Pos :(int)dots;
- (void)drawHalf:(float)x1Pos :(float)y1Pos :(int)dots;
- (void)drawQuarter:(float)x1Pos :(float)y1Pos :(int)dots;
- (void)drawEighth:(float)x1Pos :(float)y1Pos :(int)dots;
- (void)drawSixteen:(float)x1Pos :(float)y1Pos :(int)dots;
- (void)drawThirty:(float)x1Pos :(float)y1Pos :(int)dots;
- (void)drawSixty:(float)x1Pos :(float)y1Pos :(int)dots;
- (void)drawOneTwenty:(float)x1Pos :(float)y1Pos :(int)dots;

- (void)drawWholeRest:(float)x1 :(float)y1 :(int)dots;
- (void)drawHalfRest:(float)x1 :(float)y1 :(int)dots;
- (void)drawQuarterRest:(float)x1 :(float)y1 :(int)dots;
- (void)drawEighthRest:(float)x1 :(float)y1 :(int)dots;
- (void)drawSixteenRest:(float)x1 :(float)y1 :(int)dots;
- (void)drawThirtyRest:(float)x1 :(float)y1 :(int)dots;
- (void)drawSixtyRest:(float)x1 :(float)y1 :(int)dots;
- (void)drawOneTwentyRest:(float)x1 :(float)y1 :(int)dots;
- (int)valueFromRow:(int)row;
- (int)inTimeFromRow:(int)row;
- (void)buildNestedTupletFrom:(int)start toEnd:(int)end with:(int)row;
- (void)disableButtons;
- (void)updateInTime:(int)tag :(int)value;
- (void)clearTupletNumbers;
- (void)makeTuplet:(int)tValue :(int)inTime;
/*********************************************************************/
@end
