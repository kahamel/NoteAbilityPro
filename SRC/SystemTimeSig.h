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
@class MSpine;
@class ScoreView;
@class System;
/*******************************/
@interface SystemTimeSig : NSObject
/*******************************/
{
	int num;
	int type;
	NSMutableArray *timeSigList;
}
@property (nonatomic, weak) NSMutableArray *staffList;
@property (nonatomic, weak) ScoreView *score;
@property (nonatomic, weak) MSpine *mSpine;

/*******************************/
- (void)drawImage;
- (void)createImages:(int)mNum;
- (void)insertTimeSigAt:(int)sNum :(int)mNum :(NSMutableArray *)newStaffList;
- (void)removeTimeSigAt:(int)sNum :(NSMutableArray *)newStaffList;
- (NSRect)getEraseRect;
- (void)setNum:(int)theNum;
- (void)setSTSType:(int)theType;
- (void)setNAScore:(ScoreView *)theScore;
- (void)setStaffList:(NSMutableArray *)theStaffList;
- (void)setSpine:(MSpine *)theMSpine;
- (float)width;
- (float)x1;
- (float)y1;
- (NSMutableArray *)timeSigList;
- (void)repositionTimeSig:(System *)system :(MSpine *)theSpine inMeasure:(int)mNum;
- (void)removeExtraTS:(NSMutableArray *)newStaffList :(int)mNum;
- (void)addExtraTS:(NSMutableArray *)newStaffList :(int)mNum;
- (BOOL)check:(int)gNum against:(NSMutableArray *)aStaffList;
- (void)linkObjects:(ScoreView *)theScore; 
- (void)removeTimeSig:(id)tSig;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)resetMeasureNumbers:(int)mNum;
- (float) getTSSizeAt:(int)gNum;
- (NWTimeSig *)getTSAt:(int)gNum;

@end
