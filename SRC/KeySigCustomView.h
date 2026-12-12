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
#import "KeySigView.h"
#import "CustomKeySig.h"


@interface KeySigCustomView:KeySigView
{
	IBOutlet id positionOutlet;
	IBOutlet id whichAccOutlet;
	IBOutlet id pitchSliderOutlet;
	IBOutlet id textDisplay;
	CustomKeySig *customKeySig;
}

- (void)clearKeySig:(id)sender;
- (void)setInScore:(id)sender;
- (void)loadKeySig:(id)sender;
- (void)saveKeySig:(id)sender;
- (void)moveAccPitch:(id)sender;
- (void)setThisKeySig:(id)sender;

- (void)drawCustomKeySig;
- (void)drawAcc:(int)whichAcc :(int)hPos :(int)vPos;

- (void)readKeySig:(NSString *)fileName;
@end
