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



#import "FilePlayer.h"
#import "Player.h"
#import "DLSController.h"
#import "Controller.h"
/*********************************************************************/
//#define DEBUG_NA 1

@implementation FilePlayer

/*********************************************************************/
/*********************************************************************/
/*********************************************************************/
#define DLSCONTROLLER [CONTROLLER dlsController]
#define HALF_SECOND 24000
/*********************************************************************/
- (id)init
{
	numLoops = 0;
	channels = 0;
	duration = 0.0;
	fileStartTime = 0.0;
	mixerBus = 0;
	status = STATUS_INIT;
	return self;
}
/************************************************/
- (void) dealloc
{
#ifdef DEBUG_NA
	NSLog(@"dealloc FilePlayer");
#endif
	if (status == STATUS_PLAYING) {
//		NSLog(@"we are deallocating and it is still playing... this is a problem");
		[self stop];
	}
	if (audioFile) AudioFileClose(audioFile);
	delegate = NULL;
	return;
}
/************************************************/
- (BOOL)openFile
{
    NSArray *fileTypes = [NSArray arrayWithObjects: @"AIFF", @"aif", @"aiff", @"aifc", @"wav", @"WAV" ,@"mp3", @"m4a", nil];
    NSOpenPanel *oPanel = [NSOpenPanel openPanel];
    [oPanel setAllowsMultipleSelection:NO];
    [oPanel setAllowedFileTypes:fileTypes];
    [oPanel setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
    NSInteger result = [oPanel runModal];
    if (result == NSModalResponseOK) {
		[self loadAudioFileFromPath:[[[oPanel URLs] objectAtIndex:0] path]];
		return YES;
	}
	return NO;
}
/************************************************/
- (BOOL)loadAudioFileFromPath:(NSString *)path
{
	OSStatus err;
	soundFilePath = [NSString stringWithString:path];
    err = AudioFileOpenURL ((__bridge CFURLRef)[NSURL fileURLWithPath:soundFilePath], kAudioFileReadWritePermission, 0, &audioFile);

	if (err != noErr) return NO;
	err = [self getAudioFileFormat];
	if (err != noErr) return NO;
	return YES;
}
/************************************************/
- (OSStatus)getAudioFileFormat
{
	UInt32 propsize = sizeof(AudioStreamBasicDescription);
	UInt32 propsize2 = sizeof(nPackets);
	OSStatus err = AudioFileGetProperty(audioFile, kAudioFilePropertyDataFormat, &propsize, &fileFormat);	
	err = AudioFileGetProperty(audioFile, kAudioFilePropertyAudioDataPacketCount, &propsize2, &nPackets);
	duration = 	(float)(nPackets * fileFormat.mFramesPerPacket) / fileFormat.mSampleRate;	
	channels = fileFormat.mChannelsPerFrame;	
#ifdef DEBUG_NA
	NSLog(@"duration  %f", duration);
#endif
	return err;
}
/*********************************************************************/
- (void)startPlaying
{
	OSStatus err;
#ifdef DEBUG_NA
	NSLog(@"startPlaying");
#endif
	status = STATUS_PLAYING;
	AudioTimeStamp startTime;
	memset (&startTime, 0, sizeof(startTime));
	startTime.mFlags = kAudioTimeStampSampleTimeValid;
	startTime.mSampleTime = -1;
	err = AudioUnitSetProperty(fileUnit, kAudioUnitProperty_ScheduleStartTimeStamp, 
							   kAudioUnitScope_Global, 0, &startTime, sizeof(startTime));
}	
/************************************************/

- (void)stop
{
#ifdef DEBUG_NA
	NSLog(@"stop");
#endif
	if (status == STATUS_PLAYING || status == STATUS_PAUSED) {
		[DLSCONTROLLER disconnectNode:fileNode onMixerChannel:mixerBus];
		mixerBus = 0;
		status = STATUS_FINISHED;
		if (delegate && [delegate respondsToSelector:@selector(filePlayer:didFinishPlaying:)]) {
			[delegate filePlayer:self didFinishPlaying:YES];
		}
	}
}
/************************************************/
- (void)pause
{
	AudioTimeStamp currentTimeStamp;
	UInt32 size = sizeof(AudioTimeStamp);
#ifdef DEBUG_NA
	NSLog(@"pause");
#endif
	if (status == STATUS_PLAYING) {		
		status = STATUS_PAUSED;
		AudioUnitGetProperty (fileUnit, kAudioUnitProperty_CurrentPlayTime, kAudioUnitScope_Global, 0, &currentTimeStamp, &size);
		AudioUnitReset(fileUnit, kAudioUnitScope_Global, 0);
		fileStartTime += currentTimeStamp.mSampleTime;
	}
}
/************************************************/
- (void)resume
{
#ifdef DEBUG_NA
	NSLog(@"resume");
#endif
	if (status == STATUS_PAUSED) {
		status = STATUS_PLAYING;
		[self restartFile];
	}
}
/************************************************/
void myCallBackFunction(void *userData, ScheduledAudioFileRegion *fileRegion, OSStatus result)
{
    FilePlayer *this = (__bridge FilePlayer *)userData;
#ifdef DEBUG_NA
	NSLog(@"callback %d", this->status);
#endif
	if (this->status != STATUS_PAUSED && this->status != STATUS_PLAYING) {
		[this stop];
	}
}
/************************************************/
- (void)restartFile
{
	OSStatus err;
	ScheduledAudioFileRegion rgn;
	memset (&rgn.mTimeStamp, 0, sizeof(rgn.mTimeStamp));
	rgn.mTimeStamp.mFlags = kAudioTimeStampSampleTimeValid;	
	rgn.mTimeStamp.mSampleTime = 0;
	rgn.mCompletionProc = myCallBackFunction;
    rgn.mCompletionProcUserData = (__bridge void *)(self);
	rgn.mAudioFile = audioFile;
	rgn.mLoopCount = numLoops;
	rgn.mStartFrame = fileStartTime;
	rgn.mFramesToPlay = (UInt32)((nPackets * fileFormat.mFramesPerPacket) + HALF_SECOND) - fileStartTime;
	err = AudioUnitSetProperty(fileUnit, kAudioUnitProperty_ScheduledFileRegion, 
							   kAudioUnitScope_Global, 0,&rgn, sizeof(rgn));
	UInt32 defaultVal = 0;
	err = AudioUnitSetProperty(fileUnit, kAudioUnitProperty_ScheduledFilePrime, 
							   kAudioUnitScope_Global, 0, &defaultVal, sizeof(defaultVal));
	AudioTimeStamp startTime;
	memset (&startTime, 0, sizeof(startTime));
	startTime.mFlags = kAudioTimeStampSampleTimeValid;
	startTime.mSampleTime = -1;
	err = AudioUnitSetProperty(fileUnit, kAudioUnitProperty_ScheduleStartTimeStamp, 
							   kAudioUnitScope_Global, 0, &startTime, sizeof(startTime));
}	
/*********************************************************************/
- (void)createAudioUnitInGraph:(AUGraph)theGraph onBus:(UInt32)whichBus
{
	AudioComponentDescription cd;
	OSStatus err;
	cd.componentType = kAudioUnitType_Generator;
	cd.componentSubType = kAudioUnitSubType_AudioFilePlayer;
	cd.componentManufacturer = kAudioUnitManufacturer_Apple;
	cd.componentFlags = 0;
	cd.componentFlagsMask = 0;
#if MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_5
	err = AUGraphAddNode(theGraph, &cd, &fileNode);
	err = AUGraphNodeInfo(theGraph, fileNode, NULL, &fileUnit);	
#else
	err = AUGraphNewNode (theGraph, &cd, 0, NULL, &fileNode);	
	err = AUGraphGetNodeInfo(theGraph, fileNode, NULL, NULL, NULL, &fileUnit);	
#endif
	mixerBus = whichBus;
	fileStartTime = 0.0;
	[DLSCONTROLLER connectSubGraph:fileNode :mixerBus];
}
/*********************************************************************/
- (void)prepare
{	
	OSStatus err = AudioUnitSetProperty(fileUnit,kAudioUnitProperty_StreamFormat,
							   kAudioUnitScope_Output, 0, &fileFormat, sizeof(AudioStreamBasicDescription));	
	err = AudioUnitSetProperty(fileUnit,kAudioUnitProperty_ScheduledFileIDs, 
							   kAudioUnitScope_Global, 0, &audioFile, sizeof(audioFile));	
	ScheduledAudioFileRegion rgn;
#ifdef DEBUG_NA
	NSLog(@"prepare");
#endif
	memset (&rgn.mTimeStamp, 0, sizeof(rgn.mTimeStamp));
	rgn.mTimeStamp.mFlags = kAudioTimeStampSampleTimeValid;
	rgn.mTimeStamp.mSampleTime = 0;
	rgn.mCompletionProc = myCallBackFunction;
    rgn.mCompletionProcUserData = (__bridge void *)(self);
	rgn.mAudioFile = audioFile;
	rgn.mLoopCount = numLoops;
	rgn.mStartFrame = 0;
	rgn.mFramesToPlay = (UInt32)((nPackets * fileFormat.mFramesPerPacket) + HALF_SECOND);
	err = AudioUnitSetProperty(fileUnit, kAudioUnitProperty_ScheduledFileRegion, 
							   kAudioUnitScope_Global, 0,&rgn, sizeof(rgn));
	UInt32 defaultVal = 0;
	err = AudioUnitSetProperty(fileUnit, kAudioUnitProperty_ScheduledFilePrime, 
							   kAudioUnitScope_Global, 0, &defaultVal, sizeof(defaultVal));
	status = STATUS_CUED;
}
/*********************************************************************/
- (void)setNumLoops:(int)nLoops { numLoops = nLoops; }
- (float)duration { return duration; }
- (int)channels { return channels; }
- (NSString *)soundFilePath { return soundFilePath; }
- (void)setDelegate:(id)del {  delegate = del; }
- (int)status {return status; }

/*********************************************************************/
- (void)setVolume:(float)volume
{ 
	[DLSCONTROLLER setVolume:(float)volume onMixerChannel:mixerBus];;
}
/*********************************************************************/
- (float)volume
{
	return [DLSCONTROLLER getVolumeOnMixerChannel:mixerBus];
}
/*********************************************************************/
@end
