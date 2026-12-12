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


#define NO_SCALE_DEGREE -1

#import "OrnStruct.h"
#import "RoutineCodes.h"
#import "NWAll.h"


@implementation OrnStruct


@synthesize scaleDegree;
@synthesize octave;
@synthesize hookType;
@synthesize cypherAccidental;
@synthesize accBracketOn;
@synthesize pitch;


- (id)init
{
    self = [super init];
    if (self) {
        self.scaleDegree = NO_SCALE_DEGREE;
		self.octave = 0;
		self.hookType = 0;
        self.cypherAccidental = NOACC;
        self.accBracketOn = NO;
    }
    return self;
}

/************************/
- (BOOL)hasAccidental
{
	return (cypherAccidental == NOACC) ? NO: YES;
}

/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
	    [aCoder encodeInt:scaleDegree forKey:@"scaleDegree"];
	    [aCoder encodeInt:octave forKey:@"octave"];
	    [aCoder encodeInt:hookType forKey:@"hookType"];
	    [aCoder encodeInt:pitch forKey:@"pitch"];
	    [aCoder encodeInt:cypherAccidental forKey:@"cypherAccidental"];
	    [aCoder encodeBool:accBracketOn forKey:@"accBracketOn"];
	}
	else {
        [aCoder encodeValuesOfObjCTypes:"iiiiic",&scaleDegree, &octave, &hookType, &pitch, &cypherAccidental, &accBracketOn];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
     	scaleDegree = [aDecoder decodeIntForKey:@"scaleDegree"];
    	octave = [aDecoder decodeIntForKey:@"octave"];
    	pitch = [aDecoder decodeIntForKey:@"pitch"];
    	cypherAccidental = [aDecoder decodeIntForKey:@"cypherAccidental"];
    	accBracketOn = [aDecoder decodeBoolForKey:@"accBracketOn"];
	}
	else {
        [aDecoder decodeValuesOfObjCTypes:"iiiiic",&scaleDegree, &octave, &hookType, &pitch, &cypherAccidental, &accBracketOn];
     }
    return self;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    OrnStruct *newObj = [[OrnStruct allocWithZone:zone] init];
    [newObj setScaleDegree:scaleDegree];
    [newObj setOctave:octave];
    [newObj setHookType:hookType];
    [newObj setPitch:pitch];
    [newObj setCypherAccidental:cypherAccidental];
    [newObj setAccBracketOn:accBracketOn];
    return newObj;
}
/*******************************/
- (void)dealloc
{
}
/*******************************/

@end
