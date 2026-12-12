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


#import "CypherStruct.h"

@class KeySigView;
@class SymbolView;

@interface CypherView:NSView
{
	int registerLocation; // 1 is high register, -1 is low register
	
	CypherStruct *mainCypher;
    
	IBOutlet NSMatrix *mainOctaves;
	IBOutlet NSMatrix *orn1Octaves;
	IBOutlet NSMatrix *orn2Octaves;
	IBOutlet NSMatrix *orn3Octaves;
	IBOutlet NSMatrix *giftOctaves;

    IBOutlet NSButtonCell *mainBracketOutlet;
    IBOutlet NSButtonCell *orn1BracketOutlet;
    IBOutlet NSButtonCell *orn2BracketOutlet;
    IBOutlet NSButtonCell *orn3BracketOutlet;
    IBOutlet NSButtonCell *giftBracketOutlet;
   
	IBOutlet NSMatrix *symbolMatrix;
	IBOutlet NSMatrix *ornHookMatrix;
    IBOutlet NSMatrix *giftHookMatrix;
    
    IBOutlet NSTabView *tabView;
    IBOutlet NSMatrix *buttonMatrix;
    IBOutlet NSMatrix *durationMatrix;
    IBOutlet NSButton *tripletButton;
    IBOutlet NSButton *quintupletButton;
    IBOutlet NSMatrix *verticalPositionMatrix;
    IBOutlet NSTextField *measureOutlet;
    IBOutlet NSTextField *beatOutlet;
    IBOutlet NSTextField *symbolSizeOutlet;
    IBOutlet NSTextField *keyOutlet;
    IBOutlet KeySigView *keyView;
    IBOutlet NSSlider *keySlider;
    IBOutlet NSMatrix *imageSizeOutlet;
    IBOutlet NSButton *includeDurationOutlet;

    IBOutlet SymbolView *symbolView;
	float pointSize;
	float ornScaleFactor;
    int keyStart;
}
/*******************************/

- (IBAction)sendPitchNumber:(id)sender;
- (IBAction)sendRegisterNumber:(id)sender;
- (IBAction)sendDurationTagValue:(id)sender;
- (IBAction)sendAccidentalTagValue:(id)sender;

- (IBAction)sendMatrixOrnValue:(id)sender; //gets the matrix ornament value
- (IBAction)clearLastSym:(id)sender;//clear button for drawing
- (IBAction)passTabView:(id)sender; // pass the matrix (button) to select the tabview
- (IBAction)clearCypherSegment:(id)sender;

- (IBAction)enterCypher:(id)sender;

- (IBAction)doTriplet:(id)sender;
- (IBAction)doQuintuplet:(id)sender;
- (IBAction)incementCursor:(id)sender;
- (IBAction)setMeasure:(id)sender;
- (IBAction)setBeat:(id)sender;
- (IBAction)doUndo:(id)sender;
- (IBAction)doRedo:(id)sender;
- (IBAction)loadFromScore:(id)sender;
- (IBAction)returnToScore:(id)sender;

- (IBAction)passKey:(id)sender;
- (IBAction)setExtender:(id)sender;
- (IBAction)convertToCypher:(id)sender;
- (IBAction)convertToWestern:(id)sender;
- (IBAction)tieCypherNotes:(id)sender;
- (IBAction)updateDisplay:(id)sender;

- (void)passKeyStroke:(unichar)c;
- (void)setNumber:(int)whichCypher :(int)whichNumber;
- (void)drawOrnamentsAndGift:(float)x1 :(float)y1 :(float)pSize;
- (void)drawMainCypher:(CypherStruct *)cypherStruct :(float)x1 :(float)y1;
- (int)beamsFromType:(int)type;
- (void)drawCypherAcc:(float) xPosition :(float)yPosition :(int)accType  :(BOOL)brackOn :(float)pSize;
- (void)drawOrnCypher:(OrnStruct *)cypherStruct :(float)x1 :(float)y1 withExtension:(BOOL)hasExtension;
- (void)drawDurationFromNoteType:(float)xPos :(float)yPos :(int)noteType :(float)pSize;
- (void)drawHook:(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (void)drawGiftHook:(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (void) drawSymbol: (CypherSymbol *) sym;
- (void)resetInterface;
- (void)passCursorPosition:(int)mNum :(float)bPos;
- (int)getPitch:(int)scaleDegree :(int)octave :(int)keyPitch :(int)acc;
- (void)calcPitches:(CypherStruct *)cypher;
- (void)processNumber:(int)number;
- (void)passMessage:(char *)string;
- (void)changeRegister:(int)direction;
- (void)changeTab:(int)leftOrRight;


@end
