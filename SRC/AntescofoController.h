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

@interface AntescofoController : NSObject
{
    IBOutlet id playButton1;
    IBOutlet id playFromButton1;
    IBOutlet id playButton2;
    IBOutlet id playFromButton2;
    IBOutlet id followButton1;
    IBOutlet id followFromButton1;
    IBOutlet id followButton2;
    IBOutlet id followFromButton2;
    IBOutlet id antescofoPlayerPanel;
	IBOutlet NSTextField *antescofoPathOutlet;
	IBOutlet NSTextField *networkOutlet;
	NSString *antescofoPath;
	int whichPlaying;

}
- (void)openAntescofoPanel;
- (BOOL)isVisible;
- (IBAction)saveAntescofoFile:(id)sender;
- (IBAction)linkAntescofoFile:(id)sender;
- (IBAction)antescofoFollow1:(id)sender;
- (IBAction)antescofoFollow2:(id)sender;
- (IBAction)antescofoFollowFrom1:(id)sender;
- (IBAction)antescofoFollowFrom2:(id)sender;
- (IBAction)antescofoPlay1:(id)sender;
- (IBAction)antescofoPlay2:(id)sender;
- (IBAction)antescofoPlayFrom1:(id)sender;
- (IBAction)antescofoPlayFrom2:(id)sender;
- (void)updateNetwork;
- (id)asPlayButton1;
- (id)asPlayButton2;
- (id)asPlayFromButton1;
- (id)asPlayFromButton2;
- (void)turnAllButtonsOff;
- (void)waitABit;
- (void)checkButtons;
@end
