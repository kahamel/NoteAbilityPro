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



#import <Cocoa/Cocoa.h>
#import <AudioUnit/AUComponent.h>


@interface KHMeteringView : NSView {
	int 	mNumChannels;
	double  mMinDB;
	double	mMaxDB;
	double 	mMinValue;
	double 	mMaxValue; 
	
	CGFloat  *mMeterValues;
	CGFloat  *mOldMeterValues;
	
	int	   *mClipValues;
	
	float 	firstTrackOffset;
	float	div1;
	float	div2;
	float	div3;
	float	div4;
	float	div5;
	float	div6;
		
	BOOL drawsMetersOnly;
	BOOL mHasClip;
}

- (void) setNumChannels: (int) num;
- (void) setMinValue: (double) num; // min value (usually 0)
- (void) setMaxValue: (double) num; // max value (usually 1 to √2)

- (void) setMinDB: (double) num; // min db value (usually -INF)
- (void) setMaxDB: (double) num; // max db value (usually 0 to +6)

- (void) setHasClipIndicator: (BOOL) hasClip;

- (void) updateMeters: (AudioUnitParameterValue *) meterValues;	// takes an array of floats
												// meterValue[0]: db value for channel 0
												// meterValue[1]: db peak for channel 0
												// meterValue[2]: db value for channel 1
												// meterValue[3]: db peak for channel 1 ...etc

@end
