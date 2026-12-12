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

#import "NWTypes.h"

@class Controller;
@class ScoreView;

typedef struct
{
	int numNotes;
	int noteDur;
	int inTimeNum;
	int inTimeDur;
} TupletStruct;


@interface OMConverter:NSObject
{
	Controller *controller;
	NSMutableArray *pasteList;
	NSMutableArray *tupletList;
	NSMutableArray *tuplet2List;
	NSMutableArray *tieList;
	NSMutableArray *beamList;
    NSMutableArray *numeratorList;
    NSMutableArray *denominatorList;
	BOOL polyOpen;
	BOOL tempermentOpen;
	BOOL voiceOpen;
	BOOL measureOpen;
	BOOL meterOpen;
	BOOL chordOpen;
	BOOL noteOpen;
	BOOL durationOpen;
	BOOL restOpen;
	int tieOpen;
	BOOL tupletOpen;
	BOOL tuplet2Open;
	int currentDur;
	int currentNote;
	int currentVoice;
	int currentStaff;
	int currentMeasure;
	int tempermentValue;
	int eventNumber;
	int meterDenominator;
	int meterNumerator;
	int meterWhich;
	int tupletWhich;
	float beatPos;
	float lastDuration;
	float precisePos;
	TupletStruct currentTuplet;	
	TupletStruct currentTuplet2;
	BOOL adjustForNestedTuplet;
    BOOL includeTimeSigs;
}
/****************************************/

- (void)initFromPasteboard:(NSPasteboard *)pboard;
- (void)initFromString:(NSString *)stream :(ScoreView *)score;
- (void)setController:(Controller *)theController;
- (void)calculateTuplet:(noteData *)nd;
- (int)calcRestTypeFrom:(int)omDur :(int *)dots;
- (int)calcNoteTypeFrom:(int)omDur :(int *)dots;
- (float)buildNoteWithCurrentData:(ScoreView *)score;
- (float)buildRestWithCurrentData:(ScoreView *)score;
- (void)buildTupletWithCurrentData:(ScoreView *)score;
- (void)buildNestedTupletWithCurrentData:(ScoreView *)score;
- (void)buildTieWithCurrentData;
- (void)openPoly;
- (void)closePoly;
- (void)openTemperment;
- (void)closeTemperment;
- (void)openMeasure;
- (void)closeMeasure;
- (void)openMeter;
- (void)closeMeter;
- (void)openVoice;
- (void)closeVoice;
- (void)openTuplet;
- (void)closeTuplet:(ScoreView *)score;
- (void)openDuration;
- (void)closeDuration;
- (void)openBreak;
- (void)openNote;
- (void)closeNote:(ScoreView *)score;
- (void)openRest;
- (void)closeRest:(ScoreView *)score;
- (void)openChord;
- (void)closeChord;
- (void)openTie;
- (void)closeTie;
- (void)distributeValue:(int)val;
- (void)doParsingWith:(NSString *)p :(ScoreView *)score;
- (BOOL)isAnInterger:(NSString *)p;
- (void)performThePaste:(ScoreView *)score;
- (void)checkForBeam;
- (void)beamAllGroups:(ScoreView *)score;
- (void)addRestStems:(NSMutableArray *)noteList;
- (void)continueTie;
/*****************************************/
@end
