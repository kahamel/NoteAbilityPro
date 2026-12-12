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


#import <Cocoa/Cocoa.h>
#import "NWGraphics.h"
#import "PointData.h"



@interface NWExtendedPedal : NWGraphics 
{
   int pedalType;
    NSMutableArray *pointList;

}


- (void)setPedalType:(int)p;
- (int)pedalType;
- (NSMutableArray *)pointList;
- (void)copyPointList:(NSMutableArray *)oldArray;

- (void)drawPedalSegment:(float)x1Pos :(float)y1Pos :(float)x2Pos :(int)mode :(NSMutableArray *)pList;
- (void)drawSplitPedal;
- (void)addNewPoint:(int)mNum :(float)bPos :(float)xPos;
- (void)insertInList:(PointData *)data;
- (void)buildTempList:(NSMutableArray *)list from:(int)mNum1 :(float)bPos1 to:(int)mNum2 :(float)bPos2;
- (void)constrainAdjustment:(PointData *)data :(int *)mNum :(float *)bPos;
- (float)getXPosAt:(int)index;
- (float)getYPosAt:(int)index;
- (float)x3;
- (float)y3;
- (float)x4;
- (float)y4;
- (float)x5;
- (float)y5;
- (float)xExtra:(int)cp;
- (float)yExtra:(int)cp;
- (void)adjustToNewPoint3:(NSPoint)pos;
- (void)adjustToNewPoint4:(NSPoint)pos;
- (void)adjustToNewPoint5:(NSPoint)pos;
- (void)adjustToNewPointExtra:(int)whichCP by:(NSPoint)newPos;
- (void)removeSelectedMarkers;
- (int)measureNum3;
- (int)measureNum4;
- (int)measureNum5;
- (int)measureNumExtra:(int)cp;
- (int)steps3;
- (int)steps4;
- (int)steps5;
- (int)stepsExtra:(int)cp;
- (float)beatPos3;
- (float)beatPos4;
- (float)beatPos5;
- (float)beatPosExtra:(int)cp;
- (float)deltaBeat3;
- (float)deltaBeat4;
- (float)deltaBeat5;
- (float)deltaBeatExtra:(int)cp;
/*******************************/
- (void)setx3:(float)xPos;
- (void)sety3:(float)yPos;
- (void)setx4:(float)xPos;
- (void)sety4:(float)yPos;
- (void)setx5:(float)xPos;
- (void)sety5:(float)yPos;
- (void)setXExtra:(int)cp :(float)xPos;
- (void)setYExtra:(int)cp :(float)yPos;
- (void)setMeasureNum3:(int)mNum;
- (void)setMeasureNum4:(int)mNum;
- (void)setMeasureNum5:(int)mNum;
- (void)setMeasureNumExtra:(int)cp :(int)mNum;
- (void)setBeatPos3:(float)bPos;
- (void)setBeatPos4:(float)bPos;
- (void)setBeatPos5:(float)bPos;
- (void)setBeatPosExtra:(int)cp :(float)bPos;
- (void)setDeltaBeat3:(float)bPos;
- (void)setDeltaBeat4:(float)bPos;
- (void)setDeltaBeat5:(float)bPos;
- (void)setDeltaBeatExtra:(int)cp :(float)bPos;
- (void)setSteps3:(int)s;
- (void)setSteps4:(int)s;
- (void)setSteps5:(int)s;
- (void)setStepsExtra:(int)cp :(int)s;

- (void)alterPedalVelocitiesTo:(int)offVel;

@end
