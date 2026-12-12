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

#import "NWAll.h"
/*******************************/

@implementation SystemKeySig

@synthesize clefDataList, staffList, score, mSpine;
/*******************************/

- (id)init
{
    self = [super init];
    if (self) {
        mustDraw = NO;
        keySigList = [[NSMutableArray alloc] initWithCapacity:2];
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    NSEnumerator *enumerator = [keySigList objectEnumerator];
    NWKeySig *ks;
    while ((ks = [enumerator nextObject])) {
      [ks drawImage];
    }
}
/*******************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/*******************************/
- (void)createImages:(int)mNum :(int)keySigNum
{
    int i;
    for (i = 0 ; i < [staffList count]; i++) {
        [self insertKeySigAt:i :mNum :keySigNum];
    }
}
/*******************************/
- (void)insertKeySigAt:(int)sNum :(int)mNum :(int)keySigNum
{
    NWKeySig *keySig = [[NWKeySig alloc] init];
    int gNum = [[staffList objectAtIndex:sNum] gStaffNum];
    [keySig setNAScore:score];
    [keySig setImageID:[score nextID]];
    [keySig setPointSize:[(NWStaff *)[staffList objectAtIndex:sNum] pointSize]];
    [keySig setKeySig:keySigNum];
    [keySig setStaffAssoc:[staffList objectAtIndex:sNum]];
    [keySig setKSClefType:[[clefDataList objectAtIndex:gNum] firstClef]];
    [keySig setSpine:mSpine];
    [keySig setBarline:[score barlineBeforeMeasure:mNum]];
    [keySig setOffset];
    [keySig setMeasureNum:mNum];
    [keySig setVoiceNum:(sNum * [score voicesPerStaff])];
    [keySig countSteps];
    [keySig setUseNaturals:[[[score controller] useNaturalsOutlet] state]];
    [keySig setx1:0.0];
    [keySig sety1:[[staffList objectAtIndex:sNum] midLine]];
    [keySig calcWidth];
    [keySigList insertObject:keySig atIndex:sNum];
}
/*******************************/
/* MUST ALSO ACCOMMODATE DIFFERENT NUMBERS OF STAVES */
/* MIGHT ACTUALLY BE BETTER TO DESTROY AND REBUILD */
/*******************************/
- (void)recalcAllKS:(System *)system :(MSpine *)theSpine inMeasure:(int)mNum
{
    int gNum;
    NWStaff *staff;
    NSEnumerator *enum1 = [keySigList objectEnumerator];
    NSEnumerator *enum2 = [[system staffList] objectEnumerator];
    NWKeySig *keySig;
    [self setStaffList:[system staffList]];
    [self setSpine:theSpine];
    while ((keySig = [enum1 nextObject])) {
        staff = [enum2 nextObject];
        gNum = [staff gStaffNum];
        [keySig setStaffAssoc:staff];
        [keySig setKSClefType:[[clefDataList objectAtIndex:gNum] firstClef]];
        [keySig setSpine:theSpine];
        [keySig setBarline:[score barlineBeforeMeasure:mNum]];
        [keySig setOffset];
        [keySig setx1:0.0];
        [keySig sety1:[staff midLine]];
        [keySig calcWidth];
    }
}
/*******************************/
- (void)recalcKSClefs
{
    id staff, ks;
    NSEnumerator *enum1 = [keySigList objectEnumerator];
    NSEnumerator *enum2 = [staffList objectEnumerator];
    int gNum;
    while ((ks = [enum1 nextObject])) {
        staff = [enum2 nextObject];
        gNum = [staff gStaffNum];
        [ks setKSClefType:[[clefDataList objectAtIndex:gNum] firstClef]];
    }
}
/*******************************/
- (void)repositionKeySig:(System *)system :(MSpine *)theSpine inMeasure:(int)mNum
{
    NWKeySig *keySig;
    NSEnumerator *enum1 = [keySigList objectEnumerator];
    [self setStaffList:[system staffList]];
    [self setSpine:theSpine];
    while ((keySig = [enum1 nextObject])) {
        [keySig setBarline:[system getTSBarline:mNum]];
        [keySig setOffset];
        [keySig setx1:0.0];
        [keySig calcWidth];
    }
}
/*******************************/
- (void)adjustPositions
{
    NWKeySig *keySig;
    NSEnumerator *enum1 = [keySigList objectEnumerator];
    while ((keySig = [enum1 nextObject])) {
        [keySig setx1:0.0];
        [keySig sety1:0.0];
    }
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(0,0,0,0);
    return theRect;
}
/*******************************/
- (void)resetMeasureNumbers:(int)mNum
{
    id keySig;
    NSEnumerator *enum1 = [keySigList objectEnumerator];
    while ((keySig = [enum1 nextObject])) {
        [keySig setMeasureNum:mNum];
    }
}
/*******************************/
- (void)setStaffList:(NSMutableArray *)theStaffList
{
    staffList = theStaffList;
}
/*******************************/
- (void)setClefList:(NSMutableArray *)clefDList
{
    clefDataList = clefDList;
}
/*******************************/
- (void)setSpine:(MSpine *)theMSpine
{
    mSpine = theMSpine;
}
/*******************************/
- (float)width
{
    float maxWidth = 0.0;
    float tempWidth;
    NWKeySig *keySig;
    NSEnumerator *enum1 = [keySigList objectEnumerator];
    while ((keySig = [enum1 nextObject])) {
        if ([keySig visible]) {
            tempWidth = [keySig width];
            if (tempWidth > maxWidth) maxWidth = tempWidth;
        }
    }
    return maxWidth;
}
/*******************************/
- (NSMutableArray *)keySigList
{
    return keySigList;
}
/*******************************/
- (float)x1
{
    return [[[keySigList objectAtIndex:0] barline] x1];
}
/*******************************/
- (float)startPos
{
    return [[keySigList objectAtIndex:0] x1];
}
/*******************************/
- (BOOL)mustDraw
{
    return mustDraw;
}
/*******************************/
- (void)setMustDraw:(BOOL)yesOrNo;
{
    mustDraw = yesOrNo;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    NWKeySig *keySig;
    NSEnumerator *enum1 = [keySigList objectEnumerator];
    while ((keySig = [enum1 nextObject])) {
        [keySig writeNWImage:outStream];
    }
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore	/* after score, mSpine, clefList etc have been set */
{
    NWKeySig *keySig;
    NWStaff *staff;
    NSEnumerator *enum1 = [keySigList objectEnumerator];
    NSEnumerator *enum2 = [staffList objectEnumerator];
    while ((keySig = [enum1 nextObject])) {
        staff = [enum2 nextObject];
        [keySig setStaffAssoc:staff];
        [keySig setNAScore:score];
        [keySig setSpine:mSpine];
        [keySig setBarline:[score barlineBeforeMeasure:[keySig measureNum]]];
    }
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
		mustDraw = [aDecoder decodeBoolForKey:@"mustDraw"];
		keySigList = [aDecoder decodeObjectForKey:@"keySigList"];
	}
	else {

		[aDecoder decodeValueOfObjCType:"c" at:&mustDraw];
        keySigList = [aDecoder decodeObject];
	}
    score = nil;
    mSpine = nil;
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeBool:mustDraw forKey:@"mustDraw"];
	    [aCoder encodeObject:keySigList forKey:@"keySigList"];
	}
	else {
		[aCoder encodeValueOfObjCType:"c" at:&mustDraw];
		[aCoder encodeObject:keySigList];
	}
}
/******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC SystemKeySig\n");
#endif	
    [keySigList removeAllObjects];
}
/*******************************/

@end
