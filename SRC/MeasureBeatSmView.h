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
#import "MeasureBeatView.h"

@interface MeasureBeatSmView : NSView
{
    int measure;
    float beat;
}

@property (nonatomic, retain) NSImage *zero;
@property (nonatomic, retain) NSImage *one;
@property (nonatomic, retain) NSImage *two;
@property (nonatomic, retain) NSImage *three;
@property (nonatomic, retain) NSImage *four;
@property (nonatomic, retain) NSImage *five;
@property (nonatomic, retain) NSImage *six;
@property (nonatomic, retain) NSImage *seven;
@property (nonatomic, retain) NSImage *eight;
@property (nonatomic, retain) NSImage *nine;
@property (nonatomic, retain) NSImage *dot;
@property (nonatomic, retain) NSImage *blank;
@property (nonatomic, retain) NSImage *noteImage;
@property (nonatomic, retain) NSImage *measureImage;
@property (nonatomic, assign) perfList *playbackMap;

- (void)setMeasure:(int)mNum beat:(float)bNum;
- (void)drawMeasure;
- (void)drawBeat;
- (void)setFloatBeat:(float)allBeats inScore:(id)score;
- (void)setMeasureAndBeat:(float)compValue;
- (void)calcMeasureBeatFrom:(float)conductorBeat inScore:(ScoreView *)score;
- (void)setPerfMap:(perfList *)map;
@end
