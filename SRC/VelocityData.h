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

#import <Foundation/Foundation.h>
@class NWNote;


@interface VelocityData : NSObject

{
//    NWNote* note;
//    float xLoc;
//    int tempVel;
//    int originalVel;
//    int saveVel;
//    int measureNum;
//    BOOL selected;
}

@property (assign, nonatomic) NWNote* __unsafe_unretained note;
@property (nonatomic) float xLoc;
@property (nonatomic) int tempVel;
@property (nonatomic) int saveVel;
@property (nonatomic) int measureNum;
@property (nonatomic) int originalVel;
@property (nonatomic) BOOL selected;



- (id)initWithNote:(NWNote *)n :(int)mNum :(float)bPos;

- (void)calcXLocFromScore:(int)mNum :(float)sBeat;
- (void)swapVelocities;
- (void)unswapVelocities;

@end
