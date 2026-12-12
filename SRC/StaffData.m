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
/**************************/
@implementation StaffData
/**************************/
- (id)init 
{
	self = [super init];
	return self;
}
/**************************/
- (void)setGlobalNum:(int)gNum
{
	globalNum = gNum;
}
/**************************/
- (void)setMidiChannel:(int)mChan
{
	midiChannel = mChan;
}
/**************************/
- (void)setVisible:(BOOL)yesOrNo
{
	visible = yesOrNo;
}
/**************************/
- (int)globalNum
{
	return globalNum;
}
/**************************/
- (int)midiChannel
{
	return midiChannel;
}
/**************************/
- (BOOL)visible
{
	return visible;
}
/**************************/
- (void)setStaffTemplate:(NWStaff *)theStaff
{
	sTemplate = theStaff;
}
/**************************/
- (NWStaff *)sTemplate
{
	return sTemplate;
}
/**************************/
- (void)linkObjects:(ScoreView *)theScore
{
	[sTemplate setNAScore:theScore];
	[sTemplate setSystem:[theScore findSystemFromMeasure:0]];
}
/**************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
		globalNum = [aDecoder decodeIntForKey:@"globalNum"];    
		midiChannel = [aDecoder decodeIntForKey:@"midiChannel"];    
		visible = [aDecoder decodeIntForKey:@"visible"];  
		sTemplate = [aDecoder decodeObjectForKey:@"sTemplate"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"iii",&globalNum, &midiChannel, &visible];
		sTemplate = [aDecoder decodeObject];
	}
	return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:globalNum forKey:@"globalNum"];
	    [aCoder encodeInt:midiChannel forKey:@"midiChannel"];
	    [aCoder encodeInt:visible forKey:@"visible"];
		[aCoder encodeObject:sTemplate forKey:@"sTemplate"];  
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iii",&globalNum, &midiChannel, &visible];
		[aCoder encodeObject:sTemplate];	
	}
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC StaffData\n");
#endif	
}
/******************************/
@end
