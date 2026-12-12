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

/************
CONTENTS OF FILE:
implementation of BeatPoint (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "SystemStruct.h"
/*********************************************************************/

@implementation SystemStruct

/*********************************************************************/


- (id)init
{
    self = [super init];
    if (self) {
        numMeasures = 0;
        startingMeasure = NO_SYSTEM;
        isLastSystem = NO;
        leftIndent = NO_MARGIN;
        rightIndent = NO_MARGIN;
        topDistance = NO_MARGIN;
        staffDistanceArray = [[NSMutableArray alloc] initWithCapacity:2];
        [staffDistanceArray addObject:[NSNumber numberWithFloat:0.0]];
        hiddenStaffArray = [[NSMutableArray alloc] initWithCapacity:2];
        shownStaffArray = [[NSMutableArray alloc] initWithCapacity:2];
    }
	return self;
}

// we only store the distances between staves in the system -- not the inital distance above the first staff --
// that would be strored in the system top distance....  when staff number 0 is requested -- the value should always be 0.0

/*******************************/
- (void)setStartingMeasure:(int)sm { startingMeasure = sm; }
- (int)startingMeasure { return startingMeasure; }
- (void)setNumMeasures:(int)nm { numMeasures = nm; }
- (int)numMeasures { return numMeasures; }
- (void)setIsLastSystem:(BOOL)yesOrNo { isLastSystem = yesOrNo; }
- (BOOL)isLastSystem { return isLastSystem; }
- (void)setLeftIndent:(float)lm { leftIndent = lm; }
- (float)leftIndent { return leftIndent; }
- (void)setRightIndent:(float)rm { rightIndent = rm; }
- (float)rightIndent { return rightIndent; }
- (void)setTopDistance:(float)td { topDistance = td; }
- (float)topDistance { return topDistance; }
/*******************************/
- (void)setStaffDistanceAbove:(int)staffNum with:(float)value
{
	NSNumber *distance;
	while ([staffDistanceArray count] < staffNum) {
		[staffDistanceArray addObject:[NSNumber numberWithFloat:NO_MARGIN]]; 
	}
	distance = [NSNumber numberWithFloat:value];
	if (staffNum < [staffDistanceArray count]) [staffDistanceArray replaceObjectAtIndex:staffNum withObject:distance];
	else [staffDistanceArray addObject:distance];
}
/*******************************/
- (float)staffDistanceAbove:(int)whichStaff
{
	if (whichStaff > [staffDistanceArray count] - 1) return NO_MARGIN;
	else return [[staffDistanceArray objectAtIndex:whichStaff] floatValue];
}
/*******************************/
- (void)hideShowStaff:(int)hStaff :(BOOL)onOff
{
	if (onOff) [shownStaffArray addObject:[NSNumber numberWithInt:hStaff]];
	else [hiddenStaffArray addObject:[NSNumber numberWithInt:hStaff]];
}
/*******************************/
- (int)isStaffChanged:(int)whichStaff
{
	NSNumber *num;
	if (![hiddenStaffArray count] && ![shownStaffArray count]) return NO_CHANGE;
	NSEnumerator *enum1 = [hiddenStaffArray objectEnumerator];
	while ((num = [enum1 nextObject])) {
		if ([num intValue] == whichStaff) return CHANGE_TO_HIDDEN;
	}
	enum1 = [shownStaffArray objectEnumerator];
	while ((num = [enum1 nextObject])) {
		if ([num intValue] == whichStaff) return CHANGE_TO_SHOWN;
	}
	return NO_CHANGE;	
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC SystemStruct\n");
#endif	
}
/*******************************/
@end
