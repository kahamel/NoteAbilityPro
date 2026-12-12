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

#import <AppKit/AppKit.h>
#import "NWAll.h"
@interface BeatGroupView : NSView
{
    id denomOutlet;
    id numOutlet;
    NSMutableArray *nSliderList;
    NSMutableArray *dSliderList;
    id nSlider0;
    id nSlider1;
    id nSlider2;
    id nSlider3;
    id nSlider4;
    id nSlider5;
    id nSlider6;
    id nSlider7;
    id nSlider8;
    id nSlider9;
    id nSlider10;
    id nSlider11;
    id dSlider0;
    id dSlider1;
    id dSlider2;
    id dSlider3;
    id dSlider4;
    id dSlider5;
    id dSlider6;
    id dSlider7;
    id dSlider8;
    id dSlider9;
    id dSlider10;
    id dSlider11;
}

extern int calcDivision(void);
extern int count32(void);
extern void calcBeatArray(void);
extern void drawBeams(float x1, float y1, float x2, int numBeams);
extern int maxValue(void);

- (void)loadArrays;
- (void)passDenom:(id)sender;
- (void)passNum:(id)sender;
- (int)getBeatArrayAt:(int)index;
- (void)parseBeatArray;
- (void)setValuesWith:(MeasureInfo *)mInfo;
- (void)setSlidersAt:(int)index :(int)num :(int)denom;

@end
