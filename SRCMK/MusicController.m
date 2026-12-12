#import "MusicController.h"
#import "MusicKit.h"
#import "MKConductor.h"

@implementation MusicController
#define MAX_MIDI_PORTS 16
static NSArray *driversOut;
static NSArray *driversIn;
static MKMidi *midiObjectList[MAX_MIDI_PORTS];
static MKMidi *midi;
static MKScore *score;
static MKScorePerformer *scorePerformer;
/***************************/
- (void)applicationDidFinishLaunching:(NSNotification *)notification
{
	MKMidi *tempMidi;
	int i;
	NSLog(@"applicationDidFinishLaunching\n");
	driversOut = [MKMidi getDriverNamesForOutput];
	driversIn = [MKMidi getDriverNamesForInput];
	for (i = 0; i < [driversOut count] && i < MAX_MIDI_PORTS; i++) {
		tempMidi = [MKMidi midiOnDevice:[driversOut objectAtIndex:i]];
		[tempMidi retain];
		midiObjectList[i] = tempMidi;
	}
	midi = [MKMidi midiOnDevice:[driversOut objectAtIndex:0]];
	[midi retain];
	[self doInitialization];
}

static void handleMKErrors(NSString *msg)
{
    if ([MKConductor inPerformance]) return;
    else if (!NSRunAlertPanel(@"NoteAbility",msg, @"OK", @"Quit", NULL, NULL))
        [NSApp terminate:NSApp];
    return;
}
/**************************/
- (void)doInitialization
{
    MKSetErrorProc(handleMKErrors);
    [MKScore setMidifilesEvaluateTempo:NO];
    score = [[MKScore allocWithZone:[self zone]] init];
    scorePerformer = [[MKScorePerformer allocWithZone:[self zone]] init];
	[self startKeyboardPlayer];
}
/***************************/
- (void)applicationWillTerminate:(NSNotification *)notification 
{
	[self stopKeyboardPlayer];
	NSLog(@"applicationWillTerminate\n");
}

/***************************/
- (void)showTime:(id)sender
{
	float time = [MKConductor timeInSeconds];
	[timeOutlet setFloatValue:time];
	NSLog(@"showTime\n");
}
/**************************/
- (void)startKeyboardPlayer
{
	int  i;
	[MKConductor setClocked:YES];
	[MKConductor setFinishWhenEmpty:NO];
	[MKConductor useSeparateThread:NO];
	[MKConductor setThreadPriority:1.0];
	[MKConductor setDeltaT:0.0];
	[midi setUseInputTimeStamps:NO];
	if ([midi deviceStatus] == MK_devClosed) {
		[midi openInputOnly];
		[midi setOutputTimed:NO];
	}
	[[midi noteSenders] makeObjectsPerformSelector:@selector(disconnectAllReceivers)];
	for (i = 0; i <= 16; i++) 
		[[midi channelNoteSender: i] connect: [midi channelNoteReceiver: i]];
	
	
//	[self openMidiOutputs];
//  [[midi channelNoteSender:MIDI_IN_CHANNEL] connect:[myFilter noteReceiver]];
//FOR SYSEX MESSAGES
//  [[midi channelNoteSender:0] connect:[myFilter noteReceiver]];
//FOR SYSEX MESSAGES
	
	
	[midi setLocalDeltaT:0.05];
	[midi run];
			
			/*******************/
//			[self startMidiOutputs];
			//KH - TEMPORARILY REMOVE ABOVE LINE
			/*******************/
	[MKConductor startPerformance];
}
/*******************/
- (void)stopKeyboardPlayer
{
	[MKConductor lockPerformance];
	[MKConductor finishPerformance];
	[MKConductor unlockPerformance];
	[midi stop];
	[midi close];
	[[midi channelNoteSender:1] disconnectAllReceivers];
	[[midi channelNoteSender:0] disconnectAllReceivers];

	
	//	[self stopMidiOutputs];		
}

/*******************/
@end
