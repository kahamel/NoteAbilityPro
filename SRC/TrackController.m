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

#import "RoutineCodes.h"
#import "Controller.h"
#import "TrackController.h"
/******************************/
@implementation TrackController
/******************************/
- (void)awakeFromNib
{
	//NSLog(@"trackcontroller awakeFromNib");
	if (!menuArray) {
		menuArray = [NSMutableArray arrayWithCapacity:NEW_MAX_STAVES];
		[menuArray addObject:menu0Outlet];
		[menuArray addObject:menu1Outlet];
		[menuArray addObject:menu2Outlet];
		[menuArray addObject:menu3Outlet];
		[menuArray addObject:menu4Outlet];
		[menuArray addObject:menu5Outlet];
		[menuArray addObject:menu6Outlet];
		[menuArray addObject:menu7Outlet];
		[menuArray addObject:menu8Outlet];
		[menuArray addObject:menu9Outlet];
		[menuArray addObject:menu10Outlet];
		[menuArray addObject:menu11Outlet];
		[menuArray addObject:menu12Outlet];
		[menuArray addObject:menu13Outlet];
		[menuArray addObject:menu14Outlet];
		[menuArray addObject:menu15Outlet];
		[menuArray addObject:menu16Outlet];
		[menuArray addObject:menu17Outlet];
		[menuArray addObject:menu18Outlet];
		[menuArray addObject:menu19Outlet];
		[menuArray addObject:menu20Outlet];
		[menuArray addObject:menu21Outlet];
		[menuArray addObject:menu22Outlet];
		[menuArray addObject:menu23Outlet];
		[menuArray addObject:menu24Outlet];
		[menuArray addObject:menu25Outlet];
		[menuArray addObject:menu26Outlet];
		[menuArray addObject:menu27Outlet];
		[menuArray addObject:menu28Outlet];
		[menuArray addObject:menu29Outlet];
		[menuArray addObject:menu30Outlet];
		[menuArray addObject:menu31Outlet];
		[menuArray addObject:menu32Outlet];
		[menuArray addObject:menu33Outlet];
		[menuArray addObject:menu34Outlet];
		[menuArray addObject:menu35Outlet];
		[menuArray addObject:menu36Outlet];
		[menuArray addObject:menu37Outlet];
		[menuArray addObject:menu38Outlet];
		[menuArray addObject:menu39Outlet];
		[menuArray addObject:menu40Outlet];
		[menuArray addObject:menu41Outlet];
		[menuArray addObject:menu42Outlet];
		[menuArray addObject:menu43Outlet];
		[menuArray addObject:menu44Outlet];
		[menuArray addObject:menu45Outlet];
		[menuArray addObject:menu46Outlet];
		[menuArray addObject:menu47Outlet];
		[menuArray addObject:menu48Outlet];
		[menuArray addObject:menu49Outlet];
		[menuArray addObject:menu50Outlet];
		[menuArray addObject:menu51Outlet];
		[menuArray addObject:menu52Outlet];
		[menuArray addObject:menu53Outlet];
		[menuArray addObject:menu54Outlet];
		[menuArray addObject:menu55Outlet];
		[menuArray addObject:menu56Outlet];
		[menuArray addObject:menu57Outlet];
		[menuArray addObject:menu58Outlet];
		[menuArray addObject:menu59Outlet];
		[menuArray addObject:menu60Outlet];
		[menuArray addObject:menu61Outlet];
		[menuArray addObject:menu62Outlet];
		[menuArray addObject:menu63Outlet];
		[menuArray addObject:menu64Outlet];
		[menuArray addObject:menu65Outlet];
		[menuArray addObject:menu66Outlet];
		[menuArray addObject:menu67Outlet];
		[menuArray addObject:menu68Outlet];
		[menuArray addObject:menu69Outlet];
		[menuArray addObject:menu70Outlet];
		[menuArray addObject:menu71Outlet];
		[menuArray addObject:menu72Outlet];
		[menuArray addObject:menu73Outlet];
		[menuArray addObject:menu74Outlet];
		[menuArray addObject:menu75Outlet];
		[menuArray addObject:menu76Outlet];
		[menuArray addObject:menu77Outlet];
		[menuArray addObject:menu78Outlet];
		[menuArray addObject:menu79Outlet];
	}
}
/******************************/
- (void)dealloc
{
	if (menuArray) {
		[menuArray removeAllObjects];
	}
}
/******************************/
- (int)soundMessageOnTrack:(int)track
{
	NSInteger menuItem;
	if (track >= NEW_MAX_STAVES) track = 0;
	menuItem = [[menuArray objectAtIndex:track] indexOfSelectedItem];
	if (menuItem > 0) menuItem++;
	return (int)menuItem;  // Adjusted for QuuickTime...
}
/******************************/
- (void)setSoundMessage:(int)item onTrack:(int)track
{
	if (track >= NEW_MAX_STAVES) track = 0;
	if (item >= QT_OUT) item = item - 1;  // adjustment for removal of QT...
	[[menuArray objectAtIndex:track] selectItemAtIndex:item];
}
/******************************/
- (void)enableMenuAt:(int)index :(BOOL)yesOrNo
{
	if (index >= NEW_MAX_STAVES) index = 0;
	[[menuArray objectAtIndex:index] setEnabled:yesOrNo];
}
/******************************/
- (void)newSoundMessage:(id)sender
{
	int code;
	NSInteger tag = [(NSPopUpButton *)sender tag];
	NSInteger item = [(NSPopUpButton *)sender indexOfSelectedItem];
	if (item >= QT_OUT) item++;
	code = (int)(pow(2.0, (float)item));
	[score passSoundMessage:(int)tag :code];
}
/******************************/
- (int)currentSettingAt:(int)whichMenu
{
	NSInteger item = [[menuArray objectAtIndex:whichMenu] indexOfSelectedItem];
	if (item >= QT_OUT) item = item + 1;
	return (int)item;
}
/******************************/
@end
