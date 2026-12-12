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

@implementation SystemTimeSig

@synthesize staffList, score, mSpine;

/*******************************/
- (id)init
{
    self = [super init];
    if (self) timeSigList = [[NSMutableArray alloc] initWithCapacity:2];
    return self;
}
/*******************************/
- (void)drawImage		/* should never be drawn from here */
{
}
/*******************************/
- (void)createImages:(int)mNum
{
    int i;
    for (i = 0 ; i < [staffList count]; i++) {
        [self insertTimeSigAt:i :mNum :staffList];
    }
}
/*******************************/
- (NWTimeSig *)getTSAt:(int)gNum
{
	NSEnumerator *enum1 = [staffList objectEnumerator];
	NSEnumerator *enum2 = [timeSigList objectEnumerator];
	id staff, timeSig;
	while ((staff = [enum1 nextObject])) {
		timeSig = [enum2 nextObject];
		if ([staff gStaffNum] == gNum) {
			if (timeSig) return timeSig;
			else return nil;
		}
	}
	return nil;
}
/*******************************/
- (float) getTSSizeAt:(int)gNum
{
	NSEnumerator *enum1 = [staffList objectEnumerator];
	NSEnumerator *enum2 = [timeSigList objectEnumerator];
	id staff, timeSig;
	while ((staff = [enum1 nextObject])) {
		timeSig = [enum2 nextObject];
		if ([staff gStaffNum] == gNum) {
			if (timeSig) return [(NWTimeSig *)timeSig pointSize];
			else return DEFAULT_PTSIZE;
		}
	}
	return DEFAULT_PTSIZE;
}
/*******************************/
- (void)insertTimeSigAt:(int)sNum :(int)mNum :(NSMutableArray *)newStaffList
{
    NWTimeSig *timeSig = [[NWTimeSig alloc] init];
    staffList = newStaffList;
    [timeSig setNAScore:score];
    [timeSig setImageID:[score nextID]];
    [timeSig setNum:num];
    [timeSig setTSType:type];
    [timeSig setPointSize:[(NWStaff *)[staffList objectAtIndex:sNum] pointSize]];
    [timeSig setStaffAssoc:[staffList objectAtIndex:sNum]];
    [timeSig setBarline:[score barlineBeforeMeasure:mNum]];
    [timeSig setMeasureNum:mNum];
    [timeSig setVoiceNum:([[staffList objectAtIndex:sNum] gStaffNum] * [score voicesPerStaff])];
    [timeSig setOffset:[score findSystemFromMeasure:mNum]];
    [timeSig setx1:0.0];
    [timeSig sety1:[[staffList objectAtIndex:sNum] midLine]];
    [timeSig countSteps];
    [timeSigList insertObject:timeSig atIndex:sNum];
}
/*******************************/
- (void)removeTimeSigAt:(int)sNum :(NSMutableArray *)newStaffList
{
    staffList = newStaffList;
    [timeSigList removeObjectAtIndex:sNum];
}
/*******************************/
- (void)removeTimeSig:(id)tSig
{
    id theImage;
    NSInteger i = [timeSigList count] - 1;
    while (i >= 0) {
        theImage = [timeSigList objectAtIndex:i];
        if (theImage == tSig) {
            [timeSigList removeObjectAtIndex:i];
        }
        i--;
    }
}
/*******************************/
- (void)removeExtraTS:(NSMutableArray *)newStaffList :(int)mNum
{
    register int i;
    int gNum;
    NWImage *tSig;
	int counter = 0;
    for (i = 0; i < [staffList count]; i++) {
        gNum = [[staffList objectAtIndex:i] gStaffNum];
        if (![self check:gNum against:newStaffList]) {
            tSig = [timeSigList objectAtIndex:counter];
            [[[[score voices] objectAtIndex:gNum * [score voicesPerStaff]] objectAtIndex:mNum] removeImageAndFree:tSig];
            [timeSigList removeObjectAtIndex:counter];
        }
		else counter++;
    }
}
/*******************************/
- (void)addExtraTS:(NSMutableArray *)newStaffList :(int)mNum
{
    register int i;
    int gNum;
    NWTimeSig *timeSig;
    for (i = 0; i < [newStaffList count]; i++) {
        gNum = [[newStaffList objectAtIndex:i] gStaffNum];
        if (![self check:gNum against:staffList]) {
            timeSig = [[NWTimeSig alloc] init];
            [timeSig setNAScore:score];
            [timeSig setImageID:[score nextID]];
            [timeSig setNum:num];
            [timeSig setTSType:type];
            [timeSig setPointSize:[(NWStaff *)[newStaffList objectAtIndex:i] pointSize]];
            [timeSig setMeasureNum:mNum];
            [timeSig setVoiceNum:(gNum * [score voicesPerStaff])];
			
			[timeSig setx1:0.0];
            [timeSig sety1:[[newStaffList objectAtIndex:i] midLine]];	
					
			[timeSig setStaffAssoc:[newStaffList objectAtIndex:i]];	
					
            [timeSig countSteps];
			
            [timeSigList insertObject:timeSig atIndex:i];
  //          [timeSig release];	// this object is added to 2 lists - careful when deallocing...  better not to release it...
            [[[[score voices] objectAtIndex:(gNum * [score voicesPerStaff])] objectAtIndex:mNum] addImage:timeSig :0.0];
        }
    }
}
/*******************************/
- (BOOL)check:(int)gNum against:(NSMutableArray *)aStaffList
{
    NWStaff *staff;
    NSEnumerator *enum1 = [aStaffList objectEnumerator];
    while ((staff = [enum1 nextObject])) {
        if ([staff gStaffNum] == gNum) return YES;
    }
    return NO;
}
/*******************************/
- (void)repositionTimeSig:(System *)system :(MSpine *)theSpine inMeasure:(int)mNum
{
    NWStaff *staff;
    NWTimeSig *timeSig;
    NSEnumerator *enum1, *enum2;
    if ([[system staffList] count] < [timeSigList count])
        [self removeExtraTS:[system staffList] :mNum];
    if ([[system staffList] count] > [timeSigList count])
        [self addExtraTS:[system staffList] :mNum];
    [self setStaffList:[system staffList]];
    [self setSpine:theSpine];
    enum1 = [timeSigList objectEnumerator];
    enum2 = [staffList objectEnumerator];
    while ((timeSig = [enum1 nextObject])) {
        staff = [enum2 nextObject];
        [timeSig setBarline:[system getTSBarline:mNum]];
        [timeSig setStaffAssoc:staff];
        [timeSig setOffset:system];
        [timeSig setx1:0.0];
        [timeSig adjustToStaff];	
        [timeSig adjustToSpine];
    }
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(0,0,0,0);
    return theRect;
}
/*******************************/
- (void)setNAScore:(ScoreView *)theScore;
{
    score = theScore;
}
/*******************************/
- (void)setNum:(int)theNum
{
    num = theNum;
}
/*******************************/
- (void)setSTSType:(int)theType
{
    type = theType;
}
/*******************************/
- (void)setStaffList:(NSMutableArray *)theStaffList
{
    staffList = theStaffList;
}
/*******************************/
- (void)setSpine:(MSpine *)theMSpine
{
    mSpine = theMSpine;
}
/*******************************/
- (float)x1
{
    return [mSpine xStart];
}
/*******************************/
- (float)y1
{
    return [[staffList objectAtIndex:0] y1];
}
/*******************************/
- (float)width
{
    float maxWidth = 0.0;
    float tempWidth;
    NWTimeSig *timeSig;
    NSEnumerator *enum1 = [timeSigList objectEnumerator];
    while ((timeSig = [enum1 nextObject])) {
        tempWidth = [timeSig width];
        if (tempWidth > maxWidth) maxWidth = tempWidth;
    }
    return maxWidth;
}
/*******************************/
- (NSMutableArray *)timeSigList
{
    return timeSigList;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
    int mNum;
    id tSig = [timeSigList objectAtIndex:0];
    NWStaff *staff;
    NSEnumerator *enum1 = [timeSigList objectEnumerator];
    NSEnumerator *enum2 = [staffList objectEnumerator];
    if ([tSig isKindOfClass:[NWTimeSig class]]) {
        mNum = [tSig measureNum];
        while ((tSig = [enum1 nextObject])) {
            staff = [enum2 nextObject];
            if ([tSig isKindOfClass:[NWTimeSig class]]) {
                [tSig setNAScore:theScore];
                [tSig setStaffAssoc:staff];
                [tSig  setBarline:[theScore barlineBeforeMeasure:mNum]];
            }
        }
    }
}
/*******************************/
- (void)resetMeasureNumbers:(int)mNum
{
    id tSig;
    NSEnumerator *enum1 = [timeSigList objectEnumerator];
    while ((tSig = [enum1 nextObject])) {
        [tSig setMeasureNum:mNum];
    }
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
		num = [aDecoder decodeIntForKey:@"num"];
    	type = [aDecoder decodeIntForKey:@"type"];
    	timeSigList = [aDecoder decodeObjectForKey:@"timeSigList"];
	}
	else {
	    [aDecoder decodeValuesOfObjCTypes:"ii", &num, &type];
	    timeSigList = [aDecoder decodeObject];  // this creates a copy unlike a new document!!
	}
	score = nil;
    mSpine = nil;
    staffList = nil;
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:num forKey:@"num"];
	    [aCoder encodeInt:type forKey:@"type"];
	    [aCoder encodeObject:timeSigList forKey:@"timeSigList"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"ii", &num, &type];
	   	[aCoder encodeObject:timeSigList];
	}
}
/******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC SystemTimeSig\n");
#endif	
    [timeSigList removeAllObjects];
}
/*******************************/
@end
