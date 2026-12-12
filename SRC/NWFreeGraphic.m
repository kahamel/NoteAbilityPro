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
#import "RenderingView.h"
#import "NWFreeGraphic.h"
#import "PointData.h"


extern char guidoString[];
enum { NO_ARROW, ARROW_START = 4, ARROW_END = 8, ARROW_BOTH = 12 };

/*******************************/
@implementation NWFreeGraphic : NWGraphics

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        routineCode = FREEGRAPHIC;
        numCP = 2;  // start with 2 and increase as needed...
        pointList = [[NSMutableArray alloc] initWithCapacity:4];
        drawingPoint = NSZeroPoint;
        graphicsType = 0;   // for now this is a connected line..
        isClosed = NO;
        fillMethod = FRAME_ONLY;
    }
    return self;
}
/*******************************/
- (void)setDrawing:(BOOL)yesOrNo { drawing = yesOrNo; }

/*******************************/
#define DRAWSLURWIDTH 4.0
#define DRAWSLURHWIDTH 2.0
/*******************************/
- (void)toggleStartArrow
{
	if 	(graphicsType & ARROW_START) graphicsType -= ARROW_START;
	else graphicsType += ARROW_START;
}
/*******************************/
- (void)toggleEndArrow
{
	if 	(graphicsType & ARROW_END) graphicsType -= ARROW_END;
	else graphicsType += ARROW_END;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {
        [self setLineColor];
        if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
         else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];
          else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
         
         if (drawing) {
             [DRAWER PSDrawFreehandExtra:x1 :y1 :x2 :y2 :pointList :lineWidth :drawingPoint];
         }
         else {
             if (graphicsType & 1) {
                 [DRAWER PSDrawFreehandCurve:x1 :y1 :x2 :y2 :pointList :lineWidth :isClosed :fillMethod :lineColor :fillColor :(graphicsType & ARROW_START) :(graphicsType & ARROW_END) :pointSize];
             }
             else  {
                     [DRAWER PSDrawFreehand:x1 :y1 :x2 :y2 :pointList :lineWidth :isClosed :fillMethod :lineColor :fillColor :(graphicsType & ARROW_START) :(graphicsType & ARROW_END) :pointSize];
             }
         }
         if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
         else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
          else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];
         
        [self drawCP];
    }
}
/*******************************/
- (void)setDrawingPoint:(NSPoint)p { drawingPoint = p; }
/*******************************/
- (void)addNewPoint:(NSPoint)newPoint
{
    PointData *data = [[PointData alloc] initWithPoint:newPoint];
    [pointList addObject:data];
    int mNum = [score findMeasureSameSystemFromCoords:measureNum :newPoint.x :newPoint.y];
    float bPos = [score getBeatPosFromX:newPoint.x inMeasure:mNum];
    data.beatPos = bPos;
    data.measureNum = mNum;
    data.steps = iRound((newPoint.y - [staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
    numCP = (int)[pointList count] + 2;
}
/*******************************/
// incoming number of control point -- 6 = 4 in the list
- (float)getXPosAt:(int)index
{
    if (index > [pointList count] + 2) return 0.0;
    else return [[pointList objectAtIndex:index - 3] xPos];
}
/*******************************/
- (float)getYPosAt:(int)index
{
    if (index > [pointList count] + 2) return 0.0;
    else return [[pointList objectAtIndex:index - 3] yPos];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2:pos.x];
    [self sety2:pos.y];
    [self calcOffsets2];
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
    measureNum = [score findMeasureSameSystemFromCoords: measureNum :x1 :y1];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self countSteps];
}
/*******************************/
- (void)calcOffsets2
{
    measureNum2 = [score findMeasureSameSystemFromCoords: measureNum :x2 :y2];
    beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
    [self countSteps2];
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y1Pos;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x1Pos;
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    y2 = y2Pos;
}
/*******************************/
- (void)setx2:(float)x2Pos
{
    x2 = x2Pos;
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self sety2:[staffAssoc y1] + (steps2 * [staffAssoc staffSpace])];
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    while ((data = [enum1 nextObject])) {
        data.yPos = [staffAssoc y1] + (data.steps * [staffAssoc staffSpace]);
    }
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToSpine
{
    int mNum;
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    id spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    if (measureNum != measureNum2) spine = [score spineFromMeasure:measureNum2];
    [self setx2:[spine getBeatPos:[self beatPos2]] + [staffAssoc x1]];
    int lastMNum = measureNum2;
    while ((data = [enum1 nextObject])) {
        mNum = data.measureNum;
        if (mNum != lastMNum) {
            spine = [score spineFromMeasure:mNum];
            lastMNum = mNum;
        }
        data.xPos = [spine getBeatPos:data.beatPos] + [staffAssoc x1];
    }
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToNewPoint3:(NSPoint)pos
{
    if ([pointList count] < 1) return;
    PointData *data = [pointList objectAtIndex:0];
    data.xPos = pos.x;
    data.yPos = pos.y;
    int mNum = [score findMeasureSameSystemFromCoords:data.measureNum :pos.x :pos.y];
    float bPos = [score getBeatPosFromX:pos.x inMeasure:mNum];
	int st = iRound((pos.y - [staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
    data.steps = st;
    data.measureNum = mNum;
    data.beatPos = bPos;
}
/*******************************/
- (void)adjustToNewPoint4:(NSPoint)pos
{
    if ([pointList count] < 2) return;
    PointData *data = [pointList objectAtIndex:1];
    data.xPos = pos.x;
    data.yPos = pos.y;
    int mNum = [score findMeasureSameSystemFromCoords:data.measureNum :pos.x :pos.y];
    float bPos = [score getBeatPosFromX:pos.x inMeasure:mNum];
	int st = iRound((pos.y - [staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
    data.steps = st;
    data.measureNum = mNum;
    data.beatPos = bPos;
}
/*******************************/
- (void)adjustToNewPoint5:(NSPoint)pos
{
    if ([pointList count] < 3) return;
    PointData *data = [pointList objectAtIndex:2];
    data.xPos = pos.x;
    data.yPos = pos.y;
    int mNum = [score findMeasureSameSystemFromCoords:data.measureNum :pos.x :pos.y];
    float bPos = [score getBeatPosFromX:pos.x inMeasure:mNum];
	int st = iRound((pos.y - [staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
    data.steps = st;
    data.measureNum = mNum;
    data.beatPos = bPos;
}
/*******************************/
- (void)adjustToNewPointExtra:(int)whichCP by:(NSPoint)newPos
{
    
    if (whichCP > [pointList count] + 2) return;
    PointData *data = [pointList objectAtIndex:whichCP - 3];
    data.xPos += newPos.x;
    data.yPos += newPos.y;
    int mNum = [score findMeasureSameSystemFromCoords:data.measureNum :data.xPos :data.yPos];
    float bPos = [score getBeatPosFromX:data.xPos inMeasure:mNum];
	int st = iRound((data.yPos - [staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
    data.steps = st;
    data.measureNum = mNum;
    data.beatPos = bPos;
 }
/*******************************/
- (float)getSmallestX
{
    PointData *data;
    NSEnumerator *enum1 = [pointList objectEnumerator];
	float small = x1;
    if (x2 < x1) small = x2;
    while ((data = [enum1 nextObject])) {
        if (data.xPos < small) small = data.xPos;
    }
    if (drawing && drawingPoint.x < small) small = drawingPoint.x;
	return small;
}
/*******************************/
- (float)getSmallestY
{
    PointData *data;
    NSEnumerator *enum1 = [pointList objectEnumerator];
	float small = y1;
    if (y2 < y1) small = y2;
    while ((data = [enum1 nextObject])) {
        if (data.yPos < small) small = data.yPos;
    }
    if (drawing && drawingPoint.y < small) small = drawingPoint.y;
	return small;
}
/*******************************/
/*******************************/
- (float)getLargestX
{
    PointData *data;
    NSEnumerator *enum1 = [pointList objectEnumerator];
	float large = x1;
    if (x2 > x1) large = x2;
    while ((data = [enum1 nextObject])) {
        if (data.xPos > large) large = data.xPos;
    }
    if (drawing && drawingPoint.x > large) large = drawingPoint.x;
	return large;
}
/*******************************/
- (float)getLargestY
{
    PointData *data;
    NSEnumerator *enum1 = [pointList objectEnumerator];
	float large = y1;
    if (y2 > y1) large = y2;
    while ((data = [enum1 nextObject])) {
        if (data.yPos > large) large = data.yPos;
    }
    if (drawing && drawingPoint.y > large) large = drawingPoint.y;
	return large;
}
/*******************************/

- (NSRect)getEraseRect
{
    float left = [self getSmallestX];
    float right = [self getLargestX];
    float top = [self getLargestY];
    float bottom = [self getSmallestY];
    
    NSRect theRect = NSMakeRect(left - pointSize * .5, bottom - pointSize * .5, right - left + pointSize, top - bottom + pointSize);
    
    return theRect;

}

/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (float)x3
{
    if ([pointList count] > 0) return [[pointList objectAtIndex:0] xPos];
    else return 0.0;
}
/*******************************/
- (float)y3
{
    if ([pointList count] > 0) return [[pointList objectAtIndex:0] yPos];
    else return 0.0;
}
/*******************************/
- (float)x4
{
    if ([pointList count] > 1) return [[pointList objectAtIndex:1] xPos];
    else return 0.0;
}
/*******************************/
- (float)y4
{
    if ([pointList count] > 1) return [[pointList objectAtIndex:1] yPos];
    else return 0.0;
}
/*******************************/
- (float)x5
{
    if ([pointList count] > 2) return [[pointList objectAtIndex:2] xPos];
    else return 0.0;
}
/*******************************/
- (float)y5
{
    if ([pointList count] > 2) return [[pointList objectAtIndex:2] yPos];
    else return 0.0;
}
/*******************************/
- (float)xExtra:(int)cp
{
    if ([pointList count] > cp-3) return [[pointList objectAtIndex:cp-3] xPos];
    else return 0.0;
}
/*******************************/
- (float)yExtra:(int)cp
{
    if ([pointList count] > cp-3) return [[pointList objectAtIndex:cp-3] yPos];
    else return 0.0;
}
/*******************************/
/*******************************/
- (int)measureNum3
{
    if ([pointList count] > 0) return [[pointList objectAtIndex:0] measureNum];
    else return 0;
}
/*******************************/
- (int)measureNum4
{
    if ([pointList count] > 1) return [[pointList objectAtIndex:1] measureNum];
    else return 0;
}
/*******************************/
- (int)measureNum5
{
    if ([pointList count] > 2) return [[pointList objectAtIndex:2] measureNum];
    else return 0;
}
/*******************************/
- (int)measureNumExtra:(int)cp
{
    if ([pointList count] > cp-3) return [[pointList objectAtIndex:cp-3] measureNum];
    else return 0.0;
}
/*******************************/
- (int)steps3
{
    if ([pointList count] > 0) return [[pointList objectAtIndex:0] steps];
    else return 0;
}
/*******************************/
- (int)steps4
{
    if ([pointList count] > 1) return [[pointList objectAtIndex:1] steps];
    else return 0;
}
/*******************************/
- (int)steps5
{
    if ([pointList count] > 2) return [[pointList objectAtIndex:2] steps];
    else return 0;
}
/*******************************/
- (int)stepsExtra:(int)cp
{
    if ([pointList count] > cp-3) return [[pointList objectAtIndex:cp-3] steps];
    else return 0.0;
}
/*******************************/
- (float)beatPos3
{
    if ([pointList count] > 0) return [[pointList objectAtIndex:0] beatPos];
    else return 0;
}
/*******************************/
- (float)beatPos4
{
    if ([pointList count] > 1) return [[pointList objectAtIndex:1] beatPos];
    else return 0;
}
/*******************************/
- (float)beatPos5
{
    if ([pointList count] > 2) return [[pointList objectAtIndex:2] beatPos];
    else return 0;
}
/*******************************/
- (float)beatPosExtra:(int)cp
{
    if ([pointList count] > cp-3) return [[pointList objectAtIndex:cp-3] beatPos];
    else return 0.0;
}
/*******************************/
- (float)deltaBeat3
{
    if ([pointList count] > 0) return [[pointList objectAtIndex:0] deltaBeat];
    else return 0;
}
/*******************************/
- (float)deltaBeat4
{
    if ([pointList count] > 1) return [[pointList objectAtIndex:1] deltaBeat];
    else return 0;
}
/*******************************/
- (float)deltaBeat5
{
    if ([pointList count] > 2) return [[pointList objectAtIndex:2] deltaBeat];
    else return 0;
}
/*******************************/
- (float)deltaBeatExtra:(int)cp
{
    if ([pointList count] > cp-3) return [[pointList objectAtIndex:cp-3] deltaBeat];
    else return 0.0;
}
/*******************************/
/*******************************/
/*******************************/
- (void)setx3:(float)xPos
{
    if ([pointList count] > 0) [[pointList objectAtIndex:0] setXPos:xPos];
}
/*******************************/
- (void)sety3:(float)yPos
{
    if ([pointList count] > 0) [[pointList objectAtIndex:0] setYPos:yPos];
}
/*******************************/
- (void)setx4:(float)xPos
{
    if ([pointList count] > 1) [[pointList objectAtIndex:1] setXPos:xPos];
}
/*******************************/
- (void)sety4:(float)yPos
{
    if ([pointList count] > 1) [[pointList objectAtIndex:1] setYPos:yPos];
}
/*******************************/
- (void)setx5:(float)xPos
{
    if ([pointList count] > 2) [[pointList objectAtIndex:2] setXPos:xPos];
}
/*******************************/
- (void)sety5:(float)yPos
{
    if ([pointList count] > 2) [[pointList objectAtIndex:2] setYPos:yPos];
}
/*******************************/
- (void)setXExtra:(int)cp :(float)xPos
{
    if ([pointList count] > cp-3) [[pointList objectAtIndex:cp-3] setXPos:xPos];
}
/*******************************/
- (void)setYExtra:(int)cp :(float)yPos
{
    if ([pointList count] > cp-3) [[pointList objectAtIndex:cp-3] setYPos:yPos];
}
/*******************************/
- (void)setMeasureNum3:(int)mNum
{
    if ([pointList count] > 0) [[pointList objectAtIndex:0] setMeasureNum:mNum];
}
/*******************************/
- (void)setMeasureNum4:(int)mNum
{
    if ([pointList count] > 1) [[pointList objectAtIndex:1] setMeasureNum:mNum];
}
/*******************************/
- (void)setMeasureNum5:(int)mNum
{
    if ([pointList count] > 2) [[pointList objectAtIndex:2] setMeasureNum:mNum];
}
/*******************************/
- (void)setMeasureNumExtra:(int)cp :(int)mNum
{
    if ([pointList count] > cp-3) [[pointList objectAtIndex:cp-3] setMeasureNum:mNum];
}
/*******************************/
- (void)setBeatPos3:(float)bPos
{
    if ([pointList count] > 0) [[pointList objectAtIndex:0] setBeatPos:bPos];
}
/*******************************/
- (void)setBeatPos4:(float)bPos
{
    if ([pointList count] > 1) [[pointList objectAtIndex:1] setBeatPos:bPos];
}
/*******************************/
- (void)setBeatPos5:(float)bPos
{
    if ([pointList count] > 2) [[pointList objectAtIndex:2] setBeatPos:bPos];
}
/*******************************/
- (void)setBeatPosExtra:(int)cp :(float)bPos
{
    if ([pointList count] > cp-3) [[pointList objectAtIndex:cp-3] setBeatPos:bPos];
}
/*******************************/
- (void)setDeltaBeat3:(float)bPos
{
    if ([pointList count] > 0) [[pointList objectAtIndex:0] setDeltaBeat:bPos];
}
/*******************************/
- (void)setDeltaBeat4:(float)bPos
{
    if ([pointList count] > 1) [[pointList objectAtIndex:1] setDeltaBeat:bPos];
}
/*******************************/
- (void)setDeltaBeat5:(float)bPos
{
    if ([pointList count] > 2) [[pointList objectAtIndex:2] setDeltaBeat:bPos];
}
/*******************************/
- (void)setDeltaBeatExtra:(int)cp :(float)bPos
{
    if ([pointList count] > cp-3) [[pointList objectAtIndex:cp-3] setDeltaBeat:bPos];
}
/*******************************/
- (void)setSteps3:(int)s
{
    if ([pointList count] > 0) [[pointList objectAtIndex:0] setSteps:s];
}
/*******************************/
- (void)setSteps4:(int)s
{
    if ([pointList count] > 1) [[pointList objectAtIndex:1] setSteps:s];
}
/*******************************/
- (void)setSteps5:(int)s
{
    if ([pointList count] > 2) [[pointList objectAtIndex:2] setSteps:s];
}
/*******************************/
- (void)setStepsExtra:(int)cp :(int)s
{
    if ([pointList count] > cp-3) [[pointList objectAtIndex:cp-3] setSteps:s];
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
	return NO;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
}
//*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {  
        [aCoder encodeInt:graphicsType forKey:@"graphicsType"];
        [aCoder encodeBool:isClosed forKey:@"isClosed"];
        [aCoder encodeObject:pointList forKey:@"pointList"];
	}
	else {
        [aCoder encodeValuesOfObjCTypes:"ic", &graphicsType, &isClosed];
        [aCoder encodeObject:pointList];     
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
        graphicsType = [aDecoder decodeIntForKey:@"graphicsType"];
        isClosed = [aDecoder decodeBoolForKey:@"isClosed"];
        pointList = [aDecoder decodeObjectForKey:@"pointList"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"ic", &graphicsType, &isClosed];
		pointList = [aDecoder decodeObject];
	}
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setNumCP :numCP];
    [newObj setGraphicsType:graphicsType];
    [newObj setIsClosed:isClosed];
    [newObj copyPointList:pointList];
}
/*******************************/
- (void)copyPointList:(NSMutableArray *)oldArray;
{
    [pointList removeAllObjects];
    pointList = [[NSMutableArray alloc] initWithArray:oldArray copyItems:YES];
    
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWFreeGraphic *newObj = [[NWFreeGraphic allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}

/*******************************/
- (NSRect)getControlRect1
{
	NSRect theRect = NSMakeRect([self x1]-CP_WIDTH, [self y1]-CP_HEIGHT,  CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (NSRect)getControlRect2
{
	NSRect theRect = NSMakeRect([self x2]-CP_WIDTH, [self y2]-CP_HEIGHT,  CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (NSRect)getControlRect3
{
    if ([pointList count] < 1) return NSZeroRect;
	NSRect theRect = NSMakeRect([self x3]-CP_WIDTH, [self y3]-CP_HEIGHT,  CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (NSRect)getControlRect4
{
    if ([pointList count] < 2) return NSZeroRect;
	NSRect theRect = NSMakeRect([self x4]-CP_WIDTH, [self y4]-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (NSRect)getControlRect5
{
    if ([pointList count] < 2) return NSZeroRect;
	NSRect theRect = NSMakeRect([self x5]-CP_WIDTH, [self y5]-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
#define MIN_STRAIGHT 0.15
- (void)cullPointData
{
    // first move the first three control points.
    if ([pointList count] > 0) {
        x2 = [[pointList objectAtIndex:0] xPos];
        y2 = [[pointList objectAtIndex:0] yPos];
        steps2 = [[pointList objectAtIndex:0] steps];
        measureNum2 = [[pointList objectAtIndex:0] measureNum];
    }
    [pointList removeObjectAtIndex:0];
    if ([pointList count] > 2) {
        NSMutableArray *removeArray = [[NSMutableArray alloc] initWithCapacity:4];
        float angle;
        NSEnumerator *enumerator = [pointList objectEnumerator];
        PointData *data;
        PointData *prevData = [enumerator nextObject];
        NSPoint p1;
        NSPoint p2;
        p1 = NSMakePoint(prevData.xPos, prevData.yPos);
        float prevAngle = 0.0;
        while (data = [enumerator nextObject]) {
             p2 = NSMakePoint(data.xPos, data.yPos);
            angle = atan2f((p2.y - p1.y), (p2.x - p1.x));
            if (fabs(angle - prevAngle) < MIN_STRAIGHT) {
                [removeArray addObject:prevData];
            }
            prevData = data;
            p1 = NSMakePoint(prevData.xPos, prevData.yPos);
            prevAngle = angle;
        }
        NSEnumerator *e = [removeArray objectEnumerator];
        PointData *d;
        while ((d = [e nextObject])) {
            [pointList removeObject:d];
        }
        numCP = (int)[pointList count] + 2;
        [removeArray removeAllObjects];
     }
}

/*******************************/
- (void)preRelease
{
}
/*******************************/
- (void)setGraphicsType:(int)g { graphicsType = g; }
- (void)setIsClosed:(BOOL)yesOrNo { isClosed = yesOrNo; }
- (NSMutableArray *)pointList { return pointList; }
- (BOOL)isClosed { return isClosed; }
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWFreeGraphic\n");
#endif
    if (pointList) {
        [pointList removeAllObjects];
    }
}
/*******************************/
@end
