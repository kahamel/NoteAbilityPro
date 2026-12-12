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



#import "CypherStruct.h"
#import "RoutineCodes.h"
#import "NWAll.h"

#define MAX_SYMBOLS 5
#define NO_SYMBOL -1

@implementation CypherStruct

- (id)init {
    self = [super init];
    if (self) {
        key = 0;
		scaleDegree = 1;
		octave = 0;
		noteType = 4;
		cypherAccidental = NOACC;
        pitch = 0;
        symbols = [[NSMutableArray alloc] initWithCapacity:4];
        orn1 = nil;
        orn2 = nil;
        orn3 = nil;
        gift = nil;
        durationBar = YES;
        noteSize = 0;

    }
    return self;
}
/************************/
- (void)passOrnStruct:(OrnStruct *)orn :(int)whichOrn
{
     if (whichOrn == ORN1) orn1 = orn;
    else if (whichOrn == ORN2) orn2 = orn;
    else if (whichOrn == ORN3) orn3 = orn;
    else if (whichOrn == GIFT) gift = orn;
}
- (OrnStruct *)orn1 { return orn1; }
- (OrnStruct *)orn2 { return orn2; }
- (OrnStruct *)orn3 { return orn3; }
- (OrnStruct *)gift { return gift; }
- (NSMutableArray *)symbols { return symbols; }
- (void)setPitch:(int)p { pitch = p; }
- (int)pitch { return pitch; }
- (void)setKey:(int)k { key = k; }
- (int)key { return key; }
- (void)setNoteSize:(int)ns { noteSize = ns; }
- (int)noteSize { return noteSize; }
- (void)setDurationBar:(BOOL)db { durationBar = db; }
- (BOOL)durationBar { return durationBar; }

/************************/
- (BOOL) hasAugDot {
	if(noteType == 3 || noteType == 5 || noteType == 7) return YES;
	else return NO;
}
/************************/
- (void)setScaleDegree:(int)sd { scaleDegree = sd; }
- (int)scaleDegree { return scaleDegree; }
/************************/
- (void)setOctave:(int)oct { octave = oct; }
- (int)octave { return octave; }
/************************/
- (void)setNoteType:(int)nt {noteType = nt; }
- (int)noteType {return noteType;}
/************************/
- (void)setCypherAccidental:(int)ca { cypherAccidental = ca; }
- (int)cypherAccidental { return cypherAccidental; }
/************************/
- (void)addSymbol:(CypherSymbol *)gr
{ 
	[symbols addObject:gr];
}
/************************/
- (void)setSymbols:(NSMutableArray *)s { symbols = s; }

/************************/
- (CypherSymbol *)symbolAt:(int)index
{
    if (index < [symbols count]) return [symbols objectAtIndex:index];
    else return nil;
}

/************************/
- (BOOL)hasAccidental 
{
	return (cypherAccidental == NOACC) ? NO: YES;
}
/************************/
- (NSInteger)numQuarters {
	if (noteType == 0) return 4;
	else if (noteType == 1) return 3;
	else if (noteType == 2) return 2;
	else return 1;
}
/************************/
- (void)setAccBracketOn:(BOOL)yesOrNo { accBracketOn = yesOrNo; }
- (BOOL)accBracketOn { return accBracketOn; }
/*******************************/
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
	    [aCoder encodeInt:scaleDegree forKey:@"scaleDegree"];
	    [aCoder encodeInt:octave forKey:@"octave"];
	    [aCoder encodeInt:noteType forKey:@"noteType"];
	    [aCoder encodeInt:pitch forKey:@"pitch"];
	    [aCoder encodeInt:key forKey:@"key"];
	    [aCoder encodeInt:cypherAccidental forKey:@"cypherAccidental"];
	    [aCoder encodeBool:accBracketOn forKey:@"accBracketOn"];
        [aCoder encodeObject:orn1 forKey:@"orn1"];
        [aCoder encodeObject:orn2 forKey:@"orn2"];
        [aCoder encodeObject:orn3 forKey:@"orn3"];
        [aCoder encodeObject:gift forKey:@"gift"];
        [aCoder encodeObject:symbols forKey:@"symbols"];
	    [aCoder encodeInt:noteSize forKey:@"noteSize"];
	    [aCoder encodeBool:durationBar forKey:@"durationBar"];
	}
	else {
        [aCoder encodeValuesOfObjCTypes:"iiiiiic",&scaleDegree, &octave, &noteType, &pitch, &key, &cypherAccidental, &accBracketOn];
        [aCoder encodeObject:orn1];
        [aCoder encodeObject:orn2];
        [aCoder encodeObject:orn3];
        [aCoder encodeObject:gift];
        [aCoder encodeObject:symbols];
        [aCoder encodeValuesOfObjCTypes:"ic",&noteSize, &durationBar];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    NSInteger activity = [CONTROLLER activity];
    NSInteger rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
     	scaleDegree = [aDecoder decodeIntForKey:@"scaleDegree"];
    	octave = [aDecoder decodeIntForKey:@"octave"];
        noteType = [aDecoder decodeIntForKey:@"noteType"];
        pitch = [aDecoder decodeIntForKey:@"pitch"];
        key = [aDecoder decodeIntForKey:@"key"];
        cypherAccidental = [aDecoder decodeIntForKey:@"cypherAccidental"];
    	accBracketOn = [aDecoder decodeBoolForKey:@"accBracketOn"];
        orn1 = [aDecoder decodeObjectForKey:@"orn1"];
        orn2 = [aDecoder decodeObjectForKey:@"orn2"];
        orn3 = [aDecoder decodeObjectForKey:@"orn3"];
        gift = [aDecoder decodeObjectForKey:@"gift"];
        symbols = [aDecoder decodeObjectForKey:@"symbols"];
        if (activity == OPENING_FILE && rVersion < 338) {
            noteSize = 0;
            durationBar = YES;
        }
        else {
            noteSize = [aDecoder decodeIntForKey:@"noteSize"];
            durationBar = [aDecoder decodeBoolForKey:@"durationBar"];
        }
            
	}
	else {
        [aDecoder decodeValuesOfObjCTypes:"iiiiiic",&scaleDegree, &octave, &noteType, &pitch, &key, &cypherAccidental, &accBracketOn];
        orn1 = [aDecoder decodeObject];
        orn2 = [aDecoder decodeObject];
        orn3 = [aDecoder decodeObject];
        gift = [aDecoder decodeObject];
        symbols = [aDecoder decodeObject];
        if (activity == OPENING_FILE && rVersion < 338) {
            noteSize = 0;
            durationBar = YES;
        }
        else {
            [aDecoder decodeValuesOfObjCTypes:"ic",&noteSize, &durationBar];
        }
  }
    return self;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    CypherStruct *newObj = [[CypherStruct allocWithZone:zone] init];
    [newObj setScaleDegree:scaleDegree];
    [newObj setOctave:octave];
    [newObj setNoteType:noteType];
    [newObj setCypherAccidental:cypherAccidental];
    [newObj setAccBracketOn:accBracketOn];
    [newObj setPitch:pitch];
    [newObj setKey:key];
    [newObj setNoteSize:noteSize];
    [newObj setDurationBar:durationBar];
    [newObj passOrnStruct:[orn1 copy] :ORN1];
    [newObj passOrnStruct:[orn2 copy] :ORN2];
    [newObj passOrnStruct:[orn3 copy] :ORN3];
    [newObj passOrnStruct:[gift copy] :GIFT];
    
    [newObj setSymbols:[[NSMutableArray alloc] initWithCapacity:4]];
    NSInteger i;
    for (i = 0; i < [symbols count]; ++i) {
        [newObj addSymbol:[[symbols objectAtIndex:i] copy]];
    }
    
    return newObj;
}
/*******************************/
- (void)dealloc
{
    if (symbols) {
        [symbols removeAllObjects];
    }
}
@end
