//
//  MidiRecorderPanel.h
//  NoteAbilityPro
//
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

#import "NWAll.h"
#import "TSView.h"
#import <Cocoa/Cocoa.h>

@class KHMidiFileReader;
@class TSView;
@class MeasureBeatView;

@interface MidiRecorderPanel : NSWindowController

{
   BOOL playTracks[TRACKS+1];
}
@property (nonatomic, weak) IBOutlet NSMatrix *playOutlet;
@property (nonatomic, weak) IBOutlet NSMatrix *recordOutlet;
@property (nonatomic, weak) IBOutlet NSMatrix *allTracksOutlet;
@property (nonatomic, weak) IBOutlet NSButtonCell *readFileButton;
@property (nonatomic, weak) IBOutlet NSMatrix *track1Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track2Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track3Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track4Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track5Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track6Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track7Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track8Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track9Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track10Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track11Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track12Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track13Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track14Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track15Button;
@property (nonatomic, weak) IBOutlet NSMatrix *track16Button;
@property (weak) IBOutlet NSMatrix *quantizeOutlet;
@property (weak) IBOutlet NSButton *allowTriplets;
@property (weak) IBOutlet NSButton *allowQuintuplets;
@property (weak) IBOutlet NSButton *allowSeptuplets;
@property (weak) IBOutlet NSButton *inferDynamics;
@property (weak) IBOutlet NSButton *importTimeSignatures;
@property (weak) IBOutlet NSSlider *metroSlider;
@property (weak) IBOutlet NSTextField *pickupOutlet;
@property (weak) IBOutlet NSTextField *textOutlet;
@property (weak) IBOutlet NSMatrix *midiRecorderNoteType;
@property (weak) IBOutlet NSButton *importTempo;
@property (weak) IBOutlet NSButton *metroOnOutlet;
@property (weak) IBOutlet NSTextField *metroVolume;
@property (weak) IBOutlet TSView *timeSigOutlet;
@property (weak) IBOutlet MeasureBeatView *measureBeatCounter;
@property (weak) IBOutlet NSTextField *metroTextOutlet;
@property (weak) IBOutlet NSButtonCell *playMidiButton;
@property (weak) IBOutlet NSButtonCell *playScoreButton;
@property (weak) IBOutlet NSMatrix *playbackOutlet;
@property (weak) IBOutlet NSButtonCell *recordMidiButton;
@property (weak) IBOutlet NSButton *clickButton;
@property (weak) IBOutlet NSButton *insertRestsOutlet;
@property (weak) IBOutlet NSButton *formatPagesOutlet;
@property (weak) IBOutlet NSTextField *startingMeasureOutlet;
@property (weak) IBOutlet NSTextField *startingBeatOutlet;

@property (nonatomic, weak) Controller *controller;
@property (nonatomic, strong) NSMutableArray *eventList;
@property (nonatomic, strong) NSMutableArray *trackList;
@property (nonatomic, strong) NSArray *trackButtonList;
@property (nonatomic) NSInteger selectedTrack;
@property (nonatomic) BOOL playingFile;
@property (nonatomic) NSInteger startWait;
@property (nonatomic) NSInteger recordMode;
@property (nonatomic) NSInteger measuresOfPickup;
@property (nonatomic) NSInteger numberBeats;
@property (nonatomic) NSInteger beatSize;
@property (nonatomic) float quantizeValue;
@property (nonatomic) float swallowRestValue;
@property (nonatomic, strong) KHMidiFileReader *midiFileReader;
@property (nonatomic, strong) KHScore *midiScore;
@property (nonatomic, strong) KHScore *quantizedScore;
@property (nonatomic, weak) KHConductor *conductor;

@property (nonatomic, strong) NSTimer *metroRef;
@property (nonatomic, strong) KHPart *recordingPart;
@property (nonatomic) float lastEventTime;

- (id)init;
- (void)initialize;
- (IBAction)playMidiScore:(id)sender;
- (IBAction)playQuantizeScore:(id)sender;
- (IBAction)clearTrack:(id)sender;
- (IBAction)setRecordTrack:(id)sender;
- (IBAction)readMidiFile:(id)sender;
- (IBAction)setTheQuantizeValue:(id)sender;
- (IBAction)setTheSwallowRest:(id)sender;
- (IBAction)doQuantization:(id)sender;
- (IBAction)transferToScore:(id)sender;
- (IBAction)recordMidi:(id)sender;

- (void)disableTracks;
- (void)clearRestArray;
- (void)stopAll;
- (void)openRequest;
- (void)openMidiFile:(NSString *)fileName;
- (void)finishReadMidi;
- (void)finishRecord;
- (void)stopScore;
- (void)stopMidi;
- (void)trashScore:(KHScore *)byeScore;
- (void)setPlayTracks;
- (void)realizeNote:(KHNote *)aNote;
- (void)stopPlayBack;
- (void)recorderChangeTempo:(float)newTempo;
- (void)printScore:(KHScore *)pScore;
- (int)whichSoundType;
- (void)createMeterMapFromEventList:(ScoreView *)theScore startingAt:(int)mNum;
- (void)clearEventList;
- (void)parseEventList;
- (void)organizeTracks;
- (int)parseSplitPoint:(NSString *)theStr;
- (BOOL)useGraphicalNotes;
- (void)insertRests:(id)parts :(int)stMeasure :(int)endMeasure;
- (void)startRecord;
- (void)initMidiScoreForRecording;
- (int)metroLoudVolume;
- (int)metroSoftVolume;
- (void)initCounter;
- (void)startMetronomeTimerAt:(float)mTempo;
- (void)stopMetronomeTimer;
- (void)flashMetro:(id)timer;
- (void)doUpdate:(int)counter;
- (void)getTimeSig;
- (void)passNoteOn:(int)pitch :(int)vel;
- (void)passNoteOff:(int)pitch;
- (void)recordNoteOn:(int)pitch :(int)vel;
- (void)recordNoteOff:(int)pitch;
- (void)loadPlayTracks;
- (void)calcLastEvent:(KHScore *)score;
- (void)addClicksTo:(KHScore *)score;
- (void)hookCounter;
- (void)recorderChangeTS:(NSString *)message;

@end

