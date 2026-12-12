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

@interface NWFreeGraphic : NWGraphics
/*******************************/
{
    int graphicsType;
    BOOL isClosed;
    NSMutableArray *pointList;  // stores points 3 -> n
    
    
    NSPoint drawingPoint;
    BOOL drawing;
}
/*******************************/

- (void)setDrawing:(BOOL)yesOrNo;
- (void)addNewPoint:(NSPoint)newPoint;
- (void)setDrawingPoint:(NSPoint)p;
- (float)getSmallestX;
- (float)getLargestX;
- (float)getSmallestY;
- (float)getLargestY;
- (float)getXPosAt:(int)index;
- (float)getYPosAt:(int)index;

- (void)adjustToNewPoint3:(NSPoint)pos;
- (void)adjustToNewPoint4:(NSPoint)pos;
- (void)adjustToNewPoint5:(NSPoint)pos;
- (void)adjustToNewPointExtra:(int)whichCP by:(NSPoint)newPos;

- (NSMutableArray *)pointList;
- (void)setGraphicsType:(int)g;
- (void)setIsClosed:(BOOL)yesOrNo;
- (void)copyPointList:(NSMutableArray *)oldArray;
- (BOOL)isClosed;
/*******************************/
- (float)x3;
- (float)y3;
- (float)x4;
- (float)y4;
- (float)x5;
- (float)y5;
- (float)xExtra:(int)cp;
- (float)yExtra:(int)cp;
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
- (void)cullPointData;

- (void)toggleStartArrow;
- (void)toggleEndArrow;




@end
