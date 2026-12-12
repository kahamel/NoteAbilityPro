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

/************
CONTENTS OF FILE:	implementation of ClefType (subClass of Object)
*************/
/*********************************************************************/
#import "TempoData.h"
/******************************/

@implementation TempoData

/******************************/
- (id)init
{
    self = [super init];
    if (self) {
        tempo = 60.0;
        clockTime = 0.0;
    }
    return self;
}
/******************************/
- (id)initWithData:(float)sf :(float)na :(float)t
{
    self = [super init];
    if (self) {
        sfBeat = sf;
        naBeat = na;
        clockTime = t;
        tempo = 60.0;
    }
    return self;
}
/******************************/
- (void)setNABeat:(float)na
{
	naBeat = na;
}
/******************************/
- (void)setSFBeat:(float)sf
{
	sfBeat = sf;
}
/******************************/
- (void)setBeats:(float)na :(float)sf at:(float)t
{
	naBeat = na;
	sfBeat = sf;
	clockTime = t;
}
/******************************/
- (void)setTime:(float)t
{
	clockTime = t;
}
/******************************/
- (float)clockTime { return clockTime; }
/******************************/
- (float)sfBeat { return sfBeat; }
/******************************/
- (float)naBeat { return naBeat; }
/******************************/
- (float)averageTempo:(TempoData *)prevData
{
	float prevSF = [prevData sfBeat];
	float prevTime = [prevData clockTime];
	tempo = 60.0;
	if (clockTime > prevTime && sfBeat > prevSF) {
		tempo = ((sfBeat - prevSF) / (clockTime - prevTime) * 60.0);
	}
	return tempo;
}
/******************************/
- (float)longAverageTempo:(NSMutableArray *)array
{
	NSEnumerator *enum1 = [array reverseObjectEnumerator];
	float t1, t2, t3, t4, t5, t6, t7, t8, t9, t10;
	TempoData *td = [enum1 nextObject];
	t1 = t2 = t3 = t4 = t5 = t6 = t7 = t8 = t9 = t10 = 0.0;
	td = [enum1 nextObject];
	t1 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	td = [enum1 nextObject];
	t2 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	td = [enum1 nextObject];
	t3 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	td = [enum1 nextObject];
	t4 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	td = [enum1 nextObject];
	t5 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	td = [enum1 nextObject];
	t6 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	td = [enum1 nextObject];
	t7 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	td = [enum1 nextObject];
	t8 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	td = [enum1 nextObject];
	t9 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	td = [enum1 nextObject];
	t10 = ((sfBeat - [td sfBeat]) / (clockTime - [td clockTime]) * 60.0);
	tempo = ((t1 * 10) + (t2 * 9) + (t3 * 8) + (t4 * 7) + (t5 * 6) + (t6 * 5) + (t7 * 4) + (t8 * 3) + (t9 * 2) + t10) / 55.0;
	if (tempo < 1.0) tempo = 1.0;
	return tempo;
}
/******************************/
- (float)weightedAverageTempo:(TempoData *)prevData4 :(TempoData *)prevData3 :(TempoData *)prevData2 :(TempoData *)prevData1;
{
	float t1 = (sfBeat - [prevData4 sfBeat]) / (clockTime - [prevData4 clockTime]) * 60.0;
	float t2 = (sfBeat - [prevData3 sfBeat]) / (clockTime - [prevData3 clockTime]) * 60.0;
	float t3 = (sfBeat - [prevData2 sfBeat]) / (clockTime - [prevData2 clockTime]) * 60.0;
	float t4 = (sfBeat - [prevData1 sfBeat]) / (clockTime - [prevData1 clockTime]) * 60.0;
	tempo = ((t1 * 1) + (t2 * 2) + (t3 * 3) + (t4 * 4)) / 10.0;
	if (tempo < 1.0) tempo = 1.0;
	return tempo;
}	
/******************************/
- (void)storeTempo:(float)tempoValue { tempo = tempoValue; }
- (float)tempo { return tempo; }
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC TempoData\n");
#endif	

}
/******************************/



@end
