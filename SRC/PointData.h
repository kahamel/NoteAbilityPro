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

@interface PointData : NSObject
{
    float xPos;
    float yPos;
    float beatPos;
    float deltaBeat;
    int measureNum;
    int steps;
    int other;
}

- (void)setXPos:(float)x;
- (float)xPos;
- (void)setYPos:(float)y;
- (float)yPos;
- (void)setBeatPos:(float)b;
- (float)beatPos;
- (void)setDeltaBeat:(float)b;
- (float)deltaBeat;
- (void)setSteps:(int)s;
- (int)steps;
- (void)setMeasureNum:(int)m;
- (int)measureNum;
- (void)setOther:(int)o;
- (int)other;

- (id)initWithPoint:(NSPoint)newPoint;
@end
