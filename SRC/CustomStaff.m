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
implementation of CustomStaff (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "CustomStaff.h"
/*********************************************************************/
/*********************************************************************/

@implementation CustomStaff

#define MID_STAFF_LINE 9
#define DEFAULT_TOP_LINE 3.0
#define DEFAULT_BOTTOM_LINE 1.0
#define STD_LINE_DIFFERENCE 5

/*********************************************************************/
- (id)init
{
	int i;
	for (i = 0; i < NUM_CUSTOM_STAFF_LINES; i++) {
		lineArray[i] = NO;
	}
	lineColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:1.0];
	backgroundColor = [NSColor colorWithCalibratedRed:0.0 green:0.0 blue:0.0 alpha:0.0];
    return [super init];
}
/*********************************************************************/
- (void)setLineColor:(NSColor *)newColor
{	
	lineColor = newColor;
}
/*********************************************************************/
- (void)setBackgroundColor:(NSColor *)newColor
{	
	backgroundColor = newColor;
}
/*********************************************************************/
- (NSColor *)lineColor { return lineColor; }
- (NSColor *)backgroundColor { return backgroundColor; }
/*********************************************************************/
- (void)clearLineArray
{
	int i;
	for (i = 0; i < NUM_CUSTOM_STAFF_LINES; i++) {
		lineArray[i] = NO;
	}
}
/*********************************************************************/
- (void)setLineArrayAt:(int)index with:(BOOL)value
{
	lineArray[index] = value;
}
/*********************************************************************/
- (void)setLineArrayFromButtons:(NSMatrix *)buttons
{
	int i;
	for (i = 0; i < NUM_CUSTOM_STAFF_LINES; i++) {
		lineArray[(NUM_CUSTOM_STAFF_LINES - 1) - i] = [(NSButton *)[buttons cellAtRow:i column:0] state];
	}
}
/*********************************************************************/
- (CustomLines *)getLineArray
{
	return &lineArray;
}
/*********************************************************************/
- (float)getTopLine 
{ 
	int i;
	for (i = NUM_CUSTOM_STAFF_LINES - 1; i >= 0; --i) {
		if (lineArray[i]) {
			return (i - STD_LINE_DIFFERENCE) / 2.0;
		}
	}
	return DEFAULT_TOP_LINE;
}
/*********************************************************************/
- (float)getBottomLine
{
	int i;
	for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
		if (lineArray[i]) {
			return (i - STD_LINE_DIFFERENCE) / 2.0;
		}
	}
	return DEFAULT_BOTTOM_LINE;
}
/*********************************************************************/
- (id)copyWithZone:(NSZone *)zone
{
	int i;
    CustomStaff *newObj = [[CustomStaff allocWithZone:zone] init];
	for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
		[newObj setLineArrayAt:i with:lineArray[i]];
	}
	[newObj setLineColor:lineColor];
	[newObj setBackgroundColor:backgroundColor];
	return newObj;
}
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
		NSUInteger length;
		int i;
		const uint8_t *data = [aDecoder decodeBytesForKey:@"lineArray" returnedLength:&length];
		for (i = 0; i < length && i < NUM_CUSTOM_STAFF_LINES; ++i) lineArray[i] = data[i];
		float r = [aDecoder decodeFloatForKey:@"lineColor.r"];
		float g = [aDecoder decodeFloatForKey:@"lineColor.g"];
		float b = [aDecoder decodeFloatForKey:@"lineColor.b"];
		float a = [aDecoder decodeFloatForKey:@"lineColor.a"];
		lineColor = [NSColor colorWithCalibratedRed:(CGFloat)r green:(CGFloat)g blue:(CGFloat)b alpha:(CGFloat)a];
		r = [aDecoder decodeFloatForKey:@"backgroundColor.r"];
		g = [aDecoder decodeFloatForKey:@"backgroundColor.g"];
		b = [aDecoder decodeFloatForKey:@"backgroundColor.b"];
		a = [aDecoder decodeFloatForKey:@"backgroundColor.a"];
		backgroundColor = [NSColor colorWithCalibratedRed:(CGFloat)r green:(CGFloat)g blue:(CGFloat)b alpha:(CGFloat)a];
	}
	else {
	    [aDecoder decodeArrayOfObjCType:"c" count:NUM_CUSTOM_STAFF_LINES  at:&lineArray];
		lineColor = [aDecoder decodeObject];
		backgroundColor = [aDecoder decodeObject];
	}
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
 	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeBytes:(const uint8_t *)&lineArray length:NUM_CUSTOM_STAFF_LINES forKey:@"lineArray"];
		
		CGFloat r, b, g, a;
		[lineColor getRed:&r green:&g blue:&b alpha:&a];
		[aCoder encodeFloat:(float)r forKey:@"lineColor.r"];
		[aCoder encodeFloat:(float)g forKey:@"lineColor.g"];
		[aCoder encodeFloat:(float)b forKey:@"lineColor.b"];
		[aCoder encodeFloat:(float)a forKey:@"lineColor.a"];
		[backgroundColor getRed:&r green:&g blue:&b alpha:&a];
		[aCoder encodeFloat:(float)r forKey:@"backgroundColor.r"];
		[aCoder encodeFloat:(float)g forKey:@"backgroundColor.g"];
		[aCoder encodeFloat:(float)b forKey:@"backgroundColor.b"];
		[aCoder encodeFloat:(float)a forKey:@"backgroundColor.a"];
	}
	else {
		[aCoder encodeArrayOfObjCType:"c" count:NUM_CUSTOM_STAFF_LINES at:&lineArray];
		[aCoder encodeObject:lineColor];
		[aCoder encodeObject:backgroundColor];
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
