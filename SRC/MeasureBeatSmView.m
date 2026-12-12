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
#import "MeasureBeatSmView.h"

@implementation MeasureBeatSmView

@synthesize playbackMap;

static NSImage *zero;
static NSImage *one;
static NSImage *two;
static NSImage *three;
static NSImage *four;
static NSImage *five;
static NSImage *six;
static NSImage *seven;
static NSImage *eight;
static NSImage *nine;
static NSImage *dot;
static NSImage *blank;
static NSImage *noteImage;
static NSImage *measureImage;

static NSPoint mmRect = {0.0, 0.0};
static NSPoint measure1 = {8.0, 0.0};
static NSPoint measure2 = {16.0, 0.0};
static NSPoint measure3 = {24.0, 0.0};
static NSPoint blankRect = {32.0, 0.0};
static NSPoint noteRect = {40.0, 0.0};
static NSPoint beat1 = {48.0, 0.0};
static NSPoint beat2 = {56.0, 0.0};
static NSPoint dotMark = {64.0, 0.0};
static NSPoint beatFrac1 = {67.0, 0.0};
/**********************/
- (void)awakeFromNib
{
	zero = [NSImage imageNamed:@"lcdOTm_0.tiff"];
	one = [NSImage imageNamed:@"lcdOTm_1.tiff"];
	two = [NSImage imageNamed:@"lcdOTm_2.tiff"];
	three = [NSImage imageNamed:@"lcdOTm_3.tiff"];
	four = [NSImage imageNamed:@"lcdOTm_4.tiff"];
	five = [NSImage imageNamed:@"lcdOTm_5.tiff"];
	six = [NSImage imageNamed:@"lcdOTm_6.tiff"];
	seven = [NSImage imageNamed:@"lcdOTm_7.tiff"];
	eight = [NSImage imageNamed:@"lcdOTm_8.tiff"];
	nine = [NSImage imageNamed:@"lcdOTm_9.tiff"];
	dot = [NSImage imageNamed:@"lcdOTm_dot.tiff"];
	blank = [NSImage imageNamed:@"lcdOTm_blank.tiff"];
	measureImage = [NSImage imageNamed:@"lcdOTm_measure.tiff"];
	noteImage = [NSImage imageNamed:@"lcdOTm_note.tiff"];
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
			[self display];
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
	[self display];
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
//	[[measureImage bestRepresentationForDevice:nil] drawAtPoint:mmRect];
	[self drawMeasure];
	[blank drawAtPoint:blankRect fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
//	[[blank bestRepresentationForDevice:nil] drawAtPoint:blankRect];
	[noteImage drawAtPoint:noteRect fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
	[dot drawAtPoint:dotMark fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
//	[[noteImage bestRepresentationForDevice:nil] drawAtPoint:noteRect];
//	[[dot bestRepresentationForDevice:nil] drawAtPoint:dotMark];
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
//	int dig4;
	dig1 = dig2 = -1;
	dig3 = 0; //dig4 = 0;
	int dec = (int)beat;
	int frac = (int)((beat - (float)dec) * 100.0);
	if (dec >= 10) {
		dig1 = dec / 10;
		dig2 = dec % 10;
	}
	else dig2 = dec;
	if (frac >= 10) {
		dig3 = frac / 10;
//		dig4 = frac % 10;
	}
//	else dig4 = frac;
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
}
/**********************/
@end
