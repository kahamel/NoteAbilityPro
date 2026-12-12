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
#import "MeasureBeatView.h"

@implementation MeasureBeatView
@synthesize playbackMap, mmRect, measure1, measure2, measure3, measureImage, dot, dotMark, noteImage, noteRect, beat1, beat2, blank, beatFrac1, blankRect;
@synthesize zero, one, two, three, five, four, six, seven, eight, nine;
/**********************/
- (void)awakeFromNib
{
    mmRect = NSMakePoint(0.0, 0.0);
    measure1 = NSMakePoint(16.0, 0.0);
    measure2 = NSMakePoint(26.0, 0.0);
    measure3 = NSMakePoint(36.0, 0.0);
    blankRect = NSMakePoint(46.0, 0.0);
    noteRect = NSMakePoint(56.0, 0.0);
    beat1 = NSMakePoint(68.0, 0.0);
    beat2 = NSMakePoint(78.0, 0.0);
    dotMark = NSMakePoint(88.0, 0.0);
    beatFrac1 = NSMakePoint(92.0, 0.0);
	zero = [NSImage imageNamed:@"lcdOSm_0.tiff"];
	one = [NSImage imageNamed:@"lcdOSm_1.tiff"];
	two = [NSImage imageNamed:@"lcdOSm_2.tiff"];
	three = [NSImage imageNamed:@"lcdOSm_3.tiff"];
	four = [NSImage imageNamed:@"lcdOSm_4.tiff"];
	five = [NSImage imageNamed:@"lcdOSm_5.tiff"];
	six = [NSImage imageNamed:@"lcdOSm_6.tiff"];
	seven = [NSImage imageNamed:@"lcdOSm_7.tiff"];
	eight = [NSImage imageNamed:@"lcdOSm_8.tiff"];
	nine = [NSImage imageNamed:@"lcdOSm_9.tiff"];
	dot = [NSImage imageNamed:@"lcdOSm_dot.tiff"];
	blank = [NSImage imageNamed:@"lcdOSm_blank.tiff"];
	measureImage = [NSImage imageNamed:@"lcdOSm_measure.tiff"];
	noteImage = [NSImage imageNamed:@"lcdOSm_note.tiff"];
}
/**********************/
- (void)setFloatBeat:(float)allBeats inScore:(id)score
{
	NSEnumerator *enum1 = [[score mInfoList] objectEnumerator];
	MeasureInfo *mInfo;
	float beatCounter = 0.0;
	float previousBeatCounter = 0.0;	
	int measureCounter = 0;
	while ((mInfo = [enum1 nextObject])) {
		beatCounter += [mInfo fullMeasureDur];
		if (beatCounter > allBeats) {
			measure = (measureCounter + 1);
			beat = (allBeats - previousBeatCounter) + 1.0;
            [self setNeedsDisplay:YES];
			return;
		}
		previousBeatCounter = beatCounter;
		measureCounter++;
	}	
}
/**********************/
- (void)setMeasureAndBeat:(float)compValue
{
	measure = (int)compValue / 10000;
	beat = compValue - (float)(measure * 10000.0);
	measure += 1;
	beat += 1.00;
    [self setNeedsDisplay:YES];
}
/**********************/
- (void)setPerfMap:(perfList *)map
{
	playbackMap = map;
}
/**********************/
- (void)calcMeasureBeatFrom:(float)conductorBeat inScore:(ScoreView *)score
{
	NSMutableArray *mInfoList;
	float bMult = 1.0;
	int mNum;
	int measureCounter = 0;
	float startTime = 0.0;
	float prevStart = 0.0;
	int i = 0;
	MeasureInfo *mInfo;
	if (score && playbackMap) {
		mInfoList = [score mInfoList]; 
		conductorBeat -= 1.0;
		while ((*playbackMap)[i] != DONE_MEASURES && startTime <= conductorBeat) {
			mNum = (*playbackMap)[i++];
			mInfo = [mInfoList objectAtIndex:mNum];
			bMult = [mInfo beatMultiplier];
			prevStart = startTime;
			startTime += [mInfo fullMeasureDur];
			measureCounter = mNum + 1;
		}
		beat = ((conductorBeat - prevStart) / bMult) + 1.0;
		measure = measureCounter;
		[self setNeedsDisplay:YES];
	}
}
/**********************/
- (void)setMeasure:(int)mNum beat:(float)bNum
{
	measure = mNum;
	beat = bNum;
	[self display];
}
/**********************/
- (void)drawRect:(NSRect)rect
{
	[measureImage drawAtPoint:mmRect fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
	[self drawMeasure];
	[blank drawAtPoint:blankRect fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
	[noteImage drawAtPoint:noteRect fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
	[dot drawAtPoint:dotMark fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
	[self drawBeat];
}
/**********************/
- (void)drawMeasure
{
	int dig1, dig2, dig3;
	dig1 = dig2 = dig3 = -1;
	if (measure >= 100) {
		dig1 = measure / 100;
		dig2 = (measure % 100) / 10;
		dig3 = measure % 10;
	}
	else if (measure >= 10) {
		dig2 = measure / 10;
		dig3 = measure % 10;
	}
	else dig3 = measure;	
	switch (dig1) {
	 	case 0: [zero drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case -1: [blank drawAtPoint:measure1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
	switch (dig2) {
	 	case 0: [zero drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case -1: [blank drawAtPoint:measure2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
	switch (dig3) {
	 	case 0: [zero drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case -1: [blank drawAtPoint:measure3 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
}
/**********************/
- (void)drawBeat
{
	int dig1, dig2, dig3;
	dig1 = dig2 = -1;
	dig3 = 0;
	int dec = (int)beat;
	int frac = (int)((beat - (float)dec) * 100.0);
	if (dec >= 10) {
		dig1 = dec / 10;
		dig2 = dec % 10;
	}
	else dig2 = dec;
	if (frac >= 10) {
		dig3 = frac / 10;
	}
	switch (dig1) {
	 	case 0: [zero drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case -1: [blank drawAtPoint:beat1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
	switch (dig2) {
	 	case 0: [zero drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case -1: [blank drawAtPoint:beat2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
	switch (dig3) {
	 	case 0: [zero drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case -1: [blank drawAtPoint:beatFrac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
	
}	

/**********************/
- (void)dealloc
{
//    NSLog(@"dealloc measureBeatView");
}
/**********************/
@end
