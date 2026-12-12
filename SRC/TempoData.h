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
CONTENTS OF FILE:
interface for TempoData (subClass of NSObject)
*************/
/*********************************************************************/

@interface TempoData:NSObject
{
	float naBeat;
	float sfBeat;
	float clockTime;
	float tempo;
}

- (id)init;
- (id)initWithData:(float)sf :(float)na :(float)t;
- (void)setNABeat:(float)na;
- (void)setSFBeat:(float)sf;
- (void)setBeats:(float)na :(float)sf at:(float)t;
- (void)setTime:(float)t;
- (float)clockTime;
- (float)sfBeat;
- (float)naBeat;
- (float)averageTempo:(TempoData *)prevData;
- (float)weightedAverageTempo:(TempoData *)prevData4 :(TempoData *)prevData3 :(TempoData *)prevData2 :(TempoData *)prevData1;
- (void)storeTempo:(float)tempoValue;
- (float)tempo;
- (float)longAverageTempo:(NSMutableArray *)array;
@end
