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
/********************************/
@implementation BeatGroupView
/********************************/
static int numArray[NUM_BEATS] = {1,1,1,1,0,0,0,0,0,0,0,0};
static int denomArray[NUM_BEATS] = {4,4,4,4,0,0,0,0,0,0,0,0};
static int beatArray[NUM_BEATS] = {8,16,24,32,0,0,0,0,0,0,0,0};
/*************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    return self;


}
/********************************/
- (void)setValuesWith:(MeasureInfo *)mInfo
{
    register int i;
    for (i = 0; i < NUM_BEATS; i++) beatArray[i] = [mInfo getBeatArrayAt:i];
    [self parseBeatArray];
}
/********************************/
- (void)loadArrays
{
    nSliderList = [[NSMutableArray alloc] initWithCapacity:12];
    dSliderList = [[NSMutableArray alloc] initWithCapacity:12]; //KAH MAR09
    [nSliderList addObject:nSlider0];
    [nSliderList addObject:nSlider1];
    [nSliderList addObject:nSlider2];
    [nSliderList addObject:nSlider3];
    [nSliderList addObject:nSlider4];
    [nSliderList addObject:nSlider5];
    [nSliderList addObject:nSlider6];
    [nSliderList addObject:nSlider7];
    [nSliderList addObject:nSlider8];
    [nSliderList addObject:nSlider9];
    [nSliderList addObject:nSlider10];
    [nSliderList addObject:nSlider11];
    [dSliderList addObject:dSlider0];
    [dSliderList addObject:dSlider1];
    [dSliderList addObject:dSlider2];
    [dSliderList addObject:dSlider3];
    [dSliderList addObject:dSlider4];
    [dSliderList addObject:dSlider5];
    [dSliderList addObject:dSlider6];
    [dSliderList addObject:dSlider7];
    [dSliderList addObject:dSlider8];
    [dSliderList addObject:dSlider9];
    [dSliderList addObject:dSlider10];
    [dSliderList addObject:dSlider11];
}
/********************************/
- (void)parseBeatArray
{
    int i;
    int num = 4;
    int denom = 4;
    int counter = 0;
    int n32 = 0;
    int nCounter = 0;
    int previous = 0;
    if (nSliderList == nil) [self loadArrays];
    for (i = 0; i < NUM_BEATS; i++) {
        [[numOutlet cellAtRow:0 column:i] setIntValue:0];
        [[denomOutlet cellAtRow:0 column:i] setIntValue:0];
        numArray[i] = 0;
        denomArray[i] = 0;
    }
    for (i = 0; i < NUM_BEATS; i++) {
        counter = beatArray[i];
        if (counter == 0) break;
        n32 = counter - previous;
        if (n32 % 8 == 0) {
            denom = 4;
            num = n32 / 8;
        }
        else if (n32 % 4 == 0) {
            denom = 8;
            num = n32 / 4;
        }
        else if (n32 % 2 == 0) {
            denom = 16;
            num = n32 / 2;
        }
        [[numOutlet cellAtRow:0 column:nCounter] setIntValue:num];
        [[denomOutlet cellAtRow:0 column:nCounter] setIntValue:denom];
        [self setSlidersAt:nCounter :num :denom];
        nCounter++;
        previous = counter;
    }
    [self display];
}
/********************************/
- (void)setSlidersAt:(int)index :(int)num :(int)denom
{
    int dValue = denomSlider(denom);
    [[nSliderList objectAtIndex:index] setIntValue:num];
    numArray[index] = num;
    [[dSliderList objectAtIndex:index] setIntValue:dValue];
    denomArray[index] = denom;
}
/********************************/
- (void)passNum:(id)sender
{
    int val = [sender intValue];
    [[numOutlet cellAtRow:0 column:[(NSButton *)sender tag]] setIntValue:val];
    numArray[[(NSButton *)sender tag]] = val;
    [self display];
}
/********************************/
- (void)passDenom:(id)sender
{
    int val = [sender intValue];
    if (val == -1) val = 0;
    else val = (int)(pow (2.0,(double) val));
    [[denomOutlet cellAtRow:0 column:[(NSButton *)sender tag]] setIntValue:val];
    denomArray[[(NSButton *)sender tag]] = val;
    [self display];
}
/********************************/
int calcDivision(void)
{
    register int i;
    int division = 8;
    for (i = 0; i < NUM_BEATS; i++)
        if (beatArray[i] % 8 == 4) division = 16;
    for (i = 0; i < NUM_BEATS; i++)
        if (beatArray[i] % 8 == 2 || beatArray[i] % 8 == 6) division = 32;
    for (i = 0; i < NUM_BEATS; i++)
        if (((beatArray[i] % 8) % 2) == 1) division = 64;
    return division;
}
/********************************/
int count32(void)
{
    int count = 0;
    while (beatArray[count] && count < NUM_BEATS) count++;
    return count;
}
/********************************/
void calcBeatArray(void)
{
    int num, denom, i;
    int counter = 0;
    for (i = 0; i < NUM_BEATS; i++) {
        num = numArray[i];
        denom = denomArray[i];
        if (num && denom) {
            counter += num * thirtyMap(denom);
            beatArray[i] = counter;
        }
        else beatArray[i] = 0;
    }
}
/********************************/
int maxValue(void)
{
    int i;
    int val = 0;
    for (i = 0; i < NUM_BEATS; i++) {
        if (beatArray[i] > val) val = beatArray[i];
    }
    return val;
}
/********************************/
#define START_STEM 10.0
#define END_STEM 10.0
#define START_AND_END 20.0
#define TOP 32.0
#define BOTTOM 2.0
#define FULL_HEIGHT 30.0
#define BHEIGHT 4.0
#define BDISTANCE 6.0

void drawBeams(float x1, float y1, float x2, int numBeams)
{
    register int i;
    for (i = 0; i < numBeams; i++) {
        [DRAWER PSDrawBeam:x1 :y1 :x2 :y1 :BHEIGHT];
        y1 -= BDISTANCE;
    }
}

- (void)drawRect:(NSRect)rects
{
    register int i;
    float width;
    int division, count, max, numStems;
    int startValue = 0;
    int endValue = 0;
    int nBeams = 1;
    NSRect bRect = [self bounds];
    calcBeatArray();
    division = calcDivision();
    count = count32();
    max = maxValue();
    numStems = max / thirtyMap(division); // division should not be 64
    width = (bRect.size.width - START_AND_END) / (numStems - 1);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth(bRect, 1.0);
    if (division == 8) nBeams = 1;
    else if (division == 16) nBeams = 2;
    else if (division == 32) nBeams = 3;
    for (i = 0; i < numStems; i++)
        [DRAWER drawRLineWithWidth:START_STEM + (i * width) :BOTTOM :0.0 :FULL_HEIGHT :1.0];
    for (i = 0; i < count; i++) {
        endValue = beatArray[i];
        drawBeams((startValue / thirtyMap(division) * width) + START_STEM, TOP - BHEIGHT,
                  (endValue / thirtyMap(division) * width) + START_STEM - width, nBeams);
        startValue = endValue;
    }
}
/********************************/
- (int)getBeatArrayAt:(int)index
{
    if (index >= NUM_BEATS) return 0;
    return beatArray[index];
}
/********************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC BeatGroupView\n");
#endif	
    if (nSliderList) [nSliderList removeAllObjects];
    if (dSliderList) [dSliderList removeAllObjects];
}
/********************************/
@end
