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
#import "CounterView.h"

@interface MeasureBeatView : NSView
{
	int measure;
	float beat;
}
@property (nonatomic, assign) perfList *playbackMap;
@property (nonatomic, strong) NSImage *zero;
@property (nonatomic, strong) NSImage *one;
@property (nonatomic, strong) NSImage *two;
@property (nonatomic, strong) NSImage *three;
@property (nonatomic, strong) NSImage *four;
@property (nonatomic, strong) NSImage *five;
@property (nonatomic, strong) NSImage *six;
@property (nonatomic, strong) NSImage *seven;
@property (nonatomic, strong) NSImage *eight;
@property (nonatomic, strong) NSImage *nine;
@property (nonatomic, strong) NSImage *dot;
@property (nonatomic, strong) NSImage *blank;
@property (nonatomic, strong) NSImage *noteImage;
@property (nonatomic, strong) NSImage *measureImage;

@property (nonatomic) NSPoint mmRect;
@property (nonatomic) NSPoint measure1;
@property (nonatomic) NSPoint measure2;
@property (nonatomic) NSPoint measure3;
@property (nonatomic) NSPoint blankRect;
@property (nonatomic) NSPoint noteRect;
@property (nonatomic) NSPoint beat1;
@property (nonatomic) NSPoint beat2;
@property (nonatomic) NSPoint dotMark;
@property (nonatomic) NSPoint beatFrac1;


- (void)setMeasure:(int)mNum beat:(float)bNum;
- (void)drawMeasure;
- (void)drawBeat;
- (void)setFloatBeat:(float)allBeats inScore:(id)score;
- (void)setMeasureAndBeat:(float)compValue;
- (void)calcMeasureBeatFrom:(float)conductorBeat inScore:(ScoreView *)score;
- (void)setPerfMap:(perfList *)map;
@end
