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

#import <stdio.h>
#import "NWAll.h"

/*******************************/
/*******************************/

@implementation NWSystemBarline : NWImage

/*******************************/
extern char guidoString[];
/*******************************/
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        routineCode = SYSTEMBARLINE;
        barlineList = [[NSMutableArray alloc] initWithCapacity:1];
        type = NORMAL_BL;    // now can be MENSUR_BL OR NORMAL_BL OR TICK_BL
        hasBeginRepeat = NO;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    NSEnumerator *enumerator = [barlineList objectEnumerator];
    NWBarline *bl;
    [self setColor];
    while ((bl = [enumerator nextObject])) {
        [bl drawImage];
		if (hasBeginRepeat) [bl drawBeginRepeat];
    }
}
/*******************************/
- (void)drawConductorBarline
{
    [[barlineList objectAtIndex:0] addConductor];
}
/*******************************/
- (void)setX1:(float)x1Pos
{
//    x1 = (float)(int)x1Pos;
      x1 = x1Pos;
}
/*******************************/
- (void)addBarline:(NWBarline *)theBarline
{
    [theBarline setSystemBarline:self];
    [theBarline setPointSize:pointSize];
    [barlineList addObject:theBarline];
}
/*******************************/
- (void)setBlType:(int)bType
{
    type = bType;
}
/*******************************/
- (int)barlineType
{
    return type;
}
/*******************************/
- (void)setSystem:(System *)theSystem
{
    system = theSystem;
	staffAssoc = [[system staffList] objectAtIndex:0];	  // SET THE STAFFASSOC...
}
/*******************************/
- (int)barlineTypeAt:(int)gNum
{
    NSEnumerator *enum1 = [barlineList objectEnumerator];
    id bLine;
    int sNum = [system findStaffWithGNum:gNum];
    while ((bLine = [enum1 nextObject])) {
        if ([bLine startStaff] <= sNum && [bLine endStaff] >= sNum)
            return [bLine routineCode];
    }
    return BARLINE;
}
/*******************************/
- (System *)system
{
    return system;
}
/*******************************/
- (void)deleteStaff:(int)sNum
{
    NSInteger i = [barlineList count];
    while (i--) {
        if ([[barlineList objectAtIndex:i]startStaff] == sNum
            && [[barlineList objectAtIndex:i] endStaff] == sNum) {
            [barlineList removeObjectAtIndex:i];
        }
        else {
            if ([[barlineList objectAtIndex:i]startStaff] > sNum)
                [[barlineList objectAtIndex:i] decStartStaff];
            if ([[barlineList objectAtIndex:i] endStaff] >= sNum)
                [[barlineList objectAtIndex:i] decEndStaff];
        }
    }
}
/*******************************/
- (void)barlineWithAbove:(int)sNum
{
    NSEnumerator *enum1 = [barlineList objectEnumerator];
    id bLine;
    if (sNum < 1) sNum = 1;
    while ((bLine = [enum1 nextObject])) {
        if ([bLine endStaff] >= sNum - 1) {
            [bLine incEndStaff];
        }
        if ([bLine startStaff] >= sNum) {
            [bLine incStartStaff];
        }
    }
}
/*******************************/
- (void)barlineWithBelow:(int)sNum
{
    NSEnumerator *enum1 = [barlineList objectEnumerator];
    id bLine;
    while ((bLine = [enum1 nextObject])) {
        if ([bLine startStaff] > sNum) {
            [bLine incStartStaff];
        }
        if ([bLine endStaff] >= sNum) {
            [bLine incEndStaff];
        }
    }
}
/*******************************/
- (void)adjustBarlinesAfter:(int)sNum
{
    NSEnumerator *enum1 = [barlineList objectEnumerator];
    id bLine;
    while ((bLine = [enum1 nextObject])) {
        if ([bLine startStaff] >= sNum) {
            [bLine incStartStaff];
        }
        if ([bLine endStaff] >= sNum) {
            [bLine incEndStaff];
        }
    }
}
/*******************************/
- (NSMutableArray *)barlineList
{
    return barlineList;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    NSEnumerator *enum1 = [barlineList objectEnumerator];
    id bLine;
    while ((bLine = [enum1 nextObject])) {
        [bLine writeNWImage:outStream];
    }
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore :(System *)theSystem
{
    NSEnumerator *enum1 = [barlineList objectEnumerator];
    id bLine;
    score = theScore;
    system = theSystem;
    staffAssoc = [theSystem topStaff];
     while ((bLine = [enum1 nextObject]))  {
        [bLine setNAScore:theScore];
        [bLine setSystemBarline:self];
    }
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:type forKey:@"type"];
	    [aCoder encodeObject:barlineList forKey:@"barlineList"];
	    [aCoder encodeBool:hasBeginRepeat forKey:@"hasBeginRepeat"];
	}
	else {
		[aCoder encodeValueOfObjCType:"i" at:&type];
		[aCoder encodeObject:barlineList];
		[aCoder encodeValueOfObjCType:"c" at:&hasBeginRepeat];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		type = [aDecoder decodeIntForKey:@"type"];
		barlineList = [aDecoder decodeObjectForKey:@"barlineList"];
		if (activity == OPENING_FILE && rVersion < 242) hasBeginRepeat = NO;
		else hasBeginRepeat = [aDecoder decodeBoolForKey:@"hasBeginRepeat"];
	}
	else {
		[aDecoder decodeValueOfObjCType:"i" at:&type];
		barlineList = [aDecoder decodeObject];
		system = nil;
		if (activity == OPENING_FILE && rVersion < 242) hasBeginRepeat = NO;
		else [aDecoder decodeValuesOfObjCTypes:"c", &hasBeginRepeat];
	}
    return self;
}
/*******************************/
- (float)beatPos
{
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:measureNum];
    beatPos = (float)[mInfo numBeats];
    return beatPos;
}
/*******************************/
- (NSRect)getEraseRect
{
    float xPos = [[barlineList objectAtIndex:0] x1];
    float y2Pos = [[barlineList objectAtIndex:0] y2];
    float y1Pos = [[barlineList lastObject] y1];
    NSRect theRect = NSMakeRect(xPos-(pointSize*.25),y1Pos-(pointSize*.25),pointSize*.5,
         (y2Pos-y1Pos)+(pointSize*.5));
    return theRect;
}
/*******************************/
- (void)buildGuidoInVoice:(NSMutableString *)stream :(int)vNum
{
    int sNum = vNum / [score voicesPerStaff];
    int bType = [self barlineTypeAt:sNum];
    int mNum = measureNum + 2;
    switch (bType) {
        case BARLINE: sprintf((char *)guidoString, "\n\\bar<%d>\n", mNum); break;
        case DOUBLEBARLINE: sprintf((char *)guidoString, "\n\\doubleBar<%d>\n", mNum); break;
        case THINDOUBLEBARLINE: sprintf((char *)guidoString, "\n\\thinDoubleBar<%d>\n", mNum); break;
        case DOTTEDBARLINE: sprintf((char *)guidoString, "\n\\dottedBar<%d>\n", mNum); break;
        case REPEATSTART: sprintf((char *)guidoString, "\n\\repeatBeginBar<%d>\n", mNum); break;
        case REPEATEND: sprintf((char *)guidoString, "\n\\repeatEndBar<%d>\n", mNum); break;
        case REPEATBOTH: sprintf((char *)guidoString, "\n\\repeatBothBar<%d>\n", mNum); break;
        case NOBARLINE: sprintf((char *)guidoString, "\n"); break;
        default: sprintf((char *)guidoString, "\n\\bar<%d>\n", mNum); break;
    }
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)setBarlineList:(NSMutableArray *)blList { barlineList = blList; }
- (void)setHasBeginRepeat:(BOOL)yesOrNo { hasBeginRepeat = yesOrNo; }
- (BOOL)hasBeginRepeat { return hasBeginRepeat; }
- (void)toggleHasBeginRepeat { hasBeginRepeat = !hasBeginRepeat; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setBlType:type];
    [newObj setSystem:system];
    [newObj setBarlineList:barlineList];
	[newObj setHasBeginRepeat:hasBeginRepeat];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWSystemBarline *newObj = [[NWSystemBarline allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWSystemBarline\n");
#endif	
    [barlineList removeAllObjects];
}
/*******************************/

@end
