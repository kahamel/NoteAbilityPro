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

/*******************************/

#import "NWDimText.h"


@interface NWTempoText : NWDimText
/*******************************/
{
	int tempoType;
    int measureLink;
    float beatLink;

}
- (void)drawLink;
- (void)setTempoType:(int)t;
- (int)tempoType;
- (void)drawNote;
- (void)setMeasureLink:(int)t;
- (void)setBeatLink:(float)t;
- (int)measureLink;
- (float)beatLink;
- (void)insertNewTempo;
- (float)parseString;
/*******************************/
@end
