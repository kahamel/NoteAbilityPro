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

#import "TSView.h"

@interface MTSView:TSView
{
    IBOutlet id check2Outlet;
    IBOutlet id check3Outlet;
    IBOutlet id checkOutlet;
    IBOutlet id denominator2Outlet;
    IBOutlet id denominator3Outlet;
    IBOutlet id numerator2Outlet;
    IBOutlet id numerator3Outlet;   
}
- (void)setCheck:(id)sender;
- (void)drawTS:(id)sender;
- (void)drawTimeSigAt:(int)n :(int)d :(float)x;
- (void)drawCutAt:(float)x;
- (void)drawCommonAt:(float)x;
- (void)setInitialValues:(int)initNum :(int)initDenom;
@end
