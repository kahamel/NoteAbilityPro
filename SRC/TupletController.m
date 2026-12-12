/*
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
 */

#import "TupletController.h"
#import "DurView.h"
#import "NWAll.h"

@implementation TupletController


/************************************/
- (IBAction)formNestedTuplet:(id)sender
{
	int baseTuplet = [baseTupletOutlet intValue];
	int baseInTimeOf =  [baseInTimeOfOutlet intValue];
	int nestedTuplet = [nestedTupletOutlet intValue];
	int nestedInTimeOf =  [nestedInTimeOfOutlet intValue];
	
	NSLog(@"we really have to recalculate the nestedInTimeOf value here\n");
	// look at the actual number ratio between the base and nested inTimeOf...
	[[CONTROLLER editor] formNestedTupletUsing:baseTuplet :baseInTimeOf :nestedTuplet :nestedInTimeOf];
	[[NSApp mainWindow] makeKeyAndOrderFront:self];

}
/************************************/
- (IBAction)receiveDuration:(id)sender
{
	NSInteger tag = [(NSButton *)sender tag];
	switch(tag) {
		case 2: [nestedDurationOutlet incrementDuration]; break;
		case 3: [nestedDurationOutlet decrementDuration]; break;
		case 6: [baseDurationOutlet incrementDuration]; break;
		case 7: [baseDurationOutlet decrementDuration]; break;
	}
	[self doCalculation];
}
/************************************/
- (IBAction)receiveNumber:(id)sender
{
	NSInteger tag = [(NSButton *)sender tag];
	switch(tag) {
		case 0: [nestedTupletOutlet setIntValue: [sender intValue]]; break;
		case 1: [nestedInTimeOfOutlet setIntValue: [sender intValue]]; break;
		case 4: [baseTupletOutlet setIntValue: [sender intValue]]; break;
		case 5: [baseInTimeOfOutlet setIntValue: [sender intValue]]; break;
	}
	[self doCalculation];

}
/************************************/
- (void)doCalculation
{
	int baseTuplet = [baseTupletOutlet intValue];
	int baseInTimeOf =  [baseInTimeOfOutlet intValue];
	int baseDur = [baseDurationOutlet currentDuration];
	int nestedTuplet = [nestedTupletOutlet intValue];
	int nestedInTimeOf =  [nestedInTimeOfOutlet intValue];
	float calcTuplet;
	float calcInTime;
	calcTuplet = (baseTuplet * nestedTuplet);
	calcInTime = (baseInTimeOf * nestedInTimeOf);
	if (nestedTuplet > nestedInTimeOf * 8) {
		calcInTime = calcInTime * 8;
		baseDur = baseDur / 8;
	}
	if (nestedTuplet > nestedInTimeOf * 4) {
		calcInTime = calcInTime * 4;
		baseDur = baseDur / 4;
	}
	if (nestedTuplet > nestedInTimeOf * 2) {
		calcInTime = calcInTime * 2;
		baseDur = baseDur / 2;
	}
	[totalTupletOutlet setIntValue:calcTuplet];
	[totalInTimeOfOutlet setIntValue:calcInTime];
	[totalDurationOutlet setNewDuration:baseDur];
	
//	NSLog(@" base %d %d %d  nest %d %d\n", baseTuplet, baseInTimeOf, baseDur, nestedTuplet, nestedInTimeOf);
}
/************************************/
- (IBAction)transferBase:(id)sender
{
	ScoreView *score = SCORE;
	if (score) {
		[[score scoreTuplet1Form] setIntValue:[baseTupletOutlet intValue]];
		[[score scoreTuplet2Form] setIntValue:[baseInTimeOfOutlet intValue]];
		[[score scoreTupletOutlet] setIntValue:1];
		[score doScoreTuplet:[score scoreTupletOutlet]];
		[score setScoreNoteKindFrom:[baseDurationOutlet currentDuration]];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}
}
/************************************/
- (IBAction)transferNested:(id)sender
{
	ScoreView *score = SCORE;
	if (score) {
		[[score scoreTuplet1Form] setIntValue:[totalTupletOutlet intValue]];
		[[score scoreTuplet2Form] setIntValue:[totalInTimeOfOutlet intValue]];
		[[score scoreTupletOutlet] setIntValue:1];
		[score doScoreTuplet:[score scoreTupletOutlet]];
		[score setScoreNoteKindFrom:[totalDurationOutlet currentDuration]];
		[[NSApp mainWindow] makeKeyAndOrderFront:self];
	}
}
/************************************/
- (IBAction)openTupletPanel:(id)sender
{
	if ([tupletPanel isVisible]) {
		[tupletPanel orderOut:self];
	}
	else {
		[tupletPanel orderFront:sender];
	}	
}
/**********************************/
- (void)awakeFromNib
{
	[self doCalculation];
	
}

/************************************/
@end
