/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/

#import <Cocoa/Cocoa.h>
#import <AudioToolbox/ExtendedAudioFile.h>
#import <AudioUnit/AudioUnit.h>
#import <AudioToolbox/AudioToolbox.h>

enum {STATUS_INIT, STATUS_CUED, STATUS_PLAYING, STATUS_PAUSED, STATUS_FINISHED};

/*********************************************************************/
@interface FilePlayer : NSObject 
{
	AudioFileID audioFile;
	UInt32 mixerBus;
	AUNode fileNode;
	AudioUnit fileUnit;
	NSString *soundFilePath;
	float duration;
	int channels;
	int numLoops;
	
	AudioStreamBasicDescription fileFormat;
	Float64	fileStartTime;
	UInt64 nPackets;
	
	id delegate;
	int status;
}
/*********************************************************************/
- (id)init;
- (void)createAudioUnitInGraph:(AUGraph)theGraph onBus:(UInt32)whichBus;
- (BOOL)openFile;
- (BOOL)loadAudioFileFromPath:(NSString *)path;
- (OSStatus)getAudioFileFormat;
- (NSString *)soundFilePath;
- (void)setNumLoops:(int)nLoops;
- (void)prepare;
- (void)startPlaying;
- (void)stop;
- (void)pause;
- (void)resume;
- (void)restartFile;
- (float)duration;
- (int)channels;
- (void)setVolume:(float)volume;
- (float)volume;
- (void)setDelegate:(id)del;
- (int)status;
/*********************************************************************/

@end
