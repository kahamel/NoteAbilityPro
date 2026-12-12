//
//  MidiRecorderPanel.m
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

/*
- the midiScore contains the recorded file (or recorded file) and remains unquantized
- the quantizedScore contains the current quantized score
 
- after recording or reading a MIDI, any staves that are set to quantize will be adjusted
    and other tracks will just be copied.
- each time the Quantize score is evoked, the notelist in the quantizedScore is removed and
    a new notelist is created.
*/
#import "NWAll.h"
#import "MidiRecorderPanel.h"
#import "NWAll.h"
#import "midiDefs.h"
#import "KHMidiFileReader.h"
#import "SetupData.h"
#import "midiDefs.h"
#import "MeasureBeatView.h"

@implementation MidiRecorderPanel

@synthesize controller, eventList, trackList, selectedTrack;
@synthesize trackButtonList, playingFile, startWait, recordMode, measuresOfPickup;
@synthesize allTracksOutlet, readFileButton, playOutlet, recordOutlet;
@synthesize inferDynamics, importTimeSignatures, allowTriplets, allowSeptuplets, allowQuintuplets;
@synthesize midiFileReader, midiScore, metroSlider, pickupOutlet;
@synthesize numberBeats, beatSize, conductor, metroTextOutlet, playMidiButton;
@synthesize quantizedScore, playScoreButton, playbackOutlet, quantizeValue, swallowRestValue;
@synthesize quantizeOutlet, startingBeatOutlet, startingMeasureOutlet, formatPagesOutlet;
@synthesize insertRestsOutlet, textOutlet, midiRecorderNoteType, importTempo, recordMidiButton;
@synthesize metroOnOutlet, metroVolume, timeSigOutlet, clickButton, metroRef, measureBeatCounter;
@synthesize recordingPart, lastEventTime;


enum { PLAYBACK_MIDI=0, PLAYBACK_DLS, PLAYBACK_AU };
#define MIN_VEL_DIF 15

//typedef struct
//{
//    int pitch;
//    int vel;
//    int chan;
//} recorderData;

static  trackData theTrackData[TRACKS+1] =
    {{1,0,60,0},{2,0,60,0},{3,0,60,0},{4,0,60,0},
    {5,0,60,0},{6,0,60,0},{7,0,60,0},{8,0,60,0},
        {9,0,60,0},{10,0,60,0},{11,0,60,0},{12,0,60,0},
    {13,0,60,0},{14,0,60,0},{15,0,60,0}, {16,0,60,0}, {16,0,60,0}};

static BOOL filledRests[MAX_SEQ_STAVES];
static int semitoneArray[STEPS_IN_OCTAVE] = {9,11,0,2,4,5,7};

static NSString *midiFileName;
static int clickBeats = METRO_STRONG_PITCH;
static int clickAccent = METRO_WEAK_PITCH;
static int beatCounter = 0;

- (id)init
{
    self = [super initWithWindowNibName:@"MidiRecorderPanel"];
    return self;
}
/****************************************/
- (void)windowDidLoad
{
    [super windowDidLoad];
    [self initialize];
}
/****************************************/
- (void)initialize
{
    eventList = [[NSMutableArray alloc] initWithCapacity:4];
    trackButtonList = [NSArray arrayWithObjects:_track1Button,_track2Button,_track3Button,_track4Button,_track5Button,_track6Button,_track7Button,_track8Button,_track9Button,_track10Button,_track11Button,_track12Button,
        _track13Button,_track14Button,_track15Button,_track16Button, nil];
    selectedTrack = 1;
    quantizeValue = 0.25;
    swallowRestValue = 0.5;
    int value = [[controller getPreferences] getMidiRecorderTuplets];
    if (value >= 4) {
        [allowSeptuplets setState:YES];
        value -= 4;
    }
    if (value >= 2) {
        [allowQuintuplets setState:YES];
        value -= 2;
    }
    if (value >= 1) {
        [allowTriplets setState:YES];
        value -= 1;
    }
    [self initCounter];
    [self getTimeSig];
    conductor = [[CONTROLLER player] defaultConductor];
    [conductor setUsesSeparateThread:YES];
    [conductor setTimeDelay:0.0];
    recordingPart = [[KHPart alloc] init]; // use this for all recording...
    recordMode = MIDI_OFF;
    lastEventTime = MAXDUR;
    for (int i= 0; i < TRACKS+1; ++i) playTracks[i] = NO;
}
/****************************************/
- (void)getTimeSig
{
    numberBeats = [timeSigOutlet numerator];
    beatSize = 4.0 / [timeSigOutlet denominator];
}

/****************************************/
- (void)printScore:(KHScore *)pScore
{
    NSLog(@"Print Score");
    NSLog(@"Info-name %@ tempo:%f", [[pScore infoNote] message], [[pScore infoNote] tempo]);
    for (int i = 0; i < [pScore partCount]; ++i) {
        NSLog(@"\tPART\n");
        [[[pScore parts] objectAtIndex:i] printPart];
    }
}
/****************************************/
- (IBAction)readMidiFile:(id)sender
{
    playingFile = YES;
    startWait = NO_WAIT;
    measuresOfPickup = 0;
    [self disableTracks];
    [self stopAll];
    [self openRequest];
}
/****************************************/
- (void)disableTracks
{
    int i;
    for (i = 0; i < [trackButtonList count]; i++) {
        [[trackButtonList objectAtIndex:i] setEnabled:NO];
        [[allTracksOutlet cellAtRow:0 column:i] setEnabled:NO];
        [[allTracksOutlet cellAtRow:1 column:i] setEnabled:NO];
        [[allTracksOutlet cellAtRow:2 column:i] setEnabled:NO];
    }
    [self clearRestArray];
}
/****************************************/
- (void)enableTracks
{
    NSMutableArray *parts = [quantizedScore parts];
    for (int i = 1 ; i < [quantizedScore partCount] && i <= TRACKS+1; i++) {
        if ([(KHPart *)[parts objectAtIndex:i] noteCount]) {
            if (i < 17) {
                [[allTracksOutlet cellAtRow:0 column:i-1] setEnabled:YES];
                [[allTracksOutlet cellAtRow:1 column:i-1] setEnabled:YES];
                [[allTracksOutlet cellAtRow:2 column:i-1] setEnabled:YES];
                [[trackButtonList objectAtIndex:i-1] setEnabled:YES];
            }
            playTracks[i-1] = YES;
            [playOutlet selectCellWithTag:i-1];
        }
    }
}
/****************************************/
- (void)clearRestArray
{
    int i;
    for (i = 0; i < MAX_SEQ_STAVES; i++) {
        filledRests[i] = NO;
    }
}
/****************************************/
- (void)stopAll
{
    if ([controller midiProc] == PLAYBACK)
        [[controller player] stopScore];
    else if ([controller midiProc] == KEYBOARD)
        [[controller player] stopKeyboardPlayer];
    [controller setMidiProc:RECORDER];
    if (conductor && [conductor inPerformance]) [conductor finishPerformance];
    else {
        switch (recordMode) {
            case MIDI_OFF: break;
            case RECORD_MIDI: [self finishRecord]; break;
            case PLAY_MIDI: [self stopMidi]; break;
            case PLAY_SCORE:[self stopScore]; break;
            default: break;
        }
    }
}
/****************************************/
- (void)openRequest
{
    NSArray *types = [[NSArray alloc] initWithObjects:@"midi", @"mid", @"MID", @"MIDI", nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
    NSString *path = [[[[controller getPreferences] directoryOutlet] stringValue] stringByStandardizingPath];
    [openReq setDirectoryURL:[NSURL fileURLWithPath:path]];    [openReq setTitle:@"Open Midi File"];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:types];
    [openReq beginSheetModalForWindow:self.window completionHandler:^(NSInteger result) {
        if (result == NSModalResponseOK) {
            midiFileName = [[[openReq URLs] objectAtIndex:0] path];
            [self openMidiFile:midiFileName];
            [self finishReadMidi];
        }
        else {
            [openReq close];
        }
    }];
    [readFileButton setState:NO];
}
/****************************************/
- (void)openMidiFile:(NSString *)fileName
{
    NSData *dataStream = [[NSData alloc] initWithContentsOfFile:fileName];
    if (dataStream && [dataStream length] > 0) {
        midiFileReader = [[KHMidiFileReader alloc] init];
        if (midiScore) [self trashScore:midiScore];
        midiScore = [[KHScore alloc] init];
        midiFileReader.score = midiScore;
        int result = [midiFileReader readMidiFile:dataStream];
        if (result == -1) NSLog(@"it is a format 2 midi file");
    }
}
/**************************************/
- (void)trashScore:(KHScore *)byeScore
{
    [byeScore removeNoteList];
    [byeScore removeAllParts];
}
/**************************************/
- (void)finishReadMidi
{
    KHNote *infoNote;
    int scoreTempo;
    
    if (midiScore) infoNote = [midiScore infoNote];
    if (infoNote) {
        scoreTempo = (int)infoNote.tempo;
         if (scoreTempo < 4) scoreTempo = 120;
        [metroTextOutlet setIntValue:scoreTempo];
        [pickupOutlet setIntValue:0];
        numberBeats = DEFAULT_BEATS;
        beatSize = DEFAULT_SIZE;                
        [self setPlayTracks];
        [self addClicksTo:midiScore];
    }
    else {
         scoreTempo = 60;
        KHPart *p = [[KHPart alloc] init];
        [midiScore insertPart:p atIndex:0];
    }
    [self buildQuantizedScore];
}
/**************************************/
- (void)loadPlayTracks
{
    for (int i = 0; i < TRACKS+1; ++i) {
        playTracks[i] = [[playOutlet cellAtRow:0 column:i] state];
    }
}
/**************************************/
- (IBAction)playMidiScore:(id)sender
{
    if (midiScore && [midiScore partCount] > 0) {
        if (recordMode == PLAY_MIDI) {
            [conductor finishPerformance];
        }
        else {
            [self calcLastEvent:midiScore];
            [self loadPlayTracks];
            [midiScore removeNoteList];
            if (![metroOnOutlet state])  {
                BOOL saveState = playTracks[TRACKS];
                playTracks[TRACKS] = NO;
                [midiScore buildNoteListWith:playTracks];
                playTracks[TRACKS] = saveState;
            }
            else [midiScore buildNoteListWith:playTracks];
            recordMode = PLAY_MIDI;
            [midiScore setPlayer:(Player *)self];
            [conductor setScore:midiScore];
            conductor.player = (Player *)self; // for messaging;
            [conductor setTempo:[metroTextOutlet intValue]];
            [conductor startPerformance];
            [self setupClickButton];
        }
    }
    else {
        recordMode = MIDI_OFF;
        [playScoreButton setState:NO];
    }
}
/**************************************/
- (void)calcLastEvent:(KHScore *)score
{
    NSInteger partCount = [score partCount];
    lastEventTime = 0.0;
    KHNote *aNote;
    for (int i = 1; i < partCount && i < TRACKS+1; ++i) {
        if ([(KHPart *)[[score parts] objectAtIndex:i] noteCount] > 0) {
            aNote = [[(KHPart *)[[score parts] objectAtIndex:i] notes] lastObject];
            if (aNote.timeTag > lastEventTime) lastEventTime = aNote.timeTag;
        }
    }
    lastEventTime += 1.0;
    NSLog(@"lastEventTime is %f",lastEventTime );

}
/**************************************/
- (void)buildQuantizedScore
{
    if (quantizedScore) [self trashScore:quantizedScore];
    quantizedScore = [[KHScore alloc] init];
    if (midiScore) {
        quantizedScore.infoNote = [[midiScore infoNote] copy];
        for (int i = 0; i < [midiScore partCount]; ++i) {
            KHPart *newPart = [[[midiScore parts] objectAtIndex:i] copy];
            [quantizedScore addPart:newPart];
        }
        [self doQuantization:self];
    }
}
/**************************************/
// this is called after a track has been recorded...
- (void)adjustQuantizedScore
{
    KHPart *aPart;
    if (!quantizedScore || [quantizedScore partCount] < 1) [self buildQuantizedScore];
    else {
        if (midiScore) {
            for (int i = 1; i < [midiScore partCount] &&  i < TRACKS+1; i++) {
                if ([[quantizeOutlet cellAtRow:0 column:i-1] state]) {
                    aPart = [[midiScore parts] objectAtIndex:i];
                    if ([quantizedScore partCount] > i) {
                        [quantizedScore replacePartAt:i with:[aPart copy]];
                    }
                }
            }
            [self doQuantization:self];
            [self enableTracks];
        }
    }
}

/**************************************/
- (IBAction)playQuantizeScore:(id)sender
{
    if (recordMode == PLAY_MIDI) {
        [conductor finishPerformance];
    }
    if (recordMode == PLAY_SCORE) {
        [conductor finishPerformance];
    }
    else {
        if (quantizedScore && [quantizedScore partCount] > 0) {
            [self loadPlayTracks];
            recordMode = PLAY_SCORE;
            [self calcLastEvent:quantizedScore];
            
            [quantizedScore removeNoteList];
            if (![metroOnOutlet state])  {
                BOOL saveState = playTracks[TRACKS];
                playTracks[TRACKS] = NO;
                [quantizedScore buildNoteListWith:playTracks];
                playTracks[TRACKS] = saveState;
            }
            else [quantizedScore buildNoteListWith:playTracks];
            [quantizedScore setPlayer:(Player *)self];
            [conductor setScore:quantizedScore];
            conductor.player = (Player *)self; // for messaging;
            [conductor setTempo:[metroTextOutlet intValue]];
            [conductor startPerformance];
            [self setupClickButton];
        }
        else {
            recordMode = MIDI_OFF;
            [playMidiButton setState:NO];
        }
    }
}
/****************************************/
- (IBAction)clearTrack:(id)sender
{
    NSInteger whichTrack = [sender selectedTag];
    [self stopAll];
    if (quantizedScore && [quantizedScore partCount] > whichTrack+1) {
        [[[quantizedScore parts] objectAtIndex:whichTrack+1] emptyPart];
    }
         if (midiScore && [midiScore partCount] > whichTrack+1) {
            [[[midiScore parts] objectAtIndex:whichTrack+1] emptyPart];
        }
    playTracks[whichTrack] = NO;
    [[playOutlet cellAtRow:0 column:whichTrack] setState:0];
    if (whichTrack < 16) {
        [[allTracksOutlet cellAtRow:0 column:whichTrack] setEnabled:NO];
        [[allTracksOutlet cellAtRow:1 column:whichTrack] setEnabled:NO];
        [[allTracksOutlet cellAtRow:2 column:whichTrack] setEnabled:NO];
        [[trackButtonList objectAtIndex:whichTrack] setEnabled:NO];
    }
}
/****************************************/
- (IBAction)setRecordTrack:(id)sender {
}
/****************************************/
- (void)setPlayTracks
{
    int i;
    NSMutableArray *parts = [midiScore parts];
    for (i = 0; i < TRACKS + 1 && i < [parts count] - 1; i++) {
        if ([(KHPart *)[parts objectAtIndex:i+1] noteCount]){
            playTracks[i] = YES;
            [[playOutlet cellAtRow:0 column:i] setState:YES];
        }
        else {
            playTracks[i] = NO;
            [[playOutlet cellAtRow:0 column:i] setState:NO];
        }
    }
}
/****************************************/

- (void)finishRecord
{
    [recordMidiButton setState:0];
    [self stopMetronomeTimer];
    [self sendNoteOffs];
    [self initCounter];
    recordMode = MIDI_OFF;
    [recordingPart sort];
    NSInteger whichRecordChannel = [recordOutlet selectedTag] + 1;
    if ([midiScore partCount] > whichRecordChannel) {
        KHPart *newPart = [recordingPart copy];
        [midiScore replacePartAt:(int)whichRecordChannel with:newPart];
        [recordingPart emptyPart];
    }
    [self setPlayTracks];
    [self addClicksTo:midiScore];
    [self adjustQuantizedScore];
}
/****************************************/
- (void)stopScore
{
     if (recordMode == PLAY_SCORE) {
        recordMode = MIDI_OFF;
//        [self stopMetronomeTimer];
        [playScoreButton setState:NO];
        [self sendNoteOffs];
        [self initCounter];
    }
}
/****************************************/
- (void)stopMidi
{
    if (recordMode == PLAY_MIDI) {
        recordMode = MIDI_OFF;
//        [self stopMetronomeTimer];
        [playMidiButton setState:NO];
        [self sendNoteOffs];
        [self initCounter];
    }
}
/**************************/
- (void)recorderChangeTempo:(float)newTempo
{
    if (conductor) [conductor setTempo:newTempo];
    [metroSlider setIntValue:(int)newTempo];
    [metroTextOutlet setIntValue:(int)newTempo];
}
/*-------------------------------------*/
- (void)recorderChangeTS:(NSString *)message
{
    int nn, dd, cc, bb;
    NSScanner *timeSigScan = [NSScanner scannerWithString: message];
    [timeSigScan scanInt: &nn];
    [timeSigScan scanInt: &dd];
    [timeSigScan scanInt: &cc];
    [timeSigScan scanInt: &bb];
    [timeSigOutlet setNumerator:nn];
    [timeSigOutlet setDenominator:convertPower(dd)];
    [self getTimeSig];
    if (newMeasureCounter > 0) {
        newMeasureCounter++;
        newBeatCounter = 0;
    }
 }

/****************************************/
- (IBAction)setTheQuantizeValue:(id)sender
{
    switch([sender selectedTag]) {
        case 0: quantizeValue = .0625; break;
        case 1: quantizeValue = .125; break;
        case 2: quantizeValue = .25; break;
        case 3: quantizeValue = .5; break;
        case 4: quantizeValue = 1.0; break;
        case 5: quantizeValue = 2.0; break;
    }
}
/****************************************/
- (IBAction)setTheSwallowRest:(id)sender
{
    switch([sender selectedTag]) {
         case 0: swallowRestValue = .0625; break;
         case 1: swallowRestValue = .125; break;
         case 2: swallowRestValue = .25; break;
         case 3: swallowRestValue = .5; break;
         case 4: swallowRestValue = 1.0; break;
         case 5: swallowRestValue = 2.0; break;
         case 6: swallowRestValue = 4.0; break;
     }
}
/**************************/
/*
    for each staff that has the quanitize button turned on
    1) pass through the part and adjust the start time and end times
        to the quantize value (rounding)
    2) pass through the part a second time and adjust the end time to remove the rests up to the swallow rest value
    3) sort the quantized part
*/
/**************************/
- (IBAction)doQuantization:(id)sender
{
    KHPart *aPart;
    [self stopAll];
    if (quantizedScore && [quantizedScore partCount] > 1) {
        [quantizedScore removeNoteList];
        for (int i = 1; i < [quantizedScore partCount] &&  i <= TRACKS+1; i++) {
            if ([[quantizeOutlet cellAtRow:0 column:i-1] state]) {
                 KHPart *newPart = [[midiScore parts] objectAtIndex:i];
                if ([newPart noteCount] > 0) {
                     [quantizedScore replacePartAt:i with:[newPart copy]];
                    aPart = [[quantizedScore parts] objectAtIndex:i];
                    if (![self useGraphicalNotes]) {
                        [aPart quantizeWith:quantizeValue :swallowRestValue];
                        [aPart sort];
                    }
                }
            }
        }
        [self parseEventList];
    }
    [self enableTracks];
}
/**************************/
- (IBAction)transferToScore:(id)sender
{
    int i,keyNum,cStaff,cVoice,cStemDir, maxStaff, vel;
    int mNum = -1;
    int saveMNum = -1;
    int tuplet = 1;
    int maxMNum = 0;
    float duration,startTime, prevStartTime;
    int startMeasure;
    float startBeat;
    KHNote *aNote;
    NSMutableArray *notes, *parts;
    BOOL shouldInferDynamics = [inferDynamics state];
    int lastVelocity = 0;
    ScoreView *theScore = [controller scoreView];

    [self stopAll];
    [self organizeTracks];
//    NSLog(@"starting Measure %d",[startingMeasureOutlet intValue]);
//    NSLog(@"starting Beat %f",[startingBeatOutlet floatValue]);
//    NSLog(@"pickupBeats %ld", [pickupOutlet intValue] * numberBeats);

    if (theScore) {
        [self createMeterMapFromEventList:theScore startingAt:[startingMeasureOutlet intValue] - 1];
        maxStaff = (int)[[theScore voices] count] / [theScore voicesPerStaff];
        [[theScore undoer] setUndoType:ADD_PASTE];
        [[theScore undoer] setNAScore:theScore];
        cStemDir = [theScore whatStemDirection];
        startMeasure = [startingMeasureOutlet intValue] - 1;
        startBeat = [startingBeatOutlet floatValue] - 1.0;
        if (startBeat < 0.0) startBeat = 0.0;
        while (startMeasure >= [[theScore mInfoList] count])
        {
             [theScore addANewPage];
        }
        startBeat = [theScore startTimeOfMeasure:startMeasure] + startBeat;
        startBeat -= [pickupOutlet intValue] * numberBeats;
        parts = [quantizedScore parts];
        for (i = 1 ; i <= TRACKS && i < [parts count]; i++ ) {
            if ([(KHPart *)[parts objectAtIndex:i] noteCount] && playTracks[i-1]) {
                notes = [(KHPart *)[parts objectAtIndex:i] notes];
                lastVelocity = 0;
                prevStartTime = 0.0;
                [[controller scoreView] scoreSetStemDir:(theTrackData[i-1]).sDir];
                cVoice = (theTrackData[i-1]).sDir;
                NSEnumerator *enum1 = [notes objectEnumerator];
                while ((aNote = [enum1 nextObject])) {
                    if ([aNote noteType] == KH_noteOn) {
                        startTime = [aNote timeTag] + startBeat;
                        duration = [aNote duration];
                        keyNum = [aNote keyNum];
                        vel = [aNote velocity];
                        tuplet = 1;                     // we need to find a way to include tuplets...
                        cStaff = (((theTrackData[i-1]).staff2 &&
                            [aNote keyNum] <=
                            (theTrackData[i-1]).split) ? (theTrackData[i-1]).staff2-1
                                                        :(theTrackData[i-1]).staff1-1);
                        if (startTime >= 0.0 && cStaff < maxStaff) {
                            if ([self useGraphicalNotes]) {
                                mNum = [[controller chooser] insertGraphicNote:keyNum :vel : roundThree(duration) atTime:roundThree(startTime) onStaffNum:cStaff inVoice:cVoice];
                            }
                            else mNum = [[controller scoreView] insertNoteWithTuplet:keyNum :vel :duration :tuplet
                                atTime:startTime onStaffNum:cStaff inVoice:cVoice];
                            
                            if (shouldInferDynamics && ((vel - lastVelocity > MIN_VEL_DIF || vel - lastVelocity < -MIN_VEL_DIF) || (startTime - prevStartTime > 2.0))) {
                                [[controller chooser] insertDynamicMark:vel atTime:startTime onStaffNum:cStaff inVoice:cVoice];
                                lastVelocity = vel;
                            }
                            prevStartTime = startTime;
                        }
                    }
                    if (mNum != saveMNum) {
                        [textOutlet setStringValue:[NSString stringWithFormat:@"Transferring Track:%d Measure:%d",i ,mNum + 1]];
                        [textOutlet setNeedsDisplay:YES];
                        saveMNum = mNum;
                    }
                    maxMNum = (mNum > maxMNum ? mNum : maxMNum);
                }
            }
        }
        if (![self useGraphicalNotes]) [self insertRests:parts :startMeasure :maxMNum];
        [[controller scoreView] scoreSetStemDir:cStemDir];
        [textOutlet setStringValue:@"Formatting Pages"];
        [[controller formatter] formatAllPages];
        [textOutlet setStringValue:@"Finished Transfer"];
    }
}
/****************************************/
- (IBAction)recordMidi:(id)sender
{
    if (recordMode == RECORD_MIDI) {
        if ([conductor inPerformance]) [conductor finishPerformance];
    }
    else {
        [self stopAll];
        recordMode = RECORD_MIDI;
        [self startRecord];
    }
    // should we set the midiProc back to keyboard????
    // or wait until we close the window.
}
/****************************************/
// the midiScore has 18 parts
- (void)startRecord
{
    float metronomeSpeed = (float)[metroTextOutlet intValue];
    lastEventTime = MAXDUR;
    if ([controller midiProc] == PLAYBACK) {
        [[controller player] stopScore];
    }
    if ([controller midiProc] == KEYBOARD) {
        [[controller player] stopKeyboardPlayer];
    }
    if (!midiScore || [midiScore partCount] < 18) {
        [self trashScore:midiScore];
        midiScore = nil;
    }
    if (midiScore == nil) {
        [self initMidiScoreForRecording];
    }
    [recordingPart emptyPart];
    KHNote *info = [[KHNote alloc] init];
    info.noteType = KH_info;
    info.tempo = metronomeSpeed;  // use the current tempo - it might have changes.
    [midiScore setInfoNote:info];

    [controller setMidiProc:RECORDER];
    playingFile = NO;
    [self disableTracks];
    startWait = START_TIME;
    measuresOfPickup = [pickupOutlet intValue];
    
    [conductor setUsesSeparateThread:YES];
    [conductor setTempo:SECONDS];
    
    [self makeMetronome];
    [self connectOriginalScore];
    [self startMetronomeTimerAt:metronomeSpeed];
}
/****************************************/
- (void)connectOriginalScore
{
    // so what we do here is we check all the original parts and we
    // erase the one part we are recording into - remove the notes but not the part
    NSInteger whichRecordChannel = [recordOutlet selectedTag] + 1;
    if ([midiScore partCount] > whichRecordChannel) {
        [[[midiScore parts] objectAtIndex:whichRecordChannel] emptyPart];
    }
    [midiScore removeNoteList];
    [midiScore buildNoteList];
    [midiScore setPlayer:(Player *)self];
    [conductor setScore:midiScore];
    conductor.player = (Player *)self; // for messaging;
    [conductor setTempo:[metroTextOutlet intValue]];
    [conductor startPerformance];
}
/****************************************/
- (void)initMidiScoreForRecording
{
    midiScore = [[KHScore alloc] init];
    for (int i = 0; i < TRACKS + 2; ++i ) {
        KHPart *part = [[KHPart alloc] init];
        [midiScore addPart:part];
    }
}
/****************************************/
- (void)insertRests:(id)parts :(int)stMeasure :(int)endMeasure
{
    int i,j;
    if ([insertRestsOutlet intValue]) {
        [self clearRestArray];
        [textOutlet setStringValue:@"Inserting Rests"];
         for (i = 0; i <= TRACKS; i++) {
            if (playTracks[i]) {
                for (j = stMeasure; j <= endMeasure; j++) {
                    if (!filledRests[(theTrackData[i]).staff1 - 1]) {
                        [[controller scoreView] fillRestInMeasure:j
                                                          onStaff:(theTrackData[i]).staff1 - 1];
                    }
                    if ((theTrackData[i]).staff2 &&
                        !filledRests[(theTrackData[i]).staff2 - 1]) {
                        [[controller scoreView] fillRestInMeasure:j
                                                          onStaff:(theTrackData[i]).staff2 - 1];
                    }
                }
                filledRests[(theTrackData[i]).staff1 - 1] = YES;
                if ((theTrackData[i]).staff2)
                    filledRests[(theTrackData[i]).staff2 - 1] = YES;
            }
        }
    }
}
/****************************************/
- (BOOL)useGraphicalNotes
{
    return [midiRecorderNoteType selectedTag];
}
/****************************************/
- (void)organizeTracks
{
    int i;
    for (i = 0; i < TRACKS; i++) {
    (theTrackData[i]).staff1 = [[allTracksOutlet cellAtRow:STAFF1_FORM column:i] intValue];
        (theTrackData[i]).staff2 = [[allTracksOutlet cellAtRow:STAFF2_FORM column:i] intValue];
        (theTrackData[i]).split = [self parseSplitPoint:[[allTracksOutlet cellAtRow:SPLIT_FORM column:i] stringValue]];
        (theTrackData[i]).sDir = (int)[[trackButtonList objectAtIndex:i] selectedTag];
    }
}
/****************************************/
- (int)parseSplitPoint:(NSString *)theStr
{
    int semitone;
    int octave = 3;
    const char *cStr = [theStr UTF8String];
    if (cStr[0] >= 'a' && cStr[0] <= 'g')
        semitone = semitoneArray[cStr[0]-'a'];
    else if (cStr[0] >= 'A' && cStr[0] <= 'G')
        semitone = semitoneArray[cStr[0]-'A'];
    else return MIDDLE_C;
    if (strlen(cStr) == DOUBLE) {
        if (cStr[1] >= '0' && cStr[1] <= '9') octave = cStr[1]-'0';
        else return MIDDLE_C;
    }
    if (strlen(cStr) >= TRIPLE) {
        if (cStr[1]=='#') semitone++;
        else if (cStr[1]=='b') semitone--;
        if (cStr[2] >= '0' && cStr[2] <= '9') octave = cStr[2]-'0';
        else return MIDDLE_C;
    }
    return ((octave + OCTAVE_OFFSET) * OCTAVE) + semitone;
}
/******************************/
- (void)stopPlayBack
{
    switch (recordMode) {
        case MIDI_OFF: return;
        case PLAY_MIDI:
            [self stopMidi]; break;
        case RECORD_MIDI:
            [self finishRecord]; break;
        case PLAY_SCORE:
            [self stopScore]; break;
        default: break;
    }
}
/******************************/
- (int)whichSoundType
{
    NSInteger which = [playbackOutlet selectedTag];
    if (which == 0) return MIDI_OUT;
    else if (which == 1) return DLS1_OUT;
    else if (which == 2) return AU_OUT;
    else return DLS1_OUT;
}
/****************************************/
static float calcDurationUsing(int num, int denom)
{
    switch (denom) {
        case 1: return (float)(num * 4.0);
        case 2: return (float)(num * 2.0);
        case 4: return (float)(num * 1.0);
        case 8: return (float)(num * 0.5);
        case 16: return (float)(num * 0.25);
        case 32: return (float)(num * 0.125);
    }
    return (float)num;
}
/****************************************/
/* for safety we might want to set up all the timesignatures first
 then run through the tempo changes */
/****************************************/
static float previousTempoBeat = -1.0;
static int previousTempoMeasure = -1;
- (void)createMeterMapFromEventList:(ScoreView *)theScore startingAt:(int)mNum
{
    SetupData *data;
    NSEnumerator *enum1;
    int type, num, denom;
    float time;
    float timeCounter = 0.0;
    int measureCounter = mNum;
    float fullMeasureDur = 4.0;
    previousTempoBeat = -1.0;
    previousTempoMeasure = -1;
    int last = (int)[[theScore mInfoList] count];
    if ([eventList count]) {
        enum1 = [eventList objectEnumerator];
        while ((data = [enum1 nextObject])) {
            type = [data setupType];
            if (type == KH_timeSignature) {
                time = [data setupScoreTime];
                num = [data setupNumerator];
                denom = [data setupDemonimator];
                if (time == 0.0) {
                    fullMeasureDur = calcDurationUsing(num, denom);
                    [[controller formatter] changeTSig:measureCounter:last-1: num :denom];
                }
                else {
                    while (time > timeCounter) {
                        timeCounter += fullMeasureDur;
                        measureCounter++;
                    }
                    fullMeasureDur = calcDurationUsing(num, denom);
                    
                    while (measureCounter >= last - 1) {
                        [theScore addANewPage];
                        last = (int)[[theScore mInfoList] count];
                    }
                    [[controller formatter] changeTSig:measureCounter:last-1: num :denom];
                }
            }
        }
        enum1 = [eventList objectEnumerator];
        while ((data = [enum1 nextObject])) {
            type = [data setupType];
            if (type == KH_tempo) {
                measureCounter = mNum;
                 time = [data setupScoreTime];
                float tempo = [data setupTempo];
                 if (time == 0.0) {
                    [[controller chooser] createTempoTextWith:measureCounter :0.0 text:[NSString stringWithFormat:@"%d", (int)tempo]];
                    [theScore setShouldUseTempoMap:YES];
                     previousTempoMeasure = 0;
                     previousTempoBeat = 0.0;
                 }
                 else {
                     int startMeasure = measureCounter;
                     float newBeat = [[controller editor] calcNewPos:&startMeasure with:time];
                     newBeat = floor(newBeat);
                     
                     if (previousTempoMeasure == startMeasure && previousTempoBeat == newBeat) { }
                     else {
                         [[controller chooser] createTempoTextWith:startMeasure :newBeat text:[NSString stringWithFormat:@"%d", (int)tempo]];
                         [theScore setShouldUseTempoMap:YES];
                     }
                     previousTempoBeat = newBeat;
                     previousTempoMeasure = startMeasure;
                 }
            }
        }
        [theScore sortTempoMap:self];
    }
}
/****************************************/
- (void)clearEventList
{
    if ([eventList count]) [eventList removeAllObjects];
}
/****************************************/
// we are assuming all the tempo TS and KS data is in the first part.
- (void)parseEventList
{
    KHPart *aPart;
    [self clearEventList];
    if (quantizedScore && [quantizedScore partCount]) {
        aPart = [[quantizedScore parts] objectAtIndex:0];
        for (KHNote *note in [aPart notes]) {
            int type = note.noteType;
            if (type == KH_tempo || type == KH_timeSignature || type == KH_keySignature) {
                [self addTimeKeyTempoData:type :note];
            }
        }
    }
}
/****************************************/
static int convertPower(int power)
{
    switch (power) {
        case 0: return 1; break;
        case 1: return 2; break;
        case 2: return 4; break;
        case 3: return 8; break;
        case 4: return 16; break;
        case 5: return 32; break;
        default: return 4; break;
    }
}
/****************************************/
- (void)addTimeKeyTempoData:(int)type :(KHNote *)aNote
{
    NSScanner *timeSigScan;
    int nn, dd, cc, bb;
    SetupData *data;
    switch(type) {
        case KH_tempo:
            if ([importTempo state]) {
                data = [[SetupData alloc] init];
                [data setTempo:aNote.tempo :aNote.timeTag];
                [eventList addObject:data];
            }
            break;
        case KH_timeSignature:
            if ([importTimeSignatures state]) {
                timeSigScan = [NSScanner scannerWithString:aNote.message];
                [timeSigScan scanInt: &nn];
                [timeSigScan scanInt: &dd];
                [timeSigScan scanInt: &cc];
                [timeSigScan scanInt: &bb];
                data = [[SetupData alloc] init];
                [data setTimeSig:nn :convertPower(dd) :[aNote timeTag]];
                [eventList addObject:data];
            }
            break;
        case KH_keySignature:
            if ([importTimeSignatures state]) {
                timeSigScan = [NSScanner scannerWithString:aNote.message];
                [timeSigScan scanInt: &nn];
                [timeSigScan scanInt: &dd];
                data = [[SetupData alloc] init];
                [data setKeySig:nn :[aNote timeTag]];
                [eventList addObject:data];
            }
            break;
    }
}
/****************************************/
- (void)makeMetronome  // always the last channel
{
    KHPart *lastPart = [[midiScore parts] lastObject];
    KHNote *aNote, *bNote;
    float cTime = 0.0;
    numberBeats = [timeSigOutlet numerator];
    beatSize = 4.0 / [timeSigOutlet denominator];
    float duration = 1.0;   // this could be based on the meter - test this
    [lastPart emptyPart];
    for (int i = 0; cTime < MAXDUR; i++) {
        aNote = [[KHNote alloc] initWithTimeTag:cTime];
        aNote.noteType = KH_noteOn;
        aNote.keyNum = clickAccent;
        aNote.noteTag = clickAccent;
        aNote.velocity = [self metroLoudVolume];
        [lastPart addNote:aNote];
        bNote = [[KHNote alloc] initWithTimeTag:cTime + 0.5];
        bNote.noteType = KH_noteOff;
        bNote.keyNum = clickAccent;
        bNote.noteTag = clickAccent;
        [lastPart addNote:bNote];
        cTime += duration;
        for (int j = 1; j < numberBeats; j++) {
            aNote = [[KHNote alloc] initWithTimeTag:cTime];
             aNote.noteType =KH_noteOn;
             aNote.keyNum = clickBeats;
             aNote.noteTag = clickBeats;
             aNote.velocity = [self metroSoftVolume];
             [lastPart addNote:aNote];
             bNote = [[KHNote alloc] initWithTimeTag:cTime + 0.5];
             bNote.noteType = KH_noteOff;
             bNote.keyNum = clickBeats;
             bNote.noteTag = clickBeats;
             [lastPart addNote:bNote];
             cTime += duration;
        }
    }
}
/****************************************/
- (int)metroLoudVolume
{
    return [metroVolume intValue];
}
/****************************************/
- (int)metroSoftVolume;
{
    return [metroVolume intValue] / 2 * 3;
}
/****************************************/

/******************************/
/******************************/
/******************************/
/******************************/
static NoQTChannelNoteArray midiChannelNoteArray;
static NoQTChannelNoteArray dlsChannelNoteArray;
static NoQTChannelNoteArray auChannelNoteArray;
/******************************/
/******************************/
- (void)realizeNote:(KHNote *)aNote
{
    NoQTChannelNoteArray *whichArray = nil;
    AudioSystem *whichAS = nil;
    int type = [aNote noteType];
    int pitch = [aNote keyNum];
    int vel = [aNote velocity];
    int channel = [aNote midiChan];
    int outDevice = [self whichSoundType];
    float tempo;
    if (channel < 1) channel = 1;
    if (channel > 16) channel = 16;
    switch (outDevice) {
        case MIDI_OUT:
            whichArray = &midiChannelNoteArray;
            switch (type) {
                case KH_tempo:
                    tempo = aNote.tempo;
                     [self recorderChangeTempo:tempo];
                    break;
                case KH_timeSignature:
                     [self recorderChangeTS:aNote.message];
                     break;
                case KH_noteOn:
                    [[CONTROLLER player] midiMessage3:MIDI_NOTEON :pitch :vel :channel :0];
                    (*whichArray)[channel][pitch] = pitch;
                    break;
                case KH_noteOff:
                    (*whichArray)[channel][pitch] = 0;
                    [[CONTROLLER player] midiMessage3:MIDI_NOTEOFF :pitch :vel :channel :0];
                    if (aNote.timeTag > lastEventTime) {
                        if (conductor && [conductor inPerformance]) [conductor finishPerformance];
                    }
                    break;
                case KH_programChange:
                    break;
                case KH_controlChange:
                    break;
                case KH_networkMessage:
                    break;
                case KH_bankChange:
                    break;
                case KH_hook:
                    [self hookCounter];
                    if (aNote.timeTag > lastEventTime) {
                         if (conductor && [conductor inPerformance]) [conductor finishPerformance];
                     }
                    break;
                case KH_pitchBend:
                    break;
                default: break;

            }
             break;
        case DLS1_OUT:
            whichArray = &(dlsChannelNoteArray);
            switch (type) {
                case KH_tempo:
                    tempo = aNote.tempo;
                     [self recorderChangeTempo:tempo];
                    break;
                case KH_timeSignature:
                     [self recorderChangeTS:aNote.message];
                     break;
                case KH_noteOn:
                    [[CONTROLLER dlsController] turnChannelNoteOnFrac:pitch :vel :channel :0.0 inModule:0];
                    (*whichArray)[channel][pitch] = pitch;
                    break;
                case KH_noteOff:
                    (*whichArray)[channel][pitch] = 0;
                    [[CONTROLLER dlsController] turnChannelNoteOffFrac:pitch :channel :0.0 inModule:0];
                    if (aNote.timeTag > lastEventTime) {
                        if (conductor && [conductor inPerformance]) [conductor finishPerformance];
                    }
                    break;
                 case KH_programChange:
                    break;
                case KH_controlChange:
                     break;
                case KH_networkMessage:
                     break;
                case KH_bankChange:
                     break;
                case KH_hook:
                    [self hookCounter];
                    if (aNote.timeTag > lastEventTime) {
                         if (conductor && [conductor inPerformance]) [conductor finishPerformance];
                     }
                    break;
                case KH_pitchBend:
                     break;
                default: break;
            }
            break;
             
        case AU_OUT:
            whichAS = [[CONTROLLER dlsController] audioSystem];
            whichArray = &auChannelNoteArray;
            switch (type) {
                case KH_tempo:
                    tempo = aNote.tempo;
                    [self recorderChangeTempo:tempo];
                    break;
                case KH_timeSignature:
                     [self recorderChangeTS:aNote.message];
                     break;
                case KH_noteOn:
                    [whichAS auTurnChannelNoteOnFrac:pitch :vel :channel :0.0];
                    (*whichArray)[channel][pitch] = pitch;
                    break;
                case KH_noteOff:
                    (*whichArray)[channel][pitch] = 0;
                    [whichAS auTurnChannelNoteOffFrac:pitch :channel :0.0];
                    if (aNote.timeTag > lastEventTime) {
                        if (conductor && [conductor inPerformance]) [conductor finishPerformance];
                    }
                    break;
                 case KH_programChange:
                     break;
                case KH_controlChange:
                       break;
                case KH_networkMessage:
                    break;
                case KH_bankChange:
                     break;
                case KH_hook:
                    [self hookCounter];
                    if (aNote.timeTag > lastEventTime) {
                         if (conductor && [conductor inPerformance]) [conductor finishPerformance];
                     }
                    break;
                case KH_pitchBend:
                     break;
                default: break;
                }
             break;
         default: break;
    }
}
/******************************/
/******************************/
- (void)sendNoteOffs
{
    register int j;
    int soundType;
    int pitch, chan;
    NoQTChannelNoteArray *whichArray = nil;
    AudioSystem *whichAS = nil;
    soundType = [self whichSoundType];
    switch (soundType) {
        case MIDI_OUT:
            whichArray = &midiChannelNoteArray;
            for (chan = 1; chan <= MIDI_CHANNELS; ++chan) {
                for (j = 0; j < NO_QT_NOTE_ARRAY_SIZE; j++) {
                    pitch = (*whichArray)[chan][j];
                    if (pitch != 0) {
                         [[CONTROLLER player] midiMessage3:MIDI_NOTEOFF :pitch :0 :chan :0];
                        (*whichArray)[chan][j] = 0;
                    }
                }
                [[CONTROLLER player] midiMessage3:MIDI_CONTROL :SUSTAIN_PEDAL :0 :chan :0];
            }
            break;
        case DLS1_OUT:
            whichArray = &dlsChannelNoteArray;
            for (chan = 1; chan <= MIDI_CHANNELS; ++chan) {
                for (j = 0; j < NO_QT_NOTE_ARRAY_SIZE; j++) {
                    pitch = (*whichArray)[chan][j];
                    if (pitch != 0) {
                        [[CONTROLLER dlsController] turnChannelNoteOffFrac:pitch :chan :0.0 inModule:0];
                        (*whichArray)[chan][j] = 0;
                    }
                }
                [[CONTROLLER dlsController] changePedal:0 :chan inModule:0];
            }
            break;
        case AU_OUT:
            whichAS = [[CONTROLLER dlsController] audioSystem];
            whichArray = &auChannelNoteArray;
            for (chan = 1; chan <= MIDI_CHANNELS; ++chan) {
                 for (j = 0; j < NO_QT_NOTE_ARRAY_SIZE; j++) {
                    if ((*whichArray)[chan][j] != 0) {
                        pitch = (*whichArray)[chan][j];
                        [whichAS auTurnChannelNoteOffFrac:pitch :chan :0.0];
                        (*whichArray)[chan][j] = 0;
                    }
                }
                [whichAS auChangePedal:0 :chan];
             }
            break;
            default: break;
    }
}
/**************************/
/*******************************/
/*******************************/
- (void)startMetronomeTimerAt:(float)mTempo
{
    float tInterval = SECONDS/mTempo;
    beatCounter = 1;
    if (metroRef && [metroRef isValid]) {
        [metroRef invalidate];
        metroRef = nil;
    }
    metroRef = [NSTimer scheduledTimerWithTimeInterval:tInterval target:self
                                               selector:@selector(flashMetro:) userInfo:nil repeats:YES] ;
    [clickButton setState:NO];
    [clickButton setImage:[NSImage imageNamed:@"ltMetronomeOn.tiff"]];
    [clickButton setAlternateImage:[NSImage imageNamed:@"ltMetronomeOff.tiff"]];

}
/*******************************/
- (void)stopMetronomeTimer
{
    if (metroRef && [metroRef isValid]) {
        [metroRef invalidate];
        metroRef = nil;
    }
    [clickButton setImage:[NSImage imageNamed:@"ltMetronomeBlank.tiff"]];
    [clickButton setAlternateImage:[NSImage imageNamed:@"ltMetronomeBlank"]];
    beatCounter = 0;
}
/***************************************/
- (void)initCounter
{
    [measureBeatCounter setMeasure:1 beat:1.0];
    newMeasureCounter = 0 - [pickupOutlet intValue];
    newBeatCounter = 0;
}
/*******************************/
- (void)flashMetro:(id)timer
{
    [self doUpdate:beatCounter];
    beatCounter++;
}
/*******************************/
- (void)doUpdate:(int)counter
{
    int beat,measure;
    counter = (int)(counter - (numberBeats * measuresOfPickup));
    if (counter >= 0) {
        beat = counter % numberBeats;
        measure = counter / numberBeats;
        [measureBeatCounter setMeasure:measure + 1 beat:beat + 1.0];
    }
    [clickButton setState:(counter % 2)];
}
/*******************************/
- (void)passNoteOn:(int)pitch :(int)vel
{
    int outDevice = [self whichSoundType];
    int channel = 1;
    switch (outDevice) {
        case MIDI_OUT:
            [[controller player] midiPlayScreenNote:pitch :vel :channel :0];
            break;
        case DLS1_OUT:
             [[controller dlsController] turnChannelNoteOn:pitch :vel :channel inModule:0];
            break;
        case AU_OUT:
            [[[controller dlsController] audioSystem] auTurnChannelNoteOn:pitch :vel :channel];
            break;
    }
    [self recordNoteOn:pitch :vel];

}
/*******************************/
- (void)passNoteOff:(int)pitch
{
    int outDevice = [self whichSoundType];
    int channel = 1;
    switch (outDevice) {
        case MIDI_OUT:
            [[controller player] midiPlayScreenNoteOff:pitch :channel :0];
            break;
        case DLS1_OUT:
            [[controller dlsController] turnChannelNoteOff:pitch :channel inModule:0];
            break;
        case AU_OUT:
            [[[controller dlsController] audioSystem] auTurnChannelNoteOff:pitch :channel];
            break;
    }
    [self recordNoteOff:pitch];
}
/*******************************/
- (void)recordNoteOn:(int)pitch :(int)vel
{
    if (conductor && [conductor inPerformance]) {
        double recordTime = [conductor timeInSeconds];
        double beatTime = recordTime * ((double)[metroTextOutlet intValue] / 60.0);
         KHNote *aNote = [[KHNote alloc] initWithTimeTag:beatTime];
        aNote.noteType = KH_noteOn;
        aNote.noteTag = pitch;
        aNote.keyNum = pitch;
        aNote.velocity = vel;
        [recordingPart addNote:aNote];
    }
}
/*******************************/
- (void)recordNoteOff:(int)pitch
{
    if (conductor && [conductor inPerformance]) {
        double recordTime = [conductor timeInSeconds];
        double beatTime = recordTime * ((double)[metroTextOutlet intValue] / 60.0);
        KHNote *aNote = [[KHNote alloc] initWithTimeTag:beatTime];
        aNote.noteType = KH_noteOff;
        aNote.noteTag = pitch;
        aNote.keyNum = pitch;
        [recordingPart addNote:aNote];
    }
}
#define MAX_CLICKS 2000
#define EXTRA_CLICKS 4
- (void)addClicksTo:(KHScore *)score
{
    KHNote *click;
    int max = ceil(lastEventTime) + (numberBeats * [pickupOutlet intValue]) + EXTRA_CLICKS;
    [self calcLastEvent:score];
    if ([score partCount] > 0) {
        KHPart *part = [[score parts] objectAtIndex:0];
        [part removeHooks];
        for (int i = 0; i < max && i < MAX_CLICKS; ++i) {
            click = [[KHNote alloc] initWithTimeTag:(int)i];
            click.noteType = KH_hook;
            click.value1 = 1;
            [part addNote:click];
        }
        [part sort];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

static int newMeasureCounter;
static int newBeatCounter;

- (void)hookCounter
{
    if (newBeatCounter >= numberBeats) {
        newMeasureCounter++;
        newBeatCounter = 0;
    }
    if (newMeasureCounter >= 0) [measureBeatCounter setMeasure:newMeasureCounter + 1 beat:newBeatCounter + 1.0];
    [clickButton setState:(newBeatCounter % 2)];
    newBeatCounter++;
}

- (void)setupClickButton
{
    [clickButton setState:NO];
    [clickButton setImage:[NSImage imageNamed:@"ltMetronomeOn.tiff"]];
    [clickButton setAlternateImage:[NSImage imageNamed:@"ltMetronomeOff.tiff"]];
}

@end
