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

#import "TransportController.h"
#import "MetronomeView.h"
#import "Controller.h"
#import "RoutineCodes.h"
#import "Utilities.h"
#define MAX_METRONOME 420
#define MIN_METRONOME 4
@implementation TransportController

/***************************************/
- (void)openTransportPanel
{
	if ([transportPanel isVisible]) [transportPanel orderOut:self];
	else {
		[transportPanel setFloatingPanel:YES];
		[transportPanel orderFront:self];
        [transportPanel setFrameAutosaveName:@"TransportPanel"];
	}
}
/***************************************/
- (void)passTempo:(float)newTempo
{
    int newSlider = tempoSliderFromValue((int)newTempo);
    [metronomeOutlet setFloatValue:newTempo];
    [metronomeSlider setIntValue:newSlider];
	[metronomeView changeCentreTempo:newTempo];
	[metronomeView setMetronomeTempo:newTempo];
}
/***************************************/
- (BOOL)isVisible 
{
	return [transportPanel isVisible];
}
/***************************************/
- (void)adjustTempo:(float)deltaY
{
	int tempo = [metronomeOutlet floatValue];
	tempo += deltaY;
	if (tempo > MAX_METRONOME) tempo = MAX_METRONOME;
	if (tempo < MIN_METRONOME) tempo = MIN_METRONOME;
	[metronomeOutlet setIntValue:tempo];  // just use the int value here
	[self transportChangeTempo:metronomeOutlet];
}
/***************************************/
- (IBAction)transportChangeTempo:(id)sender
{
    int sValue;
    float cValue;
    if ([sender isKindOfClass:[NSSlider class]]) {
        sValue = [sender intValue];
        if (sValue > TEMPO_BREAK_3)  cValue = ((sValue - TEMPO_BREAK_3) * TEMPO_MUL_3) + TEMPO_3;
        else if (sValue > TEMPO_BREAK_2) cValue = ((sValue-TEMPO_BREAK_2) * TEMPO_MUL_2) + TEMPO_2;
        else if (sValue > TEMPO_BREAK_1) cValue = ((sValue-TEMPO_BREAK_1) * TEMPO_MUL_1) + TEMPO_1;
        else cValue = (sValue * TEMPO_MUL_0) + TEMPO_0;
		[metronomeOutlet setFloatValue:cValue];
    }
    else {
        cValue = [sender floatValue];
        sValue = tempoSliderFromValue((int)cValue);
        [metronomeSlider setIntValue:sValue];
    }
	[metronomeView setMetronomeTempo:cValue];
	[CONTROLLER changeTempoFromTransport:cValue];
}
/***************************************/
- (void)updateFromMetronomeView:(float)newTempo
{
	int sValue;
	[metronomeOutlet setFloatValue:newTempo];
	sValue = tempoSliderFromValue((int)newTempo);
	[metronomeSlider setIntValue:sValue];
	[CONTROLLER changeTempoFromTransport:newTempo];
}
/***************************************/
- (IBAction)transportPause:(TransportButtonCell *)sender
{
}
/***************************************/
- (IBAction)transportPlay:(TransportButtonCell *)sender
{
}
/***************************************/
- (IBAction)transportPlayFrom:(TransportButtonCell *)sender
{
}
/***************************************/
- (id)playButton { return playButton; };
- (id)playFromButton { return playFromButton; };
- (id)pauseButton { return pauseButton; };
- (id)measureBeatDisplay { return measureBeatDisplay; };
- (id)counterDisplay { return counterDisplay; };
/***************************************/
- (void)remoteTempoAdjust:(float)newTempo
{
	[metronomeView setMetronomeTempo:newTempo];
	[self updateFromMetronomeView:newTempo];
	[metronomeView display];
}
/***************************************/
- (void)remoteCentreTempo
{
	float newTempo = [metronomeView centreTempo];
	[metronomeView setMetronomeTempo:newTempo];
	[self updateFromMetronomeView:newTempo];
	[metronomeView display];	
}
/***************************************/

@end
