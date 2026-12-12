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
CONTENTS OF FILE:	implementation of ClefType (subClass of Object)
*************/
/*********************************************************************/
#import "AntescofoType.h"
#import "Utilities.h"
#import "RoutineCodes.h"
#import "Controller.h"

/******************************/

@implementation AntescofoType

/******************************/
- (id)init
{
    self = [super init];
    if (self) {
        pitchList = [[NSMutableArray alloc] initWithCapacity:2];
        asType = AS_NO_TYPE;
        message = nil;
        trillList = [[NSMutableArray alloc] initWithCapacity:2];
        multiTrill = NO;
        tuplet = 1;
        inTimeOf = 1;
    }
    return self;
}
/******************************/
- (void)setASType:(int)theType { asType = theType; }
/******************************/
- (int)asType { return asType; }
- (void)setStartPos:(float)st { startPos = st; }
- (float)startPos { return startPos; }
- (void)setDuration:(float)dur { duration = dur; }
- (float)duration { return duration; }
- (int)pitchCount { return (int)[pitchList count]; }
- (int)getPitchAt:(int)index { return [[pitchList objectAtIndex:index] intValue]; }
- (BOOL)hasFermata { return hasFermata; }
- (void)setHasFermata:(BOOL)yesOrNo { hasFermata = yesOrNo; }
- (float)endPos { return durRound(startPos + duration); }
- (NSString *)message { return message; }
- (int)trillCount { return (int)[trillList count]; }
- (int)getTrillAt:(int)index { return [[trillList objectAtIndex:index] intValue]; }
- (void)setMultiTrill:(BOOL)yesOrNo { multiTrill = yesOrNo ; }
- (BOOL)multiTrill { return multiTrill; }
- (void)setTupletValue:(int)tp { tuplet = tp; }
- (void)setInTimeOf:(int)ito { inTimeOf = ito; }
- (int)tupletValue { return tuplet; }
- (int)inTimeOf { return inTimeOf; } 

/******************************/
- (int)trillInterval
{
	if (![trillList count]) return 0;
	else return [[trillList objectAtIndex:0] intValue];
}
/******************************/
- (void)setTrillInterval: (int)trill
{
	[trillList addObject:[NSNumber numberWithInt:trill]];
}
/******************************/
- (void)setYPos:(float)y { yPos = y; }
- (float)yPos { return yPos; }

/******************************/
- (void)setMessage:(NSString *)antescofoMessage
{	
	message = [NSString stringWithString:antescofoMessage];
}
/******************************/
- (void)addPitch:(int)pitch 
{
	[pitchList addObject:[NSNumber numberWithInt:pitch]];
}
/******************************/
- (void)addTrillInterval:(int)tInterval 
{
	[trillList addObject:[NSNumber numberWithInt:tInterval]];
}

/******************************/
- (NSComparisonResult)compareWithObject:(id)otherObject
{
    NSComparisonResult result = NSOrderedSame;
    if (startPos < [otherObject startPos]) result = NSOrderedAscending; 
	else if (startPos > [otherObject startPos]) result = NSOrderedDescending;
    return result;
}
/******************************/
- (void)pushLater:(float)dur
{
	duration -= dur;
	startPos += dur;
}

/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
		asType = [aDecoder decodeIntForKey:@"asType"];   
		duration = [aDecoder decodeFloatForKey:@"duration"];   
		startPos = [aDecoder decodeFloatForKey:@"startPos"];   
		hasFermata = [aDecoder decodeBoolForKey:@"hasFermata"];   
		yPos = [aDecoder decodeFloatForKey:@"yPos"];   
		multiTrill = [aDecoder decodeBoolForKey:@"multiTrill"];   
		tuplet = [aDecoder decodeIntForKey:@"tuplet"];   
		inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];   
		pitchList = [aDecoder decodeObjectForKey:@"pitchList"];
		trillList = [aDecoder decodeObjectForKey:@"trillList"];
		message = [aDecoder decodeObjectForKey:@"message"];

	}
	else {
    	[aDecoder decodeValuesOfObjCTypes:"iffcfcii", &asType,&duration,&startPos, &hasFermata, &yPos, &multiTrill, &tuplet, &inTimeOf];
		pitchList = [aDecoder decodeObject];
		trillList = [aDecoder decodeObject];
		message = [aDecoder decodeObject];
	}
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:asType forKey:@"asType"];
		[aCoder encodeFloat:duration forKey:@"duration"];
		[aCoder encodeFloat:startPos forKey:@"startPos"];
		[aCoder encodeBool:hasFermata forKey:@"hasFermata"];
		[aCoder encodeFloat:yPos forKey:@"yPos"];
		[aCoder encodeBool:multiTrill forKey:@"multiTrill"];
		[aCoder encodeInt:tuplet forKey:@"tuplet"];
		[aCoder encodeInt:inTimeOf forKey:@"inTimeOf"];
		[aCoder encodeObject:pitchList forKey:@"pitchList"];
		[aCoder encodeObject:trillList forKey:@"trillList"];
		[aCoder encodeObject:message forKey:@"message"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iffcfcii", &asType, &duration, &startPos, &hasFermata, &yPos, &multiTrill, &tuplet, &inTimeOf];
		[aCoder encodeObject:pitchList];
		[aCoder encodeObject:trillList];
		[aCoder encodeObject:message];
	}
}
/******************************/
- (id)copyWithZone:(NSZone *)zone
{
	int i;
    AntescofoType *newObj = [[AntescofoType allocWithZone:zone] init];
    [newObj setASType:asType];
	[newObj setDuration:duration];
	[newObj setStartPos:startPos];
	[newObj setHasFermata:hasFermata];
	[newObj setYPos:yPos];
	[newObj setTupletValue:tuplet];
	[newObj setInTimeOf:inTimeOf];
	[newObj setMultiTrill:multiTrill];
	for (i = 0 ; i < [pitchList count]; ++i) {
		[newObj addPitch:[[pitchList objectAtIndex:i] intValue]];
	}
	for (i = 0 ; i < [trillList count]; ++i) {
		[newObj addTrillInterval:[[trillList objectAtIndex:i] intValue]];
	}
	if (message) [newObj setMessage:message];
    return newObj;
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC AntescofoType\n");
#endif	
	[pitchList removeAllObjects];
	[trillList removeAllObjects];
}
/******************************/
@end
