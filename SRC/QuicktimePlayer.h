/*
 *  QuicktimePlayer.h
 *  NoteAbilityPPC
 *
 *  Created by Keith Hamel on 9/4/11.
 *  Copyright 2011 __MyCompanyName__. All rights reserved.
 *
 */

/**************************/
/****** QUICKTIME *********/
/**************************/
//#define AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER

#import <Carbon/Carbon.h>

#import <QuickTime/QuickTimeComponents.h>
#import <QuickTime/QuickTimeMusic.h>
#import <QuickTime/QuickTime.h>

#define kNoteRequestHeaderEventLength (sizeof(NoteRequest) / sizeof(long) + 2)     // * long words
#define ASCII_ONE 49
#define NUM_POSITION 27
#define _MACV_

#define MAX_PLAYBACK_STAVES 40

NoteAllocator		gNoteAllocatorComp = nil;
static ToneDescription		gToneDesc;
static NoteChannel		soloChannel;
long patchList[MAX_PLAYBACK_STAVES] = {1,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39};
static char empty[2] = {0,0};
static char transString[QT_NAME_LENGTH];
static ToneDescription	lToneDesc;
static QTString instrumentList [MAX_PLAYBACK_STAVES];
static QTString synthesizerList [MAX_PLAYBACK_STAVES];

static NoteChannel	noteChannelArray[60];
static int numQTChannels = 0;
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢quicktimeSetup
// ---------------------------------------------------------------------------
void quicktimeSetup()
{
	register int i;
	for (i = 0; i < MAX_PLAYBACK_STAVES; i++) {
		strcpy((char *)(instrumentList[i]), "Acoustic Grand Piano");
		strcpy((char *)(synthesizerList[i]), "Default Synthesizer");
	}
}	
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢initializeQuicktime
// ---------------------------------------------------------------------------
BOOL initializeQuicktime()
{
    OSErr result;
    if (!gNoteAllocatorComp) {
#ifdef DEBUG_NA
		NSLog(@"init QT\n");
#endif
        gNoteAllocatorComp = OpenDefaultComponent(kNoteAllocatorComponentType,0); 
        if (gNoteAllocatorComp){
            result = EnterMovies();
            if (result == noErr) canSetPatches = YES;
            else canSetPatches = NO;
            return YES;
        }
        else return NO;
    }
    return NO;
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ disposeQuicktime							
// ---------------------------------------------------------------------------
void disposeQuicktime()
{
    if (isQTEnabled && gNoteAllocatorComp) {
#ifdef DEBUG_NA
		NSLog(@"dispose QT\n");
#endif
        CloseComponent(gNoteAllocatorComp);
        gNoteAllocatorComp = nil;
        ExitMovies();
        isQTEnabled = NO;
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ checkPatchIs							
// ---------------------------------------------------------------------------
BOOL checkPatchIs(int patchNum)
{
	long currentPatch;
    ComponentResult	theError = noErr;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
#if TARGET_RT_BIG_ENDIAN
		currentPatch = gToneDesc.instrumentNumber;
#else
		currentPatch = EndianU32_BtoN(gToneDesc.instrumentNumber.bigEndianValue);  // does this need to be converted??
#endif
        if (currentPatch != patchNum) {
            theError = NASetInstrumentNumber(gNoteAllocatorComp,soloChannel, patchNum);
            if (theError == noErr) return YES;
        }
        return YES;
    }
    return NO;
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ playPercussionAt							
// ---------------------------------------------------------------------------
void playPercussionAt(int pitch, int drumKit, int onChannel)
{
    if (!soloChannel) fprintf(stderr, "NO SOLO CHANNEL\n");
    onChannel = onChannel % 16;
    if (checkPatchIs(drumKit)) {
    	playNoteFor(pitch, 0.10);
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢chooseSoloInstrument
// ---------------------------------------------------------------------------
int chooseSoloInstrument()
{
    Str32		thePrompt = "\pPick QuickTime Instrument: ";
    NoteRequest theNoteRequest;
	long instrumentNumber = 0;
    ComponentResult	theResult;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled && canSetPatches){
		gChoosingInstrument = YES;
#if TARGET_RT_BIG_ENDIAN
		gToneDesc.synthesizerType = 0;
#else 
		gToneDesc.synthesizerType.bigEndianValue = 0;
#endif
		gToneDesc.synthesizerName[0] = 0;
		gToneDesc.instrumentName[0] = 0;
        theResult = NAPickInstrument(gNoteAllocatorComp,NULL,thePrompt,&gToneDesc,kPickUserInsts,0,0,0);
#if TARGET_RT_BIG_ENDIAN
		theNoteRequest.info.polyphony = 4;		/* Maximum number of voices */
		theNoteRequest.info.typicalPolyphony = 0x00020000;/* Hint for level mixing */
#else 
		theNoteRequest.info.polyphony.bigEndianValue = EndianS16_NtoB(4);		/* Maximum number of voices */
		theNoteRequest.info.typicalPolyphony.bigEndianValue = EndianU32_NtoB(0x00020000);/* Hint for level mixing */
#endif
        theNoteRequest.tone = gToneDesc;
        theResult = NANewNoteChannel(gNoteAllocatorComp, &theNoteRequest, &soloChannel);
		theResult = NAFindNoteChannelTone(gNoteAllocatorComp, soloChannel, &gToneDesc, &instrumentNumber);
		gChoosingInstrument = NO;
		return instrumentNumber;
    }
    return 1;
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢getQTSynthesizerName
// ---------------------------------------------------------------------------
char* getQTSynthesizerName()
{
	//    transferString((char *)transString, (char *)(gToneDesc.synthesizerName));
	//    return (char *)transString;  // should be the last name set
	long instrumentNumber;
	ComponentResult theError;
	if (soloChannel) {
		theError = NAFindNoteChannelTone(gNoteAllocatorComp, soloChannel, &gToneDesc, &instrumentNumber);
		if (gToneDesc.synthesizerName[0] == 0) return "Default Synthesizer";
		else return (char *)(gToneDesc.synthesizerName);
	}
	else return "Default Synthesizer";
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢getQTInstrName
// ---------------------------------------------------------------------------
char* getQTInstrName()
{
	//    transferString((char *)transString, (char *)(gToneDesc.instrumentName));
	//    return (char *)transString;  // should be the last name set
	long instrumentNumber;
	ComponentResult theError;
	if (soloChannel) {
		theError = NAFindNoteChannelTone(gNoteAllocatorComp, soloChannel, &gToneDesc, &instrumentNumber);
		return (char *)(gToneDesc.instrumentName);
	}
	else return "Acoustic Grand Piano";
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢returnQTInstrAt
// ---------------------------------------------------------------------------
char* returnQTInstrAt(int staffID)
{
	return (char *)(instrumentList[staffID]);
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢returnQTSynthAt
// ---------------------------------------------------------------------------
char* returnQTSynthAt(int staffID)
{
	return (char *)(synthesizerList[staffID]);
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢updatePatchAt
// ---------------------------------------------------------------------------
void updatePatchAt(int patchNum, int staffID)
{
	patchList[staffID] = patchNum;
	strcpy((char *)(instrumentList[staffID]), getQTInstrNameFromNum(patchNum));
	strcpy((char *)(synthesizerList[staffID]), getQTSynthNameFromNum(patchNum));
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢getQTInstrNameFromNum
// ---------------------------------------------------------------------------
char* getQTInstrNameFromNum(long num)
{
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (gNoteAllocatorComp) {
		NAStuffToneDescription(gNoteAllocatorComp, num, &lToneDesc);
		transferString((char *)&transString, (char *)(lToneDesc.instrumentName));
		return (char *)(transString);
    }
    return (char *)empty;
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢getQTSynthNameFromNum
// ---------------------------------------------------------------------------
char* getQTSynthNameFromNum(long num)
{
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (gNoteAllocatorComp) {
		NAStuffToneDescription(gNoteAllocatorComp, num, &lToneDesc);
		transferString((char *)&transString, (char *)(lToneDesc.synthesizerName));
		return (char *)(transString);
    }
    return (char *)empty;
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢changePatchToStaff
// ---------------------------------------------------------------------------
void changePatchToStaff(int newStaff, int volume)
{
    BOOL result;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
        disposeSoloInstrument();
        result = initSoloInstrument(newStaff);
		setVolumeOfSoloInstrument(volume);
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢setInstrNamesFrom										
// ---------------------------------------------------------------------------
void setInstrNamesFrom(QTString iArray[], QTString sArray[], char boolArray[])
{
    register int i;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
        for (i = 0; i < MAX_PLAYBACK_STAVES; i++) {
			if (boolArray[i]) {
				strcpy((char *)(instrumentList[i]), (char *)iArray[i]);
				strcpy((char *)(synthesizerList[i]), (char *)sArray[i]);
			}
#ifdef DEBUG_NA
			if (i < 4 ) NSLog(@"Synth: %s Instr: %s\n", (char *)(synthesizerList[i]), (char *)(instrumentList[i]));
#endif
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢setPatchesFrom										
// ---------------------------------------------------------------------------
void setPatchesFrom(int pArray[])
{
    register int i;
    int patch;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
        for (i = 0; i < MAX_PLAYBACK_STAVES; i++) {
            patch = pArray[i];
            if (patch == 0) patch = 1;
            patchList[i] = patch;
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢chooseSingleInstrument
// ---------------------------------------------------------------------------
long chooseSingleInstrument(int staff)
{
    return 1;
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ initSoloInstrument							
// ---------------------------------------------------------------------------
BOOL initSoloInstrument(int forStaff)
{
    NoteRequest		theNoteRequest;
    ComponentResult	theError = noErr;
	long instrumentNumber;
	ToneDescription aToneDesc;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
		if (forStaff >= MAX_PLAYBACK_STAVES) forStaff = 0;
#if TARGET_RT_BIG_ENDIAN
		aToneDesc.synthesizerType = 1936924704;
#else
		aToneDesc.synthesizerType.bigEndianValue =  EndianU32_NtoB(1936924704);
#endif
		strcpy((char *)aToneDesc.synthesizerName, (char *)(synthesizerList[forStaff]));
		strcpy((char *)aToneDesc.instrumentName, (char *)(instrumentList[forStaff]));
#if TARGET_RT_BIG_ENDIAN
		aToneDesc.instrumentNumber = patchList[forStaff];
		aToneDesc.gmNumber = patchList[forStaff];
        theNoteRequest.info.polyphony = 4;
        theNoteRequest.info.typicalPolyphony = 0x00020000;
        theNoteRequest.tone = aToneDesc;
#else
		aToneDesc.instrumentNumber.bigEndianValue = EndianU32_NtoB(patchList[forStaff]);
		aToneDesc.gmNumber.bigEndianValue = EndianU32_NtoB(patchList[forStaff]);
		theNoteRequest.info.polyphony.bigEndianValue = EndianS16_NtoB(4);		/* Maximum number of voices */
		theNoteRequest.info.typicalPolyphony.bigEndianValue = EndianU32_NtoB(0x00020000);/* Hint for level mixing */
#endif
		//		aToneDesc.instrumentNumber = patchList[forStaff];
		//		aToneDesc.gmNumber = patchList[forStaff];
		//        theNoteRequest.info.polyphony = 4;
		//        theNoteRequest.info.typicalPolyphony = 0x00020000;
        theNoteRequest.tone = aToneDesc;
        theError = NANewNoteChannel(gNoteAllocatorComp, &theNoteRequest, &soloChannel);
		theError = NAFindNoteChannelTone(gNoteAllocatorComp, soloChannel, &aToneDesc, &instrumentNumber);
		if (theError == noErr) return YES;
    }
    return NO;
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ createSoloToneDesc
// ---------------------------------------------------------------------------
void createSoloToneDesc(int staff)
{
#if TARGET_RT_BIG_ENDIAN
    gToneDesc.synthesizerType = 0;
#else 
    gToneDesc.synthesizerType.bigEndianValue = EndianU32_NtoB(0);
#endif
    gToneDesc.synthesizerName[0] = 0;
    gToneDesc.instrumentName[0] = 0;
    if (staff >= MAX_PLAYBACK_STAVES) {
#if TARGET_RT_BIG_ENDIAN
        gToneDesc.instrumentNumber = 1;
        gToneDesc.gmNumber = 1;
#else 
        gToneDesc.instrumentNumber.bigEndianValue = EndianU32_NtoB(1);
        gToneDesc.gmNumber.bigEndianValue = EndianU32_NtoB(1);
#endif
    }
    else {
#if TARGET_RT_BIG_ENDIAN
        gToneDesc.instrumentNumber = patchList[staff];
        gToneDesc.gmNumber = patchList[staff];
#else 
		gToneDesc.instrumentNumber.bigEndianValue = EndianU32_NtoB(patchList[staff]);
		gToneDesc.gmNumber.bigEndianValue = EndianU32_NtoB(patchList[staff]);
#endif
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ disposeSoloInstrument									
// ---------------------------------------------------------------------------
void disposeSoloInstrument()
{
    ComponentResult theError;
    if (isQTEnabled && gNoteAllocatorComp) {
        theError = NADisposeNoteChannel(gNoteAllocatorComp,soloChannel);
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ initPolyInstrument
// ---------------------------------------------------------------------------
BOOL initPolyInstrument(int numberOfParts) // CHANGE TO RETURN BOOL
{
    ComponentResult	theError = noErr;
    register int 	i;
	int counter = 0;
	long instrumentNumber;
    ToneDescription	toneDesc;
    NoteRequest		nr;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
        numQTChannels = numberOfParts;
        for (i = 0; i < numberOfParts; i++) {
            if (i >= MAX_PLAYBACK_STAVES) counter = 0;
			else counter = i;
#if TARGET_RT_BIG_ENDIAN
			toneDesc.synthesizerType = 1936924704;
#else 
			toneDesc.synthesizerType.bigEndianValue = EndianU32_NtoB(1936924704);
#endif
			strcpy((char *)toneDesc.synthesizerName, (char *)(synthesizerList[counter]));
			strcpy((char *)toneDesc.instrumentName, (char *)(instrumentList[counter]));
#if TARGET_RT_BIG_ENDIAN
			toneDesc.instrumentNumber = patchList[counter];
			toneDesc.gmNumber = patchList[counter];
			nr.info.polyphony = 4;		/* Maximum number of voices */
			nr.info.typicalPolyphony = 0x00020000;/* Hint for level mixing */
#else 
			toneDesc.instrumentNumber.bigEndianValue = EndianU32_NtoB(patchList[counter]);
			toneDesc.gmNumber.bigEndianValue = EndianU32_NtoB(patchList[counter]);
			nr.info.polyphony.bigEndianValue = EndianS16_NtoB(4);		/* Maximum number of voices */
			nr.info.typicalPolyphony.bigEndianValue = EndianU32_NtoB(0x00020000);/* Hint for level mixing */
#endif
			nr.tone = toneDesc;
            theError = NANewNoteChannel(gNoteAllocatorComp, &nr, &(noteChannelArray[i]));
			theError = NAFindNoteChannelTone(gNoteAllocatorComp, (noteChannelArray[i]), &toneDesc, &instrumentNumber);
            if (theError != noErr) return NO;
        }
    }
    return YES;
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ changePanLocation								
// ---------------------------------------------------------------------------
void changePanLocation(int location, int onChannel)
{
    ComponentResult	theError = noErr;
    onChannel = onChannel % 16;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
		if (onChannel < 1) onChannel = 1;
        if (onChannel > numQTChannels) onChannel = numQTChannels;
        if (noteChannelArray[onChannel-1]) {
            theError = NASetNoteChannelBalance(gNoteAllocatorComp, noteChannelArray[onChannel-1], location);
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ changeVolume								
// ---------------------------------------------------------------------------
void changeVolume(int volume, int onChannel)
{
    ComponentResult	theError = noErr;
	Fixed fVolume = FloatToFixed((float)volume / 127.0);
    onChannel = onChannel % 16;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
		if (onChannel < 1) onChannel = 1;
        if (onChannel > numQTChannels) onChannel = numQTChannels;
        if (noteChannelArray[onChannel-1]) {
            theError = NASetNoteChannelVolume(gNoteAllocatorComp, noteChannelArray[onChannel-1], fVolume);
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ changePedal								
// ---------------------------------------------------------------------------
void changePedal(int value, int onChannel)
{
    ComponentResult	theError = noErr;
    onChannel = onChannel % 16;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
		if (onChannel < 1) onChannel = 1;
        if (onChannel > numQTChannels) onChannel = numQTChannels;
        if (noteChannelArray[onChannel-1]) {
			theError = NASetController(gNoteAllocatorComp, noteChannelArray[onChannel-1], SUSTAIN_PEDAL, value);
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ changePedal								
// ---------------------------------------------------------------------------
void changeMod(int value, int onChannel)
{
    ComponentResult	theError = noErr;
    onChannel = onChannel % 16;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
		if (onChannel < 1) onChannel = 1;
        if (onChannel > numQTChannels) onChannel = numQTChannels;
        if (noteChannelArray[onChannel-1]) {
			theError = NASetController(gNoteAllocatorComp, noteChannelArray[onChannel-1], 1, value);
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ setVolumeOfSoloInstrument								
// ---------------------------------------------------------------------------
void setVolumeOfSoloInstrument(int volume)
{
	ComponentResult	theError = noErr;
	Fixed fVolume = FloatToFixed((float)volume / 127.0);
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
        if (soloChannel) {
            theError = NASetNoteChannelVolume(gNoteAllocatorComp, soloChannel, fVolume);
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ changePatch								
// ---------------------------------------------------------------------------
void changePatch(int newPatch, int onChannel)
{
    ComponentResult	theError = noErr;
    onChannel = onChannel % 16;
    if (!isQTEnabled) isQTEnabled = initializeQuicktime();
    if (isQTEnabled) {
		if (onChannel < 1) onChannel = 1;
        if (onChannel > numQTChannels) onChannel = numQTChannels;
        if (noteChannelArray[onChannel-1]) {
            theError = NASetInstrumentNumber(gNoteAllocatorComp,noteChannelArray[onChannel-1], newPatch);
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ disposePolyInstrument								
// ---------------------------------------------------------------------------
void disposePolyInstrument()
{
    ComponentResult theError;
    register int i;
    if (isQTEnabled) {
        for (i = 0; i < numQTChannels; i++) {
            theError = NADisposeNoteChannel(gNoteAllocatorComp,noteChannelArray[i]);
        	noteChannelArray[i] = 0;
        }
        numQTChannels = 0;
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ playScreenNote								
// ---------------------------------------------------------------------------
void playScreenNote(short pitch)
{
    if (isQTEnabled) {
        playingPitch = pitch;
        turnNoteOn(pitch);
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ lastNoteOff								
// ---------------------------------------------------------------------------
void lastNoteOff()
{
    if (isQTEnabled) turnNoteOff(playingPitch);
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ changeNote								
// ---------------------------------------------------------------------------
void changeNote(short newPitch)
{
    if (isQTEnabled) {
        turnNoteOff(playingPitch);
        playScreenNote(newPitch);
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ turnNoteOn									
// ---------------------------------------------------------------------------
void turnNoteOn(short thePitch)
{
    if (isQTEnabled) {
        NAPlayNote(gNoteAllocatorComp, soloChannel, thePitch, 100);
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ turnNoteOnVel									
// ---------------------------------------------------------------------------
void turnNoteOnVel(short thePitch, short theVel)
{
    if (isQTEnabled) {
        NAPlayNote(gNoteAllocatorComp, soloChannel, thePitch, theVel);
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ turnNoteOff								
// ---------------------------------------------------------------------------
void turnNoteOff(short thePitch)
{
    if (isQTEnabled) {
        NAPlayNote(gNoteAllocatorComp, soloChannel, thePitch, 0);//vel = 0
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ turnChannelNoteOn									
// ---------------------------------------------------------------------------
void turnChannelNoteOn(short pitch, short vel, short channel)
{
	channel = channel % 16;
    if (isQTEnabled) {
        if (numQTChannels > 0) {
            if (channel < 1) channel = 1;
            if (channel > numQTChannels) channel = numQTChannels;
            if (noteChannelArray[channel-1])
                NAPlayNote(gNoteAllocatorComp, noteChannelArray[channel-1], pitch, vel);
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ turnChannelNoteOff								
// ---------------------------------------------------------------------------
void turnChannelNoteOff(short pitch, short channel)
{
	channel = channel % 16;
    if (isQTEnabled) {
        if (numQTChannels > 0) {
            if (channel < 1) channel = 1;
            if (channel > numQTChannels) channel = numQTChannels;
            if (noteChannelArray[channel-1])
                NAPlayNote(gNoteAllocatorComp, noteChannelArray[channel-1], pitch, 0);            
        }
    }
}
// ---------------------------------------------------------------------------
//	‚Äö√Ñ¬¢ playNoteFor
// ---------------------------------------------------------------------------
void playNoteFor(int keyNum, float dur)
{
    unsigned long delay;
    if (isQTEnabled) {
        NAPlayNote(gNoteAllocatorComp, soloChannel, keyNum, 80);
        Delay((int)(dur * 60.0), &delay);
        NAPlayNote(gNoteAllocatorComp, soloChannel, keyNum, 0);//vel = 0
    }
}
// ---------------------------------------------------------------------------
// check preferences MIDI ports....
