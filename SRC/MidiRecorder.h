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

//#import "MusicKit.h"

@class Controller;
@class MKMidi;
@class ScoreView;

@interface MidiRecorder:NSObject
{
	BOOL 	metronomeOn;
	BOOL	needsUpdate;
	int 	selectedTrack;
	id		playScoreButton;
	id		playMidiButton;
	id		pickupOutlet;
	id		startDataOutlet;
	id		recordMidiButton;
	id		readFileButton;
	id		quantizeValueOutlet;
	id		metroSpeedOutlet;
	id		textOutlet;
	id		timeSigOutlet;
	id 		metroSlider;
	Controller 	*controller;
	NSWindow 	*window;
	id		allTracksOutlet;
	id		track1Buttons;
	id		track2Buttons;
	id		track3Buttons;
	id		track4Buttons;
	id		track5Buttons;
	id		track6Buttons;
	id		track7Buttons;
	id		track8Buttons;
	id		track9Buttons;
	id		track10Buttons;
	id		track11Buttons;
	id		track12Buttons;
	id		track13Buttons;
	id		track14Buttons;
	id		track15Buttons;
	id		track16Buttons;
	id 		trackList;
	id 		trackButtonList;
	id		insertRestsOutlet;
	id		recordOutlet;
	id		playOutlet;
	id		clickButton;
	id		metroPart;
	id		score;
	id 		quantizeScore;
	id 		allowTriplets;
	id		allowQuintuplets;
	id		allowSeptuplets;
	id		importTimeSignatures;
	id		precisionOutlet;
	id		metroVolume;
	id		quantizeOutlet;
	id		hotButton22;
	id		hotButton23;
	id		hotButton24;
	NSTimer 	*metroRef;
	NSMutableArray *eventList;
	id		measureBeatCounter;
	id		playbackOutlet;
	id		dlsFilter;
//	MKMidi *midiIn;
//	MKMidi *midiOut;
	IBOutlet NSMatrix *midiRecorderNoteType;
	IBOutlet NSButton *inferDynamicsOutlet;
}

- (void)initialize;

- (void)performMidi:(id)whichScore;
- (void)setMetroOn:sender;
- (void)setSwallowRest:sender;
- (void)requantize:sender;
- (void)recordMidi:sender;
- (void)playMidi:sender;
- (void)playScore:sender;
- (void)insertInScore:sender;
- (void)readMidiFile:sender;
- (void)setQuantizeValue:(id)sender;
- (void)setRecorderTuplets:(id)sender;
- (void)clearTrack:sender;
- (void)setRecordTrack:sender;
- (void)reset:sender;
- (void)doHotButton:sender;
- (void)insertInNewDocument:sender;

- (void)stopScore;
- (void)stopMidi;
- (void)makeMetronome;
- (void)setNoteOn:(id)aNote;
- (void)setNoteOff:(id)aNote inPart:(id)thePart;
- (void)setNoteDur:(id)aNote inPart:(id)thePart;
- (float)quantize:(float)time :(int *)tuplet;
- (void)quantizeScore;
- (void)addANote:(int)keyNum :(int)vel :(int)channel :(int)tuplet at:(float)startBeat for:(float)duration
	inPart:(id)thePart;
- (void)stopAll;
- (float)findTimeOfFirstNote:(id)theParts;
- (void)removeFollowingRests;
- (void)stretchToBeat:(NSMutableArray *)noteList;
- (void)setController:(Controller *)theController;
- (NSWindow *)window;
- (void)checkRestLength:(id)aNote :(float)startTime :(float)endTime;
- (float)findNextStart:(NSMutableArray *)noteList :(int)counter :(float)endTime;

- (void)insertRests:(id)parts :(int)stMeasure :(int)endMeasure;

- (int)findLastMeasure:(id)parts;
- (void)organizeTracks;
- (int)parseSplitPoint:(NSString *)theString;
- (void)initScore;
- (void)setTracks;
- (void)enableTracks;
- (void)disableTracks;
- (void)clearRestArray;
- (void)connectOriginalScore;
- (void)checkPlayTracks;

- (void)setPlayTracks;
- (void)clearPlayTrack;
- (void)sendNotesOff;
- (void)setUpCounter;
- (void)updateCounter:(int)counter;
- (void)initCounter;
//- (MKMidi *)midi;
//- (MKMidi *)midiOut;
- (int)metroLoudVolume;
- (int)metroSoftVolume;
- (id)hotButton22;
- (id)hotButton23;
- (id)hotButton24;
- (void)doUpdate:(int)counter;
- (void)afterPerformance;
//- (void)makeQuantizeMetronome:(float)endTime :(MKPart*)newPart;
- (void)startMetronomeTimerAt:(float)mTempo;
- (void)stopMetronomeTimer;
- (void)flashMetro:(id)timer;

//- (void)trashScore:(MKScore *)badScore;
//- (void)addTimeKeyTempoData:(int)type :(MKNote *)aNote;
//-(void)killMidi:(MKMidi *)midiObj;
//- (void)removeRepetitionsFrom:(MKPart *)part;
- (BOOL)appOpenMidiFile:(NSString *)path;
- (void)insertMeter:(int)num :(int)denom inMeasure:(int)mNum;
- (void)createMeterMapFromEventList:(ScoreView *)theScore startingAt:(int)mNum;
- (void)getTimeSig;
- (BOOL)useGraphicalNotes;
- (void)openRequest;
- (void)openMidiFile:(NSString *)fileName;
- (void)finishReadMidi;
- (void)readMidiDidEnd:(NSWindow *)sheet returnCode:(int)returnCode contextInfo:(void *)contextInfo;
- (void)addARawNote:(int)keyNum :(int)vel :(int)channel :(int)tuplet at:(float)startBeat for:(float)duration inPart:(id)thePart;
@end
