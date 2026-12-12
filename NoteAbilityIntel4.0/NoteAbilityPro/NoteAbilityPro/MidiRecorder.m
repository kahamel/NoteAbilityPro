//*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import <math.h>
#import <stdio.h>
#import "NWAll.h"
#import "midiDefs.h"
#import "MusicKit.h"
#import "MKNoteExterns.h"
#import "SetupData.h"
#import "MeasureBeatView.h"
#import "DLSFilter.h"

// I AM GETTING REPEATED NOTES IN THE RECORDING -- THAT IS WHAT IS MESSING UP THE QUANTIZATION....
/****************************************/
enum { PLAYBACK_MIDI=0, PLAYBACK_DLS, PLAYBACK_AU };
/****************************************/

@implementation MidiRecorder

/****************************************/
/****************************************/
// THERE ARE 16 tracks plus a click track =  TRACKS+1
/* 
    A total of 17 midi tracks are created + 1 Click track 
    The first is a common track, 2 -> 17 are channel tracks
    the click track is always track 18 (id 17)     
*/
static  trackData theTrackData[TRACKS+1] = 	
	{{1,0,60,0},{2,0,60,0},{3,0,60,0},{4,0,60,0},
	{5,0,60,0},{6,0,60,0},{7,0,60,0},{8,0,60,0},
        {9,0,60,0},{10,0,60,0},{11,0,60,0},{12,0,60,0},
	{13,0,60,0},{14,0,60,0},{15,0,60,0}, {16,0,60,0}, {16,0,60,0}};
static	BOOL		playTracks[TRACKS+1]	= {NO,NO,NO,NO,NO,NO,NO,NO,NO,NO,NO,NO,NO,NO,NO,NO,NO};
//static	NSString	*displayString;
static 	int 	semitoneArray[STEPS_IN_OCTAVE] = {9,11,0,2,4,5,7};
static	BOOL	filledRests[MAX_SEQ_STAVES];
static 	BOOL	playingFile = NO;
static	int	numBeats = DEFAULT_BEATS;
static	int	measuresOfPickup = 2;
static	int	recordMode = MIDI_OFF;
static 	int	startMeasure = 1;
static	int	clickBeats = METRO_STRONG_PITCH;
static	int	clickAccent = METRO_WEAK_PITCH;
static	float	swallowRestValue = .5;
static	float	quantizeValue = .125;
static 	float	beatSize = DEFAULT_SIZE;
static	float	startWait = START_TIME;
static	float	startBeat = 1.0;
static	NSString *midiFileName;
static	MKScoreRecorder	 *scoreRecorder = nil;
static	MKScorePerformer *scorePerf = nil;
extern 	NSOpenPanel *openReq;
static NSArray *driversIn = nil;
static NSArray *driversOut = nil;




/****************************************/
/*

AFTER READING SHIFT ALL THE NOTES IN THE SCORE ACCORDING TO THE PICKUP MEASURES
- THEN THEY CAN BE ADJUSTED BACK IF A DIFFERENT PICKUP OR TEMPO IS USED
ALSO MAKES QUANTIZATION EASIER SINCE THE NOTES WILL START AT 0
*/
/****************************************/

static id noteArray[128];

/****************************************/
// holds a list of 127 notes.

- (id)init
{
    [super init];
    return self;
}
/****************************************/
- (void)initialize
{
	int i;
	eventList = [[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:4] retain];
    for (i = 0; i < 128; i++) noteArray[i] = nil;
    metronomeOn = YES;
    selectedTrack = 1;
    [self initScore];
    [MKPartPerformer setFastActivation:YES]; 
//    [textOutlet setStringValue:@"Stopped"];
    trackButtonList = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:TRACKS];
    [self setTracks];
    [self disableTracks];
    [self initCounter];
    [self getTimeSig];
	dlsFilter = [[DLSFilter allocWithZone:[self zone]] init];	
}
/****************************************/
- (void)initScore
{
    int i;
    id aPart,info;
    score = [[[MKScore allocWithZone:[self zone]] init] retain];
    quantizeScore = [[[MKScore allocWithZone:[self zone]] init] retain];
    for (i = 0; i < TRACKS + 2; i++) {	
        aPart = [[MKPart allocWithZone:[self zone]] init];
        info = [[MKNote allocWithZone:[self zone]] init];
        if (i > 16) {
            [info setPar:MK_midiChan toInt:[controller clickChannel]];
            [aPart setInfoNote:info];
        }
        else if (i != 0)  {
            [info setPar:MK_midiChan toInt:i];
            [aPart setInfoNote:info];
        }
        [score addPart:aPart];
        aPart = [[MKPart allocWithZone:[self zone]] init];
        info = [[MKNote allocWithZone:[self zone]] init];
        if (i > 16) {
            [info setPar:MK_midiChan toInt:[controller clickChannel]];
            [aPart setInfoNote:info];
        }
        if (i != 0)  {
            [info setPar:MK_midiChan toInt:i];
            [aPart setInfoNote:info];
        }
        [quantizeScore addPart:aPart];
    }
}
/****************************************/
- (void)setRecorderTuplets:(id)sender
{
	int value = 0;
	if ([(NSButton *)allowTriplets state]) value += 1;
	if ([(NSButton *)allowQuintuplets state]) value += 2;
	if ([(NSButton *)allowSeptuplets state]) value += 4;
	[[controller getPreferences] passMidiRecorderTuplets:value];
}
/****************************************/
- (void)setTracks
{
    [trackButtonList addObject:track1Buttons];
    [trackButtonList addObject:track2Buttons];
    [trackButtonList addObject:track3Buttons];
    [trackButtonList addObject:track4Buttons];
    [trackButtonList addObject:track5Buttons];
    [trackButtonList addObject:track6Buttons];
    [trackButtonList addObject:track7Buttons];
    [trackButtonList addObject:track8Buttons];
    [trackButtonList addObject:track9Buttons];
    [trackButtonList addObject:track10Buttons];
    [trackButtonList addObject:track11Buttons];
    [trackButtonList addObject:track12Buttons];
    [trackButtonList addObject:track13Buttons];
    [trackButtonList addObject:track14Buttons];
    [trackButtonList addObject:track15Buttons];
    [trackButtonList addObject:track16Buttons];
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
- (void)clearRestArray
{
    int i;
    for (i = 0; i < MAX_SEQ_STAVES; i++) {
        filledRests[i] = NO;
    }
}
/****************************************/
- (void)enableTracks
{
    int i;
    NSMutableArray *parts = [quantizeScore parts];
    for (i = 1 ; i < [quantizeScore partCount] && i <= TRACKS+1; i++) {
        if ([[parts objectAtIndex:i] noteCount]) {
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
    [parts release];
}
/****************************************/
- (void)organizeTracks
{
    int i;
    for (i = 0; i < TRACKS; i++) {
	(theTrackData[i]).staff1 = [[allTracksOutlet cellAtRow:STAFF1_FORM column:i] intValue];        
        (theTrackData[i]).staff2 = [[allTracksOutlet cellAtRow:STAFF2_FORM column:i] intValue]; 
        (theTrackData[i]).split = [self parseSplitPoint:[[allTracksOutlet cellAtRow:SPLIT_FORM column:i] stringValue]];     
        (theTrackData[i]).sDir = (int)[(NSButton *)[trackButtonList objectAtIndex:i] selectedTag];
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
/****************************************/
-(void)killMidi:(MKMidi *)midiObj
{
	[midiObj stop];
	[midiObj close];
	[midiObj abort];
	[midiObj release];
	midiObj = nil;
}	
/****************************************/
- (void)startRecord
{
	driversIn = [MKMidi getDriverNamesForInput];
	driversOut = [MKMidi getDriverNamesForOutput];
    float metronomeSpeed = (float)[metroSpeedOutlet intValue];
    if ([controller midiProc] == PLAYBACK) {
        [[controller player] stopScore];
    }
    if ([controller midiProc] == KEYBOARD) {
        [[controller player] stopKeyboardPlayer];
    }
    [controller setMidiProc:RECORDER];
    playingFile = NO;
    [self disableTracks];
//    [textOutlet setStringValue:@"Start Recording"];
    startWait = START_TIME;
    measuresOfPickup = [pickupOutlet intValue];
	if ([playbackOutlet selectedTag] == PLAYBACK_DLS) initPolyInstrument(16); 
    [MKConductor useSeparateThread:YES];
    [MKConductor setThreadPriority:1.0];
    [[MKConductor defaultConductor] setTempo:SECONDS];	
    [MKConductor setFinishWhenEmpty:NO];

	if (midiIn) {
		[self killMidi:midiIn];
		midiIn = nil;
	}
	if ([driversIn count]) {
		midiIn = [MKMidi midiOnDevice:[driversIn objectAtIndex:0]];
		[midiIn retain];
		[midiIn setUseInputTimeStamps:YES];
		[midiIn openInputOnly];  
		[midiIn setOutputTimed:NO];
	}
	if ([playbackOutlet selectedTag] == PLAYBACK_MIDI) {
		if (midiOut) {
			[self killMidi:midiOut];
			midiOut = nil;
		}
		if ([driversOut count]) {
			midiOut = [MKMidi midiOnDevice:[driversOut objectAtIndex:0]];
			[midiOut retain];
			[midiOut openOutputOnly];  
			[midiOut setOutputTimed:YES];
		}
	}
    [self makeMetronome];
    [self setUpCounter];
	
    [self connectOriginalScore];
	[scorePerf activate];
    
	
	if (midiIn) [midiIn run];
	if ([playbackOutlet selectedTag] == PLAYBACK_MIDI && midiOut) [midiOut run];
    [MKConductor startPerformance];
    [self startMetronomeTimerAt:metronomeSpeed];
}
/****************************************/
- (void)afterPerformance
{
}
/****************************************/

- (void)setUpCounter
{
}
/***************************************/
- (void)initCounter
{	
	[measureBeatCounter setMeasure:1 beat:1.0];
}
/***************************************/
- (void)updateCounter:(int)counter
{
    [MKConductor sendMsgToApplicationThreadSel:@selector(doUpdate:)
            to:self argCount:1, counter];
}
/***************************************/
/* 
for now -- just try a timed entry...
*/

/*******************************/
static int beatCounter = 0;
/*******************************/
- (void)startMetronomeTimerAt:(float)mTempo
{
    float tInterval = SECONDS/mTempo;
    beatCounter = 1;
    if (metroRef) [metroRef release];
    metroRef = [[NSTimer scheduledTimerWithTimeInterval:tInterval target:self
	selector:@selector(flashMetro:) userInfo:nil repeats:YES] retain];
	[clickButton setState:NO];
	[clickButton setImage:[NSImage imageNamed:@"ltMetronomeOn.tiff"]];
	[clickButton setAlternateImage:[NSImage imageNamed:@"ltMetronomeOff.tiff"]];

}
/*******************************/
- (void)stopMetronomeTimer
{
    if (metroRef && [metroRef isValid]) {
        [metroRef invalidate];
        [metroRef release];
        metroRef = nil;
    }
	[clickButton setImage:[NSImage imageNamed:@"ltMetronomeBlank.tiff"]];
	[clickButton setAlternateImage:[NSImage imageNamed:@"ltMetronomeBlank"]];
    beatCounter = 0;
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
    counter = counter - (numBeats * measuresOfPickup);
    if (counter >= 0) {
        beat = counter % numBeats;
        measure = counter / numBeats;
		[measureBeatCounter setMeasure:measure + 1 beat:beat + 1.0];
    }
    [clickButton setState:(counter % 2)];
}
/****************************************/
- (void)connectOriginalScore
{
    int i;
	NSInteger playbackType = [playbackOutlet selectedTag];
    NSArray *partPerfs;
    NSArray *partRecorders;
	if (scoreRecorder) {
		[scoreRecorder release];
		scoreRecorder = nil;
	}
    scoreRecorder = [[[MKScoreRecorder allocWithZone:[self zone]] init] retain];
    [scoreRecorder setScore:score];
    
    partRecorders = [scoreRecorder partRecorders];
	[[midiIn channelNoteSender:[controller inputChannel]] disconnectAllReceivers];
    [[midiIn channelNoteSender:[controller inputChannel]] connect:
        [[partRecorders objectAtIndex:selectedTrack] noteReceiver]];
	
	if (playbackType == PLAYBACK_MIDI) {
        [[midiIn channelNoteSender:[controller inputChannel]] connect:
			[midiOut channelNoteReceiver:selectedTrack]];
    }
    else if (playbackType == PLAYBACK_DLS) {
        [[midiIn channelNoteSender:[controller inputChannel]] connect:
        [dlsFilter channelNoteReceiver:selectedTrack]];
    }
	if (scorePerf) {
		[scorePerf release];
		scorePerf = nil;
	}
    scorePerf = [[MKScorePerformer scorePerformer] retain];
    [scorePerf setScore:score];        
    partPerfs = [scorePerf partPerformers];
	if (playbackType == PLAYBACK_MIDI) {
        for (i = 1; i <= TRACKS; i++) {
            if (playTracks[i-1]) {
                [[[partPerfs objectAtIndex:i] noteSender] connect:[midiOut channelNoteReceiver:i]];
            }
        }
        if (metronomeOn) {
            [[[partPerfs lastObject] noteSender] connect:
                [[self midiOut] channelNoteReceiver:[controller clickChannel]]];
        }
    }
	else if (playbackType == PLAYBACK_DLS) {
        for (i = 1; i <= TRACKS; i++) {
            if (playTracks[i-1]) {
                [[[partPerfs objectAtIndex:i] noteSender] connect:[dlsFilter
                   channelNoteReceiver:i]];
            }
        }
        if (metronomeOn) { 
            [[[partPerfs lastObject] noteSender] connect:
                [dlsFilter channelNoteReceiver:[controller clickChannel]]];
        }
    }
    [partPerfs release];	
    [partRecorders release];
}
/****************************************/
- (void)reset:sender
{	
    if ([[self midi] deviceStatus] == MK_devClosed) [[self midi] open];
    if ([[self midi] deviceStatus] == MK_devStopped) [[self midi] run];
    [self sendNotesOff];	
    [self stopAll];

}		
/****************************************/
- (void)makeQuantizeMetronome:(float)endTime :(MKPart*)newPart
{
	NSInteger playbackType = [playbackOutlet selectedTag];
    register int i, j;
    float duration, cTime;
	id info = [[MKNote allocWithZone:[self zone]] init];
    id aNote, bNote, aNoteOff, bNoteOff;
    [info setPar:MK_midiChan toInt:[controller clickChannel]];
    [newPart setInfoNote:info];
    duration = beatSize;
    cTime = startWait;
    endTime += startWait;
    endTime = endTime * ((float)[metroSpeedOutlet intValue] / SECONDS);
    if (metronomeOn){
		if (playbackType == PLAYBACK_MIDI) {
//		if ([controller midiOn]) {
            for (i = 0; cTime < endTime; i++) {
                aNote = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime];
                [(MKNote *)aNote setNoteType: MK_noteDur];
                [aNote setPar:MK_keyNum toInt:clickAccent];
                [aNote setPar:MK_velocity toInt:[self metroLoudVolume]];
                [aNote setPar:MK_midiChan toInt:[controller clickChannel]];
                [aNote setDur:METRO_LENGTH];
                [newPart addNote:aNote];
                //MAY 05/02
                [aNote release];
                cTime += duration;
                for (j = 1; j < numBeats; j++) {
                    bNote = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime];
                    [(MKNote *)bNote setNoteType: MK_noteDur];
                    [bNote setPar:MK_keyNum toInt:clickBeats];
                    [bNote setPar:MK_velocity toInt:[self metroSoftVolume]];
                    [bNote setPar:MK_midiChan toInt:[controller clickChannel]];
                    [bNote setDur:METRO_LENGTH];
                    [newPart addNote:bNote];
                   //MAY 05/02
                    [bNote release];
                    cTime += duration;
                }
            }
        }
		else if (playbackType == PLAYBACK_DLS) {
//		if ([controller quicktimeOn]) {                          	
			cTime = startWait;
			endTime += startWait;
			endTime = endTime * ((float)[metroSpeedOutlet intValue] / SECONDS);
            for (i = 0; cTime < endTime; i++) {	
                aNote = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime];
                [(MKNote *)aNote setNoteType: MK_noteOn];
                [aNote setPar:MK_keyNum toInt:clickAccent];
                [aNote setPar:MK_velocity toInt:[self metroLoudVolume]];
                [aNote setPar:MK_midiChan toInt:[controller clickChannel]];
                [newPart addNote:aNote];
                   //MAY 05/02
                [aNote release];
                aNoteOff = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime+METRO_LENGTH];
                [(MKNote *)aNoteOff setNoteType: MK_noteOff];
                [aNoteOff setPar:MK_keyNum toInt:clickAccent];
                [aNoteOff setPar:MK_midiChan toInt:[controller clickChannel]];
                [aNoteOff setNoteTag:[aNote noteTag]];
                [newPart addNote:aNoteOff];
                   //MAY 05/02
                [aNoteOff release];
                cTime += duration;
                for (j = 1; j < numBeats; j++) {
                    bNote = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime];
                    [(MKNote *)bNote setNoteType: MK_noteOn];
                    [bNote setPar:MK_keyNum toInt:clickBeats];
                    [bNote setPar:MK_velocity toInt:[self metroSoftVolume]];
                    [bNote setPar:MK_midiChan toInt:[controller clickChannel]];
                    [newPart addNote:bNote];
                    //MAY 05/02
                    [bNote release];
                    bNoteOff = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime+METRO_LENGTH];
                    [(MKNote *)bNoteOff setNoteType: MK_noteOff];
                    [bNoteOff setPar:MK_keyNum toInt:clickBeats];
                    [bNoteOff setPar:MK_midiChan toInt:[controller clickChannel]];
                    [newPart addNote:bNoteOff];
                    [bNoteOff setNoteTag:[bNote noteTag]];
                    //MAY 05/02
                    [bNoteOff release];
                    cTime += duration;
                }
            }
        }
    }
}
/********************************/
- (void)makeMetronome
{
    NSInteger i, j;
	NSInteger playbackType = [playbackOutlet selectedTag];
    MKPart *mPart, *oldPart;
    float duration, cTime;
    id aNote, bNote, aNoteOff, bNoteOff;
    id info = [[MKNote allocWithZone:[self zone]] initWithTimeTag:0.0];
    [info setPar:MK_midiChan toInt:[controller clickChannel]];
    [self getTimeSig];
    oldPart = [[score parts] lastObject];
    [score removePart:oldPart];
    [oldPart release];
    mPart = [[MKPart allocWithZone:[self zone]] init];
    [mPart setInfoNote:info];
    duration = SECONDS /(float)[metroSpeedOutlet intValue];
    cTime = startWait;
    if (metronomeOn){
		if (playbackType == PLAYBACK_MIDI) {
			for (i = 0; cTime < MAXDUR; i++) {
				aNote = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime];
				[(MKNote *)aNote setNoteType: MK_noteDur];
				[aNote setPar:MK_keyNum toInt:clickAccent];
				[aNote setPar:MK_velocity toInt:[self metroLoudVolume]];
				[aNote setPar:MK_midiChan toInt:[controller clickChannel]];
				[aNote setDur:METRO_LENGTH];
				[mPart addNote:aNote];
				[aNote release];
				cTime += duration;
				for (j = 1; j < numBeats; j++) {
					bNote = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime];
					[(MKNote *)bNote setNoteType: MK_noteDur];
					[bNote setPar:MK_keyNum toInt:clickBeats];
					[bNote setPar:MK_velocity toInt:[self metroSoftVolume]];
					[bNote setPar:MK_midiChan toInt:[controller clickChannel]];
					[bNote setDur:METRO_LENGTH];
					[mPart addNote:bNote];
					//MAY 05/02
					[bNote release];
					cTime += duration;
				}
			}
		}
		else if (playbackType == PLAYBACK_DLS) {
			cTime = startWait;
			for (i = 0; cTime < MAXDUR; i++) {
				aNote = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime];
				[(MKNote *)aNote setNoteType: MK_noteOn];
				[aNote setPar:MK_keyNum toInt:clickAccent];
				[aNote setPar:MK_velocity toInt:[self metroLoudVolume]];
				[aNote setPar:MK_midiChan toInt:[controller clickChannel]];
				[mPart addNote:aNote];
				//MAY 05/02
				[aNote release];
				aNoteOff = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime+METRO_LENGTH];
				[(MKNote *)aNoteOff setNoteType: MK_noteOff];
				[aNoteOff setPar:MK_keyNum toInt:clickAccent];
				[aNoteOff setPar:MK_midiChan toInt:[controller clickChannel]];
				[aNoteOff setNoteTag:[aNote noteTag]];
				[mPart addNote:aNoteOff];
				//MAY 05/02
				[aNoteOff release];
				cTime += duration;
				for (j = 1; j < numBeats; j++) {
					bNote = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime];
					[(MKNote *)bNote setNoteType: MK_noteOn];
					[bNote setPar:MK_keyNum toInt:clickBeats];
					[bNote setPar:MK_velocity toInt:[self metroSoftVolume]];
					[bNote setPar:MK_midiChan toInt:[controller clickChannel]];
					//MAY 05/02
					[mPart addNote:bNote];
					[bNote release];
					bNoteOff = [[MKNote allocWithZone:[self zone]] initWithTimeTag:cTime+METRO_LENGTH];
					[(MKNote *)bNoteOff setNoteType: MK_noteOff];
					[bNoteOff setPar:MK_keyNum toInt:clickBeats];
					[bNoteOff setPar:MK_midiChan toInt:[controller clickChannel]];
					[bNoteOff setNoteTag:[bNote noteTag]];
					[mPart addNote:bNoteOff];
					[bNoteOff release];
					cTime += duration;
				}
			}
		}
    }
     [score addPart:mPart];
     [mPart release];
}
/****************************************/
- (void)finishRecord
{
    id partRecorders;
    NSMutableArray *notes;
    NSEnumerator *enum1;
    MKNote *aNote;
	MKPart *part;
//    [textOutlet setStringValue:@"Finished Recording"];
    [recordMidiButton setState:0];
    [MKConductor lockPerformance];
    [MKConductor finishPerformance];
    [MKConductor unlockPerformance];
    [self stopMetronomeTimer];
	[self sendNotesOff];
    if (midiIn) {
		[midiIn stop];
		[midiIn close];
		[[midiIn channelNoteSender:[controller inputChannel]] disconnectAllReceivers];
		[midiIn release];
		midiIn = nil;
	}
	if ([playbackOutlet selectedTag] == PLAYBACK_MIDI && midiOut) {
		[midiOut stop];
		[midiOut close];
		[midiOut release];
		midiOut = nil;
	}
    if (scoreRecorder) {    
        partRecorders = [scoreRecorder partRecorders]; 
		part = [[partRecorders objectAtIndex:selectedTrack] part];
		[self removeRepetitionsFrom:part];
		notes = [part notesNoCopy];
        enum1 = [notes objectEnumerator];
        while ((aNote = [enum1 nextObject])) {
            [aNote setPar:MK_midiChan toInt:selectedTrack];
        }
        [partRecorders release];
    }
    [scoreRecorder release];
    scoreRecorder = nil;
    [scorePerf release];
    scorePerf = nil;

    [self initCounter];
    recordMode = MIDI_OFF;
    [self quantizeScore];
    disposePolyInstrument();  
}
/****************************************/
- (void)removeRepetitionsFrom:(MKPart *)part
{
	MKNote *checkNote = nil;
	MKNote *aNote = nil;
	NSMutableArray *noteList = [part notesNoCopy];
	NSEnumerator *enum1 = [noteList objectEnumerator];
	while ((aNote = [enum1 nextObject])) {
		if (checkNote && aNote && [checkNote noteType] == MK_noteOn && [aNote noteType] == MK_noteOn &&
			[checkNote noteTag] == [aNote noteTag]) {
			[part removeNote:aNote];
		}
		else checkNote = aNote;
	}
	noteList = [part notesNoCopy];
}
/****************************************/
- (void)setNoteOn:(id)aNote
{
      int index = [aNote noteTag] % 128;
      [aNote retain];
      noteArray[index] = aNote;
}	
/**********************/
- (void)setNoteOff:(id)aNote inPart:(id)thePart
{
    MKNote *prevNote;
	int tuplet = 1;
    float metronomeSpeed = (float)[metroSpeedOutlet intValue];
    float st, et, duration, startBeat;
    int tag = [aNote noteTag] % 128;
    prevNote = noteArray[tag];
    if (prevNote) {
        st = [prevNote timeTag] - (startWait + (numBeats *
              (SECONDS / metronomeSpeed)) * measuresOfPickup);
        st = [self quantize:st * beatSize :&tuplet];
        et = [aNote timeTag] - (startWait + (numBeats *
               (SECONDS / metronomeSpeed)) * measuresOfPickup);
        et = [self quantize:et * beatSize :&tuplet];
        startBeat =  st * (metronomeSpeed) / SECONDS;
        duration = (et - st) * ((metronomeSpeed)/ SECONDS);
		if ([self useGraphicalNotes]) {
			if (duration <= 0.0) duration = ONETWENTY_DUR;
			[self addARawNote:[prevNote keyNum] :[prevNote parAsInt:MK_velocity] :[prevNote parAsInt:MK_midiChan ] :tuplet at:startBeat for:duration inPart:thePart];
		}
		else {
	      	if (duration <= 0.0) duration = quantizeValue;
	        [self addANote:[prevNote keyNum] :[prevNote parAsInt:MK_velocity] :[prevNote parAsInt:MK_midiChan] :tuplet at:startBeat for:duration inPart:thePart];
		}
        [prevNote release];
        noteArray[tag] = nil;
    }	
}
/****************************************/
- (void)setNoteDur:(id)aNote inPart:(id)thePart
{
    float metronomeSpeed = (float)[metroSpeedOutlet intValue];
    float st, et, duration, startBeat;
	int tuplet = 1;
    st = [aNote timeTag] - (startWait + (numBeats *
       (SECONDS / metronomeSpeed)) * measuresOfPickup);
    st = [self quantize:st * beatSize :&tuplet];
    et = st + ([aNote dur] * ((metronomeSpeed)/ SECONDS));
    et = [self quantize:et * beatSize :&tuplet];
    startBeat =  st * (metronomeSpeed) / SECONDS;
    duration = et - st;
	if ([self useGraphicalNotes]) {
		if (duration <= 0.0) duration = ONETWENTY_DUR;
    	[self addARawNote:[aNote keyNum] :[aNote parAsInt:MK_velocity] :[aNote parAsInt:MK_midiChan ] :tuplet at:startBeat for:duration inPart:thePart];
	}
	else {
    	if (duration <= 0.0) duration = quantizeValue;
    	[self addANote:[aNote keyNum] :[aNote parAsInt:MK_velocity] :[aNote parAsInt:MK_midiChan ] :tuplet at:startBeat for:duration inPart:thePart];
	}
}
/****************************************/
int intRound(float value)
{
    if (value - (int) value > .5)
        return ( (int) (value + 1));
    else
        return ((int)(value));
}
/****************************************/
/* 
this is where the work is really done...
1) use the quantize value for rounding 
2) check for triplets (must be accurate to high percentage)
3) check for quintuplets (must be accurate to high percentage)
4) compare closeness of duplet and triplet
*/
/****************************************/
- (float)quantize:(float)time :(int *)tuplet
{
    float quotient;
    float rem = 0.0;
    int div, tDiv, qDiv, sDiv;
	BOOL tripOn = [(NSButton *)allowTriplets state];
	BOOL quintOn = [(NSButton *)allowQuintuplets state];
	BOOL septOn = [(NSButton *)allowSeptuplets state];
	float tripletQ, quintupletQ, septupletQ;
    if (time <= 0.0) return 0.0;
	if ([self useGraphicalNotes]) return time;
    else {
        quotient = (quantizeValue * SECONDS / [metroSpeedOutlet intValue]);
		tripletQ = quotient * 2.0 / 3.0;
		quintupletQ = quotient * 4.0 / 5.0;
		septupletQ = quotient * 4.0 / 7.0;
        rem = fmod(time, quotient);
        div = intRound(time / quotient);
		tDiv = intRound(time / tripletQ);
		qDiv = intRound(time / quintupletQ);
		sDiv = intRound(time / septupletQ);
		if (rem > 0.004 ||  (rem > (quotient - 0.004) && *tuplet == 1)) {
			if (tripOn) {
				rem = fmod(time, tripletQ);
				if (rem < 0.004|| rem > (tripletQ - 0.004)) {
					*tuplet = 3;
					return (float) (tDiv * tripletQ);
				}
			}
			if (quintOn) {
				rem = fmod(time, quintupletQ);
				if (rem < 0.004 || rem > (quintupletQ - 0.004)) {
					*tuplet = 5;
					return (float) (qDiv * quintupletQ);
				}
			}
			if (septOn) {
				rem = fmod(time, septupletQ);
				if (rem < 0.004 || rem > (septupletQ - 0.004)) {
					*tuplet = 7;
					return (float) (sDiv * septupletQ);
				}	
			}			
		}
        return (float) (div * quotient);
    }
}	
/****************************************/
- (void)setMetroOn:sender
{
    metronomeOn = [sender intValue];	
}
/****************************************/
- (void)getTimeSig
{
    numBeats = [timeSigOutlet numerator];
    beatSize = 4.0 / [timeSigOutlet denominator];
}
/****************************************/
- (void)setQuantizeValue:sender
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
- (void)openRequest
{
//    const char  *ext;
    NSArray *types = [[NSArray allocWithZone:[self zone]] initWithObjects:@"midi", @"mid", @"MID", @"MIDI", nil];
    if (!openReq) {
        openReq = [[NSOpenPanel openPanel] retain];
        NSString *path = [[[[controller getPreferences] directoryOutlet] stringValue] stringByStandardizingPath];
        [openReq setDirectoryURL:[NSURL fileURLWithPath:path]];
   }
	[openReq setTitle:@"Open Midi File"];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:types];
    [openReq beginSheetModalForWindow:window completionHandler:^(NSInteger result) {
        if (result == NSFileHandlingPanelOKButton) {
            id infoNote;
            int scoreTempo = 0;
            midiFileName = [[[openReq URLs] objectAtIndex:0] path];
            [self openMidiFile:midiFileName];
            
            [self finishReadMidi];
            infoNote = [score infoNote];
            if (infoNote) {
                scoreTempo = [infoNote parAsInt:MK_tempo];
            }
            if ([self useGraphicalNotes]) {
                [infoNote setPar:MK_tempo toDouble:30.0];
                [metroSpeedOutlet setIntValue:30.0];
                [metroSlider setIntValue:30.0];
            }
            else {
                [infoNote setPar:MK_tempo toDouble:SECONDS];
                [metroSpeedOutlet setIntValue:(int)SECONDS];
                [metroSlider setIntValue:(int)SECONDS];
            }
            [pickupOutlet setIntValue:0];
            [MKConductor lockPerformance];
            [[MKConductor defaultConductor] setTempo:SECONDS];
            [MKConductor unlockPerformance];
            numBeats = DEFAULT_BEATS;
            beatSize = DEFAULT_SIZE;
            
            [self quantizeScore]; 
            [self setPlayTracks];
            
        }
        else {
            [openReq close];
        }
    }];
    [readFileButton setState:NO];

    
    
    
//	[openReq beginSheetForDirectory:[openReq directory] file:@"" types:types modalForWindow:window modalDelegate:self didEndSelector:@selector(readMidiDidEnd:returnCode:contextInfo:) contextInfo:NULL];
}
/**************************************/	
/****************************************/
- (void)readMidiDidEnd:(NSWindow *)sheet returnCode:(int)returnCode contextInfo:(void *)contextInfo
{
/*	id infoNote;
    int scoreTempo = 0;
	if (returnCode == NSAlertDefaultReturn) {
		midiFileName = [[openReq filenames] objectAtIndex:0];
		[self openMidiFile:midiFileName];

		[self finishReadMidi];		
		infoNote = [score infoNote];
		if (infoNote) {
			scoreTempo = [infoNote parAsInt:MK_tempo];
		}
		if ([self useGraphicalNotes]) {
			[infoNote setPar:MK_tempo toDouble:30.0];
			[metroSpeedOutlet setIntValue:30.0];
			[metroSlider setIntValue:30.0];
		}
		else {
			[infoNote setPar:MK_tempo toDouble:SECONDS];
			[metroSpeedOutlet setIntValue:(int)SECONDS];
			[metroSlider setIntValue:(int)SECONDS];
		}
		[pickupOutlet setIntValue:0];
		[MKConductor lockPerformance];
		[[MKConductor defaultConductor] setTempo:SECONDS];
		[MKConductor unlockPerformance];
		numBeats = DEFAULT_BEATS;
		beatSize = DEFAULT_SIZE;

		[self quantizeScore]; 
		[self setPlayTracks];

	}
	[readFileButton setState:NO];
*/
}
/****************************************/
- (void)openMidiFile:(NSString *)fileName
{
     [textOutlet setStringValue:@"Reading Standard MIDI File..."];
	if (score) [self trashScore:score];
	score = [[MKScore score] retain];
	[score readMidifile:fileName];
}	
/**************************************/		
- (void)finishReadMidi
{
	int numParts, i;
    int level = 1;
    id aPart, info, partInfo;
    NSMutableArray *pList;
	numParts = [score partCount];
    if (numParts > 0) {
        pList = [score parts];
		for (i = 0; i < numParts; i++) {
			partInfo =  [[pList objectAtIndex:i] infoNote];
			if (partInfo) {
				if (MKIsNoteParPresent(partInfo, MK_track)) {
					level = 1;
					break;
				}
				else if (MKIsNoteParPresent(partInfo, MK_sequence)) {
					level = 2;
					break;
				}
			}
 		}
		while (numParts > 16) {
			[score removePart:[pList lastObject]];
			numParts--;
		}
        [pList release];
   }
    if (level == 2) {
        NSRunAlertPanel(@"Open MIDI File",
                        @"NoteAbility cannot read level 2 format MIDI files.",NULL, NULL, NULL);
        return;
    }
    if	(level == 0) {
        for (i = numParts+1; i <= NUM_MIDI_CHANNELS+2; i++) {
            aPart =[[MKPart allocWithZone:[self zone]] init];
            info = [[MKNote allocWithZone:[self zone]] initWithTimeTag:0.0];
            if (i == 18) [info setPar:MK_midiChan toInt:[controller clickChannel]];
            else [info setPar:MK_midiChan toInt:i-1];
            [aPart setInfoNote:info];
            [score addPart:aPart];
            [aPart release];
        }
    }
    else {
        for (i = numParts + 1; i <= NUM_MIDI_CHANNELS+2; i++) {
			

            aPart =[[MKPart allocWithZone:[self zone]] init];
            info = [[MKNote allocWithZone:[self zone]] initWithTimeTag:0.0];
            if (i == 18) [info setPar:MK_midiChan toInt:[controller clickChannel]];
            else [info setPar:MK_midiChan toInt:i-1];
            [aPart setInfoNote:info];
            [score addPart:aPart];
            [aPart release];
            [info release];
        } 
    }
}
/**************************************/		
- (int)openScoreFile:(NSString *)fileName
{
    int numParts, i;
    id aPart,info, parts;
    [textOutlet setStringValue:@"Reading NeXT Score File..."];
    if (score) [self trashScore:score];
    score = [[[MKScore allocWithZone:[self zone]] init] retain];
    [score readScorefile:fileName];
    numParts = [score partCount];
    parts = [score parts];
    for (i = 1; i < numParts; i++) { 
       [[[parts objectAtIndex:i] infoNote] setPar:MK_midiChan toInt:i % NUM_MIDI_CHANNELS];
    }	
    for (i = numParts + 1; i < NUM_MIDI_CHANNELS + 2; i++) {
        aPart =[[MKPart allocWithZone:[self zone]] init];
        info = [[MKNote allocWithZone:[self zone]] initWithTimeTag:0];
        if (i == 18) [info setPar:MK_midiChan toInt:[controller clickChannel]];
        else [info setPar:MK_midiChan toInt:i-1];
        [aPart setInfoNote:info];
        [score addPart:aPart];
    }	
    // ADDED FEB 18 /02
    [parts release];
    // ADDED FEB 18 /02
    return YES;
}
/****************************************/
/****************************************/
/****************************************/
/****************************************/
static int trackNoteCounter[TRACKS+1] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
enum {TEMPO_DATA = 1, TIMESIG_DATA = 2, KEYSIG_DATA = 3};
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
//NSMutableArray *eventList = nil;
/* create a setupstructure
1) number of staves
2) time signatures..
3) key signatures..
4) tempo map...

A) store this data in an eventList until the parsing is done...
B) create a setup structure from the data...
   1) time sig used to create measures..
   2) key sigs added to measures
   3) tempo map transferred to tempo map...
*/
/****************************************/
- (void)clearEventList
{
	if ([eventList count]) [eventList removeAllObjects];
}
/****************************************/
- (void)addTimeKeyTempoData:(int)type :(MKNote *)aNote
{
	NSScanner *timeSigScan;
	int nn, dd, cc, bb;
	SetupData *data;
	if ([(NSButton *)importTimeSignatures state]) {
		switch(type) {
			case TEMPO_DATA:
	#ifdef DEBUG_NA
				NSLog(@"TEMPO is %f at %f\n", [aNote parAsDouble: MK_tempo], [aNote timeTag]);
	#endif
				data = [[SetupData allocWithZone:[self zone]] init];
				[data setTempo:[aNote parAsDouble: MK_tempo] :[aNote timeTag]];
				[eventList addObject:data];
				[data release];
				break;
			case TIMESIG_DATA:
				if (MKIsNoteParPresent(aNote,MK_timeSignature)) {
					timeSigScan = [NSScanner scannerWithString:[aNote parAsString: MK_timeSignature]];
					[timeSigScan scanInt: &nn];
					[timeSigScan scanInt: &dd];
					[timeSigScan scanInt: &cc];
					[timeSigScan scanInt: &bb];
	#ifdef DEBUG_NA
					NSLog(@"TIME SIG is %d %d %d %d at %f\n", nn, convertPower(dd), cc, bb, [aNote timeTag]);
	#endif
					data = [[SetupData allocWithZone:[self zone]] init];
					[data setTimeSig:nn :convertPower(dd) :[aNote timeTag]];
					[eventList addObject:data];
					[data release];
				}
				break;
			case KEYSIG_DATA:
				if (MKIsNoteParPresent(aNote,MK_keySignature)) {
					timeSigScan = [NSScanner scannerWithString:[aNote parAsString: MK_keySignature]];
					[timeSigScan scanInt: &nn];
					[timeSigScan scanInt: &dd];			
		#ifdef DEBUG_NA
					NSLog(@"KEY SIG is %d %d at %f\n", nn, dd, [aNote timeTag]);
		#endif
					data = [[SetupData allocWithZone:[self zone]] init];
					[data setKeySig:nn :[aNote timeTag]];
					[eventList addObject:data];
					[data release];
				}
				break;
		}
	#ifdef DEBUG_NA
		NSLog(@"eventList has %d elements\n", [eventList count]);
	#endif
	}
}
/****************************************/

- (void)quantizeScore
{
   int i, max;
    id notes, aNote, info;
    id parts = [score parts];
    id qparts = [quantizeScore parts];
    id qpart, part;
    float endTime, cTime;
	int realNoteCounter = 0;
    NSEnumerator *enum1;
	[self clearEventList];
	cTime = endTime = 12.0; // final time in beats..
    measuresOfPickup = [pickupOutlet intValue];
    [textOutlet setStringValue:@"Quantizing MIDI Data..."];
    max = [score partCount];	// should always be 17 or 18
	if (max > 18) max = 18;
    for (i = 0; i < max; i++ ) {
		realNoteCounter = 0;
        part = [parts objectAtIndex:i];
        qpart = [qparts objectAtIndex:i];
       if (i < 17) notes = [part notesNoCopy]; 
        else notes = nil;
        if (i == [score partCount]-1 && i == 17) { // must be a click track
            [qpart releaseNotes];
            [self makeQuantizeMetronome:endTime :qpart];
        }
		else if (i == 0)  { // CHECK FOR TS KS ETC....
            enum1 = [notes objectEnumerator];
			while ((aNote = [enum1 nextObject])) {
				if ([aNote isKindOfClass:[MKNote class]]) {
					if ([aNote noteType] == MK_mute) {
						if (MKIsNoteParPresent(aNote,MK_tempo)) {
							[self addTimeKeyTempoData:TEMPO_DATA :aNote];
						}
						else if (MKIsNoteParPresent(aNote,MK_timeSignature)) {
							[self addTimeKeyTempoData:TIMESIG_DATA :aNote];
						}
						else if (MKIsNoteParPresent(aNote,MK_keySignature)) {
							[self addTimeKeyTempoData:KEYSIG_DATA :aNote];
						}
					}
				}
			}
		}							
        else if ((i == [score partCount]-1) || 
            (i < 17 && [(NSButton *)[quantizeOutlet cellAtRow:0 column:i-1] state])) {
            [qpart releaseNotes];
			info = [part infoNote];
            [qpart setInfoNote:info];
            enum1 = [notes objectEnumerator];
			trackNoteCounter[i-1] = 0;
            while ((aNote = [enum1 nextObject])) {
				if ([aNote isKindOfClass:[MKNote class]]) {
					if ([aNote noteType] == MK_noteOn)
						[self setNoteOn:aNote];
					else if ([aNote noteType] == MK_noteOff) {
						realNoteCounter++;
						[self setNoteOff:aNote inPart:qpart];
					}
					else if ([aNote noteType] == MK_noteDur)
					{
						realNoteCounter++;
						[self setNoteDur:aNote inPart:qpart];
					}
					else if ([aNote noteType] == MK_mute) {
						if (MKIsNoteParPresent(aNote, MK_programChange)) {
#ifdef DEBUG_NA
							NSLog(@"Patch Change in Midi file - Not implemented...\n");
#endif
						}
						else if (MKIsNoteParPresent(aNote,MK_tempo)) {
							[self addTimeKeyTempoData:TEMPO_DATA :aNote];
						}
						else if (MKIsNoteParPresent(aNote,MK_timeSignature)) {
							[self addTimeKeyTempoData:TIMESIG_DATA :aNote];
						}
						else if (MKIsNoteParPresent(aNote,MK_keySignature)) {
							[self addTimeKeyTempoData:KEYSIG_DATA :aNote];
						}
					}					
					cTime = [aNote timeTag];
					if (cTime > endTime) endTime = cTime;
				}
            }
			trackNoteCounter[i-1] = realNoteCounter;
        }
    }
    if (![self useGraphicalNotes]) [self removeFollowingRests];
    [self enableTracks];
    [textOutlet setStringValue:@"Finished Quantizing"];
    [parts release];
    [qparts release];	
}
/****************************************/
- (void)removeFollowingRests
{
    int i,j;
    id notes, info, aNote;
    float startTime,endTime;
    int cChannel = [controller clickChannel];
    NSMutableArray *parts = [quantizeScore parts];
    for (i = 0 ; i < [quantizeScore partCount]; i++ ) {
        if ([[parts objectAtIndex:i] noteCount]) {
            if (![[parts objectAtIndex:i] isSorted]) [[parts objectAtIndex:i] sort];
            info = [[parts objectAtIndex:i] infoNote];
            if (i < 17 && [info parAsInt:MK_midiChan] != cChannel &&
                [(NSButton *)[quantizeOutlet cellAtRow:0 column:i-1] state]) {
                // ADDED FEB 18 /02
                notes = [[parts objectAtIndex:i] notesNoCopy];
                // ADDED FEB 18 /02
                for (j = 0; j < [notes count]; j++) {
                    aNote = [notes objectAtIndex:j];
                    if ([aNote noteType] == MK_noteOn) {
                        endTime = [aNote timeTag] + [aNote parAsDouble:MK_bearing];
                        startTime = [self findNextStart:notes :j :endTime];
                        [self checkRestLength:aNote :startTime :endTime];
                    }
                }
 
			[self stretchToBeat:notes];
			
           }
        }
    }
    [parts release];
}
/****************************************/
/* if it is the last note in the track then round it to the next beat.... */
- (float)findNextStart:(NSMutableArray *)noteList :(int)counter :(float)endTime
{
    int i;
    id aNote;
    for (i = counter + 1; i < [noteList count]; i++) {
        aNote = [noteList objectAtIndex:i];
        if ([aNote noteType] == MK_noteOn) {
            if ([aNote timeTag] >= endTime)
                return [aNote timeTag];
        }
    }
    return ceil(endTime);
}		
/****************************************/
/* PASS THE PREVIOUS NOTE TO BE ALTERED, STARTTIME AND ENDTIME */
/****************************************/
- (void)checkRestLength:(id)aNote :(float)startTime :(float)endTime
{
    float addValue, dur;
	int tuplet;
    if (startTime - endTime > 0.0 && startTime - endTime <= swallowRestValue) {
        addValue = (startTime - endTime);
        if (addValue > swallowRestValue) addValue = swallowRestValue;
        if ([aNote noteType] == MK_noteOn) {
            dur = [aNote parAsDouble:MK_bearing];
			tuplet = (MKIsNoteParPresent(aNote,MK_portamento) ? [aNote parAsInt:MK_portamento] : 1);
			if (tuplet == 1) {
				[aNote setPar:MK_bearing toDouble:dur + addValue];
			}
			endTime += addValue;
        }
    }
}
/****************************************/
- (void)stretchToBeat:(NSMutableArray *)noteList
{
    float start,startBeat,beats,extra;
    NSInteger i;
    id aNote;
	int tuplet = 1;
    float minBeat = (swallowRestValue >= 2.0 ? swallowRestValue - 1.0 : 0.0);
    start = [[noteList lastObject] timeTag] / beatSize;
    for (i = [noteList count] - 1; i >= 0; i--) {
        aNote = [noteList objectAtIndex:i];
        if ([aNote noteType] == MK_noteOn) {
            startBeat = [aNote timeTag] / beatSize;
            beats = [aNote parAsDouble:MK_bearing] / beatSize;
			tuplet = (MKIsNoteParPresent(aNote,MK_portamento) ? [aNote parAsInt:MK_portamento] : 1);
            extra = ceil(startBeat + beats + minBeat) - (startBeat + beats);
            if (startBeat == start && tuplet != 1) {
//                [aNote setDur:[[noteList objectAtIndex:i] dur] + (extra * beatSize)];
                [aNote setPar:MK_bearing toDouble:[aNote parAsDouble:MK_bearing] + (extra * beatSize)];
            }
            else return;
        }
    }

}		
/****************************************/
- (float)findTimeOfFirstNote:(id)theParts
{
    int i;
    id aNote;
    NSEnumerator *enum1;
    float min = MAXFLOAT;
    float time = NO_WAIT;
    for (i = 0; i < [theParts count]; i++) {
        // ADDED FEB 18 /02
        enum1 = [[[theParts objectAtIndex:i] notesNoCopy] objectEnumerator];
        // ADDED FEB 18 /02
        while ((aNote = [enum1 nextObject])) {
            if ([aNote noteType] == MK_noteOn) {
                time = [aNote timeTag];
                if (time < min) min = time;
            }
        }
    }
    if (min == MAXFLOAT) return NO_WAIT;
    else return min;
}	
/****************************************/
- (float)beatAlign:(float)value
{
	return ((float)((int)(value * ADJUST_VALUE))) / ADJUST_VALUE;
}
/****************************************/
/*** THIS WAS CHANGED - add the duration to the note On - easier to retrieve later... 
    there is a bit of a kludge - the note on stores duration in the bearing parameter ***/
- (void)addANote:(int)keyNum :(int)vel :(int)channel :(int)tuplet at:(float)startBeat for:(float)duration inPart:(id)thePart
{
    int tag;
    MKNote *aNote = [[MKNote allocWithZone:[self zone]] init];
    MKNote *bNote = [[MKNote allocWithZone:[self zone]] init];
    [aNote setNoteType: MK_noteOn];
    [aNote setPar:MK_keyNum toInt:keyNum];
    [aNote setPar:MK_velocity toInt:vel];
    [aNote setTimeTag:[self beatAlign:startBeat]];
    [aNote setPar:MK_midiChan toInt:channel];
    [aNote setPar:MK_bearing toDouble:[self beatAlign:duration]];
	[aNote setPar:MK_portamento toInt:tuplet];
    tag = MKNoteTag();
    [aNote setNoteTag:tag];
    [thePart addNote:aNote];
    [bNote setNoteType: MK_noteOff];
    [bNote setPar:MK_keyNum toInt:keyNum];
    [bNote setTimeTag:[self beatAlign:startBeat]+[self beatAlign:duration]];
    [bNote setPar:MK_midiChan toInt:channel];
    [bNote setNoteTag:tag];
    [thePart addNote:bNote];
    //MAY 05/02
    [aNote release];
    [bNote release];
}
/****************************************/
/*** THIS WAS CHANGED - add the duration to the note On - easier to retrieve later... 
 there is a bit of a kludge - the note on stores duration in the bearing parameter ***/
- (void)addARawNote:(int)keyNum :(int)vel :(int)channel :(int)tuplet at:(float)startBeat for:(float)duration inPart:(id)thePart
{
    int tag;
    MKNote *aNote = [[MKNote allocWithZone:[self zone]] init];
    MKNote *bNote = [[MKNote allocWithZone:[self zone]] init];
    [aNote setNoteType: MK_noteOn];
    [aNote setPar:MK_keyNum toInt:keyNum];
    [aNote setPar:MK_velocity toInt:vel];
//    [aNote setTimeTag:[self beatAlign:startBeat]];
	[aNote setTimeTag:startBeat];
    [aNote setPar:MK_midiChan toInt:channel];
    [aNote setPar:MK_bearing toDouble:duration];
	[aNote setPar:MK_portamento toInt:tuplet];
    tag = MKNoteTag();
    [aNote setNoteTag:tag];
    [thePart addNote:aNote];
    [bNote setNoteType: MK_noteOff];
    [bNote setPar:MK_keyNum toInt:keyNum];
    [bNote setTimeTag:startBeat+duration];
    [bNote setPar:MK_midiChan toInt:channel];
    [bNote setNoteTag:tag];
    [thePart addNote:bNote];
    //MAY 05/02
    [aNote release];
    [bNote release];
}

/****************************************/
- (void)performMidi:(id)whichScore
{
    int i;
    id partPerfs;
	NSInteger playbackType = [playbackOutlet selectedTag];
    float metronomeSpeed = (float)[metroSpeedOutlet intValue];
	driversIn = [MKMidi getDriverNamesForInput];
	driversOut = [MKMidi getDriverNamesForOutput];
    scorePerf = [[MKScorePerformer scorePerformer] retain];
    [scorePerf setScore:whichScore];
    [self checkPlayTracks];
    [MKConductor lockPerformance];
    [MKConductor setClocked:YES];
    [MKConductor useSeparateThread:YES];
    [MKConductor setThreadPriority:1.0];
    [MKConductor unlockPerformance];    
    partPerfs = [scorePerf partPerformers];
//	if (midiIn) {
//		[self killMidi:midiIn];
//		midiIn = nil;
//	}
//	if ([driversIn count]) {
//		midiIn = [MKMidi midiOnDevice:[driversIn objectAtIndex:0]];
//		[midiIn retain];
//		[midiIn setUseInputTimeStamps:YES];
//		[midiIn openInputOnly];  
//		[midiIn setOutputTimed:NO];
//		NSLog(@"opening %@ for input\n", [midiIn driverName]);
//	}
	if (playbackType == PLAYBACK_MIDI) {
		if (midiOut) {
			[self killMidi:midiOut];
			midiOut = nil;
		}
		if ([driversOut count]) {
			midiOut = [MKMidi midiOnDevice:[driversOut objectAtIndex:0]];
			[midiOut retain];
			[midiOut openOutputOnly];  
			[midiOut setOutputTimed:YES];
		}
        if (midiOut) {
			for (i = 1; i <= TRACKS; i++) {
				if (playTracks[i-1]) {
					[[[partPerfs objectAtIndex:i] noteSender] connect:[[self midiOut]  // CHANGED KH
							channelNoteReceiver:i]];
				}
			}
			if (metronomeOn) { 
				[[[partPerfs lastObject] noteSender]
					connect:[[self midiOut] channelNoteReceiver:[controller clickChannel]]];
			}
		}
    }
	else if (playbackType == PLAYBACK_DLS) {
        for (i = 1; i <= TRACKS; i++) {
            if (playTracks[i-1]) {
                [[[partPerfs objectAtIndex:i] noteSender] connect:[dlsFilter
                        channelNoteReceiver:i]];
            }
        }
        if (metronomeOn) { 
             [[[partPerfs lastObject] noteSender]
                connect:[dlsFilter channelNoteReceiver:[controller clickChannel]]];
        }
	} 
	[partPerfs release];	
    [self setUpCounter];
//	if (midiIn) [midiIn run];
	if (playbackType == PLAYBACK_MIDI && midiOut) [midiOut run];
    [scorePerf activate];
    [MKConductor startPerformance];
    [self startMetronomeTimerAt:metronomeSpeed];
}
/****************************************/
- (void)playScore:sender
{
    float metronomeSpeed = (float)[metroSpeedOutlet intValue];
    if (recordMode == PLAY_SCORE) {
        [self stopScore];
    }
    else {
        [self stopAll];
        recordMode = PLAY_SCORE;
        [MKConductor lockPerformance];
        [[MKConductor defaultConductor] setTempo:metronomeSpeed * beatSize];
 //       [textOutlet setStringValue:@"Playing Quantized Score..."];
        startWait = NO_WAIT;
        measuresOfPickup = 0;
        [MKConductor unlockPerformance];
		if ([playbackOutlet selectedTag] == PLAYBACK_DLS)  initPolyInstrument(16);
        [self performMidi:quantizeScore];
    }
}
/****************************************/
- (void)stopScore
{
    id partPerfs;
    int i;
    if (recordMode == PLAY_SCORE) {	
        [playScoreButton setState:0];
        recordMode = MIDI_OFF;
        [MKConductor lockPerformance];
        [MKConductor finishPerformance];
        [[MKConductor defaultConductor] setTempo:SECONDS];
        [MKConductor unlockPerformance];
        [self stopMetronomeTimer];
        [self sendNotesOff];
		
		if ([playbackOutlet selectedTag] == PLAYBACK_MIDI && midiOut) {
			[midiOut stop];
			[midiOut close];
			[midiOut release];
			midiOut = nil;
		}
		[self initCounter];
 //       [textOutlet setStringValue:@"Stopped"];
        if (scorePerf) {
            partPerfs = [scorePerf partPerformers];
            for (i = 0; i < [partPerfs count]; i++) {
				[[[partPerfs objectAtIndex:i] noteSender] disconnectAllReceivers];
            }
            [partPerfs release];
        }
        if ([controller quicktimeOn]) disposePolyInstrument();
    }
//    ns = [scorePerf noteSenders];
//    [ns removeAllObjects]; 
//    [scorePerf releasePartPerformers];
//    while ([scorePerf retainCount] >= 2) [scorePerf release];
    [scorePerf release];
    scorePerf = nil;

}
/****************************************/
- (void)setSwallowRest:sender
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
/****************************************/
- (void)requantize:sender
{
    [self stopAll];
    [self quantizeScore];
}
/****************************************/
- (void)recordMidi:sender
{
    if (recordMode == RECORD_MIDI) {
        recordMode = MIDI_OFF;
        [self finishRecord];
    }
    else {
        [self stopAll];
        recordMode = RECORD_MIDI;
        [self startRecord];
    }
}
/****************************************/
- (void)playMidi:sender
{
    if (recordMode == PLAY_MIDI) {
        [self stopMidi];
    }
    else {
        [self stopAll];
        recordMode = PLAY_MIDI;
//        [textOutlet setStringValue:@"Playing Original Score..."];
        if (!playingFile) {
            startWait = START_TIME;
            measuresOfPickup = [pickupOutlet intValue];
        }
        if ([controller quicktimeOn]) initPolyInstrument(16);
        [self performMidi:score];
    }
}
/****************************************/
- (void)stopMidi
{
    id partPerfs, ns;
    int i;
    if (recordMode == RECORD_MIDI) {
        [recordMidiButton setState:0];
        recordMode = MIDI_OFF;
        [self finishRecord];
    }
    else if (recordMode == PLAY_MIDI) {	
        [playMidiButton setState:0];
        [MKConductor lockPerformance];
        [MKConductor finishPerformance];
        [[MKConductor defaultConductor] setTempo:SECONDS];
        [MKConductor unlockPerformance];
        [self stopMetronomeTimer];
        [self sendNotesOff];
		if (midiIn) {
			[midiIn stop];
			[midiIn close];
			[[midiIn channelNoteSender:[controller inputChannel]] disconnectAllReceivers];
			[midiIn release];
			midiIn = nil;
		}
		if (midiOut) {
			[midiOut stop];
			[midiOut close];
			[midiOut release];
			midiOut = nil;
		}
        recordMode = MIDI_OFF;
        [self initCounter];
//        [textOutlet setStringValue:@"Stopped"];
        if (scorePerf) {
            partPerfs = [scorePerf partPerformers];
            for (i = 0; i < [partPerfs count]; i++) {
				[[[partPerfs objectAtIndex:i] noteSender] disconnectAllReceivers];
            }
            [partPerfs release];
         }
		if ([playbackOutlet selectedTag] == PLAYBACK_DLS) disposePolyInstrument();
    }
    ns = [scorePerf noteSenders];
    [ns removeAllObjects]; 
    [scorePerf release];
    scorePerf = nil;
}
/****************************************/
- (void)insertInNewDocument:sender
{
#ifdef DEBUG_NA
	NSLog(@"insert in New Document\n");
#endif
}
/****************************************/ // this should use the start measure position......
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
- (void)createMeterMapFromEventList:(ScoreView *)theScore startingAt:(int)mNum
{
	SetupData *data;
	NSEnumerator *enum1;
	int type, num, denom;
	float time;
	float timeCounter = 0.0;
	int measureCounter = mNum;
	float fullMeasureDur = 4.0;
	NSInteger last = [[theScore mInfoList] count];
	if ([eventList count]) {
		enum1 = [eventList objectEnumerator];
		while ((data = [enum1 nextObject])) {
			type = [data setupType];
			if (type == TEMPO_DATA) {
				time = [data setupScoreTime];
				num = [data setupNumerator];
				denom = [data setupDemonimator];
				if (time == 0.0) {
					fullMeasureDur = calcDurationUsing(num, denom);
					[[controller formatter] changeTSig:measureCounter:(int)(last-1): num :denom];
				}
				else {
					while (time > timeCounter) {
						timeCounter += fullMeasureDur;
						measureCounter++;
					}
					fullMeasureDur = calcDurationUsing(num, denom);
					
					while (measureCounter >= last - 1) {
						[theScore addANewPage];
						last = [[theScore mInfoList] count];
					}	
//					NSLog(@"changing meter at %d to %d %d", measureCounter, num, denom);			
					[[controller formatter] changeTSig:measureCounter:(int)(last-1): num :denom];
				}
			}
		}
	}
}
/****************************************/
- (void)insertMeter:(int)num :(int)denom inMeasure:(int)mNum
{


}

/****************************************/
#define MIN_VEL_DIF 15
- (void)insertInScore:sender
{
    int i,keyNum,cStaff,cVoice,cStemDir, maxStaff, vel;
    int mNum = -1;
    int saveMNum = -1;
	int tuplet = 1;
	int maxMNum = 0;
    float duration,startTime, prevStartTime;
    id notes, parts;
	BOOL shouldInferRests = [inferDynamicsOutlet state];
	int lastVelocity = 0;
    NSEnumerator *enum1;
    id aNote;
    char dString[256];
    ScoreView *theScore = [controller scoreView];
	[self stopAll];
	[self organizeTracks];
	
	if (theScore) {
		[self createMeterMapFromEventList:theScore startingAt:[[startDataOutlet cellAtIndex:MEASURE_FORM] intValue] - 1];
		maxStaff = (int)[[theScore voices] count] / [theScore voicesPerStaff];
		[[theScore undoer] setUndoType:ADD_PASTE];
		[[theScore undoer] setNAScore:theScore];
		cStemDir = [theScore whatStemDirection];
		startMeasure = [[startDataOutlet cellAtIndex:MEASURE_FORM] intValue] - 1;
		startBeat = [[startDataOutlet cellAtIndex:BEAT_FORM] floatValue] - 1.0;
		startBeat = [theScore startTimeOfMeasure:startMeasure]+ startBeat;
		parts = [quantizeScore parts];
		
		for (i = 1 ; i <= TRACKS && i < [parts count]; i++ ) {
			if ([[parts objectAtIndex:i] noteCount] && playTracks[i-1]) {
			//ALTERED FEB 18 / 02
				notes = [[parts objectAtIndex:i] notesNoCopy];
			//ALTERED FEB 18 / 02
				lastVelocity = 0; // always start part with 0 velocity
				prevStartTime = 0.0;
				[[controller scoreView] scoreSetStemDir:(theTrackData[i-1]).sDir];
				cVoice = (theTrackData[i-1]).sDir;
				enum1 = [notes objectEnumerator];
				while ((aNote = [enum1 nextObject])) {
					if ([aNote noteType] == MK_noteDur) {
						startTime = [aNote timeTag] + startBeat;
						duration = [aNote dur];
						keyNum = [aNote keyNum];
						vel = [aNote parAsInt:MK_velocity];
						if (MKIsNoteParPresent(aNote,MK_portamento)) tuplet = [aNote parAsInt:MK_portamento];
						else tuplet = 1;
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
							if (shouldInferRests && ((vel - lastVelocity > MIN_VEL_DIF || vel - lastVelocity < -MIN_VEL_DIF) || (startTime - prevStartTime > 2.0))) {
								[[controller chooser] insertDynamicMark:vel atTime:startTime onStaffNum:cStaff inVoice:cVoice];
								lastVelocity = vel;
							}
							prevStartTime = startTime;
						}
					}
					else if ([aNote noteType] == MK_noteOn) {
						startTime = [aNote timeTag] + startBeat;
						duration = [aNote parAsDouble:MK_bearing];
						if (MKIsNoteParPresent(aNote,MK_portamento)) tuplet = [aNote parAsInt:MK_portamento];
						else tuplet = 1;
						keyNum = [aNote keyNum];
						vel = [aNote parAsInt:MK_velocity];
						cStaff = (((theTrackData[i-1]).staff2 &&
							[aNote keyNum] <=
							(theTrackData[i-1]).split) ? (theTrackData[i-1]).staff2-1
														:(theTrackData[i-1]).staff1-1);
						if (startTime >= 0.0 && cStaff < maxStaff) {
							if (duration < ONETWENTY_DUR) duration = ONETWENTY_DUR;
							if ([self useGraphicalNotes]) {
								mNum = [[controller chooser] insertGraphicNote:keyNum :vel :roundThree(duration) atTime:roundThree(startTime) onStaffNum:cStaff inVoice:cVoice];
							}
							else mNum = [[controller scoreView] insertNoteWithTuplet:keyNum :vel :duration :tuplet
								atTime:startTime onStaffNum:cStaff inVoice:cVoice];
							if (shouldInferRests && ((vel - lastVelocity > MIN_VEL_DIF || vel - lastVelocity < -MIN_VEL_DIF) || (startTime - prevStartTime > 2.0))) {
								[[controller chooser] insertDynamicMark:vel atTime:startTime onStaffNum:cStaff inVoice:cVoice];
								lastVelocity = vel;
							}	
							prevStartTime = startTime;					
						}
					}
					if (mNum != saveMNum) {
						sprintf((char *)dString, "Transferring Track:%d Measure:%d",i ,mNum + 1);
						[textOutlet setStringValue:[NSString stringWithCString:dString encoding:NSUTF8StringEncoding]];
						[textOutlet display];
						saveMNum = mNum;
					}
					maxMNum = (mNum > maxMNum ? mNum : maxMNum);
				}
			}
		}
		if (![self useGraphicalNotes]) [self insertRests:parts :startMeasure :maxMNum];
		[parts release];
		[[controller scoreView] scoreSetStemDir:cStemDir];
		[textOutlet setStringValue:@"Formatting Pages"];
		[[controller formatter] formatAllPages];
		[textOutlet setStringValue:@"Finished Transfer"];
	}
}
/****************************************/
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
- (int)findLastMeasure:parts
{
    int i;
    float maxTime = 0.0;
    float endTime,remainder;
    for (i = 0; i < [parts count] &&  i <= TRACKS; i++) {
        endTime = [[[[parts objectAtIndex:i] notesNoCopy] lastObject] timeTag];
        if (endTime > maxTime) maxTime = endTime;
    }
    return [[controller scoreView] findMeasureOfStartTime:maxTime :&remainder];

}	
/****************************************/
- (void)readMidiFile:sender
{

    playingFile = YES;
    startWait = NO_WAIT;
    measuresOfPickup = 0;
    [self disableTracks];
    [self stopAll];
    [self openRequest];
}
/****************************************/
- (BOOL)appOpenMidiFile:(NSString *)path
{
	id infoNote;
    int scoreTempo = 0;
    playingFile = YES;
    startWait = NO_WAIT;
    measuresOfPickup = 0;
    [self disableTracks];
    [self stopAll];
    [self openMidiFile:path];  // should be a different routine
    infoNote = [score infoNote];
    if (infoNote) {
        scoreTempo = [infoNote parAsInt:MK_tempo];
        [infoNote setPar:MK_tempo toDouble:SECONDS];
    }
    [metroSpeedOutlet setIntValue:(int)SECONDS];
    [metroSlider setIntValue:(int)SECONDS];
    [pickupOutlet setIntValue:0];
    [MKConductor lockPerformance];
    [[MKConductor defaultConductor] setTempo:SECONDS];
    [MKConductor unlockPerformance];
    numBeats = DEFAULT_BEATS;
    beatSize = DEFAULT_SIZE;
    [self quantizeScore]; 
	[self setPlayTracks];
	return YES;
}	
/****************************************/
- (void)stopAll
{
    if ([controller midiProc] == PLAYBACK)
        [[controller player] stopScore];
    else if ([controller midiProc] == KEYBOARD)
        [[controller player] stopKeyboardPlayer];
    [controller setMidiProc:RECORDER];
    switch (recordMode) {
        case MIDI_OFF: break;
        case RECORD_MIDI: [self finishRecord]; break;
        case PLAY_MIDI: [self stopMidi]; break;
        case PLAY_SCORE:[self stopScore]; break;
        default: break;
    }
}
/****************************************/
- (void)setController:(Controller *)theController
{
	int value = 0;
	controller = theController;
	value = [[controller getPreferences] getMidiRecorderTuplets];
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
}
/****************************************/
- (NSWindow *)window
{
    return window;
}
/****************************************/
/*** MAKE SURE WE ARE NOT PLAYING...****/

- (void)clearTrack:sender
{	
    NSInteger whichTrack = [sender selectedTag];
    NSMutableArray *parts;
    [self stopAll];
    parts = [quantizeScore parts];
    if ([[parts objectAtIndex:whichTrack+1] noteCount]) {
#ifdef MK_VERSION_5_5_1
        [[parts objectAtIndex:whichTrack+1] removeAllNotes];
#else
        [[parts objectAtIndex:whichTrack+1] removeAllObjects];
#endif
   }
   // ALTERED FEB 18 /02
    [parts release];
   // ALTERED FEB 18 /02
    parts = [score parts];
    if ([[parts objectAtIndex:whichTrack+1] noteCount]) {
#ifdef MK_VERSION_5_5_1
        [[parts objectAtIndex:whichTrack+1] removeAllNotes];
#else
        [[parts objectAtIndex:whichTrack+1] removeAllObjects];
#endif
    }
   // ALTERED FEB 18 /02
    [parts release];
   // ALTERED FEB 18 /02
    playTracks[whichTrack] = NO;
    [[playOutlet cellAtRow:0 column:whichTrack] setState:0];
    if (whichTrack < 16) {	// NOT THE CLICK TRACK
        [[allTracksOutlet cellAtRow:0 column:whichTrack] setEnabled:NO];
        [[allTracksOutlet cellAtRow:1 column:whichTrack] setEnabled:NO];
        [[allTracksOutlet cellAtRow:2 column:whichTrack] setEnabled:NO];
        [[trackButtonList objectAtIndex:whichTrack] setEnabled:NO];
    }
}
/****************************************/
- (void)setRecordTrack:sender
{		
    selectedTrack = (int)[(NSButton *)sender selectedTag] + 1;
}
/****************************************/
- (void)checkPlayTracks
{
    int i;
    for (i = 0; i < TRACKS + 1; i++) {
        playTracks[i] = [(NSButton *)[playOutlet cellAtRow:0 column:i] state];
    }
}
/****************************************/
- (void)setPlayTracks
{
    int i;
    NSMutableArray *parts = [score parts];
    for (i = 0; i < TRACKS + 1 && i < [parts count] - 1; i++) {
        if ([[parts objectAtIndex:i+1] noteCount]){
            playTracks[i] = YES;
            [[playOutlet cellAtRow:0 column:i] setState:YES];
        }
        else {
            playTracks[i] = NO;
            [[playOutlet cellAtRow:0 column:i] setState:NO];
        }
    }
    // ALTERED FEB 18  /02
    [parts release];
    // ALTERED FEB 18  /02

}
/****************************************/
- (void)clearPlayTrack
{
    int i;
    for (i = 0; i < TRACKS+1; i++) {
        playTracks[i] = NO;
        [[playOutlet cellAtRow:0 column:i] setState:NO];
    }
}
/****************************************/
- (void)sendNotesOff
{
	switch ([playbackOutlet selectedTag]) {
		case PLAYBACK_MIDI:	if (midiOut) [midiOut allNotesOff]; break;
		case PLAYBACK_DLS: [dlsFilter sendAllNotesOff]; break;
		case PLAYBACK_AU: [dlsFilter sendAllNotesOff]; break;
	}
}
/****************************************/
- (MKMidi *)midi
{
    return midiIn;
}
/****************************************/
- (MKMidi *)midiOut
{
    return midiOut;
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
- (id)hotButton22
{
    return hotButton22;
}
/****************************************/
- (id)hotButton23
{
    return hotButton23;
}
/****************************************/
- (id)hotButton24
{
    return hotButton24;
}
/****************************************/
- (void)doHotButton:sender
{
    [controller doHotButton:sender];
}
/****************************************/
- (void)trashScore:(MKScore *)badScore
{
    while ([badScore retainCount] > 1) [badScore release];
    [badScore release];
}
/****************************************/
- (BOOL)useGraphicalNotes
{
	return [midiRecorderNoteType selectedTag];
}
/****************************************/
- (void)cleanUp
{
    [trackButtonList removeAllObjects];
    [trackButtonList release];
    if (scorePerf) [scorePerf release];
    if (scoreRecorder) [scoreRecorder release];
    if (score) [self trashScore:score];
    if (quantizeScore) [self trashScore:quantizeScore];
    trackList = nil;
    trackButtonList = nil;
    score = nil;
    quantizeScore = nil;
    scorePerf = nil;
    scoreRecorder = nil;
}
/****************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC MidiRecorder\n");
#endif
	[dlsFilter release];
    [super dealloc];
    return;
}
/****************************************/

@end
