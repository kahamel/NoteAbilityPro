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

#import "AntescofoController.h"
#import "MetronomeView.h"
#import "Controller.h"
#import "RoutineCodes.h"
#import "Utilities.h"

// Tthe first play button just triggers antescofo
// The second play button sends the file then triggers antescofo
// Same with the playFrom buttons 

@implementation AntescofoController

/***************************************/
- (id)init
{
   
    self = [super init];
    if (self) {
        antescofoPath = @"";
    }
    return self;
}
/***************************************/
- (void)openAntescofoPanel
{
	if ([antescofoPlayerPanel isVisible]) [antescofoPlayerPanel orderOut:self];
	else {
		[antescofoPlayerPanel setFloatingPanel:YES];
		[antescofoPlayerPanel orderFront:self];
        [antescofoPlayerPanel setFrameAutosaveName:@"AntescofoPlayerPanel"];
		[self updateNetwork];
	}
}
/***************************************/
- (void)updateNetwork
{
	NSString *string = [NSString stringWithFormat:@"%@ %d", [SCORE getFirstNetworkAddress], 
		[SCORE getFirstNetworkPort]];
	[networkOutlet setStringValue:string];
}
/***************************************/
enum { ALL_OFF, FOLLOW1, FOLLOW2, FOLLOWFROM1, FOLLOWFROM2,
	PLAY1, PLAY2, PLAYFROM1, PLAYFROM2, 
};
/***************************************/
- (BOOL)isVisible 
{
	return [antescofoPlayerPanel isVisible];
}
/***************************************/
- (IBAction)saveAntescofoFile:(id)sender
{
	ScoreView *score = SCORE;
	if (score) {
		[CONTROLLER saveAntescofoFirst];
		[antescofoPathOutlet setStringValue:[CONTROLLER getScoreFilePath]];
		[self updateNetwork];
	}
}
/***************************************/
- (IBAction)linkAntescofoFile:(id)sender
{
	ScoreView *score = SCORE;
	if (score) {
		[CONTROLLER linkAntescofo];
		[antescofoPathOutlet setStringValue:[CONTROLLER getScoreFilePath]];
		[self updateNetwork];
	}
}
/***************************************/
- (IBAction)antescofoFollow1:(id)sender
{
	ScoreView *score = SCORE;
	if (whichPlaying == FOLLOW1) {
		[self turnAllButtonsOff];
	}
	else {
		whichPlaying = FOLLOW1;
		if (score) {
			[[CONTROLLER player] sendImmediateMessage:@"antescofo-mess start" :score];
		}
	}
}
/***************************************/
- (IBAction)antescofoFollowFrom1:(id)sender
{
	float bPos;
	ScoreView *score = SCORE;
	if (whichPlaying == FOLLOWFROM1) {
		[self turnAllButtonsOff];
	}
	else {
		[self checkButtons];
		whichPlaying = FOLLOWFROM1;
		if (score) {
			bPos = [[CONTROLLER editor] calcDurFrom:0 :0.0 to:[score cMeasure] :0.0 inScore:score];
			[[CONTROLLER player] sendImmediateMessage:[NSString stringWithFormat:@"antescofo-mess gotobeat %.2f", bPos] :score];
		}
	}
}
/***************************************/
- (IBAction)antescofoFollow2:(id)sender
{
	ScoreView *score = SCORE;
	if (whichPlaying == FOLLOW2) {
		[self turnAllButtonsOff];
	}
	else {
		[self checkButtons];
		whichPlaying = FOLLOW2;
		if (score) {
			if ([[antescofoPathOutlet stringValue] length]) {
				[CONTROLLER remoteAntescofoSave:[antescofoPathOutlet stringValue]];
			}
 			[[CONTROLLER player] sendImmediateMessage:@"antescofo-mess reloadscore"  :score];
			[self waitABit];
			[[CONTROLLER player] sendImmediateMessage:@"antescofo-mess start" :score];
		}
	}
}
/***************************************/
- (IBAction)antescofoFollowFrom2:(id)sender
{
	float bPos;
	ScoreView *score = SCORE;
	if (whichPlaying == FOLLOWFROM2) {
		[self turnAllButtonsOff];
	}
	else {
		[self checkButtons];
		whichPlaying = FOLLOWFROM2;
		if (score) {
			bPos = [[CONTROLLER editor] calcDurFrom:0 :0.0 to:[score cMeasure] :0.0 inScore:score];			
			if ([[antescofoPathOutlet stringValue] length]) {
				[CONTROLLER remoteAntescofoSave:[antescofoPathOutlet stringValue]];
			}
			[[CONTROLLER player] sendImmediateMessage:@"antescofo-mess reloadscore" :score];
			[self waitABit];
			[[CONTROLLER player] sendImmediateMessage:[NSString stringWithFormat:@"antescofo-mess gotobeat %.2f", bPos] :score];
		}
	}
}

/***************************************/
- (IBAction)antescofoPlay1:(id)sender
{
	ScoreView *score = SCORE;
	if (whichPlaying == PLAY1) {
		[self turnAllButtonsOff];
	}
	else {
		[self checkButtons];
		whichPlaying = PLAY1;
		if (score) {
			[[CONTROLLER player] sendImmediateMessage:@"antescofo-mess play" :score];
		}
	}
}
/***************************************/
- (IBAction)antescofoPlayFrom1:(id)sender
{
	float bPos;
	ScoreView *score = SCORE;
	if (whichPlaying == PLAYFROM1) {
		[self turnAllButtonsOff];
	}
	else {
		[self checkButtons];
		whichPlaying = PLAYFROM1;
		if (score) {
			bPos = [[CONTROLLER editor] calcDurFrom:0 :0.0 to:[score cMeasure] :0.0 inScore:score];
			[[CONTROLLER player] sendImmediateMessage:[NSString stringWithFormat:@"antescofo-mess playfrombeat %.2f", bPos] :score];
		}
	}
}
/***************************************/
- (IBAction)antescofoPlay2:(id)sender
{
	ScoreView *score = SCORE;
	if (whichPlaying == PLAY2) {
		[self turnAllButtonsOff];
	}
	else {
		[self checkButtons];
		whichPlaying = PLAY2;
		if (score) {
			if ([[antescofoPathOutlet stringValue] length]) {
				[CONTROLLER remoteAntescofoSave:[antescofoPathOutlet stringValue]];
			}
 			[[CONTROLLER player] sendImmediateMessage:@"antescofo-mess reloadscore" :score];
			[self waitABit];
			[[CONTROLLER player] sendImmediateMessage:@"antescofo-mess play" :score];
		}
	}
}
/***************************************/
- (IBAction)antescofoPlayFrom2:(id)sender
{
	float bPos;
	ScoreView *score = SCORE;
	if (whichPlaying == PLAYFROM2) {
		[self turnAllButtonsOff];
	}
	else {
		[self checkButtons];
		whichPlaying = PLAYFROM2;
		if (score) {
			bPos = [[CONTROLLER editor] calcDurFrom:0 :0.0 to:[score cMeasure] :0.0 inScore:score];			
			if ([[antescofoPathOutlet stringValue] length]) {
				[CONTROLLER remoteAntescofoSave:[antescofoPathOutlet stringValue]];
			}
			[[CONTROLLER player] sendImmediateMessage:@"antescofo-mess reloadscore" :score];
			[self waitABit];
			[[CONTROLLER player] sendImmediateMessage:[NSString stringWithFormat:@"antescofo-mess playfrombeat %.2f", bPos] :score];
		}
	}
}
/***************************************/
- (void)waitABit
{
	NSTimeInterval startTime = [NSDate timeIntervalSinceReferenceDate];
	NSTimeInterval endTime;
	do {
		endTime = [NSDate timeIntervalSinceReferenceDate];
	}
	while (endTime - startTime < 1.0);
}
/***************************************/
- (void)turnAllButtonsOff
{
	ScoreView *score = SCORE;
	switch (whichPlaying) {
		case FOLLOW1: [followButton1 setState:NO]; break;
		case FOLLOW2: [followButton2 setState:NO]; break;
		case FOLLOWFROM1: [followFromButton1 setState:NO]; break;
		case FOLLOWFROM2: [followFromButton2 setState:NO]; break;
		case PLAY1: [playButton1 setState:NO]; break;
		case PLAY2: [playButton2 setState:NO]; break;
		case PLAYFROM1: [playFromButton1 setState:NO]; break;
		case PLAYFROM2: [playFromButton2 setState:NO]; break;
	}
	if (score) [[CONTROLLER player] sendImmediateMessage:@"antescofo-mess stop" :score];
	whichPlaying = ALL_OFF;
}
/***************************************/
- (void)checkButtons
{
	ScoreView *score = SCORE;
	switch (whichPlaying) {
		case FOLLOW1: [followButton1 setState:NO]; break;
		case FOLLOW2: [followButton2 setState:NO]; break;
		case FOLLOWFROM1: [followFromButton1 setState:NO]; break;
		case FOLLOWFROM2: [followFromButton2 setState:NO]; break;
		case PLAY1: [playButton1 setState:NO]; break;
		case PLAY2: [playButton2 setState:NO]; break;
		case PLAYFROM1: [playFromButton1 setState:NO]; break;
		case PLAYFROM2: [playFromButton2 setState:NO]; break;
	}
	if (score) [[CONTROLLER player] sendImmediateMessage:@"antescofo-mess stop" :score];
	whichPlaying = ALL_OFF;
}

/***************************************/
- (id)asPlayButton1 { return playButton1; }
- (id)asPlayButton2  { return playButton2; }
- (id)asPlayFromButton1  { return playFromButton1; }
- (id)asPlayFromButton2  { return playFromButton2; }

@end
