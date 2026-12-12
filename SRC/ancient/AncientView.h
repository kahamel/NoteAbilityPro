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



#import "AncientStruct.h"

@class KeySigView;
@class SymbolView;

@interface AncientView:NSView
{
	int registerLocation; // 1 is high register, -1 is low register
	
	AncientStruct *mainAncient;
    
    IBOutlet NSMatrix *buttonMatrix;
    IBOutlet NSMatrix *durationMatrix;
    IBOutlet NSButton *tripletButton;
    IBOutlet NSButton *quintupletButton;
    IBOutlet NSTextField *measureOutlet;
    IBOutlet NSTextField *beatOutlet;
    IBOutlet NSTextField *keyOutlet;
    IBOutlet KeySigView *keyView;
    IBOutlet NSSlider *keySlider;

	float pointSize;
}
/*******************************/

- (IBAction)sendPitchNumber:(id)sender;
- (IBAction)sendDurationTagValue:(id)sender;
- (IBAction)sendCircle:(id)sender;
- (void)drawMainAncient:(AncientStruct *)ancientStruct :(float)x1 :(float)y1;
- (void)passKeyStroke:(unichar)c;
- (void)passMessage:(char *)string;
- (void)processNumber:(int)number;
- (void)resetInterface;
- (IBAction)enterCypher:(id)sender;
- (IBAction)enterRest:(id)sender;

- (void)passCursorPosition:(int)mNum :(float)bPos;

- (IBAction)setMeasure:(id)sender;
- (IBAction)setBeat:(id)sender;
- (IBAction)incementCursor:(id)sender;
- (IBAction)doTriplet:(id)sender;
- (IBAction)doQuintuplet:(id)sender;
- (IBAction)doUndo:(id)sender;
- (IBAction)doRedo:(id)sender;
- (IBAction)loadFromScore:(id)sender;
- (void)loadSavedImage;
- (IBAction)returnToScore:(id)sender;
- (IBAction)convertToCypher:(id)sender;
- (IBAction)convertToWestern:(id)sender;
- (IBAction)convertToAncient:(id)sender;
- (IBAction)tieCypherNotes:(id)sender;
- (void)drawAncientAcc:(float) xPosition :(float)yPosition :(int)accType  :(float)pSize;

@end
