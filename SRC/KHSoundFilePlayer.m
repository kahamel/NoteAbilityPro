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
#import "KHSoundFilePlayer.h"
#import "Controller.h"
#import "DLSController.h"
#import <Cocoa/Cocoa.h>
#import <AudioToolbox/DefaultAudioOutput.h>
#import <CoreAudio/CoreAudio.h>
#import <unistd.h>
#import <mach/mach.h>
#import <mach/mach_error.h>
#import <mach/mach_time.h>
#import <AudioToolbox/AudioToolbox.h>
#import "VirtualRingBuffer.h"
/*********************************************************************/
/*********************************************************************/
#define DEBUG 0
#define RING_BUFFER_SIZE (128 * 1024)
#define RING_BUFFER_WRITE_CHUNK_SIZE (16 * 1024)
#define FILE_SAMPLE_BUFFER_SIZE (64 * 1024)
#define FEEDER_THREAD_IMPORTANCE 6
/*********************************************************************/
/*********************************************************************/
#define CONTROLLER [NSApp delegate]
#define DLSCONTROLLER [CONTROLLER dlsController]

@interface KHSoundFilePlayer (Private)

- (BOOL)openFileAsMovie;
- (BOOL)getMovieSoundFormat:(SoundComponentData *)outSoundFormat decompressionAtom:(AudioFormatAtomPtr *)outAtom isVBR: (BOOL*)outIsVBRPtr;
- (BOOL)startSoundConverter;
- (void)stopSoundConverter;
static Boolean fillSoundConverterBuffer(SoundComponentDataPtr *data, void *refCon);
- (Boolean)fillSoundConverterBuffer:(SoundComponentDataPtr *)data;
- (BOOL)setUpAudioOutput;
- (BOOL)getOutputSoundConverterFormat:(SoundComponentData *)outputSoundConverterFormat;
static UnsignedFixed ConvertFloat64ToUnsignedFixed(Float64 float64Value);
- (void)tearDownAudioOutput;
- (void)setThreadPolicy;
- (void)fillRingBufferInThread:(id)unused;
- (void)convertIntoRingBuffer;
static OSStatus renderCallback(void *inRefCon, AudioUnitRenderActionFlags inActionFlags, const AudioTimeStamp *inTimeStamp, UInt32 inBusNumber, UInt32 inNumberFrames, AudioBufferList *ioDataList);
- (void)renderWithFlags:(AudioUnitRenderActionFlags)flags timeStamp:(const AudioTimeStamp *)timeStamp bus:(UInt32)busNumber buffer:(AudioBufferList *)ioData;
- (BOOL)checkIfInControllingThreadWithSelector:(SEL)selector;
- (void)addSignalFinishPortToControllingRunLoop;
- (void)removeSignalFinishPortFromControllingRunLoop;
- (void)handlePortMessage:(NSPortMessage *)message;

@end

/*********************************************************************/
/*********************************************************************/
@implementation KHSoundFilePlayer
/*********************************************************************/
/*********************************************************************/
enum {
    statusStopped = 0,
    statusReadingFromFile,
    statusPaused,
    statusDoneReadingFromFile,
    statusDonePlaying,
	statusCued
};
/*********************************************************************/
static NSString *KHSoundFilePlayerStoppingRunLoopMode = @"KHSoundFilePlayerStoppingRunLoopMode";
/*********************************************************************/
/*********************************************************************/
+ (void)initialize
{
    static BOOL initialized = NO;
    [super initialize];    
    if (!initialized) {
        OSErr err;
        initialized = YES;
        err = EnterMovies();
        if (err != noErr)
            NSLog(@"+[KHSoundFilePlayer initialize]: EnterMovies() failed with error code %hd", err);
    }
}
/*********************************************************************/
/*********************************************************************/
- (AUNode)subGraphNode { return subGraphNode; }
/*********************************************************************/
- (UInt32)mixerChannel { return mixerChannel; }
/*********************************************************************/
- (id)initWithContentsOfFile:(NSString *)path andAU:(AUGraph)aGraph :(int)whichBus  
{
	kern_return_t err;
    NSURL *url;
	mainGraph = aGraph;
	mixerChannel = whichBus;
    url = [NSURL fileURLWithPath:path];
    if (url) {
		if (![super init]) return nil;
		flags.shouldLoop = NO;
		flags.isStopping = NO;
		hasEverPlayed = NO;
		url = [url standardizedURL];
		if (![url isFileURL]) goto errorReturn;
		fileName = [[url path] copy];
		mediaTimeLock = [[NSLock alloc] init];
		soundConverterBufferFillerUPP = NewSoundConverterFillBufferDataUPP(fillSoundConverterBuffer);
		converterSourceSampleDataHandle = NewHandle(FILE_SAMPLE_BUFFER_SIZE);
		if (![self openFileAsMovie]) goto errorReturn;
		ringBuffer = [(VirtualRingBuffer *)[VirtualRingBuffer alloc] initWithLength:RING_BUFFER_SIZE];
		if (!ringBuffer) goto errorReturn;
		err = semaphore_create(mach_task_self(), &semaphore, SYNC_POLICY_FIFO, 0);
		if (err)  goto errorReturn;
		signalFinishPort = [[NSPort alloc] init];
		[signalFinishPort setDelegate:self];
		signalFinishPortMessage = [[NSPortMessage alloc] initWithSendPort:signalFinishPort receivePort:nil components:nil];
		signalFinishRunLoopModes = [[NSArray alloc] initWithObjects:NSDefaultRunLoopMode, NSEventTrackingRunLoopMode, KHSoundFilePlayerStoppingRunLoopMode, nil];    
		playbackStatus = statusStopped;
		if (whichBus >= 2) {
			if (![self setUpAudioOutput]) goto errorReturn;
		}
		return self;
	}
    else {
        [self release];
        return nil;
    }
errorReturn:
	[self release];
	return nil;		
}
/*********************************************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"KHPLAYER dealloc\n");
#endif
    if (mainGraph)
        [self tearDownAudioOutput];
    [fileName release];
    [ringBuffer release];
    if (movie) {
		DisposeMovie(movie);
	}
    if (converterSourceSampleDataHandle)
        DisposeHandle(converterSourceSampleDataHandle);
    if (semaphore)
        semaphore_destroy(mach_task_self(), semaphore);
    [signalFinishPort invalidate];
    [signalFinishPort release];
    [signalFinishPortMessage release];
    [signalFinishRunLoopModes release];
    [mediaTimeLock release];
    [super dealloc];
}
/*********************************************************************/
/*********************************************************************/
- (BOOL)cue
{
//	NSLog(@"cue\n");
    if ([self isPlaying]) return NO;
    if (!fileName) return NO;
    if (![self startSoundConverter]) return NO;
	playbackStatus = statusCued;
    [ringBuffer empty];
	return YES;
}	
/*********************************************************************/
- (BOOL)play;
{
//	NSLog(@"play\n");
    if ([self isPlaying]) return NO;
    if (!fileName) return NO;
    controllingRunLoop = [NSRunLoop currentRunLoop];
 	hasEverPlayed = YES;
    playbackStatus = statusReadingFromFile;
	[self addSignalFinishPortToControllingRunLoop];
	[NSThread detachNewThreadSelector:@selector(fillRingBufferInThread:) toTarget:self withObject:nil];
	return YES;
}
/*********************************************************************/
- (BOOL)pause;
{
//	NSLog(@"pause\n");
    if (![self checkIfInControllingThreadWithSelector:_cmd]) return NO;
    if (playbackStatus != statusReadingFromFile) return NO;
    playbackStatus = statusPaused;
    return YES;
}
/*********************************************************************/
- (BOOL)resume;
{
//	NSLog(@"resume\n");
    if (![self checkIfInControllingThreadWithSelector:_cmd]) return NO;
    if (playbackStatus != statusPaused) return NO;
    playbackStatus = statusReadingFromFile;
	return YES;
}
/*********************************************************************/
- (int)playbackStatus
{
	return playbackStatus;
}
/*********************************************************************/
- (BOOL)hasEverPlayed
{
	return hasEverPlayed;
}
/*********************************************************************/
- (BOOL)stop;
{
//	NSLog(@"stop\n");
    if (![self checkIfInControllingThreadWithSelector:_cmd]) return NO;
    if (![self isPlaying]) return NO;
    playbackStatus = statusDoneReadingFromFile;
    flags.isStopping = YES;
    if ([self isPlaying])
        [[NSRunLoop currentRunLoop] runMode:KHSoundFilePlayerStoppingRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:5.0]];
    flags.isStopping = NO;
    return (![self isPlaying]);
}
/*********************************************************************/
- (BOOL)isFinished
{
	return (playbackStatus == statusDonePlaying);
}
/*********************************************************************/
- (BOOL)isPlaying
{
    return (playbackStatus != statusStopped && playbackStatus != statusCued);
}
/*********************************************************************/
- (BOOL)isPaused
{
    return (playbackStatus == statusPaused);
}
/*********************************************************************/
- (id)delegate
{
    return nonretainedDelegate;
}
/*********************************************************************/
- (void)setDelegate:(id)aDelegate
{
    nonretainedDelegate = aDelegate;
}
/*********************************************************************/
// VOLUME NOW NEEDS TO BE SET IN THE DLSCONTROLLER - USE THE mixerChannel to do this...
/*********************************************************************/
- (float)volume;
{
 	return [DLSCONTROLLER getVolumeOnMixerChannel:mixerChannel];
//    AudioUnitGetParameter(outputAudioUnit, kHALOutputParam_Volume, kAudioUnitScope_Output, 0, &volume);
//   return volume;
}
/*********************************************************************/
- (void)setVolume:(float)value;
{
	[DLSCONTROLLER setVolume:value onMixerChannel:mixerChannel];
//    AudioUnitSetParameter(outputAudioUnit, kHALOutputParam_Volume, kAudioUnitScope_Output, 0, value, 0);
}
/*********************************************************************/
- (BOOL)shouldLoop;
{
    return flags.shouldLoop;
}
/*********************************************************************/
- (void)setShouldLoop:(BOOL)value;
{
    flags.shouldLoop = value;
}
/*********************************************************************/
- (float)duration;
{
	if (media) {
	    mediaDuration = GetMediaDuration(media);
		mediaTimeScale = GetMediaTimeScale(media);
	}
     if (mediaTimeScale == 0)
        return 0.0f;
    else
        return (double)mediaDuration / (double)mediaTimeScale;
}
/*********************************************************************/
- (float)playbackPosition;
{
    if (mediaTimeScale == 0)
        return 0.0f;
    else
        return (double)currentMediaTime / (double)mediaTimeScale;
}
/*********************************************************************/
- (void)setPlaybackPosition:(float)value
{
    TimeValue newTime;
    [mediaTimeLock lock];
    newTime = (TimeValue)floor(value * (double)mediaTimeScale);
    if (newTime < 0)
        newTime = 0;
    else if (newTime > mediaDuration)
        newTime = mediaDuration;
    currentMediaTime = newTime;
    flags.currentMediaTimeWasChanged = YES;
    [mediaTimeLock unlock];
}
/*********************************************************************/
- (void)finishPlaying
{
    id capturedDelegate;
	[self stopSoundConverter];	
    playbackStatus = statusStopped;
    capturedDelegate = nonretainedDelegate;
	if ([capturedDelegate respondsToSelector:@selector(khSoundFilePlayer:didFinishPlaying:)]) {	
//		NSLog(@"send the delegate message with %d", (currentMediaTime == mediaDuration));
		[capturedDelegate khSoundFilePlayer:self didFinishPlaying:(currentMediaTime == mediaDuration)];
	}
}
/*********************************************************************/
@end


@implementation KHSoundFilePlayer (Private)

//
// Reading file as a QuickTime movie
//


- (BOOL)openFileAsMovie;
{
    NSURL *fileURL;
    FSRef fsRef;
    FSSpec fsSpec;
    OSErr err;
    short fileRefNum;
    short resID = 0;
    Boolean wasChanged;
    Track track;

    // Convert our file name to an FSSpec
    fileURL = [NSURL fileURLWithPath:fileName];
    if (!CFURLGetFSRef((CFURLRef)fileURL, &fsRef))
        return NO;
    if (FSGetCatalogInfo(&fsRef, kFSCatInfoNone, NULL, NULL, &fsSpec, NULL) != noErr)
        return NO;

    // Open the movie file
    err = OpenMovieFile(&fsSpec, &fileRefNum, fsRdPerm);
    if (err != noErr)
        return NO;

    // Instantiate the movie and close the file
    err = NewMovieFromFile(&movie, fileRefNum, &resID, NULL, newMovieActive, &wasChanged);
    CloseMovieFile(fileRefNum);
    if (err != noErr)
        return NO;

    // Get the first sound track
    track = GetMovieIndTrackType(movie, 1, SoundMediaType, movieTrackMediaType);
    if (!track) 
        return NO;

    // Get the sound track's media
    media = GetTrackMedia(track);
    if (!media)
        return NO;
    
    return YES;
}

- (BOOL)getMovieSoundFormat:(SoundComponentData *)outSoundFormat decompressionAtom:(AudioFormatAtomPtr *)outAtom isVBR: (BOOL*)outIsVBRPtr
{
    OSErr err;
    SoundDescriptionV1Handle sourceSoundDescription;
    Handle extension;

    // Get the description of the sample data
    sourceSoundDescription = (SoundDescriptionV1Handle)NewHandle(0);
    GetMediaSampleDescription(media, 1, (SampleDescriptionHandle)sourceSoundDescription);
    err = GetMoviesError();
    if (err != noErr) {
        DisposeHandle((Handle)sourceSoundDescription);
        return NO;
    }

    // Get the "magic" decompression atom.
    // This extension to the SoundDescription information stores data specific to a given audio decompressor.
    // Some audio decompression algorithms require a set of out-of-stream values to configure the decompressor.
    extension = NewHandle(0);
    err = GetSoundDescriptionExtension((SoundDescriptionHandle)sourceSoundDescription, &extension, siDecompressionParams);
    if (noErr == err) {
        // Copy the atom
        Size size;

        size = GetHandleSize(extension);
        HLock(extension);
        *outAtom = malloc(size);
        memcpy(*outAtom, *extension, size);
        HUnlock(extension);
    } else {
        // If it doesn't have an atom, that's OK
        *outAtom = NULL;
    }

    // Remember the format of the audio in the movie
    // (converting from a SoundDescription to a SoundComponentData)
    outSoundFormat->flags = 0;
    outSoundFormat->format = (*sourceSoundDescription)->desc.dataFormat;
    outSoundFormat->numChannels = (*sourceSoundDescription)->desc.numChannels;
    outSoundFormat->sampleSize = (*sourceSoundDescription)->desc.sampleSize;
    outSoundFormat->sampleRate = (*sourceSoundDescription)->desc.sampleRate;
    outSoundFormat->sampleCount = 0;
    outSoundFormat->buffer = 0;
    outSoundFormat->reserved = 0;

    if (outIsVBRPtr)
        *outIsVBRPtr = ((*sourceSoundDescription)->desc.compressionID == variableCompression);

    DisposeHandle(extension);
    DisposeHandle((Handle)sourceSoundDescription);

    return YES;
}


//
// Using the SoundConverter to translate from file samples to the audio output's format
//

- (BOOL)startSoundConverter;
{
    OSErr err;
    SoundComponentData outputSoundConverterFormat;
    SoundComponentData sourceSoundConverterFormat;
    AudioFormatAtomPtr audioFormatAtom = NULL;
    BOOL isVBR;

    // Get the audio output's format, in a structure that the SoundConverter understands
    if (![self getOutputSoundConverterFormat:&outputSoundConverterFormat])
        goto errorReturn;

    // Get the format of the input file, along with any additional decompression parameters
    if (![self getMovieSoundFormat:&sourceSoundConverterFormat decompressionAtom:&audioFormatAtom isVBR: &isVBR])
        goto errorReturn;

    // Remember if this source is VBR or not
    isSourceVBR = isVBR;

    // Create the sound converter
    err = SoundConverterOpen(&sourceSoundConverterFormat, &outputSoundConverterFormat, &soundConverter);
    if (err != noErr || soundConverter == NULL)
        goto errorReturn;

    // Let the sound converter know that we can handle VBR formats.
    // (This doesn't seem to be strictly necessary but the QT 6 docs say to do it.)
    SoundConverterSetInfo(soundConverter, siClientAcceptsVBR, (void*)true);

    // If we have a decompression atom, give it to the SoundConverter
    if (audioFormatAtom) {
        err = SoundConverterSetInfo(soundConverter, siDecompressionParams, audioFormatAtom);

        // and get rid of it
        free(audioFormatAtom);
        audioFormatAtom = NULL;

        // Sometimes we get the error siUnknownInfoType. (I've seen this in AIFF files which contain a chunk of type 'wave'.)
        // However, we can still continue on and decode successfully.
        if (err != noErr && err != siUnknownInfoType)
            goto errorReturn;
    }        

    // Start reading the movie from the beginning, and remember how long it is
    mediaDuration = GetMediaDuration(media);
    mediaTimeScale = GetMediaTimeScale(media);
    currentMediaTime = 0;
    flags.currentMediaTimeWasChanged = NO;

    // Fill in converterSourceSoundComponentData so as little of it needs to change as possible later on
    converterSourceSoundComponentData.desc.flags = kExtendedSoundData;
    converterSourceSoundComponentData.desc.format = sourceSoundConverterFormat.format;
    converterSourceSoundComponentData.desc.numChannels = sourceSoundConverterFormat.numChannels;
    converterSourceSoundComponentData.desc.sampleSize = sourceSoundConverterFormat.sampleSize;
    converterSourceSoundComponentData.desc.sampleRate = sourceSoundConverterFormat.sampleRate;
    converterSourceSoundComponentData.desc.flags = kExtendedSoundData;
    converterSourceSoundComponentData.recordSize = sizeof(ExtendedSoundComponentData);
    converterSourceSoundComponentData.extendedFlags = kExtendedSoundSampleCountNotValid | kExtendedSoundBufferSizeValid;
    if (isSourceVBR)
        converterSourceSoundComponentData.extendedFlags |= kExtendedSoundCommonFrameSizeValid;
        
    // Finally, begin the conversion
    err = SoundConverterBeginConversion(soundConverter);
    if (err != noErr)
        goto errorReturn;

    return YES;

errorReturn:
    if (soundConverter) {
        SoundConverterClose(soundConverter);
        soundConverter = NULL;
    }

    if (audioFormatAtom)
        free(audioFormatAtom);
    
    return NO;
}

- (void)stopSoundConverter;
{
    if (soundConverter) SoundConverterClose(soundConverter);
    soundConverter = NULL;
}

Boolean fillSoundConverterBuffer(SoundComponentDataPtr *data, void *refCon)
{
    return [(KHSoundFilePlayer *)refCon fillSoundConverterBuffer:data];
}

- (Boolean)fillSoundConverterBuffer:(SoundComponentDataPtr *)data;
{
    long sourceBytesReturned;
    long numberOfSamples;
    TimeValue sourceReturnedTime, durationPerSample;
    OSErr err;
    Boolean success;

    if (currentMediaTime >= mediaDuration) {
        if (flags.shouldLoop)
            currentMediaTime = 0;
        else
            return false;
    }

    [mediaTimeLock lock];
    flags.currentMediaTimeWasChanged = NO;
    HUnlock(converterSourceSampleDataHandle);

    err = GetMediaSample(
                media,
                converterSourceSampleDataHandle,	// sample data is returned into this handle
                FILE_SAMPLE_BUFFER_SIZE,	// maximum number of bytes of sample data to be returned
                &sourceBytesReturned,	// the number of bytes of sample data returned
                currentMediaTime,		// starting time of the sample to be retrieved
                &sourceReturnedTime,	// indicates the actual time of the returned sample data
                &durationPerSample,		// duration of each sample in the media
                NULL,				// sample description corresponding to the returned sample data (NULL to ignore)
                NULL,				// index value to the sample description that corresponds to the returned sample data (NULL to ignore)
                0,					// maximum number of samples to be returned (0 to use a value that is appropriate for the media)
                &numberOfSamples,		// number of samples it actually returned
                NULL);				// flags that describe the sample (NULL to ignore)

    HLock(converterSourceSampleDataHandle);

    if (noErr == err && sourceBytesReturned > 0) {
        currentMediaTime = sourceReturnedTime + (durationPerSample * numberOfSamples);

        converterSourceSoundComponentData.bufferSize = sourceBytesReturned;
        converterSourceSoundComponentData.desc.buffer = (Byte *)*converterSourceSampleDataHandle;

        // For VBR audio we specified the kExtendedSoundCommonFrameSizeValid flag,
        // so we must fill in the commonFrameSize field appropriately.
        // GetMediaSample always returns all frames with the same size.
        if (isSourceVBR)
            converterSourceSoundComponentData.commonFrameSize = sourceBytesReturned / numberOfSamples;

        *data = (SoundComponentDataPtr)&converterSourceSoundComponentData;
        success = true;
    } else {
        success = false;
    }

    [mediaTimeLock unlock];

    return success;
}
/*********************************************************************/
/*********************************************************************/
- (BOOL)setUpAudioOutput
{
	AUGraph subGraph;  
	OSStatus err;
	AURenderCallbackStruct rcbs;	
	ComponentDescription desc;
	AUNode outputNode;
	AUGraphNewNodeSubGraph(mainGraph, &subGraphNode);
	AUGraphGetNodeInfoSubGraph(mainGraph, subGraphNode, &subGraph);
	desc.componentFlags = 0;        
	desc.componentFlagsMask = 0;   
	desc.componentType = kAudioUnitType_Output;
	desc.componentSubType = kAudioUnitSubType_GenericOutput; 
	desc.componentManufacturer = kAudioUnitManufacturer_Apple;
	AUGraphNewNode(subGraph, &desc, 0, NULL, &outputNode);
	err = AUGraphGetNodeInfo (subGraph, outputNode, NULL, NULL, NULL, &outputAudioUnit);
	[[[NSApp delegate] dlsController] connectSubGraph:subGraphNode :mixerChannel];
	rcbs.inputProc = renderCallback;
	rcbs.inputProcRefCon = self;
	err = AudioUnitSetProperty(outputAudioUnit, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &rcbs, sizeof(rcbs));
	AUGraphUpdate(mainGraph, NULL);
	if (err) return NO;	
	return YES;
}
/*********************************************************************/
- (BOOL)getOutputSoundConverterFormat:(SoundComponentData *)outputSoundConverterFormat
{
    OSErr err;
    AudioStreamBasicDescription outputCoreAudioFormat;
    UInt32 size;

    // Get the format that the AudioUnit expects us to give it
    size = sizeof(AudioStreamBasicDescription);
    err = AudioUnitGetProperty(outputAudioUnit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &outputCoreAudioFormat, &size);
    if (err)
        return NO;
	
    // If it wants float but little-endian, change it to big-endian.  We have to do this because the SoundConverter
    // can only output big-endian floats (sadly).  The output AU will do the swapping necessary to get the data to the hardware.
    // This is necessary to make things work correctly on Intel machines.
	
/* KAH REMOVED THIS -- MAY CREATE A FORMAT ISSUE... */

    if ((outputCoreAudioFormat.mFormatFlags & kLinearPCMFormatFlagIsFloat) && !(outputCoreAudioFormat.mFormatFlags & kLinearPCMFormatFlagIsBigEndian))
    {
        outputCoreAudioFormat.mFormatFlags |= kLinearPCMFormatFlagIsBigEndian;
        err = AudioUnitSetProperty(outputAudioUnit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &outputCoreAudioFormat, size);

        if (err)
            return NO;
    }
/* KAH REMOVED THIS -- MAY CREATE A FORMAT ISSUE... */


    // Translate the format to a SoundComponentData for the sound converter. Yuck.
    outputSoundConverterFormat->flags = 0;

    if (outputCoreAudioFormat.mFormatID != kAudioFormatLinearPCM)
        return NO;

    if (outputCoreAudioFormat.mFormatFlags & kLinearPCMFormatFlagIsFloat) {
        if (outputCoreAudioFormat.mBitsPerChannel == 32)
            outputSoundConverterFormat->format = kFloat32Format;
        else if (outputCoreAudioFormat.mBitsPerChannel == 64)
            outputSoundConverterFormat->format = kFloat64Format;
        else
            return NO;
    } else {
        BOOL isBigEndian = (outputCoreAudioFormat.mFormatFlags & kLinearPCMFormatFlagIsBigEndian);

        if (outputCoreAudioFormat.mBitsPerChannel == 16)
            outputSoundConverterFormat->format = (isBigEndian ? k16BitBigEndianFormat : k16BitLittleEndianFormat);
        else if (outputCoreAudioFormat.mBitsPerChannel == 32)
            outputSoundConverterFormat->format = (isBigEndian ? k32BitFormat : k32BitLittleEndianFormat);
        else
            return NO;
    }

    outputSoundConverterFormat->numChannels = outputCoreAudioFormat.mChannelsPerFrame;
    outputSoundConverterFormat->sampleSize = outputCoreAudioFormat.mBitsPerChannel;
    outputSoundConverterFormat->sampleRate = ConvertFloat64ToUnsignedFixed(outputCoreAudioFormat.mSampleRate);
    outputSoundConverterFormat->sampleCount = 0;
    outputSoundConverterFormat->buffer = NULL;
    outputSoundConverterFormat->reserved = 0;

    return YES;
}

UnsignedFixed ConvertFloat64ToUnsignedFixed(Float64 float64Value)
{
    UnsignedFixed fixedValue;

    // High 2 bytes is the integer part of the value
    // Low 2 bytes is the floating point part of the value
    fixedValue = ((UInt32)float64Value << 16) + ((UInt16)((float64Value - floor(float64Value)) * 65536.0));

    return fixedValue;
}
/***************************/
- (void)tearDownAudioOutput;
{
	OSStatus err;
	AURenderCallbackStruct rcbs;	
	if (subGraphNode) {
		rcbs.inputProc = NULL;
		rcbs.inputProcRefCon = NULL;
		err = AudioUnitSetProperty(outputAudioUnit, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &rcbs, sizeof(rcbs));	
		err = AudioOutputUnitStop(outputAudioUnit);
		[DLSCONTROLLER disconnectMixerChannel:mixerChannel];
		AUGraphRemoveNode(mainGraph,subGraphNode);
		AUGraphUpdate(mainGraph, NULL);
		outputAudioUnit = NULL;
		subGraphNode = 0;
		mainGraph = NULL;
	}
}
/***************************///
// File reading thread
// (an ordinary thread, managed by this app)
//

- (void)setThreadPolicy;
{
    // Increase this thread's priority, and turn off timesharing.  See the notes at the top of this file.

    kern_return_t error;
    thread_extended_policy_data_t extendedPolicy;
    thread_precedence_policy_data_t precedencePolicy;

    extendedPolicy.timeshare = 0;
    error = thread_policy_set(mach_thread_self(), THREAD_EXTENDED_POLICY,  (thread_policy_t)&extendedPolicy, THREAD_EXTENDED_POLICY_COUNT);
    if (error != KERN_SUCCESS) {
#if DEBUG
        mach_error("Couldn't set feeder thread's extended policy", error);
#endif
    }

    precedencePolicy.importance = FEEDER_THREAD_IMPORTANCE;
    error = thread_policy_set(mach_thread_self(), THREAD_PRECEDENCE_POLICY, (thread_policy_t)&precedencePolicy, THREAD_PRECEDENCE_POLICY_COUNT);
    if (error != KERN_SUCCESS) {
#if DEBUG
        mach_error("Couldn't set feeder thread's precedence policy", error);
#endif
    }
}

- (void)fillRingBufferInThread:(id)unused
{
    NSAutoreleasePool *pool;

    pool = [[NSAutoreleasePool alloc] init];

    [self setThreadPolicy];
    if (playbackStatus == statusCued) {}
	else {
		NS_DURING {
			mach_timespec_t timeout = { 2, 0 };	// 2 seconds, 0 nanoseconds

			// While there is still data to be read from the file, fill as much of the ring buffer as is practical.
			// Then sleep until the playback thread wakes us up; at that time, there will be space to write into the buffer again,
			// or playbackStatus will be set to statusDonePlaying.
			while (playbackStatus != statusDonePlaying) {
				if (playbackStatus == statusReadingFromFile)
					[self convertIntoRingBuffer];

				// Wait for the audio thread to signal us that it could use more data, or for the timeout to happen
				semaphore_timedwait(semaphore, timeout);
			}

			// Now we are done playing sound, but we still need to clean things up in the control thread.

	#if 0
			// This should work but it doesn't. If it did, we could avoid all the NSPort stuff...
			// Bugs have been filed with Apple: 3157666 and 3157696.
			[controllingRunLoop performSelector:@selector(finishPlaying) target:self argument:nil order:0 modes:[NSArray arrayWithObjects:NSDefaultRunLoopMode, NSEventTrackingRunLoopMode, KHSoundFilePlayerStoppingRunLoopMode, nil]];            
	#else
			[signalFinishPortMessage sendBeforeDate:[NSDate distantFuture]];
	#endif
			
		} NS_HANDLER {
			NSLog(@"KHSoundFilePlayer: exception raised in fillRingBufferInThread: %@", localException);
		} NS_ENDHANDLER;
	}
    [pool release];
}

- (void)convertIntoRingBuffer
{
    // Check if there is a reasonable amount of space available to write to the ring buffer.
    // If there is, ask the SoundConverter to put a chunk of converted data into the ring buffer.
    // Repeat this until the available space to write is too small, or we run out of data to convert.
	
    BOOL continueReading;
    do {
        UInt32 bytesToWrite, bytesAvailableToWrite;
        void *writePointer;

        continueReading = NO;

        bytesToWrite = RING_BUFFER_WRITE_CHUNK_SIZE;
        bytesAvailableToWrite = [ringBuffer lengthAvailableToWriteReturningPointer:&writePointer];

        if (bytesAvailableToWrite >= bytesToWrite) {
            OSErr err = noErr;
            UInt32 bytesWritten;
            UInt32 framesWritten;
            UInt32 outputFlags;

            if (flags.currentMediaTimeWasChanged) {
                // Throw away any data that may have been buffered inside the SoundConverter,
                // and restart the conversion at the new time.
                UInt32 discardBytesWritten, discardFramesWritten;

                err = SoundConverterEndConversion(soundConverter, NULL, &discardFramesWritten, &discardBytesWritten);
                if (err == noErr)
                    err = SoundConverterBeginConversion(soundConverter);
            }

            if (err == noErr) {
                // Request the sound converter to convert one buffer of data.
	            err = SoundConverterFillBuffer(soundConverter,
                                               soundConverterBufferFillerUPP,
                                               self,
                                               writePointer,
                                               bytesToWrite,
                                               &bytesWritten,
                                               &framesWritten,
                                               &outputFlags);
            }
            
            if (err != noErr) {
                // Act like there's no more data
                bytesWritten = 0;
                outputFlags = kSoundConverterDidntFillBuffer;
#if DEBUG
                NSLog(@"SoundConverterFillBuffer returned error %d, terminating playback", err);
#endif
            }
            
            if (bytesWritten > 0)
                [ringBuffer didWriteLength:bytesWritten];

            if (outputFlags & kSoundConverterDidntFillBuffer) {
                // We have read the last of the file (or hit an error in reading it, or EOF). So now we're done.
                playbackStatus = statusDoneReadingFromFile;
            } else {
                // Immediately go back around for another chunk.
                continueReading = YES;
            }
        }
    } while (continueReading);
}


//
// Audio playback thread
// (time-constraint, managed by CoreAudio)
//

// OSStatus AudioInputProc( void* inRefCon, AudioUnitRenderActionFlags* ioActionFlags, const AudioTimeStamp* inTimeStamp, UInt32 inBusNumber, UInt32 inNumberFrames, AudioBufferList* ioData)

static OSStatus renderCallback(void *inRefCon, AudioUnitRenderActionFlags inActionFlags, const AudioTimeStamp *inTimeStamp, UInt32 inBusNumber, UInt32 inNumberFrames, AudioBufferList *ioData)
{
    // Thunk over to the Objective-C object
	[(KHSoundFilePlayer *)inRefCon renderWithFlags:inActionFlags timeStamp:inTimeStamp bus:inBusNumber buffer:ioData];
   return noErr;
}

#define LOCAL_BUFFER_SIZE 2048
- (void)renderWithFlags:(AudioUnitRenderActionFlags)renderFlags timeStamp:(const AudioTimeStamp *)timeStamp bus:(UInt32)busNumber buffer:(AudioBufferList *)ioDataList;
{
    UInt32 bytesAvailable, bytesToRead;
	UInt32 totalBytes, bytesChannel1, bytesChannel2;
    void *readPointer;
	UInt32 dataSize = sizeof(Float32);
	Float32 localData[LOCAL_BUFFER_SIZE];
	int i, count;
    id capturedDelegate;
//	AudioBuffer* ioData = ioDataList->mBuffers;
	float *outA = (Float32 *)ioDataList->mBuffers[0].mData;
	float *outB = (Float32 *)ioDataList->mBuffers[1].mData;
	bytesChannel1 = ioDataList->mBuffers[0].mDataByteSize;
	bytesChannel2 = ioDataList->mBuffers[1].mDataByteSize;
	totalBytes = (bytesChannel1 + bytesChannel2);
	
    // If we're stopping early, short-circuit through a lot of work
    if (flags.isStopping && playbackStatus != statusDonePlaying) {
        // Play silence
 
//		bzero(ioData->mData, ioData->mDataByteSize);
		
		bzero(outA, bytesChannel1);
		bzero(outB, bytesChannel2);
		
		playbackStatus = statusDonePlaying;
        semaphore_signal(semaphore);
        return;
    }
    
    // If playback is stopped, or if we have played all the sound there is to play, just play silence
    if (playbackStatus == statusStopped || playbackStatus == statusDonePlaying) {
  		
//		bzero(ioData->mData, ioData->mDataByteSize);
		bzero(outA, bytesChannel1);
		bzero(outB, bytesChannel2);


        return;
    }

    // Normal case: we want to read some audio data from the ring buffer.
    // How much is available?
    bytesAvailable = [ringBuffer lengthAvailableToReadReturningPointer:&readPointer];
	
    if (bytesAvailable >= totalBytes) {
        bytesToRead = totalBytes;
    } 
	else {
        // The ring buffer has run dry.  This happens normally when we get to the end of the file's data, and
        // also often happens after the audio has been started but before the feeder thread has run yet.
        // If neither condition is the case, then the filler thread did not keep up for some reason, and we are
        // forced to play a dropout.
        
        // Just read as much as possible from the ring buffer, and fill the result of the audio buffer with zero.

        bytesToRead = bytesAvailable;
		bzero(outA, bytesChannel1);	// just write all the zeros first
		bzero(outB, bytesChannel2);	// just write all the zeros first

//      bzero(ioData->mData + bytesToRead, ioData->mDataByteSize - bytesToRead);

//		bzero(outA + bytesToRead/2, bytesChannel1 - (bytesToRead/2));
//		bzero(outB + bytesToRead/2, bytesChannel2 - (bytesToRead/2));

        // We may change playbackStatus later (see below).
    }

    if (bytesToRead > 0) {
        // Finally read from the ring buffer.
		memcpy(&localData, readPointer, bytesToRead);
		for (i = 0, count = 0; i < (bytesToRead/dataSize); ++i, count +=2) {
			outA[i] = localData[count];
			outB[i] = localData[count+1];
		}
		
		[ringBuffer didReadLength:bytesToRead];
		
    }

    // Someone could be changing the delegate in another thread,
    // so make sure we grab the value of the variable 'nonretainedDelegate' exactly once
    capturedDelegate = nonretainedDelegate;
	
// KAH - I AM NOT USING THIS...
//    if ([capturedDelegate respondsToSelector:@selector(khSoundFilePlayer:didPlayAudioBuffer:)])
//        [capturedDelegate khSoundFilePlayer:self didPlayAudioBuffer:ioDataList];
// KAH TO HERE...
    // If there is no more data to be read, tell the feeder thread that we are done playing.
    if (bytesAvailable == 0 && playbackStatus == statusDoneReadingFromFile) {
        playbackStatus = statusDonePlaying;
	}
    // If there is now enough space available to write into the ring buffer, wake up the feeder thread.
    if (bytesAvailable < (RING_BUFFER_SIZE - RING_BUFFER_WRITE_CHUNK_SIZE)) {
        semaphore_signal(semaphore);
	}
}

//
// Control thread (finishing up)
//

- (BOOL)checkIfInControllingThreadWithSelector:(SEL)selector
{
    BOOL inRightThread = ([NSRunLoop currentRunLoop] == controllingRunLoop);

#if DEBUG
    if (!inRightThread)
        NSLog(@"KHSoundFilePlayer: %@ should only be called in the same thread that called -play", NSStringFromSelector(selector));
#endif

    return inRightThread;
}

- (void)addSignalFinishPortToControllingRunLoop
{
    NSEnumerator *enumerator;
    NSString *mode;
    enumerator = [signalFinishRunLoopModes objectEnumerator];
    while ((mode = [enumerator nextObject]))
        [controllingRunLoop addPort:signalFinishPort forMode:mode];
}

- (void)removeSignalFinishPortFromControllingRunLoop
{
    NSEnumerator *enumerator;
    NSString *mode;

    enumerator = [signalFinishRunLoopModes objectEnumerator];
    while ((mode = [enumerator nextObject]))
        [controllingRunLoop removePort:signalFinishPort forMode:mode];
}

- (void)handlePortMessage:(NSPortMessage *)message
{
    [self removeSignalFinishPortFromControllingRunLoop];
    [self finishPlaying];
}


@end
