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

/*******************************/
#import "NWAll.h"
#import "StaffSwitch.h"
@class System;

@interface NWStaff : NWImage

/*******************************/
/*******************************/
{
	staffLabel mainLabel;
	staffLabel secondLabel;
	NSFont *mainFont;
	NSFont *secondFont;
	id system;
	int staffNum;
	int gStaffNum;
	int clefType;
	NSMutableArray *switchList;
	NSString *mainString;
	NSString *secondString;
	
//        int numSegs;
//        StaffSegArray segArray;
}

- (void)drawImage;
- (void)drawReference;
- (float)top;
- (float)topAt:(int)mNum;
- (float)topWith:(int)rCode;
- (float)midLine;
- (float)bottom;
- (float)bottomAt:(int)mNum;
- (float)bottomWith:(int)rCode;
- (void)setStaffNum:(int)theNum;
- (void)setMainLabel:(staffLabel *)theLabel;
- (void)setSecondLabel:(staffLabel *)theLabel;
- (void)setGStaffNum:(int)theNum;
- (void)setSystem:(System *)theSystem;
- (int)staffNum;
- (int)gStaffNum;
- (float)staffSpace;
- (float)staffLine;
- (void)drawLabels;
- (void)setMainTextSize:(float)newSize;
- (void)setSecondTextSize:(float)newSize;
- (float)mainTextSize;
- (float)secondTextSize;
- (void)setCType:(int)theClefType;
- (int)clefType;
- (staffLabel *)mainLabel;
- (staffLabel *)secondLabel;
- (void)setMainFont:(NSFont *)theFont;
- (void)setSecondFont:(NSFont *)theFont;
- (float)topLine;
- (float)topLineAt:(int)mNum :(float)bPos;
- (float)topLineWith:(int)rCode;
- (float)bottomLine;
- (float)bottomLineAt:(int)mNum :(float)bPos;
- (float)bottomLineWith:(int)rCode;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
//- (void)copySegs:(StaffSegArray *)sArray;
//- (void)setNumSegs:(int)nSegs;
- (void)insertTypeChange:(int)newType :(int)mNum :(float)bPos;
- (void)checkSwitchIn:(int)mNum :(id)spine;
- (void)copySwitchList:(NSMutableArray *)oldList;
- (void)drawStaffWith:(int)rCode :(float) x1Pos :(float)y1Pos :(float)y2Pos;
- (id)switchList;
//- (void)drawMultiLabel:(NSFont *)font :(int)just :(float)labelY :(staffLabel)label;
- (void)drawMultiLabel:(NSFont *)font :(int)just :(float)labelY :(NSString *)string;
- (void) clearSwitchList;
- (id)system;
- (int)lastStaffType;
- (int)firstStaffType;
- (void)setMainLabelFromString:(NSString *)string;
- (void)setSecondLabelFromString:(NSString *)string;
- (NSString *)mainString;
- (NSString *)secondString;
- (void)setMainString:(NSString *)str;
- (void)setSecondString:(NSString *)str;
- (float)width;
- (void)drawNoStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize;
- (void)drawCypherStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize;
- (void)drawAncientStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize;
- (float)braceTop;
- (float)braceBottom;
- (float)getDynamicLine;
@end
