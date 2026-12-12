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
implementation of SetupData (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "CustomKeySig.h"
/*********************************************************************/
#define NUM_CUSTOM_SLIDER_VALUES 12
static int mapAccidentals[NUM_CUSTOM_SLIDER_VALUES] = {1,2,3,4,5,6,0,1,2,3,4,5};
#define CUSTOM_ACC_TYPES 9
static int typeToAcc[CUSTOM_ACC_TYPES] = {DBLFLAT, FLAT, NATURAL, SHARP, DBLSHARP, THREEQ_FLAT, ONEQ_FLAT, ONEQ_SHARP, THREEQ_SHARP};
/*********************************************************************/

@implementation CustomKeySig

/*********************************************************************/
- (id)init
{
	int i;
	for (i = 0; i < NUM_CUSTOM_ACCS; i++) {
		accArray[i].accType = NO_CUSTOM_ACC;
		accArray[i].accPitch = NO_CUSTOM_PITCH;
		accTable[i] = 0;			// set table for no accidentals
	}	
    return [super init];
}
/*********************************************************************/
- (void)clearAccArray
{
	int i;
	for (i = 0; i < NUM_CUSTOM_ACCS; i++) {
		accArray[i].accType = NO_CUSTOM_ACC;
		accArray[i].accPitch = NO_CUSTOM_PITCH;
		accTable[i] = 0;						// set table for no accidentals
	}		
}
/*********************************************************************/
- (void)setAccArrayAt:(int)index :(int)type :(int)pitch
{
	if (index < NUM_CUSTOM_ACCS) {
		accArray[index].accType = type;
		accArray[index].accPitch = pitch;
		if (type != NO_CUSTOM_ACC) accTable[ mapAccidentals[pitch] ] = typeToAcc[type];
	}
}
/*********************************************************************/
- (int)getAccidentalType:(int)index
{
	if (index >= STEPS_PER_OCTAVE) index = 0;
	return accTable[index];
}	
/*********************************************************************/
- (int)keySigWidth
{
	int count = 0;
	while (accArray[count].accType != NO_CUSTOM_ACC && count < NUM_CUSTOM_ACCS) {	
		count++;		
	}
	return count;
}
/*********************************************************************/
- (CustomAccArray *)getAccArray
{
	return &accArray;
}
/*********************************************************************/
- (id)copyWithZone:(NSZone *)zone
{
	int i, type, pitch;
    CustomKeySig *newObj = [[CustomKeySig allocWithZone:zone] init];
	for (i = 0; i <  NUM_CUSTOM_ACCS; ++i) {
		type = accArray[i].accType;
		pitch = accArray[i].accPitch;
		[newObj setAccArrayAt:i :type :pitch];
	}	
	return newObj;
}
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	int i;
	if ([CONTROLLER importFromIPad] == YES) {    
		for (i = 0; i < NUM_CUSTOM_ACCS; ++i) {
			accArray[i].accType = [aDecoder decodeIntForKey:[NSString stringWithFormat:@"accType_%d", i]];
			accArray[i].accPitch = [aDecoder decodeIntForKey:[NSString stringWithFormat:@"accPitch_%d", i]];
		}
	}
	else {
    	[aDecoder decodeArrayOfObjCType:"ii" count:NUM_CUSTOM_ACCS  at:&accArray];
		for (i = 0; i < NUM_CUSTOM_ACCS; ++i) {
			if (accArray[i].accType != NO_CUSTOM_ACC) accTable[ mapAccidentals[accArray[i].accPitch] ] = typeToAcc[accArray[i].accType];
		}
	}
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	int i;
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		for (i = 0; i < NUM_CUSTOM_ACCS; ++i) {
			[aCoder encodeInt:accArray[i].accType forKey:[NSString stringWithFormat:@"accType_%d", i ]];
			[aCoder encodeInt:accArray[i].accPitch forKey:[NSString stringWithFormat:@"accPitch_%d", i ]];
		}
	}
	else {
	 	[aCoder encodeArrayOfObjCType:"ii" count:NUM_CUSTOM_ACCS at:&accArray];
	}
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC CustomKeySig\n");
#endif	
}
/*********************************************************************/
@end
