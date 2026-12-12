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

/*******************************/
#import "NWAll.h"
#import "DLSController.h"
#import "OutputCapturer.h"
#import "AudioSystem.h"
#import "NetConnector.h"
#import "FilePlayer.h"
#import "KHNote.h"
#import "KHPart.h"
#import "KHScore.h"
#import "KHConductor.h"

/*******************************/
@class Controller;
@class Chooser;
@class NetConnector;
@class ScoreView;
@class KHScore;
@class KHNote;
@class MIDIController;
@class Scheduler;

@interface Player:NSObject
{
	BOOL scorePlaying;
	BOOL isPaused;
//	QuicktimeFilter *quicktimeFilter;
//    MidiFilter *midiFilter;
//	MKMidi 	*midi;
//	MKScorePerformer *scorePerformer;
    KHScore   *score;
    KHConductor *defaultConductor;
    Scheduler *scheduler;
	NSTimer *pauseRef;
	NSTimer *linkRef;
	NetConnector *netConnector;
	NSMutableArray *argList;
	BOOL isRecording;
	OutputCapturer *captor;
	ScoreView *playScore;
	NSMutableArray *sfArray;
	NSMutableArray *sfVolumeArray;
	UInt32 channelCounter;
	NSMutableArray *tempoList;
	float scoreFollowingTempo;
	float minTrackingTime;
	float bpfTempo;
	float bpfMetroSpeed;
	BOOL shouldUpdateTempo;
	NSMutableArray *beatPosArray;
	int followArrayCounter;	
	BOOL linkedToStaff;
	int precision;
    int lastGNum;
    BOOL lockStop;
    MIDIController __strong *midiController;
    double thisBeatTime; // we use this to store the current beat time
    double playbackTempo; // use this to store the tempo changes during playback
    float jumpBeginTime;

}
@property (nonatomic, weak) DLSController *dlsController;
@property (nonatomic, weak) Controller *controller;
@property (nonatomic, weak) Chooser *chooser;

/*******************************/
- (id)init;
- (void)setController:(Controller *)theController;
- (void)setupVoice:(int)vNumber :(ScoreView *)score;
- (void)addANote:note :(int)key :(float)duration :(int)vel at:(float)time inVoice:(int)vNumber;
- (float)adjustQuarterTone:(double)freq :(int)acc;
- (void)startKeyboardPlayer;
- (void)stopKeyboardPlayer;
- (void)setChooser:(Chooser *)theChooser;
- (void)clearPerformer;
- (void)startScore:(float)tempo :(float)beatDelay :(ScoreView *)theScore;
- (void)stopScore;
- (void)stopPlayBack;
- (void)initializeScore:(float)tempo :(NSString *)title;
- (void)sortScore;
- (BOOL)scorePlaying;
- (BOOL)pausePlayback;
- (void)addMaxText:(char *)mText inVoice:(int)vNumber at:(float)time;
- (void)addMaxExtendedNote:(id)note inVoice:(int)vNumber at:(float)time;
- (void)addMax:(id)message inVoice:(int)vNumber at:(float)time;
- (void)addMaxBPF:(NSString *)message inVoice:(int)vNumber at:(float)time;
- (void)addControlBPF:(float)value inVoice:(int)vNumber at:(float)time :(int)type :(int)cNum;
- (void)playSingleNote:(int)keyNum for:(float)dur inScore:(ScoreView *)theScore;
- (void)sendNotesOff;
- (void)sendPatchChange:(int)patchNum inVoice:(int)vNum at:(float)time;
- (void)sendBankChange:(int)patchNum inVoice:(int)vNum at:(float)time;
- (void)sendPedalChange:(int)vel inVoice:(int)vNum at:(float)time;
- (void)sendPanningLocationFloat:(float)precise inVoice:(int)vNum atTime:(float)time;
- (void)sendModValue:(int)mod inVoice:(int)vNum atTime:(float)time;
- (void)sendBendValue:(int)mod inVoice:(int)vNum atTime:(float)time;
- (void)sendControllerValue:(int)mod :(int)whichControl inVoice:(int)vNum atTime:(float)time;
//- (MidiFilter *)midiFilter;
- (void)addScrollTo:(int)pNum at:(float)time;
- (void)addTempoChange:(float)newTempo at:(float)time;
- (void)changeScoreTempo:(float)newTempo;
- (void)addLastMessageAt:(float)endTime;
- (void)afterPerformance;
- (void)flashPause:(id)timer;
- (void)startPauseFlash;
- (void)stopPauseFlash;
- (void)addFlash:(int)mNum at:(float)time;
- (void)addFlashBeat:(int)mNum :(int)bNum at:(float)time;
#ifdef NA_VERSION_3
- (void)addFlash:(int)mNum :(int)numBeats :(float)bMult at:(float)time;
- (void)addFlashBeat:(int)mNum :(int)bNum :(float)bMult at:(float)time;
#endif
- (void)addFlashSubBeat:(int)mNum :(int)bNum :(float)bMult at:(float)time inScore:(ScoreView *)theScore;
- (void)doFlash:(int)mNum;
- (float)deltaTime;
- (void)setMidiPortWith:(int)index;
- (void)changeMidiOutPort:(int)index :(int)bank;
- (void)readMidiOutPreferences;
- (KHScore *)getScore;
- (void)clearActiveMidi;

- (void)sendMidiPatch:(int)pNum to:(int)bank :(int)chan;
- (void)sendPanningLocation:(int)location inVoice:(int)vNum atTime:(float)time;
- (void)playPercussionAt:(int)pitch :(int)bank :(int)onChannel onDevice:(int)dev;
- (void)reloadAllPorts;
- (void)sendVolumeSetting:(int)volume inVoice:(int)vNum atTime:(float)time;
- (void)addTimeSig:(float)startTime :(int)mNum :(id)mInfo;
- (void)processMessage:(NSString *)message :(NSMutableArray *)numbers;
- (BOOL)isPaused;
- (void)setDLSController:(DLSController *)theC;
- (void)addCounter:(int)mNum :(int)bNum :(float)bMult at:(float)time;
- (void)startNetworkConnections:(ScoreView *)theScore;
- (void)closeNetworkConnections;
- (void)sendNetMessage:(id)aNote fromScore:(ScoreView *)theScore;
- (void)addNetMessage:(NSString *)message inVoice:(int)vNumber at:(float)time;
- (void)addSoundFile:(NSString *)path volume:(float)vol at:(float)time in:(int)vNumber;
- (void)playSoundfile:(int)sfNumber;
- (void)releaseSoundfilePlayers;
- (void)pauseSoundfiles;
- (void)resumeSoundfiles;
- (void)forceSoundfileStop;
- (void)decodeMaxFromNetwork:(char *)message;
- (NetConnector *)netConnector;
- (void)resetTempo:(NSTimer *)timer;
- (void)resetTempoExtreme:(NSTimer *)timer;
- (void)restoreTempo;
- (void)setTrackingMode:(int)newMode;
- (void)setLatency:(int)newLatency;
- (void)adjustMinTrackingTime:(float)newTime;
- (void)modMinTrackingTime:(float)newTime;
- (void)doAnteScofoSync:(int)event :(float)tempoValue :(float)bSec;
- (void)decodeMaxFrom:(id)aNote;
- (void)changeScoreTempoRemote:(NSNumber *)newTempo;
- (void)addPauseHooks:(int)mNum :(int)bNum :(float)bMult at:(float)time;
- (void)addPlaybackMetro:(int)mNum :(int)numBeats :(int)typeBeats :(float)bMult at:(float)startTime inVoice:(int)voiceNum;
- (void)addAMetroNote:(int)key :(float)duration :(int)vel at:(float)time inVoice:(int)vNumber;
- (void)setIsRecording:(BOOL)yesOrNo;
- (BOOL)isRecording;
- (void)startRecordingWithPath:(NSString *)path andType:(int)fileType;
- (void)stopRecording;
- (void)resetChannelCounter;

- (void)filePlayer:(FilePlayer *)thePlayer didFinishPlaying:(BOOL)yesOrNo;
- (void)doBPFSync:(float)bSec;
- (void)setPlaybackStart:(float)startTime inVoice:(int)vNumber;
- (void)rampTempoFrom:(float)start to:(float)end inTime:(float)dur;
- (void)setTempo:(NSTimer *)timer;
- (void)simpleResetTempo:(NSTimer *)timer;
- (void)followTempo:(float)newTempo;
- (void)sendMessagesNow:(NSMutableArray *)eList :(NSString *)chars fromScore:(ScoreView *)theScore;
- (void)setEventJumps:(int)newJumps;
- (void)setEventErrors:(int)newErrors;
- (void)sendNewTempoChange:(float)startTime :(float)tempo inVoice:(int)vNumber;
- (void)resetFollower;
- (void)sendKeySwitch:(int)patchNum inVoice:(int)vNum at:(float)time;
//- (void)sendPedalOff:(MKMidi *)mDevice;
- (void)wait:(double)seconds;
- (void)forceAllNotesOff;
- (void)addTempoNoteChange:(int)noteType at:(float)time;
- (void)sendImmediateMessage:(NSString *)mess :(ScoreView *)theScore;
- (void)linkStaff:(int)whichStaff :(int)toStaff;
- (void)stopLink;
- (void)startLinkTimer;
- (void)stopLinkTimer;
- (void)checkFollow:(NSTimer *)timer;
- (void)calcActiveMidiOuts;


- (void)playScreenNote:(id)noteImage inScore:(ScoreView *)theScore;
- (void)lastNoteOffInScore:(ScoreView *)theScore;
- (void)addANote:note :(int)key :(float)duration :(int)vel at:(float)time inVoice:(int)vNumber inScore:(ScoreView *)theScore;
- (void)changeNote:(id)noteImage inScore:(ScoreView *)theScore;

//- (void)sendConTimbreOnMessage:(MKNote *)aNote fromScore:(ScoreView *)score;
//- (void)sendConTimbreOffMessage:(MKNote *)aNote fromScore:(ScoreView *)score;
//- (void)sendConTimbreDynamic:(MKNote *)aNote fromScore:(ScoreView *)theScore;
//- (void)turnConTimbreOff:(int)noteID :(int)chan fromScore:(ScoreView *)theScore;
//- (void)setConTimbreProgramChange:(MKNote *)aNote fromScore:(ScoreView *)theScore;
- (void)stopPlay;

- (void)playScreenNote:(int)keyNum;
- (void)lastNoteOff;
/**************************/
- (void)addOrnament:(NWNote *)note :(int)trans :(float)duration :(int)vel at:(float)time inVoice:(int)vNumber inScore:(ScoreView *)theScore tempo:(float)tempo;
- (void)playNote:(int)pitch :(int)rawChannel :(int)vel :(int)gNum :(float)time for:(float)duration in:(KHPart *)aPart;
- (void)addDynamic:(float)dyn :(int)whichStaff at:(float)time inVoice:(int)vNum inScore:(ScoreView *)theScore;
- (void)addMetroFlash :(int)mNum :(MeasureInfo *)mInfo atTime:(float)startTime;
- (void)addChordOrnament:(NWNote *)note :(int)trans :(float)duration at:(float)time inVoice:(int)vNumber inScore:(ScoreView *)theScore;
- (void)sendGlissando:(int)startPitch :(int)endPitch :(float)duration inVoice:(int)vNum atTime:(float)time inScore:(ScoreView *)theScore;
- (void)doPauseHook:(KHNote *)aNote;

- (void)realizeNote:(KHNote *)aNote;
- (void)passNotes:(NSMutableArray *)array;
- (MIDIController *)midiController;
- (void)playNoteOn:(NSNumber *)key;
- (void)playNoteOff:(NSNumber *)key;

- (void)midiPlayScreenNote:(int)keyNum :(int)vel :(int)channel :(int)bank;
- (void)midiPlayScreenNoteOff:(int)keyNum :(int)channel :(int)bank;
- (void)midiLastNoteOff:(int)channel :(int)bank;
- (void)midiMessage3:(int)status :(int)data1 :(int)data2 :(int)channel :(int)bank;
- (void)midiMessage2:(int)status :(int)data1  :(int)channel :(int)bank;
- (void)newPlayNoteOn:(NSArray *)data;
- (KHConductor *)defaultConductor;
- (double)timeInBeats;
- (void)setJumpTime:(float)jt;
@end

/*********************************************************************/
/*********************************************************************/
/*********************************************************************/

