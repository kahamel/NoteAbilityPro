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
CONTENTS OF FILE:	interface of StaffSwitch (subClass of Object)
*************/
/*********************************************************************/

#import <AppKit/AppKit.h>

@interface StaffSwitch : NSObject
{
    int switchType;
    int switchMNum;
    float switchBPos;
    float switchXPos;
}
- (void)setSwitch:(int)theType :(int)mNum :(float)bPos :(float)xPos;
- (int)switchType;
- (int)switchMNum;
- (float)switchBPos;
- (float)switchXPos;
- (void)setSwitchXPos:(float)xPos;
- (void)setSwitchBPos:(float)bPos;
- (void)setSwitchType:(int)newType;
@end
