/*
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
 */



#import "KHMeteringView.h"
#include <math.h>
#import "versionSettings.h"

@class NSGradient;


double dbamp(double db) { return pow(10., 0.05 * db); }
double ampdb(double amp) { return 20. * log10(amp); }

#define kMinBarGap 			3
#define kBarWidth  			11
#define kBarInteriorWidth 	9
#define kClipBoxHeight		6

static NSColor *startColor, *midColor;
static NSColor *color1, *color2, *color3, *color4, *color5, *color6;
@implementation KHMeteringView

- (id)initWithFrame:(NSRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
		mMeterValues = nil;
		mOldMeterValues = nil;	
		drawsMetersOnly = NO;
		mHasClip = NO;
		mMinValue = 0.;
		mMinDB = ampdb(0.);
		mMaxValue = 1.0;
		mMaxDB = ampdb(1.0);
#if MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_5
		if (!startColor) startColor = [NSColor colorWithCalibratedRed:0.0 green:1.0 blue:0.0 alpha:1.0];
		if (!midColor) midColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:0.0 alpha:1.0];
		div2 = (int)(frame.size.width - 2.0);
		div1 = (int)(div2 * 0.65);
#else
		if (!color1) color1 = [[NSColor colorWithCalibratedRed:0.5 green:1.0 blue:0.0 alpha:1.0] retain];
		if (!color2) color2 = [[NSColor colorWithCalibratedRed:0.65 green:1.0 blue:0.0 alpha:1.0] retain];
		if (!color3) color3 = [[NSColor colorWithCalibratedRed:0.8 green:1.0 blue:0.0 alpha:1.0] retain];
		if (!color4) color4 = [[NSColor colorWithCalibratedRed:0.9 green:1.0 blue:0.0 alpha:1.0] retain];
		if (!color5) color5 = [[NSColor colorWithCalibratedRed:1.0 green:0.9 blue:0.0 alpha:1.0] retain];
		if (!color6) color6 = [[NSColor colorWithCalibratedRed:1.0 green:0.75 blue:0.0 alpha:1.0] retain];
		div6 = (int)(frame.size.width - 2.0);
		div1 = (int)((frame.size.width - 2.0) * .3);
		div2 = (int)((frame.size.width - 2.0) * .55);
		div3 = (int)((frame.size.width - 2.0) * .75);
		div4 = (int)((frame.size.width - 2.0) * .85);
		div5 = (int)((frame.size.width - 2.0) * .93);
#endif
    }
    return self;
}
/*************************************/
- (void) dealloc {
}
/*************************************/
- (void)colorTheRect:(NSRect)rect
{
	NSRect subRect;
	CGFloat x1 = NSMinX(rect);
	CGFloat x2 = NSMaxX(rect);
	CGFloat y1 = NSMinY(rect);
	CGFloat y2 = NSMaxY(rect);
#if MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_5
	if (NSAppKitVersionNumber >= NSAppKitVersionNumber10_5) {
		NSGradient *gradient = NULL;
		NSColor *partColor;
		if (x2 > div1) {
			subRect = NSMakeRect(x1, y1, div1-x1, y2-y1);
			gradient = [[NSGradient alloc] initWithStartingColor:startColor endingColor: midColor];
			[gradient drawInRect: subRect angle:0.0];
			subRect = NSMakeRect(div1, y1, x2-div1, y2-y1);
			partColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 - ((x2-div1)/(div2-div1) * .75) blue:0.0 alpha:1.0];
			gradient = [[NSGradient alloc] initWithStartingColor:midColor endingColor:partColor];
			[gradient drawInRect: subRect angle:0.0];
		}
		else {
			partColor = [NSColor colorWithCalibratedRed:((x2/div1) * 1.0) + 0.0 green:1.0 blue:0.0 alpha:1.0];
			gradient = [[NSGradient alloc] initWithStartingColor:startColor endingColor: partColor];
			[gradient drawInRect:rect angle:0.0];
		}
	}
	else {
		if (x2 < div1) {
			[color1 set];
			[NSBezierPath fillRect:rect];
			return;
		}
		else {
			subRect = NSMakeRect(x1, y1, div1-x1,y2-y1);
			[color1 set];
			[NSBezierPath fillRect:subRect];
		}
		if (x2 < div2) {
			subRect = NSMakeRect(div1, y1, x2-div1,y2-y1);
			[color2 set];
			[NSBezierPath fillRect:subRect];
			return;
		}
		else {
			subRect = NSMakeRect(div1, y1, div2-div1,y2-y1);
			[color2 set];
			[NSBezierPath fillRect:subRect];
		}
		if (x2 < div3) {
			subRect = NSMakeRect(div2, y1, x2-div2,y2-y1);
			[color3 set];
			[NSBezierPath fillRect:subRect];
			return;
		}
		else {
			subRect = NSMakeRect(div2, y1, div3-div2,y2-y1);
			[color3 set];
			[NSBezierPath fillRect:subRect];
		}
		if (x2 < div4) {
			subRect = NSMakeRect(div3, y1, x2-div3,y2-y1);
			[color4 set];
			[NSBezierPath fillRect:subRect];
			return;
		}
		else {
			subRect = NSMakeRect(div3, y1, div4-div3,y2-y1);
			[color4 set];
			[NSBezierPath fillRect:subRect];
		}
		if (x2 < div5) {
			subRect = NSMakeRect(div4, y1, x2-div4,y2-y1);
			[color5 set];
			[NSBezierPath fillRect:subRect];
			return;
		}
		else {
			subRect = NSMakeRect(div4, y1, div5-div4,y2-y1);
			[color5 set];
			[NSBezierPath fillRect:subRect];
		}
		subRect = NSMakeRect(div5, y1, x2-div5,y2-y1);
		[color6 set];
		[NSBezierPath fillRect:subRect];	
	}
#else
	if (x2 < div1) {
		[color1 set];
		[NSBezierPath fillRect:rect];
		return;
	}
	else {
		subRect = NSMakeRect(x1, y1, div1-x1,y2-y1);
		[color1 set];
		[NSBezierPath fillRect:subRect];
	}
	if (x2 < div2) {
		subRect = NSMakeRect(div1, y1, x2-div1,y2-y1);
		[color2 set];
		[NSBezierPath fillRect:subRect];
		return;
	}
	else {
		subRect = NSMakeRect(div1, y1, div2-div1,y2-y1);
		[color2 set];
		[NSBezierPath fillRect:subRect];
	}
	if (x2 < div3) {
		subRect = NSMakeRect(div2, y1, x2-div2,y2-y1);
		[color3 set];
		[NSBezierPath fillRect:subRect];
		return;
	}
	else {
		subRect = NSMakeRect(div2, y1, div3-div2,y2-y1);
		[color3 set];
		[NSBezierPath fillRect:subRect];
	}
	if (x2 < div4) {
		subRect = NSMakeRect(div3, y1, x2-div3,y2-y1);
		[color4 set];
		[NSBezierPath fillRect:subRect];
		return;
	}
	else {
		subRect = NSMakeRect(div3, y1, div4-div3,y2-y1);
		[color4 set];
		[NSBezierPath fillRect:subRect];
	}
	if (x2 < div5) {
		subRect = NSMakeRect(div4, y1, x2-div4,y2-y1);
		[color5 set];
		[NSBezierPath fillRect:subRect];
		return;
	}
	else {
		subRect = NSMakeRect(div4, y1, div5-div4,y2-y1);
		[color5 set];
		[NSBezierPath fillRect:subRect];
	}
	subRect = NSMakeRect(div5, y1, x2-div5,y2-y1);
	[color6 set];
	[NSBezierPath fillRect:subRect];	
	
#endif

}	 
/*************************************/
- (void)drawRect:(NSRect)rect {
	int i;
	NSRect bounds = [self bounds];
	
	CGFloat yOffset = firstTrackOffset + .5;
	CGFloat xOffset = 0;
	CGFloat rightGap  = mHasClip ? kClipBoxHeight + 2: 0;
	for ( i = 0; i < mNumChannels; i++) {
		NSRect  barRect = NSMakeRect(.5,  yOffset + .5, bounds.size.width-1.5 - rightGap, kBarWidth-2);
		
		NSPoint pt1 = NSMakePoint(xOffset, yOffset);
		NSPoint pt2 = NSMakePoint(bounds.size.width-.5 - rightGap, yOffset);
		NSPoint pt3 = NSMakePoint(pt2.x, yOffset + kBarWidth-1);
		NSPoint pt4 = NSMakePoint(xOffset, pt3.y);
			
		[[NSColor colorWithCalibratedWhite: .37 alpha: 1] set];	// light color
		[NSBezierPath strokeLineFromPoint: pt1 toPoint: pt2];
		[NSBezierPath strokeLineFromPoint: pt2 toPoint: pt3];
		
		[[NSColor colorWithCalibratedWhite: .75 alpha: 1] set];	// shadow color
		[NSBezierPath strokeLineFromPoint: pt3 toPoint: pt4];
		[NSBezierPath strokeLineFromPoint: pt4 toPoint: pt1];
		
		[[NSColor colorWithCalibratedWhite: .4 alpha: 1] set];
		CGFloat value = roundf(mMeterValues[i * 2]);
		barRect.origin.x = value + 1;
		barRect.size.width = bounds.size.width-2 - value - rightGap;
		[NSBezierPath fillRect: barRect];
        AudioUnitParameterValue curr = mMeterValues[i * 2];
        AudioUnitParameterValue newPeak = mMeterValues[(i * 2) + 1] + .5;
      
        barRect.origin.x = 1;
        barRect.size.width = (CGFloat)curr;
        [self colorTheRect:barRect];
        [[NSColor colorWithCalibratedWhite: .8 alpha: 1] set];
        [NSBezierPath strokeLineFromPoint: NSMakePoint((CGFloat)newPeak, barRect.origin.y) toPoint: NSMakePoint((CGFloat)newPeak, barRect.origin.y+barRect.size.height)];
		yOffset += kMinBarGap + kBarWidth;
	}
	drawsMetersOnly = NO;
}

- (void) setNumChannels: (int) num {
	if (mNumChannels != num) {
		mNumChannels = num;
		if (mMeterValues != nil)
			free(mMeterValues);
		if (mOldMeterValues != nil)
			free(mOldMeterValues);
		if (mClipValues != nil)
			free(mClipValues);
		mMeterValues = (CGFloat *) calloc (2 * num, sizeof(CGFloat));
		mOldMeterValues = (CGFloat *) calloc (2 * num, sizeof(CGFloat));
		mClipValues = (int *) calloc (num, sizeof(int));
		drawsMetersOnly = NO;		
		firstTrackOffset = floorf(([self bounds].size.height - (num * kBarWidth + (num-1) * kMinBarGap))/2);
		[self setNeedsDisplay: YES];
		
	}
}

- (void) setMinValue: (double) num { // lowest value possible slider (should be divisible by 2)
	if (num != mMinValue) {
		mMinValue = num;
		mMinDB = ampdb(num);
		drawsMetersOnly = NO;
		[self setNeedsDisplay: YES];
	}
}

- (void) setMaxValue: (double) num { // highest possible slider value (should be divisible by 2)
	if (num != mMaxValue) {
		mMaxValue = num;
		mMaxDB = ampdb(num);
		drawsMetersOnly = NO;
		[self setNeedsDisplay: YES];
	}
}

- (void) setMinDB: (double) num { 
	if (num != mMinDB) {
		mMinDB = num;
		mMinValue = dbamp(num);
		drawsMetersOnly = NO;
		[self setNeedsDisplay: YES];
	}
}

- (void) setMaxDB: (double) num { 
	if (num != mMaxDB) {
		mMaxDB = num;
		mMaxValue = dbamp(num);
		drawsMetersOnly = NO;
		[self setNeedsDisplay: YES];
	}
}

- (void) setHasClipIndicator: (BOOL) hasClip {
	if (hasClip != mHasClip) {
		mHasClip = hasClip;
		drawsMetersOnly = NO;
		[self setNeedsDisplay: YES];
	}
}

- (CGFloat)pixelForValue: (double) value inSize: (int) size {
	return size * ((value - mMinValue) / (mMaxValue - mMinValue));		// figure out what percentage the value is of the entire range
}

- (void) updateMeters: (AudioUnitParameterValue *) meterValues 
{
	int i;
	if (![self inLiveResize]) {
		int numItems = 4;  // there are only 4 values...
		for (i = 0; i < numItems; i++) {
			double tempValue = dbamp(meterValues[i]);
			mOldMeterValues[i] = mMeterValues[i];
			CGFloat pixelValue = [self pixelForValue: tempValue inSize: (int) [self bounds].size.width];
			CGFloat top = [self bounds].size.width - 2;
			if (pixelValue < 0)
				pixelValue = 0;
			else if (pixelValue > top)
				pixelValue = top;
				
			mMeterValues[i] = pixelValue;
			if (mHasClip) {
				if (tempValue > mMaxValue)
					mClipValues[i] = 1;
			}		
		}
		drawsMetersOnly = YES;
		[self setNeedsDisplay: YES];
	}
}


@end
