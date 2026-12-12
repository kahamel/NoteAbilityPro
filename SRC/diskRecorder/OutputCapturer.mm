/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/

#import "OutputCapturer.h"
#import <mach/mach.h>
#import <mach/mach_error.h>
#import <mach/mach_time.h>
/*********************************************************************/

@implementation OutputCapturer

/*********************************************************************/
/*********************************************************************/
static OSStatus RenderCallback(	void *							inRefCon,
							   AudioUnitRenderActionFlags *	ioActionFlags,
							   const AudioTimeStamp *			inTimeStamp,
							   UInt32							inBusNumber,
							   UInt32							inNumberFrames,
							   AudioBufferList *				ioData)
{
	if (*ioActionFlags & kAudioUnitRenderAction_PostRender) {	
		OutputCapturer *SELF = (OutputCapturer*)inRefCon;
		static int TEMP_kAudioUnitRenderAction_PostRenderError = (1 << 8);
		if (SELF->mBusNumber == inBusNumber && !(*ioActionFlags & TEMP_kAudioUnitRenderAction_PostRenderError)) {
			ExtAudioFileWriteAsync(SELF->mExtAudioFile, inNumberFrames, ioData);

//			SInt64 s = (SInt64) (SELF->mRenderStamp.mSampleTime);
//			SELF->mAudioBuffer->Store(ioData, inNumberFrames, s);
//			SELF->mRenderStamp.mSampleTime += (Float64) inNumberFrames;
		}
	}
	return noErr;
}
/*********************************************************************/
/*********************************************************************/
#define kMaxBufferSize 512 * 32
static const UInt64 kDefaultValue_BufferSize = kMaxBufferSize;

#define MIN_FETCH 1200
#define FEEDER_THREAD_IMPORTANCE 6
/*********************************************************************/
/*
- (void)setThreadPolicy;
{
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
*/
/*********************************************************************/
/*
- (void)writeFileFromBufferInThread:(id)unused
{
    NSAutoreleasePool *pool;	
    pool = [[NSAutoreleasePool alloc] init];	
	SInt64 startTime, endTime;
	UInt32 numFrames = 0;
	OSStatus err;
	bool yesOrNo = 1;
	AudioBufferList *bufferList;
	[self setThreadPolicy];

    NS_DURING {
        while (isRunning) {
				mAudioBuffer->GetTimeBounds((SInt64 &)startTime, (SInt64 &)endTime);
				numFrames = endTime - readPos;
				if ((numFrames) > MIN_FETCH) {
					bufferList = &mFetchingBufferList->GetModifiableBufferList();
					mAudioBuffer->Fetch(bufferList, numFrames, readPos, yesOrNo);
					readPos += numFrames;
					err = ExtAudioFileWriteAsync(mExtAudioFile, numFrames, bufferList);
//					if (err != noErr) 
//						NSLog(@"fileWrite err %d", err);
				}
			}
        
    } NS_HANDLER {
        NSLog(@"exception raised in writeFileFromBufferInThread: %@", localException);
    } NS_ENDHANDLER;	
    [pool release];
}
*/
/*********************************************************************/
- (id)initForM4AFile
{
    if (![super init])  return nil;
	destFormat.mSampleRate = 44100.;
	destFormat.mFormatID = kAudioFormatMPEG4AAC;
	destFormat.mFormatFlags = 2;
	destFormat.mBytesPerPacket = 0;
	destFormat.mFramesPerPacket = 1024;
	destFormat.mBytesPerFrame = 0;
	destFormat.mChannelsPerFrame = 2;
	destFormat.mBitsPerChannel = 0;	
	fileType = kAudioFileM4AType;
	readPos = 0;
	mFileOpen = NO;
	mClientFormatSet = NO;
	mBusNumber = 0;	
	mExtAudioFile = NULL;
	isRunning = NO;
	return self;
}
/*********************************************************************/
- (id)initForCAFFile
{
	if (![super init])  return nil;
	destFormat.mSampleRate = 44100.;
	destFormat.mFormatID = kAudioFormatMPEG4AAC;
	destFormat.mFormatFlags = 2;
	destFormat.mBytesPerPacket = 0;
	destFormat.mFramesPerPacket = 1024;
	destFormat.mBytesPerFrame = 0;
	destFormat.mChannelsPerFrame = 2;
	destFormat.mBitsPerChannel = 0;	
	fileType = kAudioFileCAFType;
	readPos = 0;
	mFileOpen = NO;
	mClientFormatSet = NO;
	mBusNumber = 0;	
	mExtAudioFile = NULL;
	isRunning = NO;
	return self;
}

/*********************************************************************/
- (id)initForWAVFile
{
    if (![super init])  return nil;
	destFormat.mSampleRate = 44100.;
	destFormat.mFormatID = kAudioFormatLinearPCM;
	destFormat.mFormatFlags = ( kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked);
	destFormat.mBytesPerPacket = 4;
	destFormat.mFramesPerPacket = 1;
	destFormat.mBytesPerFrame = 4;
	destFormat.mChannelsPerFrame = 2;
	destFormat.mBitsPerChannel = 16;
	fileType = kAudioFileWAVEType;
	readPos = 0;
	mFileOpen = NO;
	mClientFormatSet = NO;
	mBusNumber = 0;	
	mExtAudioFile = NULL;
	isRunning = NO;
	return self;
}
/*********************************************************************/
- (id)initForAIFFile
{
    if (![super init])  return nil;
	destFormat.mSampleRate = 44100.;
	destFormat.mFormatID = kAudioFormatLinearPCM;
	destFormat.mFormatFlags = ( kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked | kAudioFormatFlagIsBigEndian );
	destFormat.mBytesPerPacket = 4;
	destFormat.mFramesPerPacket = 1;
	destFormat.mBytesPerFrame = 4;
	destFormat.mChannelsPerFrame = 2;
	destFormat.mBitsPerChannel = 16;
	fileType = kAudioFileAIFFType;
	readPos = 0;
	mFileOpen = NO;
	mClientFormatSet = NO;
	mBusNumber = 0;	
	mExtAudioFile = NULL;
	isRunning = NO;
	return self;
}
/*********************************************************************/
- (void) dealloc
{
	[self close];
	[super dealloc];
	return;
}
/*********************************************************************/
- (void)initializeWith:(AudioUnit)au :(NSString *)outputFile :(UInt32) busNumber
{
    NSURL *fileURL = [NSURL fileURLWithPath:outputFile];
	CFURLRef directory;
	CFStringRef filename;
    FSRef fsRef;
	mAudioUnit = au;
	mBusNumber = busNumber;
	UInt32 bufferSizeBytes = 131072;
    if (CFURLGetFSRef((CFURLRef)fileURL, &fsRef) )FSDeleteObject(&fsRef);
	directory = CFURLCreateCopyDeletingLastPathComponent(NULL, (CFURLRef)fileURL);
	filename = CFURLCopyLastPathComponent((CFURLRef)fileURL);
	if (CFURLGetFSRef(directory, &fsRef)) {
		OSStatus err = ExtAudioFileCreateNew(&fsRef, filename, fileType, &destFormat, NULL, &mExtAudioFile);
		if (err != noErr) NSLog(@"failed to open audio file for writing %d\n", err);
		else mFileOpen = YES;
		err = ExtAudioFileSetProperty(mExtAudioFile, kExtAudioFileProperty_IOBufferSizeBytes, sizeof(UInt32), &bufferSizeBytes);
		if (err != noErr) NSLog(@"failed to create large buffer %d\n", err);

	}
	CFRelease(directory);
	CFRelease(filename);
}
/*********************************************************************/
- (void)startRecording
{
	if (mFileOpen) {
		if (!mClientFormatSet) {
			AudioStreamBasicDescription clientFormat;
			UInt32 size = sizeof(clientFormat);
			AudioUnitGetProperty(mAudioUnit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Output, mBusNumber, &clientFormat, &size);
			ExtAudioFileSetProperty(mExtAudioFile, kExtAudioFileProperty_ClientDataFormat, size, &clientFormat);
			mClientFormatSet = true;
//			[self setClientFormat:clientFormat];
		}
		ExtAudioFileWriteAsync(mExtAudioFile, 0, NULL);
		AudioUnitAddRenderNotify(mAudioUnit, RenderCallback, self);		
		isRunning = YES;
//		[NSThread detachNewThreadSelector:@selector(writeFileFromBufferInThread:) toTarget:self withObject:nil];
	}
}
/*********************************************************************/
/*
- (void)setClientFormat:(AudioStreamBasicDescription)cFormat
{
	if (mFetchingBufferList) {
		mFetchingBufferList->DeallocateBuffers();
		delete(mFetchingBufferList);
	}
	mFetchingBufferList = CABufferList::New("fetch buffer", CAStreamBasicDescription (cFormat));
	mFetchingBufferList->AllocateBuffers(sizeof(Float32) * kDefaultValue_BufferSize);
	
	if (mAudioBuffer) delete (mAudioBuffer);
	mAudioBuffer = new CARingBuffer();
	mAudioBuffer->Allocate(cFormat.mChannelsPerFrame, cFormat.mBytesPerFrame, kDefaultValue_BufferSize); 	
	memset (&mRenderStamp, 0, sizeof(AudioTimeStamp));
	mRenderStamp.mFlags = kAudioTimeStampSampleTimeValid;
}
*/
/*********************************************************************/
- (void)stopRecording
 {
	if (mFileOpen) AudioUnitRemoveRenderNotify(mAudioUnit, RenderCallback, self);
	isRunning = NO;
}
/*********************************************************************/
- (void)close
{
	if (mExtAudioFile) {
		ExtAudioFileDispose(mExtAudioFile);
		mExtAudioFile = NULL;
		mFileOpen = false;
		mClientFormatSet = false;
		mAudioUnit = NULL;
	}
}
/*********************************************************************/
- (BOOL)isRunning
{
	return isRunning;
}
/*********************************************************************/
@end
