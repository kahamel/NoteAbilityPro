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


#import "OutputCapturer.h"
#import <mach/mach.h>
#import <mach/mach_error.h>
#import <mach/mach_time.h>
/*********************************************************************/

@implementation OutputCapturer

#define SAMPLING_RATE 44100.
#define LARGE_BUFFER 131072
#define LARGER_BUFFER 262144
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
        OutputCapturer *SELF = (__bridge OutputCapturer*)inRefCon;
		static int TEMP_kAudioUnitRenderAction_PostRenderError = (1 << 8);
		if (SELF->mBusNumber == inBusNumber && !(*ioActionFlags & TEMP_kAudioUnitRenderAction_PostRenderError)) {
			ExtAudioFileWriteAsync(SELF->mExtAudioFile, inNumberFrames, ioData);
		}
	}
	return noErr;
}
/*********************************************************************/
/*********************************************************************/
- (id)initForM4AFile
{
    if (![super init])  return nil;
	destFormat.mSampleRate = SAMPLING_RATE;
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
	destFormat.mSampleRate = SAMPLING_RATE;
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
	destFormat.mSampleRate = SAMPLING_RATE;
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
	destFormat.mSampleRate = SAMPLING_RATE;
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
}
/*********************************************************************/
/*
 ExtAudioFileCreateNew(		
 const struct FSRef *				inParentDir,
 CFStringRef							inFileName,
 AudioFileTypeID						inFileType,
 const AudioStreamBasicDescription * inStreamDesc,
 const AudioChannelLayout *			inChannelLayout,
 ExtAudioFileRef *					outExtAudioFile)
*/
- (void)initializeWith:(AudioUnit)au :(NSString *)outputFile :(UInt32) busNumber
{
    NSURL *fileURL = [NSURL fileURLWithPath:outputFile];
//	CFURLRef directory;
//	CFStringRef filename;
//    FSRef fsRef;
	mAudioUnit = au;
	mBusNumber = busNumber;
	UInt32 bufferSizeBytes = LARGER_BUFFER;
    NSFileManager *fm = [NSFileManager defaultManager];
    NSError *error;
    if ([fm isDeletableFileAtPath:[fileURL path]]) {
        BOOL success = [fm removeItemAtPath:[fileURL path] error:&error];
        if (!success) {
         NSLog(@"Error removing file at path: %@", error.localizedDescription);
        }
    }
//	directory = CFURLCreateCopyDeletingLastPathComponent(NULL, (CFURLRef)fileURL);
//	filename = CFURLCopyLastPathComponent((CFURLRef)fileURL);
    
//    CFURLRef fileRef = CFURLCreateWithFileSystemPath(NULL, (CFStringRef)[fileURL path], kCFURLPOSIXPathStyle, NO);
    
    
//	if (CFURLGetFSRef(directory, &fsRef)) {
    OSStatus err = ExtAudioFileCreateWithURL((__bridge CFURLRef)fileURL, fileType, &destFormat, NULL, kAudioFileReadWritePermission, &mExtAudioFile);
//      NSLog(@"error is %d", err);
//		OSStatus err = ExtAudioFileCreateNew(&fsRef, filename, fileType, &destFormat, NULL, &mExtAudioFile);
		if (err != noErr) NSLog(@"failed to open audio file for writing %d\n", (int)err);
		else mFileOpen = YES;
		err = ExtAudioFileSetProperty(mExtAudioFile, kExtAudioFileProperty_IOBufferSizeBytes, sizeof(UInt32), &bufferSizeBytes);
		if (err != noErr) NSLog(@"failed to create large buffer %d\n", (int)err);

//	}
//	CFRelease(directory);
//	CFRelease(filename);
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
		}
		ExtAudioFileWriteAsync(mExtAudioFile, 0, NULL);
        AudioUnitAddRenderNotify(mAudioUnit, RenderCallback, (__bridge void *)(self));		
		isRunning = YES;
	}
}
/*********************************************************************/
- (void)stopRecording
 {
     if (mFileOpen) AudioUnitRemoveRenderNotify(mAudioUnit, RenderCallback, (__bridge void *)(self));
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
