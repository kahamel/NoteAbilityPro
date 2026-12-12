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

@interface TupletController : NSObject
{
    IBOutlet id baseDurationOutlet;
    IBOutlet id baseInTimeOfOutlet;
    IBOutlet id baseTupletOutlet;
    IBOutlet id nestedDurationOutlet;
    IBOutlet id nestedInTimeOfOutlet;
    IBOutlet id nestedTupletOutlet;
    IBOutlet id totalDurationOutlet;
    IBOutlet id totalInTimeOfOutlet;
    IBOutlet id totalTupletOutlet;
    IBOutlet id tupletPanel;
}
- (IBAction)formNestedTuplet:(id)sender;
- (IBAction)receiveDuration:(id)sender;
- (IBAction)receiveNumber:(id)sender;
- (IBAction)transferBase:(id)sender;
- (IBAction)transferNested:(id)sender;
- (IBAction)openTupletPanel:(id)sender;
- (void)doCalculation;
@end
