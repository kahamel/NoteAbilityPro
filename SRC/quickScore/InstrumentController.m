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



#import "InstrumentController.h"
#import "InstrumentData.h"
#import "QuickScoreController.h"
#import "EnsembleView.h"
#import "NWAll.h"


/*********************************/
@implementation InstrumentController
/*********************************/
- (id)init
{
	self = [super init];
	if (self) {
        [[NSBundle mainBundle] loadNibNamed:@"EnsembleCell" owner:self topLevelObjects:nil];
 		data = [[InstrumentData alloc] init];
	}
	return self;
}	
/*********************************/
- (void)setAttributesFor:(int)sNum :(int)cat :(int)item
{
	if (!data) data = [[InstrumentData alloc] init];
	[data getAttributesFrom:cat :item];
	[staffNumber setIntValue:sNum];
	[label setStringValue:[data label]];
	[abbrev setStringValue:[data abbreviation]];
	[keyMenu selectItemWithTag:[data key]];	
	[patchName setStringValue:[data instrumentName]];
	[self setTranspositionFrom:[data transposition]];
}
/*********************************/
- (void)setAttributesUsing:(InstrumentData *)theData :(int)sNum
{
	data = [theData copy];  // probably don't need a copy here
	[staffNumber setIntValue:sNum];
	[label setStringValue:[data label]];
	[abbrev setStringValue:[data abbreviation]];
	[keyMenu selectItemWithTag:[data key]];	
	[patchName setStringValue:[data instrumentName]];
	[self setTranspositionFrom:[data transposition]];
}	

/*********************************/
- (void)setTranspositionFrom:(int)t
{
	int whichItem = 0;
    if (t > 12) whichItem = 2;
    else if (t > 0) whichItem = 1;
    else if (t > -12) whichItem = 0;
    else if (t > -24) whichItem = -1;
    else whichItem = -2;
	[octaveMenu selectItemWithTag:whichItem];
}
/*********************************/
- (void)setStaffNumTo:(int)sNum
{
	[staffNumber setIntValue:sNum];
}
/*********************************/
- (int)numStaves
{
	if (!data) return 0;
	else return [data numStaves];
}
/*********************************/
- (IBAction)doDelete:(id)sender
{
	[[CONTROLLER quickScoreController] deleteInstrument:[staffNumber intValue]];
	
}
/*********************************/
- (IBAction)shiftPosition:(id)sender
{
	int tag = (int)[(NSButton *)sender tag];
	int num = [staffNumber intValue];
	[[CONTROLLER quickScoreController] doEnsembleShift:num - 1 :tag];
}
/*********************************/
- (IBAction)deleteLabel:(id)sender
{
	int tag = (int)[(NSButton *)sender tag];
	if (tag == 0) {
		[label setStringValue:@""];
	}
	else {
		[abbrev setStringValue:@""];
	}
}
/*********************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
	    [aCoder encodeObject:data forKey:@"data"];
	}
	else {
 		[aCoder encodeObject:data];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
		data = [aDecoder decodeObjectForKey:@"data"];
 	}
	else {
        data  = [aDecoder decodeObject];
	}
	return self;
}
- (id)copyWithZone:(NSZone *)zone
{
    InstrumentController *newObj = [[InstrumentController allocWithZone:zone] init];
    [newObj setData:data];
    return newObj;
}
/*********************************/
- (void)setData:(InstrumentData *)d 
{
	data = [d copy];
}
/*********************************/
- (NSView *)view { return view; }
- (InstrumentData *)data { return data; }
- (NSTextField *)labelOutlet { return label; }
- (NSTextField *)abbrevOutlet { return abbrev; }
/*********************************/
- (void)dealloc
{
}
/*********************************/
@end
