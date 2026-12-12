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

@interface TrackController : NSObject
{
    IBOutlet id menu0Outlet;
    IBOutlet id menu1Outlet;
    IBOutlet id menu2Outlet;
    IBOutlet id menu3Outlet;
    IBOutlet id menu4Outlet;
    IBOutlet id menu5Outlet;
    IBOutlet id menu6Outlet;
    IBOutlet id menu7Outlet;
    IBOutlet id menu8Outlet;
    IBOutlet id menu9Outlet;
    IBOutlet id menu10Outlet;
    IBOutlet id menu11Outlet;
    IBOutlet id menu12Outlet;
    IBOutlet id menu13Outlet;
    IBOutlet id menu14Outlet;
    IBOutlet id menu15Outlet;
    IBOutlet id menu16Outlet;
    IBOutlet id menu17Outlet;
    IBOutlet id menu18Outlet;
    IBOutlet id menu19Outlet;
    IBOutlet id menu20Outlet;
    IBOutlet id menu21Outlet;
    IBOutlet id menu22Outlet;
    IBOutlet id menu23Outlet;
    IBOutlet id menu24Outlet;
    IBOutlet id menu25Outlet;
    IBOutlet id menu26Outlet;
    IBOutlet id menu27Outlet;
    IBOutlet id menu28Outlet;
    IBOutlet id menu29Outlet;
    IBOutlet id menu30Outlet;
    IBOutlet id menu31Outlet;
    IBOutlet id menu32Outlet;
    IBOutlet id menu33Outlet;
    IBOutlet id menu34Outlet;
    IBOutlet id menu35Outlet;
    IBOutlet id menu36Outlet;
    IBOutlet id menu37Outlet;
    IBOutlet id menu38Outlet;
    IBOutlet id menu39Outlet;
    IBOutlet id menu40Outlet;
    IBOutlet id menu41Outlet;
    IBOutlet id menu42Outlet;
    IBOutlet id menu43Outlet;
    IBOutlet id menu44Outlet;
    IBOutlet id menu45Outlet;
    IBOutlet id menu46Outlet;
    IBOutlet id menu47Outlet;
    IBOutlet id menu48Outlet;
    IBOutlet id menu49Outlet;
    IBOutlet id menu50Outlet;
    IBOutlet id menu51Outlet;
    IBOutlet id menu52Outlet;
    IBOutlet id menu53Outlet;
    IBOutlet id menu54Outlet;
    IBOutlet id menu55Outlet;
    IBOutlet id menu56Outlet;
    IBOutlet id menu57Outlet;
    IBOutlet id menu58Outlet;
    IBOutlet id menu59Outlet;
    IBOutlet id menu60Outlet;
    IBOutlet id menu61Outlet;
    IBOutlet id menu62Outlet;
    IBOutlet id menu63Outlet;
    IBOutlet id menu64Outlet;
    IBOutlet id menu65Outlet;
    IBOutlet id menu66Outlet;
    IBOutlet id menu67Outlet;
    IBOutlet id menu68Outlet;
    IBOutlet id menu69Outlet;
    IBOutlet id menu70Outlet;
    IBOutlet id menu71Outlet;
    IBOutlet id menu72Outlet;
    IBOutlet id menu73Outlet;
    IBOutlet id menu74Outlet;
    IBOutlet id menu75Outlet;
    IBOutlet id menu76Outlet;
    IBOutlet id menu77Outlet;
    IBOutlet id menu78Outlet;
    IBOutlet id menu79Outlet;
	IBOutlet ScoreView *score;
	NSMutableArray *menuArray;
}
- (int)soundMessageOnTrack:(int)track;
- (void)setSoundMessage:(int)item onTrack:(int)track;
- (void)enableMenuAt:(int)index :(BOOL)yesOrNo;


- (IBAction)newSoundMessage:(id)sender;


- (int)currentSettingAt:(int)whichMenu;
@end
