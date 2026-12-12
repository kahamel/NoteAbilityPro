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

//
#import "NWAll.h"
#import "NWExtendedPedal.h"
#import"PointData.h"

#define CPNEW ([self pointSize] / 4.0)
#define HALF_CPNEW ([self pointSize] / 8.0)


extern int drawingPage;

@implementation NWExtendedPedal


/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        routineCode = EXTENDED_PEDAL;
        numCP = 2;  // start with 2 and increase as needed...
        pointList = [[NSMutableArray alloc] initWithCapacity:2];
        pedalType = 0;
        lineWidth = 0.75;
        isSplit = SPLIT_PEDAL;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) { 
	    [self setColor];
		[self drawSplitPedal];
        [self drawCP];        
    }
}

/*******************************/
- (BOOL)isSplitPedal  // always return yess since we need to keep these in the splitGraphicList
{
	return YES;
}
/*******************************/ 
enum {PEDAL_BEGINNING, PEDAL_MIDDLE, PEDAL_ENDING, PEDAL_COMPLETE};

/*******************************/
- (float)calculateYPosAt:(int)mNum :(float)bPos
{
	int gNum = [staffAssoc gStaffNum];
	System *system = [score findSystemFromMeasure:mNum];
	NWStaff *staff = [system findGlobalStaff:gNum];
	return [[system lyricButtonOn:staff] yPos];
}

/*******************************/
- (void)addNewPoint:(int)mNum :(float)bPos :(float)xPos
{
	NSPoint pt = NSMakePoint(xPos, [self calculateYPosAt:mNum :bPos]);
    PointData *data = [[PointData alloc] initWithPoint:pt];
    data.beatPos = bPos;
    data.measureNum = mNum;
    data.steps = steps;
	[self insertInList:data];
    numCP = (int)[pointList count] + 2;
}
/*******************************/
- (void)insertInList:(PointData *)data
{
	PointData	*cData;
	int counter = 0;
	float currentPoint;
	float insertionPoint = [data beatPos] + ([data measureNum] * 100.0);
	if (![pointList count]) {
		[pointList addObject:data];
		return;
	}
	NSEnumerator *enum1 = [pointList objectEnumerator];
	while ((cData = [enum1 nextObject])) {
		currentPoint = [cData beatPos] + ([cData measureNum] * 100.0);
		if (insertionPoint < currentPoint) {
			[pointList insertObject:data atIndex:counter];
			return;
		}
		counter++;
	}
	[pointList addObject:data];
}
/*******************************/
- (void)adjustToSpine
{
	[super adjustToSpine];
	PointData	*cData;
	NSEnumerator *enum1 = [pointList objectEnumerator];
	int gNum = [staffAssoc gStaffNum];
	while ((cData = [enum1 nextObject])) {
		System *system = [score findSystemFromMeasure:cData.measureNum];
		NWStaff *staff = [system findGlobalStaff:gNum];
		float xPos = [score getXPosFromBeatPos:cData.beatPos inMeasure:cData.measureNum];
        [cData setYPos:[[system lyricButtonOn:staff] yPos]];
//		[cData setYPos:[staff y1] + (steps * [staff staffSpace])];
		[cData setXPos:xPos];
	}		

}
/*******************************/
- (void)adjustToStaff
{
	[super adjustToStaff];
	PointData	*cData;
	NSEnumerator *enum1 = [pointList objectEnumerator];
	int gNum = [staffAssoc gStaffNum];
	while ((cData = [enum1 nextObject])) {
		System *system = [score findSystemFromMeasure:cData.measureNum];
		NWStaff *staff = [system findGlobalStaff:gNum];
        [cData setYPos:[[system lyricButtonOn:staff] yPos]];
//		[cData setYPos:[staff y1] + (steps * [staff staffSpace])];
	}		
}
/*******************************/
- (void)drawSplitPedal
{
	float yStart;
	float xStart = x1;
	float xEnd = x2;
	float startBeat = 0.0;
	float endBeat = 0.0;
	int startM, endM;
	MSpine *mSpine;
	System *nextSys;
	System *system = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];

    if (isSelected) [[CONTROLLER selectionColour] set];
    else [self setLineColor];
    if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
     else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
     else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];

	startM = measureNum;
//	float distance;
    if (staffAssoc != nil) {
        NSMutableArray *tempList = [[NSMutableArray alloc] initWithCapacity:2];
        if (system != system2) {	
            yStart = [[system lyricButtonOn:staffAssoc] yPos];
            mSpine = [[system systemSpine] lastObject];
            xEnd = [[mSpine barline] x1];
            if ([score measure:measureNum isOnPage:drawingPage]) {
                endM = [system lastMeasure];
                startBeat = beatPos;
                endBeat = [[[score mInfoList] objectAtIndex:endM] numBeats] + 0.25;
    //			distance = [[score editor] calcDurFrom:measureNum :beatPos to:endM :endBeat inScore:score];
                [self buildTempList:tempList from:measureNum :beatPos to:endM :endBeat];
                [self drawPedalSegment:xStart :yStart :xEnd :PEDAL_BEGINNING :tempList];		
            }
            nextSys = [score nextSystem:system];
            while (nextSys && nextSys != system2) {
                if ([score measure:[nextSys firstMeasure] isOnPage:drawingPage]) {
                    mSpine = [[system systemSpine] lastObject];
                    xEnd = [[mSpine barline] x1];
                    startM = [nextSys firstMeasure];
                    endM = [nextSys lastMeasure];
                    startBeat = -.25;
                    endBeat = [[[score mInfoList] objectAtIndex:endM] numBeats] + 0.25;
                    NWStaff *thisStaff = [nextSys findGlobalStaff:[staffAssoc gStaffNum]];
                    yStart = [[nextSys lyricButtonOn:thisStaff] yPos];

    //				yStart = [thisStaff y1] + (steps * [thisStaff staffSpace]);
                    xStart = [[[nextSys systemSpine] objectAtIndex:0] startMeasure];
    //				distance = [[score editor] calcDurFrom:startM :startBeat to:endM :endBeat inScore:score];
                    [self buildTempList:tempList from:startM :startBeat to:endM :endBeat];
                    [self drawPedalSegment:xStart :yStart :xEnd : PEDAL_MIDDLE :tempList];
                }
                nextSys = [score nextSystem:nextSys];
            }
            xStart = [[[system2 systemSpine] objectAtIndex:0] startMeasure];
            yStart = [[system2 lyricButtonOn:staffAssoc2] yPos];
            xEnd = x2;
            if ([score measure:measureNum2 isOnPage:drawingPage]) {
                startM = [system2 firstMeasure];
                endM = measureNum2;
                startBeat = -.25;
                endBeat = beatPos2;
    //			distance = [[score editor] calcDurFrom:startM :startBeat to:endM :endBeat inScore:score];
                [self buildTempList:tempList from:startM :startBeat to:endM :endBeat];
                [self drawPedalSegment:xStart :yStart :xEnd :PEDAL_ENDING :tempList];			
            }
        }
        else {
            yStart = [[system lyricButtonOn:staffAssoc] yPos];
            [self buildTempList:tempList from:measureNum :beatPos to:measureNum2 :beatPos2];
            [self drawPedalSegment:xStart :yStart :xEnd :PEDAL_COMPLETE :tempList];
        }
        [tempList removeAllObjects];
     }
    if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
    else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
    else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];
}
//enum {NO_BAR, START_BAR, END_ARROW, END_BAR, END_BAR_ONLY};
/*******************************/
- (void)buildTempList:(NSMutableArray *)list from:(int)mNum1 :(float)bPos1 to:(int)mNum2 :(float)bPos2
{
	[list removeAllObjects];
	PointData *cData;
	NSEnumerator *enum1 = [pointList objectEnumerator];
	while ((cData = [enum1 nextObject])) {
		if (mNum1 == mNum2) {
			if ([cData measureNum] == mNum1 && [cData beatPos] >= bPos1 && [cData beatPos] <= bPos2)  [list addObject:cData];		
		}
		else if ([cData measureNum] == mNum1) {
			if ([cData beatPos] >= bPos1) [list addObject:cData];

		}
		else if ([cData measureNum] == mNum2) {
			if ([cData beatPos] <= bPos2) [list addObject:cData];

		}
		else {
			if ([cData measureNum] > mNum1 && [cData measureNum] < mNum2) [list addObject:cData];	
		}
	}
}
/*******************************/
/* 
we can assume that all the point are on the line and that they are in order - we sort them when they 
are adjusted to ensure this.
*/
/*******************************/
- (void)drawPedalSegment:(float)x1Pos :(float)y1Pos :(float)x2Pos :(int)mode :(NSMutableArray *)pList
{
    switch (mode) {
        case PEDAL_BEGINNING:
            switch(pedalType) {
                case NO_BAR:
                case START_BAR:
                case END_ARROW:
                case END_BAR:
                case END_BAR_ONLY:
                    [DRAWER PSPianoHumpStart:x1Pos :y1Pos :x2Pos :y1Pos :pointSize :lineWidth :pedalType :pList]; break;
            }
            break;
        case PEDAL_MIDDLE:
            switch(pedalType) {
                case NO_BAR:
                case START_BAR:
                case END_ARROW:
                case END_BAR:
                case END_BAR_ONLY:
                    [DRAWER PSPianoHumpMiddle:x1Pos :y1Pos :x2Pos :y1Pos :pointSize :lineWidth :pedalType :pList]; break;
            }
            break;
        case PEDAL_ENDING:
            switch(pedalType) {
                case NO_BAR:
                case START_BAR:
                case END_ARROW:
                case END_BAR:
                case END_BAR_ONLY:
                    [DRAWER PSPianoHumpEnd:x1Pos :y1Pos :x2Pos :y1Pos :pointSize :lineWidth :pedalType :pList]; break;
            }
                break;
        case PEDAL_COMPLETE:
            switch(pedalType) {
                case NO_BAR:
                case START_BAR:
                case END_ARROW:
                case END_BAR:
                case END_BAR_ONLY:
                  [DRAWER PSPianoHumpComplete:x1Pos :y1Pos :x2Pos :y1Pos :pointSize :lineWidth :pedalType :pList]; break;
            }
            break;
    }
}
/*******************************/
- (void)removeSelectedMarkers
{
	UInt64 CPCalc = selectedCP;
	NSMutableArray *removedList = [[NSMutableArray alloc] initWithCapacity:2];
	while (CPCalc > SELECT_SECOND) {
		float result = log2(CPCalc);
		UInt64 whichCP = (UInt64)result;
		CPCalc -= (UInt64)pow(2, whichCP);
		if (whichCP - 2 >= 0 && whichCP - 2 < [pointList count])
			[removedList addObject:[pointList objectAtIndex:whichCP-2]];		
	}
	selectedCP = 0;
	[pointList removeObjectsInArray:removedList];
	[removedList removeAllObjects];
	numCP = (int)[pointList count] + 2;

}
/*******************************/
- (void)sety1:(float)yPos
{
	System *system = [score findSystemFromMeasure:measureNum];
	y1 = [[system lyricButtonOn:staffAssoc] yPos];
}
/*******************************/
- (void)sety2:(float)yPos
{
	System *system = [score findSystemFromMeasure:measureNum2];
	NWStaff *staff = [system findGlobalStaff:[staffAssoc gStaffNum]];
	y2 = [[system lyricButtonOn:staff] yPos];
}
/*******************************/
- (void)constrainAdjustment:(PointData *)data :(int *)mNum :(float *)bPos
{
	System *sys = [score findSystemFromMeasure:*mNum];
	int fMeasure = [sys firstMeasure];
	int lMeasure = [sys lastMeasure];
	float numBeats = [[[score mInfoList] objectAtIndex:lMeasure] numBeats];
	if (*mNum == measureNum && *bPos < beatPos) {
		*bPos = beatPos;
		data.xPos = [score getXPosFromBeatPos:*bPos inMeasure:*mNum];
	}
	else if (*mNum == measureNum2 && *bPos > beatPos2) {
		*bPos = beatPos2;
		data.xPos = [score getXPosFromBeatPos:*bPos inMeasure:*mNum];
	}
	else if (*mNum == fMeasure && *bPos < -0.25) {
		if ( measureNum < *mNum) {
			*mNum = *mNum - 1;
			*bPos = [[[score mInfoList] objectAtIndex:*mNum] numBeats] - 0.25;
			data.xPos = [score getXPosFromBeatPos:*bPos inMeasure:*mNum];
			System *system = [score findSystemFromMeasure:*mNum];
			NWStaff *staff = [system findGlobalStaff:[staffAssoc gStaffNum]];
        	data.yPos = [[system lyricButtonOn:staff] yPos];
			selectedCP = 0;
		}
	}
	else if (*mNum  == lMeasure && *bPos > numBeats) {
		if ( measureNum2 > *mNum) {
			*mNum = *mNum + 1;
			*bPos = 0.0;
			data.xPos = [score getXPosFromBeatPos:*bPos inMeasure:*mNum];
			System *system = [score findSystemFromMeasure:*mNum];
			NWStaff *staff = [system findGlobalStaff:[staffAssoc gStaffNum]];
        	data.yPos = [[system lyricButtonOn:staff] yPos];
			selectedCP = 0;
		}
	}
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2: pos.x];
    measureNum2 = [score findMeasureSameSystemFromCoords:measureNum2 :pos.x :pos.y];
    beatPos2 = [score getBeatPosFromX:pos.x inMeasure:measureNum2];
	System *system = [score findSystemFromMeasure:measureNum2];
	NWStaff *staff = [system findGlobalStaff:[staffAssoc gStaffNum]];
	[self sety2:[[system lyricButtonOn:staff] yPos]];
	[self countSteps2];
}
/*******************************/
- (void)adjustToNewPoint3:(NSPoint)pos
{
    if ([pointList count] < 1) return;
    PointData *data = [pointList objectAtIndex:0];
    data.xPos = pos.x;
    int mNum = [score findMeasureSameSystemFromCoords:data.measureNum :pos.x :pos.y];
    float bPos = [score getBeatPosFromX:pos.x inMeasure:mNum];	
	[self constrainAdjustment:data :&mNum :&bPos];
    data.measureNum = mNum;
    data.beatPos = bPos;
}
/*******************************/
- (void)adjustToNewPoint4:(NSPoint)pos
{
    if ([pointList count] < 2) return;
    PointData *data = [pointList objectAtIndex:1];
    data.xPos = pos.x;
    int mNum = [score findMeasureSameSystemFromCoords:data.measureNum :pos.x :pos.y];
    float bPos = [score getBeatPosFromX:pos.x inMeasure:mNum];
	[self constrainAdjustment:data :&mNum :&bPos];
    data.measureNum = mNum;
    data.beatPos = bPos;
}
/*******************************/
- (void)adjustToNewPoint5:(NSPoint)pos
{
    if ([pointList count] < 3) return;
    PointData *data = [pointList objectAtIndex:2];
    data.xPos = pos.x;
    int mNum = [score findMeasureSameSystemFromCoords:data.measureNum :pos.x :pos.y];
    float bPos = [score getBeatPosFromX:pos.x inMeasure:mNum];
	[self constrainAdjustment:data :&mNum :&bPos];
    data.measureNum = mNum;
    data.beatPos = bPos;
}
/*******************************/
- (void)adjustToNewPointExtra:(int)whichCP by:(NSPoint)newPos
{
    if (whichCP > [pointList count] + 2) return;
    PointData *data = [pointList objectAtIndex:whichCP - 3];
    data.xPos += newPos.x;
    int mNum = [score findMeasureSameSystemFromCoords:data.measureNum :data.xPos :data.yPos];
    float bPos = [score getBeatPosFromX:data.xPos inMeasure:mNum];
	[self constrainAdjustment:data :&mNum :&bPos];
    data.measureNum = mNum;
    data.beatPos = bPos;
 }
/*******************************/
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
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {  
        [aCoder encodeInt:pedalType forKey:@"pedalType"];
        [aCoder encodeObject:pointList forKey:@"humpList"];
	}
	else {
        [aCoder encodeValuesOfObjCTypes:"i", &pedalType];
        [aCoder encodeObject:pointList];     
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
        pedalType = [aDecoder decodeIntForKey:@"pedalType"];
        pointList = [aDecoder decodeObjectForKey:@"humpList"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"i", &pedalType];
		pointList = [aDecoder decodeObject];
	}
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setPedalType:pedalType];
    [newObj copyPointList:pointList];
	[newObj setNumCP:numCP];
}
/*******************************/
- (void)copyPointList:(NSMutableArray *)oldArray;
{
    [pointList removeAllObjects];
    pointList = [[NSMutableArray alloc] initWithArray:oldArray copyItems:YES];
    numCP = (int)[pointList count] + 2;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWExtendedPedal *newObj = [[NWExtendedPedal allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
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
}/*******************************/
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
- (void)setPedalType:(int)p { pedalType = p; }
- (NSMutableArray *)pointList { return pointList; }
- (int)pedalType { return pedalType; }
/*******************************/
/*******************************/
- (id)checkCPAgainstRect:(NSRect)checkRect;
{
    NSRect cPRect;
	int checkM = 0;
    selectedCP = SELECT_NONE;
	if ([score measure:measureNum isOnPage:drawingPage]) {
		cPRect = [self getControlRect1];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
			selectedCP = SELECT_FIRST;
		}
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
        cPRect = [self getControlRect2];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_SECOND;
    }
    if (numCP >= 3) {
	
		checkM = [[pointList objectAtIndex:0] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
        	cPRect = [self getControlRect3];
        	if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            	selectedCP += SELECT_THIRD;
		}
    }
	if (numCP >= 4) {
		checkM = [[pointList objectAtIndex:1] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
        	cPRect = [self getControlRect4];
        	if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            	selectedCP += SELECT_FOURTH;
		}
	}
	if (numCP >= 5) {
		checkM = [[pointList objectAtIndex:2] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
        	cPRect = [self getControlRect5];
        	if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            	selectedCP += SELECT_FIFTH;
		}
	}
    if (numCP > 5) {
        int i;
        PointData *data;
        if ([pointList count] > 3) {
            for (i = 3; i < [pointList count]; ++i) {
                data = [pointList objectAtIndex:i];
				checkM = data.measureNum;
  				if ([score measure:checkM isOnPage:drawingPage]) {
				  cPRect = NSMakeRect(data.xPos-CP_WIDTH, data.yPos-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
					if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
						selectedCP += ((UInt64)(1) << (i + 2));
					}
				}
            }            
        }
    }
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (id)checkCPAgainstNextRect:(NSRect)checkRect;
{
    NSRect cPRect;
	int checkM = 0;
    selectedCP = SELECT_NONE;
	if ([score measure:measureNum isOnPage:drawingPage]) {
       	cPRect = [self getControlRect1];
 		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP = SELECT_FIRST;
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
        cPRect = [self getControlRect2];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_SECOND;
    }
    if (numCP >= 3) {
		checkM = [[pointList objectAtIndex:0] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
        	cPRect = [self getControlRect3];
        	if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            	selectedCP += SELECT_THIRD;
		}
    }
	if (numCP >= 4) {
		checkM = [[pointList objectAtIndex:1] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
        	cPRect = [self getControlRect4];
        	if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            	selectedCP += SELECT_FOURTH;
		}
	}
	if (numCP >= 5) {
		checkM = [[pointList objectAtIndex:2] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
        	cPRect = [self getControlRect5];
        	if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            	selectedCP += SELECT_FIFTH;
		}
	}
    if (numCP > 5) {
        int i;
        PointData *data;
        if ([pointList count] > 3) {
            for (i = 3; i < [pointList count]; ++i) {
                data = [pointList objectAtIndex:i];
				checkM = data.measureNum;
  				if ([score measure:checkM isOnPage:drawingPage]) {
					cPRect = NSMakeRect(data.xPos-CP_WIDTH, data.yPos-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
					if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
						selectedCP += ((UInt64)(1) << (i + 2));
					}
				}
            }            
        }
    }
    if (selectedCP) return self;
    else return nil;
}
- (id)checkCPAgainstRects:(const NSRect *)rectList :(int)count
{
    register int i;
    const NSRect *checkRects = rectList;
    NSRect cPRect, cRect;
	int checkM = 0;
    selectedCP = SELECT_NONE;
	if ([score measure:measureNum isOnPage:drawingPage]) {
    	cPRect = [self getControlRect1];
		for (i = 0; i < count; i++) {
			cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width,
							   checkRects->size.height);
			if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
				selectedCP = SELECT_FIRST; break;
			}
			checkRects++;
		}
	}
    if (numCP >= 2) {
		if ([score measure:measureNum2 isOnPage:drawingPage]) {
			checkRects = rectList;
			cPRect = [self getControlRect2];
			for (i = 0; i < count; i++) {
				cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
				if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
					selectedCP += SELECT_SECOND; break;
				}
				checkRects++;
			}
		}
    }
    if (numCP >= 3) {
		checkM = [[pointList objectAtIndex:0] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
			cPRect = [self getControlRect3];
			for (i = 0; i < count; i++) {
				cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
				if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
					selectedCP += SELECT_THIRD; break;
				}
				checkRects++;
			}
		}
	}
    if (numCP >= 4) {
		checkM = [[pointList objectAtIndex:1] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
			cPRect = [self getControlRect4];
			for (i = 0; i < count; i++) {
				cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
				if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
					selectedCP += SELECT_FOURTH; break;
				}
				checkRects++;
			}
		}
	}
    if (numCP >= 5) {
		checkM = [[pointList objectAtIndex:2] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
			cPRect = [self getControlRect5];
			for (i = 0; i < count; i++) {
				cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
				if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
					selectedCP += SELECT_FIFTH; break;
				}
				checkRects++;
			}
		}
	}
    if (numCP > 5) {
        int j;
        PointData *data;
        NSMutableArray *list = [(NWFreeGraphic *)self pointList];
        if ([list count] > 3) {
            for (j = 3; j < [list count]; ++j) {
                data = [list objectAtIndex:j];
				checkM = [data measureNum];
  				if ([score measure:checkM isOnPage:drawingPage]) {
               		cPRect = NSMakeRect(data.xPos-CP_WIDTH, data.yPos-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
					for (i = 0; i < count; i++) {
						cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
						if (!NSIsEmptyRect(NSIntersectionRect(cRect , cPRect))) {
							selectedCP += ((UInt64)(1) << (j + 2)); break;
						}
						checkRects++;
					}
				}
			}
        }
    }
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (id)checkCPAgainstPt:(NSPoint)checkPoint
{
    NSRect cPRect;
	int checkM = 0;
    selectedCP = SELECT_NONE;
	if ([score measure:measureNum isOnPage:drawingPage]) {
		cPRect = [self getControlRect1];
		if (NSPointInRect(checkPoint , cPRect)) {
			selectedCP = SELECT_FIRST;
			return self;
		}
	}
    if (numCP >= 2) {
		if ([score measure:measureNum2 isOnPage:drawingPage]) {
			cPRect = [self getControlRect2];
			if (NSPointInRect(checkPoint , cPRect))	{
				selectedCP = SELECT_SECOND;
				return self;
			}
		}
	}
    if (numCP >= 3) {
		checkM = [[pointList objectAtIndex:0] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
			cPRect = [self getControlRect3];
			if (NSPointInRect(checkPoint , cPRect)) {
				selectedCP = SELECT_THIRD;
				return self;
			}
		}
    }
    if (numCP >= 4 ) {
		checkM = [[pointList objectAtIndex:1] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
			cPRect = [self getControlRect4];
			if (NSPointInRect(checkPoint , cPRect)) {
				selectedCP = SELECT_FOURTH;
				return self;
			}
		}
	}
    if (numCP >= 5) {
		checkM = [[pointList objectAtIndex:2] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) {
			cPRect = [self getControlRect5];
			if (NSPointInRect(checkPoint , cPRect)) {
				selectedCP = SELECT_FIFTH;
				return self;
			}
		}
    }
    if (numCP > 5 && (routineCode == FREEGRAPHIC || routineCode == EXTENDED_PEDAL)) {
        int i;
        PointData *data;
        NSMutableArray *list = [(NWFreeGraphic *)self pointList];
        if ([list count] > 3) {
            for (i = 3; i < [list count]; ++i) {
                data = [list objectAtIndex:i];
 				checkM = [data measureNum];
 				if ([score measure:checkM isOnPage:drawingPage]) {
				   cPRect = NSMakeRect(data.xPos-CP_WIDTH, data.yPos-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
					if (NSPointInRect(checkPoint , cPRect)) {
						selectedCP = ((UInt64)(1) << (i + 2));
						return self;
					}
				}
			}
        }
            
    }
    return nil;
}
/*******************************/
- (NSRect)getEraseRect
{
	NSRect theRect = [self calcSplitEraseRect];
	return NSInsetRect(theRect, (pointSize * -0.5), (pointSize * -0.5));
}
/*******************************/
- (void)drawSelectedCP1
{
	if ([score measure:measureNum isOnPage:drawingPage]) [super drawSelectedCP1];
}
/*******************************/
- (void)drawSelectedCP2
{
	if ([score measure:measureNum2 isOnPage:drawingPage]) [super drawSelectedCP2];
}
/*******************************/
- (void)drawSelectedCP3
{
	int checkM;
	if (numCP >= 3) {
		checkM = [[pointList objectAtIndex:0] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) [super drawSelectedCP3];
	}
}
/*******************************/
- (void)drawSelectedCP4
{
	int checkM;
	if (numCP >= 4) {
		checkM = [[pointList objectAtIndex:1] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) [super drawSelectedCP4];
	}
}
/*******************************/
- (void)drawSelectedCP5
{
	int checkM;
	if (numCP >= 5) {
		checkM = [[pointList objectAtIndex:2] measureNum];
		if ([score measure:checkM isOnPage:drawingPage]) [super drawSelectedCP5];
	}
}
/*******************************/
- (void)drawSelectedCPExtra
{
    int i, checkM;
    if (numCP > 5) {
        for (i = 6; i <= numCP; ++i) {
			checkM = [[pointList objectAtIndex:i - 3] measureNum];
            if ([score measure:checkM isOnPage:drawingPage]) {
				float xPos = [(NWFreeGraphic *)self getXPosAt:i];
				float yPos = [(NWFreeGraphic *)self getYPosAt:i];
				[[NSColor colorWithCalibratedRed:1.0 green:0.5 blue:0.0 alpha:0.5] set];
                [DRAWER PSFillOval:xPos-CP_HALFWIDTH :yPos-HALF_CPNEW: CPNEW :CPNEW];
                [[NSColor blackColor] set];
                [DRAWER PSFrameOval:xPos-CP_HALFWIDTH :yPos-HALF_CPNEW :CPNEW :CPNEW :0.5];
			}
		}
	}
}
/*******************************/
- (void)drawSelectedExtra
{
	if (selectedCP >= SELECT_EXTRA) {
        int i, checkM;
        for (i = 3; i < [[(NWFreeGraphic *)self pointList] count]; ++i) {
            PointData *data = [[(NWFreeGraphic *)self pointList] objectAtIndex:i];
			checkM = [data measureNum];
            if ([score measure:checkM isOnPage:drawingPage]) {
				 if (selectedCP & ((UInt64)(1) << (i + 2) )) {
                    [[NSColor colorWithCalibratedRed:1.0 green:0.5 blue:0.0 alpha:0.5] set];
                    [DRAWER PSFillOval:data.xPos-CP_HALFWIDTH :data.yPos-HALF_CPNEW :CPNEW :CPNEW];
                     [[NSColor blackColor] set];
                     [DRAWER PSFrameOval:data.xPos-CP_HALFWIDTH :data.yPos-HALF_CPNEW :CPNEW :CPNEW :0.5];
				}
			}
        }
    }
}
/*******************************/
- (void)alterPedalVelocitiesTo:(int)offVel
{
	NSInteger CPCalc = selectedCP;
	while (CPCalc > SELECT_SECOND) {
		float result = log2(CPCalc);
		int whichCP = (int)result;
		CPCalc -= (int)pow(2, whichCP);
		if (whichCP - 2 >= 0 && whichCP - 2 < [pointList count]) {
			[[pointList objectAtIndex:whichCP-2] setOther:offVel];
		}
	}
}

/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWExtendedPedal\n");
#endif
    if (pointList) {
        [pointList removeAllObjects];
    }
}
/*******************************/
@end
