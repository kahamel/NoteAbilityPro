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
	interface for SystemStruct (subclass of Object)
*************/
/*********************************************************************/
/*********************************************************************/

@interface SystemStruct:NSObject
{
	int startingMeasure;
	int numMeasures;
	BOOL isLastSystem;
	float leftIndent;
	float rightIndent;
	float topDistance;
	NSMutableArray *staffDistanceArray;
	NSMutableArray *hiddenStaffArray;
	NSMutableArray *shownStaffArray;

} 
/*********************************************************************/
- (id)init;

- (void)setStartingMeasure:(int)sm;
- (int)startingMeasure;
- (void)setNumMeasures:(int)nm;
- (int)numMeasures;
- (void)setIsLastSystem:(BOOL)yesOrNo;
- (BOOL)isLastSystem;
- (void)setLeftIndent:(float)lm;
- (float)leftIndent;
- (void)setRightIndent:(float)rm;
- (float)rightIndent;
- (void)setTopDistance:(float)td;
- (float)topDistance;
- (void)setStaffDistanceAbove:(int)staffNum with:(float)value;
- (float)staffDistanceAbove:(int)whichStaff;
- (void)hideShowStaff:(int)hStaff :(BOOL)onOff;
- (int)isStaffChanged:(int)whichStaff;

/*********************************************************************/
@end
