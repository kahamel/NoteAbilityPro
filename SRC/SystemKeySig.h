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
@class MSpine;
@class System;
@class ScoreView;
/*******************************/
@interface SystemKeySig : NSObject
/*******************************/
{
    BOOL    mustDraw;
    NSMutableArray *keySigList;
    
//  NSMutableArray *clefDataList;
//  NSMutableArray *staffList;
//    MSpine *mSpine;
//    ScoreView *score;
    
}
// none of these are owned by this object
@property (nonatomic, weak) NSMutableArray *clefDataList;
@property (nonatomic, weak) NSMutableArray *staffList;
@property (nonatomic, weak) ScoreView *score;
@property (nonatomic, weak) MSpine *mSpine;
/*******************************/
- (void)drawImage;
- (void)createImages:(int)mNum :(int)keySigNum;
- (void)insertKeySigAt:(int)sNum :(int)mNum :(int)keySigNum;
- (NSRect)getEraseRect;
- (void)setStaffList:(NSMutableArray *)theStaffList;
- (void)setClefList:(NSMutableArray *)clefDList;
- (void)setSpine:(MSpine *)theMSpine;
- (void)setNAScore:(ScoreView *)theScore;
- (float)width;
- (NSMutableArray *)keySigList;
- (void)adjustPositions;
- (float)x1;
- (void)repositionKeySig:(System *)system :(MSpine *)theSpine inMeasure:(int)mNum;
- (BOOL)mustDraw;
- (void)setMustDraw:(BOOL)yesOrNo;
- (void)recalcKSClefs;
- (void)recalcAllKS:(System *)system :(MSpine *)theSpine inMeasure:(int)mNum;
- (float)startPos;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)resetMeasureNumbers:(int)mNum;
- (void)linkObjects:(ScoreView *)theScore;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;

@end
