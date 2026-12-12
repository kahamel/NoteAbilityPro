/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
//
// Acknowledgements:
//
// Contributions from Kurt Revis and
// Ben Haller -- threading bug fixes
// Steven Frank -- bug fixes
// Frank Vernon -- changes for QuickTime 4 AAC decoding (VBR)
//
/*********************************************************************/
/*********************************************************************/
#import <Cocoa/Cocoa.h>
#import <AudioUnit/AudioUnit.h>
#import <AudioToolbox/AUGraph.h>
#import <QuickTime/QuickTime.h>
#import <mach/mach.h>
/*********************************************************************/
/*********************************************************************/
@class VirtualRingBuffer;

@interface KHSoundFilePlayer : NSObject
{
/*  KAH REMOVED THIS CODE>>>>>
    NSString *fileName;
    Movie movie;
    Media media;
    TimeValue mediaDuration;	// in arbitrary 'units'
    TimeScale mediaTimeScale;	// units per second
    TimeValue currentMediaTime;	// in 'units'
    NSLock *mediaTimeLock;
    SoundConverter soundConverter;
    SoundConverterFillBufferDataUPP soundConverterBufferFillerUPP;
    ExtendedSoundComponentData converterSourceSoundComponentData;
    BOOL isSourceVBR;
    Handle converterSourceSampleDataHandle;

 	AUGraph mainGraph;
    AudioUnit outputAudioUnit;
	AUNode subGraphNode;
	UInt32 mixerChannel;
	
    VirtualRingBuffer *ringBuffer;
    int playbackStatus;
    semaphore_t semaphore;

    NSPort *signalFinishPort;
    NSPortMessage *signalFinishPortMessage;
    NSArray *signalFinishRunLoopModes;
    NSRunLoop *controllingRunLoop;

    struct {
        unsigned int shouldLoop:1;
        unsigned int currentMediaTimeWasChanged:1;
        unsigned int isStopping:1;
    } flags;
    BOOL hasEverPlayed;
    id nonretainedDelegate;
*/ 
}
- (id)initWithContentsOfFile:(NSString *)path andAU:(AUGraph)aGraph :(int)whichBus;
- (AUNode)subGraphNode;
- (UInt32)mixerChannel;

- (BOOL)play;
- (BOOL)pause;
- (BOOL)resume;
- (BOOL)stop;

- (BOOL)isPlaying;
- (BOOL)isPaused;
- (BOOL)isFinished;
- (BOOL)hasEverPlayed;
- (int)playbackStatus;
- (void)finishPlaying;
- (BOOL)cue;

- (id)delegate;
- (void)setDelegate:(id)aDelegate;

- (float)volume;
- (void)setVolume:(float)value;

- (BOOL)shouldLoop;
- (void)setShouldLoop:(BOOL)value;

- (float)duration;
- (float)playbackPosition;
- (void)setPlaybackPosition:(float)value;

@end


@interface NSObject (KHSoundFilePlayerDelegateMethods)

- (void)khSoundFilePlayer:(KHSoundFilePlayer *)player didFinishPlaying:(BOOL)aBool;
- (void)khSoundFilePlayer:(KHSoundFilePlayer *)aPlayer didPlayAudioBuffer:(AudioBufferList *)buffer;

@end
