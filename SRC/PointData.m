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
#import "PointData.h"

@implementation PointData

/**********************/
- (id)init
{
    self = [super init];
    if (self) other = 0;
    return self;
}
/**********************/
- (id)initWithPoint:(NSPoint)newPoint
{
    self = [super init];
    xPos = newPoint.x;
    yPos = newPoint.y;
    return self;
}
/**********************/
- (void)setXPos:(float)x { xPos = x; };
- (float)xPos { return xPos; }
- (void)setYPos:(float)y { yPos = y; };
- (float)yPos { return yPos; }
- (void)setBeatPos:(float)b { beatPos = b; };
- (float)beatPos { return beatPos; }
- (void)setDeltaBeat:(float)b { deltaBeat = b; };
- (float)deltaBeat { return deltaBeat; }
- (void)setSteps:(int)s { steps = s; };
- (int)steps { return steps; }
- (void)setMeasureNum:(int)m { measureNum = m; };
- (int)measureNum { return measureNum; }
- (void)setOther:(int)o { other = o; }
- (int)other { return other; }


/*******************************/
- (void)copyDataTo:(id)newObj
{
    [newObj setXPos:xPos];
    [newObj setYPos:yPos];
    [newObj setBeatPos:beatPos];
    [newObj setDeltaBeat:deltaBeat];
    [newObj setSteps:steps];
    [newObj setMeasureNum:measureNum];
    [newObj setOther:other];
}

/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    PointData *newObj = [[PointData allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
        [aCoder encodeFloat:xPos forKey:@"xPos"];
        [aCoder encodeFloat:yPos forKey:@"yPos"];
        [aCoder encodeFloat:beatPos forKey:@"beatPos"];
        [aCoder encodeFloat:deltaBeat forKey:@"deltaBeat"];
        [aCoder encodeInt:measureNum forKey:@"measureNum"];
        [aCoder encodeInt:steps forKey:@"steps"];        
        [aCoder encodeInt:other forKey:@"other"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ffffii",&xPos, &yPos, &beatPos, &deltaBeat, &measureNum, &steps];
		[aCoder encodeValueOfObjCType:"i" at:&other];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
 		xPos = [aDecoder decodeFloatForKey:@"xPos"];
		yPos = [aDecoder decodeFloatForKey:@"yPos"];
		beatPos = [aDecoder decodeFloatForKey:@"beatPos"];
		deltaBeat = [aDecoder decodeFloatForKey:@"deltaBeat"];
		measureNum = [aDecoder decodeIntForKey:@"measureNum"];
		steps = [aDecoder decodeIntForKey:@"steps"];
		if (activity == OPENING_FILE && rVersion < 333) other = 0;
		else  other = [aDecoder decodeIntForKey:@"other"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"ffffii", &xPos, &yPos, &beatPos, &deltaBeat, &measureNum, &steps];
		if (activity == OPENING_FILE && rVersion < 333) other = 0;
		else  [aDecoder decodeValueOfObjCType:"i"at:&other];
	}
    return self;
}
//*******************************/
- (void)dealloc
{
}
@end
