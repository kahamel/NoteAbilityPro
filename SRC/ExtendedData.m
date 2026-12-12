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
#import "ExtendedData.h"
/*******************************/
/*******************************/
@implementation ExtendedData
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        extendedNoteData.pitch = DEFAULT_DATA_PITCH;
        extendedNoteData.velocity = DEFAULT_DATA_VEL;
        extendedNoteData.channel = DEFAULT_DATA_CHAN;
        extendedNoteData.duration = DEFAULT_DATA_DURATION;
        extendedNoteData.pitchFraction = DEFAULT_DATA_PFRAC;
        extendedNoteData.panLR = DEFAULT_DATA_PAN_LR;
        extendedNoteData.panFB = DEFAULT_DATA_PAN_FB;
        extendedNoteData.panBT = DEFAULT_DATA_PAN_BT;
        extendedNoteData.c2M = DEFAULT_DATA_C2M;
        extendedNoteData.c2M2 = DEFAULT_DATA_C2M2;
        extendedNoteData.stretchFactor = DEFAULT_DATA_STRETCH;
        extendedNoteData.grainSize = DEFAULT_DATA_GRAIN;
        extendedNoteData.extra1 = 0;
        extendedNoteData.extra2 = 0;
        extendedNoteData.extraF1 = 0.0;
        extendedNoteData.extraF2 = 0.0;
    }
    return self;
}
/*********************************************/
- (extendedDataStruct *)extendedNoteData
{
	return &extendedNoteData;
}
/*********************************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		NSLog(@"exporting extendedData");
		[aCoder encodeInt:extendedNoteData.pitch forKey:@"ex.pitch"];
		[aCoder encodeInt:extendedNoteData.velocity forKey:@"ex.velocity"];
		[aCoder encodeInt:extendedNoteData.channel forKey:@"ex.channel"];
		[aCoder encodeInt:extendedNoteData.duration forKey:@"ex.duration"];
		[aCoder encodeFloat:extendedNoteData.pitchFraction forKey:@"ex.pitchFraction"];
		[aCoder encodeFloat:extendedNoteData.panLR forKey:@"ex.panLR"];
		[aCoder encodeFloat:extendedNoteData.panFB forKey:@"ex.panFB"];
		[aCoder encodeFloat:extendedNoteData.panBT forKey:@"ex.panBT"];
		[aCoder encodeFloat:extendedNoteData.c2M forKey:@"ex.c2M"];
		[aCoder encodeFloat:extendedNoteData.c2M2 forKey:@"ex.c2M2"];
		[aCoder encodeFloat:extendedNoteData.stretchFactor forKey:@"ex.stretchFactor"];
		[aCoder encodeInt:extendedNoteData.grainSize forKey:@"ex.grainSize"];
		[aCoder encodeInt:extendedNoteData.extra1 forKey:@"ex.extra1"];
		[aCoder encodeInt:extendedNoteData.extra2 forKey:@"ex.extra2"];
		[aCoder encodeFloat:extendedNoteData.extraF1 forKey:@"ex.extraF1"];
		[aCoder encodeFloat:extendedNoteData.extraF2 forKey:@"ex.extraF2"];
	}
	else {
		[aCoder encodeValueOfObjCType:"{cccifffffffiiiff}" at:&extendedNoteData];
	}
}
/*********************************************/
- (int)getChannel
{
	return extendedNoteData.channel;
}
/*********************************************/
- (int)getPitch
{
	return extendedNoteData.pitch;
}
/*********************************************/
- (int)getVelocity
{
	return extendedNoteData.velocity;
}
/*********************************************/
- (int)getDuration
{
	return extendedNoteData.duration;
}
/*********************************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
		extendedNoteData.pitch = (char)[aDecoder decodeIntForKey:@"ex.pitch"]; 
		extendedNoteData.velocity = (char)[aDecoder decodeIntForKey:@"ex.velocity"]; 
		extendedNoteData.channel = (char)[aDecoder decodeIntForKey:@"ex.channel"]; 
		extendedNoteData.duration = [aDecoder decodeIntForKey:@"ex.duration"]; 
		extendedNoteData.pitchFraction = [aDecoder decodeFloatForKey:@"ex.pitchFraction"]; 
		extendedNoteData.panLR = [aDecoder decodeFloatForKey:@"ex.panLR"]; 
		extendedNoteData.panFB = [aDecoder decodeFloatForKey:@"ex.panFB"]; 
		extendedNoteData.panBT = [aDecoder decodeFloatForKey:@"ex.panBT"]; 
		extendedNoteData.c2M = [aDecoder decodeFloatForKey:@"ex.c2M"]; 
		extendedNoteData.c2M2 = [aDecoder decodeFloatForKey:@"ex.c2M2"]; 
		extendedNoteData.stretchFactor = [aDecoder decodeFloatForKey:@"ex.stretchFactor"]; 
		extendedNoteData.grainSize = [aDecoder decodeIntForKey:@"ex.grainSize"]; 
		extendedNoteData.extra1 = [aDecoder decodeIntForKey:@"ex.extra1"]; 
		extendedNoteData.extra2 = [aDecoder decodeIntForKey:@"ex.extra2"]; 
		extendedNoteData.extraF1 = [aDecoder decodeFloatForKey:@"ex.extraF1"]; 
		extendedNoteData.extraF2 = [aDecoder decodeFloatForKey:@"ex.extraF2"]; 
	}
	else [aDecoder decodeValueOfObjCType:"{cccifffffffiiiff}" at:&extendedNoteData];
    return self;
}
- (void)setExtendedPitch:(int)ptch { extendedNoteData.pitch = ptch; }
- (void)setExtendedVelocity:(int)vel { extendedNoteData.velocity = vel; }
- (void)setExtendedDuration:(int)dur { extendedNoteData.duration = dur; }
/*********************************************/
- (NSString *)message
{
	return [NSString stringWithFormat:@"naNoteIn %d %d %d %d %.2f %.2f %.2f %.2f %.2f %.2f %.2f %d %d %d %.2f %.2f", 
		extendedNoteData.pitch, extendedNoteData.velocity, extendedNoteData.channel, extendedNoteData.duration,
		extendedNoteData.pitchFraction, extendedNoteData.panLR, extendedNoteData.panFB, extendedNoteData.panBT,
		extendedNoteData.c2M, extendedNoteData.c2M2, extendedNoteData.stretchFactor, extendedNoteData.grainSize,
		extendedNoteData.extra1, extendedNoteData.extra2, extendedNoteData.extraF1, extendedNoteData.extraF2];
}
/*********************************************/
- (NSString *)oscMessage
{
	return [NSString stringWithFormat:@"/naNoteIn %d %d %d %d %.2f %.2f %.2f %.2f %.2f %.2f %.2f %d %d %d %.2f %.2f",
            extendedNoteData.pitch, extendedNoteData.velocity, extendedNoteData.channel, extendedNoteData.duration,
            extendedNoteData.pitchFraction, extendedNoteData.panLR, extendedNoteData.panFB, extendedNoteData.panBT,
            extendedNoteData.c2M, extendedNoteData.c2M2, extendedNoteData.stretchFactor, extendedNoteData.grainSize,
            extendedNoteData.extra1, extendedNoteData.extra2, extendedNoteData.extraF1, extendedNoteData.extraF2];
}
/*********************************************/
- (void)copyDataTo:newObj
{
	extendedDataStruct *newData = [newObj extendedNoteData];
	newData->pitch = extendedNoteData.pitch;
	newData->velocity = extendedNoteData.velocity;
	newData->channel = extendedNoteData.channel;
	newData->duration = extendedNoteData.duration;
	newData->pitchFraction = extendedNoteData.pitchFraction;
	newData->panLR = extendedNoteData.panLR;
	newData->panFB = extendedNoteData.panFB;
	newData->panBT = extendedNoteData.panBT;
	newData->c2M = extendedNoteData.c2M;
	newData->c2M2 = extendedNoteData.c2M2;
	newData->stretchFactor = extendedNoteData.stretchFactor;
	newData->grainSize = extendedNoteData.grainSize;
	newData->extra1 = extendedNoteData.extra1;
	newData->extra2 = extendedNoteData.extra2;
	newData->extraF1 = extendedNoteData.extraF1;
	newData->extraF2 = extendedNoteData.extraF2;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    ExtendedData *newObj = [[ExtendedData allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC ExtendedData\n");
#endif	
}
/*******************************/
@end
