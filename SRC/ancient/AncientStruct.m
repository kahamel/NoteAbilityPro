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



#import "AncientStruct.h"
#import "AncientDefs.h"
#import "RoutineCodes.h"
#import "NWAll.h"



@implementation AncientStruct

- (id)init
{
    self = [super init];
    if (self) {
 		scaleDegree = 1;
		noteType = 4;
        pitch = 0;
        circleType = NO_CIRCLE;
        addition = NO_ADDITION;
        ancientAccidental = NOACC;
    }
    return self;
}
- (void)setPitch:(int)p { pitch = p; }
- (int)pitch { return pitch; }
- (void)setCircleType:(int)cType { circleType = cType; }
- (int)circleType { return circleType; }
- (void)setAddition:(int)p { addition = p; }
- (int)addition { return addition; }
- (void)setHasTie:(BOOL)yesOrNo { hasTie = yesOrNo; }
- (BOOL)hasTie { return hasTie; }

/************************/
- (void)setScaleDegree:(int)sd { scaleDegree = sd; }
- (int)scaleDegree { return scaleDegree; }
/************************/
- (void)setNoteType:(int)nt {noteType = nt; }
- (int)noteType {return noteType;}
/************************/
- (void)setAncientAccidental:(int)ca { ancientAccidental = ca; }
- (int)ancientAccidental { return ancientAccidental; }

/************************/
- (int)numQuarters {
	if (noteType == 0) return 4;
	else if (noteType == 1) return 3;
	else if (noteType == 2) return 2;
	else return 1;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
	    [aCoder encodeInt:scaleDegree forKey:@"scaleDegree"];
	    [aCoder encodeInt:noteType forKey:@"noteType"];
	    [aCoder encodeInt:pitch forKey:@"pitch"];
        [aCoder encodeInt:circleType forKey:@"circleType"];
        [aCoder encodeInt:addition forKey:@"addition"];
        [aCoder encodeInt:ancientAccidental forKey:@"ancientAccidental"];
        [aCoder encodeBool:hasTie forKey:@"hasTie"];
	}
	else {
        [aCoder encodeValuesOfObjCTypes:"iiiiiic",&scaleDegree, &noteType, &pitch, &circleType, &addition, &ancientAccidental, &hasTie];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
     	scaleDegree = [aDecoder decodeIntForKey:@"scaleDegree"];
        noteType = [aDecoder decodeIntForKey:@"noteType"];
        pitch = [aDecoder decodeIntForKey:@"pitch"];
        circleType = [aDecoder decodeIntForKey:@"circleType"];
        addition = [aDecoder decodeIntForKey:@"addition"];
        ancientAccidental = [aDecoder decodeIntForKey:@"ancientAccidental"];
        hasTie = [aDecoder decodeIntForKey:@"hasTie"];
	}
	else {
        [aDecoder decodeValuesOfObjCTypes:"iiiiiic",&scaleDegree, &noteType, &pitch, &circleType, &addition, &ancientAccidental, &hasTie];
    }
    return self;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    AncientStruct *newObj = [[AncientStruct allocWithZone:zone] init];
    [newObj setScaleDegree:scaleDegree];
    [newObj setNoteType:noteType];
    [newObj setPitch:pitch];
    [newObj setCircleType:circleType];
    [newObj setAddition:addition];
    [newObj setAncientAccidental:ancientAccidental];
    [newObj setHasTie:hasTie];
    return newObj;
}
/*******************************/
- (void)dealloc
{
}
@end
