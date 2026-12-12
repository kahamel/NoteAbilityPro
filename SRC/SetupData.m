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
implementation of SetupData (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "SetupData.h"
/*********************************************************************/
enum { NO_DATA_KH = -1, TEMPO_DATA = 0, TIMESIG_DATA, KEYSIG_DATA };

@implementation SetupData

/*********************************************************************/
- (id)init
{
    self = [super init];
    if (self) setupType = NO_DATA_KH;
     return self;
}
/*********************************************************************/
- (void)setTempo:(float)tempoValue :(float)time
{
	setupType = KH_tempo;
	tempo = tempoValue;
	scoreTime = time;
}
/*********************************************************************/
- (void)setKeySig:(int)keySigValue :(float)time
{
	setupType = KH_keySignature;
	keySig = keySigValue;
	scoreTime = time;
}
/*********************************************************************/
- (void)setTimeSig:(int)numValue :(int)denomValue :(float)time
{
	setupType = KH_timeSignature;
	num = numValue;
	denom = denomValue;
	scoreTime = time;
}
/*********************************************************************/
- (int)setupType { return setupType; }
- (float)setupScoreTime { return scoreTime; }
- (int)setupNumerator { return num; }
- (int)setupDemonimator { return denom; }
- (float)setupTempo { return tempo; }

/*********************************************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC SetupData\n");
#endif	
}
/*********************************************************************/
@end
