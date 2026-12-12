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
/*********************************************************************/
@interface OutputCapturer : NSObject 
{

	BOOL						mFileOpen;
	BOOL						mClientFormatSet;
	BOOL						isRunning;
	AudioUnit					mAudioUnit;
	ExtAudioFileRef				mExtAudioFile;
	UInt32						mBusNumber;	
	AudioStreamBasicDescription destFormat;
	AudioTimeStamp				mRenderStamp;
	SInt64						readPos;
	AudioFileTypeID				fileType;

}
/*********************************************************************/
- (id)initForM4AFile;
- (id)initForCAFFile;
- (id)initForAIFFile;
- (id)initForWAVFile;
- (void)initializeWith:(AudioUnit)au :(NSString *)outputFile :(UInt32)busNumber;
- (void)startRecording;
- (void)stopRecording;
- (void)close;
- (BOOL)isRunning;
/*********************************************************************/

@end
