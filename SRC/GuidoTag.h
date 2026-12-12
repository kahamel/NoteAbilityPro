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
	interface for GuidoTag (subclass of Object)
*************/
/*********************************************************************/
//#import "NWAll.h"
#import "NWTypes.h"
#define UNDEFINED -100000
#define NO_ID -1
/*********************************************************************/

@interface GuidoTag:NSObject
{
	int 	numArgs;
	int 	tagType;
	int 	tagID;
	gTag 	tagString;
	float 	durPos;
	float 	durPos2;
	gTag 	strArgArray[MAX_GUIDO_ARGS];
	int 	intArgArray[MAX_GUIDO_ARGS];
	float 	floatArgArray[MAX_GUIDO_ARGS];
	char 	argType[MAX_GUIDO_ARGS];
	gTag 	tagNameArray[MAX_GUIDO_ARGS];
	int 	unitArray[MAX_GUIDO_ARGS];
	float 	dy;
	float 	dx;
	int 	staffID;
	int		instance;
} 
/*********************************************************************/
- (void)setInstance:(int)i;
- (int)instance;
- (int)tagType;
- (int)tagID;
-(void)setTag:(char *)aString :(int)theID :(float)pos :(int)i;
- (void)setDurPos:(float)pos;
- (void)setDurPos2:(float)pos;
- (int)findTag;
- (float)durPos;
- (float)durPos2;
- (void)setStringArg:(char *)aString;
- (void)setIntArg:(int)anInt;
- (void)setFloatArg:(float)aFloat;
- (int)getDynamicType;
- (void)setDY:(float)dyvalue;
- (float)getDY;
- (void)setDX:(float)dxvalue;
- (float)getDX;
- (void)setID:(int)idvalue;
- (int)getID;
- (void)setUnitType:(char *)aString;
- (void)setTagName:(char *)aString;
- (char)getArgTypeAt:(int)index;
- (char *)getStringAt:(int)index;
- (int)getIntAt:(int)index;
- (float)getFloatAt:(int)index;
- (int)numArgs;
- (char *)getTagNameAt:(int)index;

@end
