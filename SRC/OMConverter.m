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

#import "NWAll.h"
#import "OMConverter.h"

#define REST_DEFAULT_STEPS 4
#define OM_FLOATQUARTER 1024.0
#define E_TONE_DIV 25.0
#define Q_TONE_DIV 50.0
#define OM_QUARTER_DUR 1024
#define OM_FULL_MEASURE 4096
/**************************************/
#define MIN_POWER 5
#define MAX_POWER 13
#define NUM_NOTE_TYPES 9
static int noteArray[NUM_NOTE_TYPES] =
{ONETWENTYNOTE,SIXTYNOTE,THIRTYNOTE,SIXTEENNOTE,EIGHTHNOTE,QUARTERNOTE,HALFNOTE,WHOLENOTE,DOUBLEWHOLENOTE};
static int restArray[NUM_NOTE_TYPES] =
{ONETWENTYREST,SIXTYREST,THIRTYREST,SIXTEENREST,EIGHTHREST,QUARTERREST,HALFREST,WHOLEREST,DOUBLEWHOLEREST};

@implementation OMConverter

/***********************************************/
extern NSMutableString *gString;
extern char guidoString[];
static int stepArray[SEMITONES_PER_OCTAVE] = {0,0,1,1,2,3,3,4,4,5,5,6};
static id lastNote;
static int tieArray [64];
static NSTextField *tf = nil;
static BOOL justOpened;

- init
{
    NSRect frame = NSMakeRect(0.0, 0.0, 100.0, 24.0);
    self = [super init];
    if (self) {
        if (tf == nil) tf = [[NSTextField alloc] initWithFrame:frame];
        pasteList = [[NSMutableArray alloc] initWithCapacity:24];
        tupletList = [[NSMutableArray alloc] initWithCapacity:4];
        tuplet2List = [[NSMutableArray alloc] initWithCapacity:4];
        tieList = [[NSMutableArray alloc] initWithCapacity:4];
        beamList = [[NSMutableArray alloc] initWithCapacity:4];
        numeratorList = [[NSMutableArray alloc] initWithCapacity:4];
        denominatorList = [[NSMutableArray alloc] initWithCapacity:4];
        includeTimeSigs = NO;
    }
    return self;
}
/**************************************/

- (void)parseScore:(ScoreView *)score
{
}

/****************************************/
- (void)initFromPasteboard:(NSPasteboard *)pboard
{
    NSString *parseString;
    NSString *stream = [pboard stringForType:NSPasteboardTypeString];
    NSScanner *netScan = [NSScanner scannerWithString:stream];
    [pasteList removeAllObjects];
    includeTimeSigs = NO;
    while (![netScan isAtEnd]) {
        [netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&parseString];
        [self doParsingWith:parseString :SCORE];
    }
    [self performThePaste:SCORE];
    
}

/**************************************/
- (void)initFromString:(NSString *)stream :(ScoreView *)score
{
    NSString *parseString;
    NSScanner *netScan = [NSScanner scannerWithString:stream];
    [pasteList removeAllObjects];
    includeTimeSigs = YES;
    while (![netScan isAtEnd]) {
        [netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&parseString];
        [self doParsingWith:parseString :score];
    }
    [self performThePaste:score];
    
}
/**************************************/
- (int)calcNoteTypeFrom:(int)omDur :(int *)dots
{
    int i, j;
    int calc = 0;
    *dots = 0;
    for (j = 0; j < 4; j++) {
        for (i = MIN_POWER; i <= MAX_POWER; i++) {
            if (j == 0) calc = (int)pow(2, i);
            else if (j == 1) calc = (int)pow(2, i) + (int)pow(2, i-1);
            else if (j == 2) calc = (int)pow(2, i) + (int)pow(2, i-1) + (int)pow(2, i-2);
            else calc = (int)pow(2, i) + (int)pow(2, i-1) + (int)pow(2, i-2) + (int)pow(2, i-3);
            if (calc == omDur) {
                *dots = j;
                return noteArray[i - 5];
            }
        }
    }
    return 0;
}
/**************************************/
- (int)calcRestTypeFrom:(int)omDur :(int *)dots
{
    int i, j, calc;
    *dots = 0;
    for (j = 0; j < 4; j++) {
        for (i = MIN_POWER; i <= MAX_POWER; i++) {
            if (j == 0) calc = (int)pow(2, i);
            else if (j == 1) calc = (int)pow(2, i) + (int)pow(2, i-1);
            else if (j == 2) calc = (int)pow(2, i) + (int)pow(2, i-1) + (int)pow(2, i-2);
            else calc = (int)pow(2, i) + (int)pow(2, i-1) + (int)pow(2, i-2) + (int)pow(2, i-3);
            if (calc == omDur) {
                *dots = j;
                return restArray[i - 5];
            }
        }
    }
    return 0;
}
/**************************************/
/****************************************/
static int stepsFromBase(int pitch, int clef)
{
    int octs = pitch / SEMITONES_PER_OCTAVE;
    int pc = pitch % SEMITONES_PER_OCTAVE;
    return ((octs * STEPS_PER_OCTAVE) + stepArray[pc]) - getBaseValue(clef);
}
/****************************************/
static int accFromKeyNum(int pitch, int steps, int clef)
{
    int baseKeyNum;
    int index = steps;
    if (clef == 0) clef = TREBLECLEF;
    index += getBaseValue(clef);
    baseKeyNum = keyNoteTable[index];
    return  pitch - baseKeyNum;
}
/****************************************/
//* Returns a keynum adjust since sometimes they must be represented as a semitone higher
static int adjustAccForEighthTones(int acc, int eTone, int *keyNum)
{
    switch (acc) {
        case FLAT:
            if (eTone == 1) return FLATU;
            else if (eTone == 2) return ONEQ_FLAT;
            else if (eTone == 3) return QFLATU;
            break;
        case NATURAL:
        case NOACC:
            if (eTone == 1) return NATU;
            else if (eTone == 2) {
                *keyNum = *keyNum + 1;
                return ONEQ_SHARP;
            }
            else if (eTone == 3) {
                *keyNum = *keyNum + 1;
                return QSHARPU;
            }
            break;
        case SHARP:
            if (eTone == 1) return SHARPU;
            else if (eTone == 2) return THREEQ_SHARP;
            else if (eTone == 3) return TQSHARPU;
            break;
        case DBLFLAT:
            if (eTone == 1) return TQFLATD;
            else if (eTone == 2) return THREEQ_FLAT;
            else if (eTone == 3) return FLATU;
            break;
    }
    return acc;
}
static int adjustAccForQuarterTones(int acc, int qTone, int *keyNum)
{
    switch (acc) {
        case FLAT:
            return ONEQ_FLAT;
        case NATURAL:
        case NOACC:
            *keyNum = *keyNum + 1;
            return ONEQ_SHARP;
        case SHARP:
            return THREEQ_SHARP;
        case DBLFLAT:
            return THREEQ_FLAT;
    }
    return acc;
}
/****************************************/
- (void)calculateTuplet:(noteData *)nd
{
    float ratio, ratio2, value1, value2;
    float nest2Base;
    //	NSLog(@" currentDuration is %d\n", currentDur);
    //	NSLog(@" base tuplet is %d %d \n", currentTuplet.numNotes, currentTuplet.noteDur);
    //	NSLog(@" in time of  is %d %d \n\n", currentTuplet.inTimeNum, currentTuplet.inTimeDur);
    //	NSLog(@" second tuplet is %d %d \n", currentTuplet2.numNotes, currentTuplet2.noteDur);
    //	NSLog(@" in time of  is %d %d \n\n", currentTuplet2.inTimeNum, currentTuplet2.inTimeDur);
    
    nest2Base = currentTuplet2.inTimeDur * currentTuplet2.inTimeNum;
    //	NSLog(@"the nested duration is equal to %f\n", nest2Base);
    ratio = nest2Base / currentTuplet.inTimeDur;
    //	NSLog(@"the ration of nested to base is %f - how many base units are taken up (1.0)\n", ratio);
    value1 = (currentTuplet.numNotes / ratio) * currentTuplet2.numNotes;
    //	NSLog(@"there are %f notes in the total duration\n", value1);
    ratio2 = currentDur / currentTuplet2.noteDur;
    
    if (fmod(value1, 1.0) == 0.5) {
        value1 *= 2.0;
        ratio2 *= 2.0;
    }
    
    else if (fmod(value1, 0.5) == 0.25) {
        value1 *= 4.0;
        ratio2 *= 4.0;
    }
    
    
    //	NSLog(@"there are %f units of currentDur in to base units\n", ratio2);
    value2 =  currentTuplet.inTimeDur / currentDur;
    //	NSLog(@"the ratio between base Dur and current Dur is (2.0)  %f", value2);
    
    nd->tuplet = (int)value1;
    nd->inTimeOf = (currentTuplet.inTimeNum * value2 * ratio2);
    //	NSLog(@"there are %d notes in the time of %d with a duration of %d\n", nd->tuplet, nd->inTimeOf, currentDur);
}
- (float)buildNoteWithCurrentData:(ScoreView *)score
{
    id theImage;
    int nType, steps;
    int acc = NOACC;
    noteData theData;
    noteData theData2;
    float adjustedDur;
    float realDur = (currentDur / OM_FLOATQUARTER);
    int pitch = (currentNote / CENTS);
    int eTone = (int)roundf((currentNote - (pitch * CENTS)) / E_TONE_DIV);
    int qTone = (int)roundf((currentNote - (pitch * CENTS)) / Q_TONE_DIV);
    int dots = 0;
    adjustedDur = realDur;
    theData.duration = realDur;
    theData2.tuplet = 1;
    theData2.inTimeOf = 1;
    if (tupletOpen) {
        theData.tuplet = currentTuplet.numNotes;
        theData.inTimeOf = currentTuplet.inTimeNum;
        if (tuplet2Open) {
            [self calculateTuplet:&theData];
            theData2.tuplet = currentTuplet2.numNotes;
            theData2.inTimeOf = currentTuplet2.inTimeNum;
        }
    }
    else {
        theData.tuplet = 1;
        theData.inTimeOf = 1;
    }
    theImage = [[NWNote alloc] init];
    nType = [self calcNoteTypeFrom:currentDur :&dots];
    if (nType) {
        [theImage setRoutineCode:nType];
        adjustedDur = durRound(realDur * theData.inTimeOf / theData.tuplet);
        [theImage setNADuration:adjustedDur];
        [theImage setTupletValue:theData.tuplet];
        [theImage setInTimeOf:theData.inTimeOf];
        [theImage setTuplet2:theData2.tuplet];
        [theImage setInTimeOf2:theData2.inTimeOf];
        [theImage setDotted:dots];
        [theImage setPointSize:[score currentImageSize]];
        [theImage setStaffAssoc:nil];
        [theImage setImageID:[score nextID]];
        [theImage setNAScore:score];
        steps = stepsFromBase(pitch, TREBLECLEF);
        [theImage setSteps:steps];
        acc = accFromKeyNum(pitch, [theImage steps],TREBLECLEF);
        if (tempermentValue == 8 && eTone) {
            acc = adjustAccForEighthTones(acc, eTone, &pitch);
        }
        else if (tempermentValue == 4 && qTone) {
            acc = adjustAccForQuarterTones(acc, qTone, &pitch);
        }
        [theImage setKeyNote:pitch];
        [theImage setAccidental:acc];
        [theImage setPasteOffset:beatPos];
        [theImage setClef:TREBLECLEF];
        [theImage setMeasureNum:0];
        [theImage setVoiceNum:currentStaff * 3];
        [theImage setSaveStaffNum:currentStaff];
        [pasteList addObject:theImage];
        if (tupletOpen) [tupletList addObject:theImage];
        if (tuplet2Open) [tuplet2List addObject:theImage];
        if (tieOpen) [tieList addObject:theImage];
        if (currentDur < OM_QUARTER_DUR)  [[beamList lastObject] addObject:theImage];
        else [self checkForBeam];
        lastNote = theImage;
    }
    //	return adjustedDur;
    return realDur * theData.inTimeOf / theData.tuplet;
}
/********************/
- (float)buildRestWithCurrentData:(ScoreView *)score
{
    NWRest *theImage = [[NWRest alloc] init];
    int rType;
    int dots = 0;
    float adjustedDur;
    float realDur = (currentDur / OM_FLOATQUARTER);
    noteData theData;
    noteData theData2;
    adjustedDur = realDur;
    theData.duration = realDur;
    theData2.tuplet = 1;
    theData2.inTimeOf = 1;
    if (tupletOpen) {
        theData.tuplet = currentTuplet.numNotes;
        theData.inTimeOf = currentTuplet.inTimeNum;
        if (tuplet2Open) {
            [self calculateTuplet:&theData ];
            theData2.tuplet = currentTuplet2.numNotes;
            theData2.inTimeOf = currentTuplet2.inTimeNum;
        }
    }
    else {
        theData.tuplet = 1;
        theData.inTimeOf = 1;
    }
    rType = [self calcRestTypeFrom:currentDur :&dots];
    if (rType) {
        [theImage setRoutineCode:rType];
        adjustedDur = durRound(realDur * theData.inTimeOf / theData.tuplet);
        [theImage setNADuration:adjustedDur];
        [theImage setTupletValue:theData.tuplet];
        [theImage setInTimeOf:theData.inTimeOf];
        [theImage setTuplet2:theData2.tuplet];
        [theImage setInTimeOf2:theData2.inTimeOf];
        [theImage setDotted:dots];
        [theImage setPointSize:[score currentImageSize]];
        [theImage setStaffAssoc:nil];
        [theImage setImageID:[score nextID]];
        [theImage setNAScore:score];
        [theImage setPasteOffset:beatPos];
        [theImage setMeasureNum:0];
        [theImage setVoiceNum:currentStaff * 3];
        [theImage setSteps:REST_DEFAULT_STEPS];
        [theImage setSaveStaffNum:currentStaff];
        [pasteList addObject:theImage];
        if (tupletOpen) [tupletList addObject:theImage];
        if (tuplet2Open) [tuplet2List addObject:theImage];
        if (currentDur < OM_QUARTER_DUR)  [[beamList lastObject] addObject:theImage];
        else [self checkForBeam];
    }
    //	return adjustedDur;
    return realDur * theData.inTimeOf / theData.tuplet;
}
/********************/
- (void)buildTupletWithCurrentData:(ScoreView *)score
{
    NWTuplet *theImage;
    id note;
    NSEnumerator *enum1 = [tupletList objectEnumerator];
    if ([tupletList count] > 1) {
        theImage = [[NWTuplet alloc] init];
        [theImage setRoutineCode:TUPLET];
        [theImage setPointSize :[(NWTuplet *)[tupletList objectAtIndex:0] pointSize]];
        [theImage setStartNote:[tupletList objectAtIndex:0]];
        [theImage setEndNote:[tupletList lastObject]];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        while ((note = [enum1 nextObject])) {
            [note setTupletImage:theImage];
            [theImage insertNoteInList:note];
        }
        [theImage setTupletValues:currentTuplet.numNotes :currentTuplet.inTimeNum];
        note = [tupletList objectAtIndex:0];
        [theImage setVoiceNum:[note voiceNum]];
        [theImage setMeasureNum:[note measureNum]];
        [theImage setBeatPos:[note beatPos]];
        [theImage setStaffAssoc:[note staffAssoc]];
        [note setDrawsTuplet:YES];
        if (currentTuplet.inTimeNum == 2 || currentTuplet.inTimeNum == 4 || currentTuplet.inTimeNum == 8 ||
            currentTuplet.inTimeNum == 16 || currentTuplet.inTimeNum == 32) {}
        else [theImage toggleShowRatio];
        [pasteList addObject:theImage];
    }
    [tupletList removeAllObjects];
}
/********************/
- (void)buildNestedTupletWithCurrentData:(ScoreView *)score
{
    NWTuplet *theImage;
    id note;
    NSEnumerator *enum1 = [tuplet2List objectEnumerator];
    if ([tuplet2List count] > 1) {
        theImage = [[NWTuplet alloc] init];
        [theImage setRoutineCode:TUPLET];
        [theImage setPointSize :[(NWTuplet *)[tuplet2List objectAtIndex:0] pointSize]];
        [theImage setStartNote:[tuplet2List objectAtIndex:0]];
        [theImage setEndNote:[tuplet2List lastObject]];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        while ((note = [enum1 nextObject])) {
            [note setTupletImage2:theImage];
            [theImage insertNoteInList:note];
        }
        [theImage setTupletValues:currentTuplet2.numNotes :currentTuplet2.inTimeNum];
        note = [tuplet2List objectAtIndex:0];
        [theImage setVoiceNum:[note voiceNum]];
        [theImage setMeasureNum:[note measureNum]];
        [theImage setBeatPos:[note beatPos]];
        [theImage setStaffAssoc:[note staffAssoc]];
        [theImage setIsNested:YES];
        [note setDrawsTuplet2:YES];
        if (currentTuplet2.inTimeNum == 2 || currentTuplet2.inTimeNum == 4 || currentTuplet2.inTimeNum == 8 ||
            currentTuplet2.inTimeNum == 16 || currentTuplet2.inTimeNum == 32) {}
        else [theImage toggleShowRatio];
        [pasteList addObject:theImage];
    }
    [tuplet2List removeAllObjects];
}
/********************/
- (BOOL)isAValidNote:(int)pitch
{
    int counter = 0;
    while (tieArray[counter] != 0) {
        if (pitch == tieArray[counter++]) return YES;
    }
    return NO;
}
/********************/
- (void)buildTieWithCurrentData
{
    register int i, j;
    id image1, image2;
    if ([tieList count] > 1) {
        for (i = 0; i < [tieList count]-1; i++) {
            image1 = [tieList objectAtIndex:i];
            if (isAnyNote ([image1 routineCode])) {
                if ([self isAValidNote:[image1 keyNote]]) {
                    for (j = i+1; j < [tieList count]; j++) {
                        image2 = [tieList objectAtIndex:j];
                        if (isAnyNote ([image2 routineCode])) {
                            if (([image1 keyNote] == [image2 keyNote] &&
                                 [image1 voiceNum] == [image2 voiceNum] )) {
                                [image1 setTiedTo:image2];
                                [image2 setTiedFrom:image1];
                                [image1 setStartsTie:YES];
                                [image2 setEndsTie:YES];
                                [image2 calcAcc];
                                [image1 setDottedTie:[CONTROLLER getTieType]];
                                break;
                            }
                        }
                    }
                }
            }
        }
    }
    [tieList removeAllObjects];
}
/********************/
- (void)checkForBeam
{
    NSMutableArray *cList = [beamList lastObject];
    if ([cList count] < 2) {
        [cList removeAllObjects];
        return;
    }
    else {
        [beamList addObject:[[NSMutableArray alloc] initWithCapacity:4]];
    }
}
/********************/
- (void)openPoly
{
    currentDur = 0;
    currentNote = 0;
    currentVoice = -1;
    currentStaff = -1;
    polyOpen = YES;
    tempermentValue = 2;
    eventNumber = -1;
    currentMeasure = -1;
    meterNumerator = 4;
    meterDenominator = OM_QUARTER_DUR;
    meterWhich = 0;
    currentTuplet.numNotes = 0;
    currentTuplet.noteDur = 0;
    currentTuplet.inTimeNum = 0;
    currentTuplet.inTimeDur = 0;
    currentTuplet2.numNotes = 0;
    currentTuplet2.noteDur = 0;
    currentTuplet2.inTimeNum = 0;
    currentTuplet2.inTimeDur = 0;
    tupletWhich = 0;
    beatPos = 0.0;
    lastDuration = 0.0;
    precisePos = 0.0;
    adjustForNestedTuplet = NO;
    [beamList addObject:[[NSMutableArray alloc] initWithCapacity:4]];
    [numeratorList removeAllObjects];
    [denominatorList removeAllObjects];
    lastNote = nil;
}
/**************************************/
- (void)closePoly
{
    polyOpen = NO;
    [self checkForBeam];
}
/**************************************/
- (void)openTemperment
{
    tempermentOpen = YES;
}
/**************************************/
- (void)closeTemperment
{
    tempermentOpen = NO;
}
/**************************************/
- (void)openMeasure
{
    measureOpen = YES;
    currentMeasure++;
}
/**************************************/
- (void)closeMeasure
{
    measureOpen = NO;
    [self checkForBeam];
}
/**************************************/
- (void)openMeter
{
    meterOpen = YES;
    meterWhich = 0;
    meterNumerator = 4;
    meterDenominator = OM_QUARTER_DUR;
}
/**************************************/
- (void)closeMeter
{
    meterOpen = NO;
}
/**************************************/
- (void)openVoice
{
    voiceOpen = YES;
    currentVoice++;
    currentStaff++;
    currentMeasure = -1;
    beatPos = 0.0;
    precisePos = 0.0;
}
/**************************************/
- (void)closeVoice
{
    voiceOpen = NO;
}
/**************************************/
- (void)openTuplet
{
    if (tupletOpen) {
        tuplet2Open = YES;
        tupletWhich = 0;
        currentTuplet2.numNotes = 0;
        currentTuplet2.noteDur = 0;
        currentTuplet2.inTimeNum = 0;
        currentTuplet2.inTimeDur = 0;
        adjustForNestedTuplet = YES;
    }
    else {
        tupletOpen = YES;
        tupletWhich = 0;
        currentTuplet.numNotes = 0;
        currentTuplet.noteDur = 0;
        currentTuplet.inTimeNum = 0;
        currentTuplet.inTimeDur = 0;
    }
}
/**************************************/
- (void)closeTuplet:(ScoreView *)score
{
    if (tuplet2Open) {
        tuplet2Open = NO;
        [self buildNestedTupletWithCurrentData:score];
    }
    else {
        [self buildTupletWithCurrentData:score];
        tupletOpen = NO;
        adjustForNestedTuplet = NO;
    }
}
/**************************************/
- (void)openDuration
{
    durationOpen = YES;
    currentDur = 256;
}
/**************************************/
- (void)closeDuration
{
    durationOpen = NO;
}
/**************************************/
- (void)openBreak
{
    [self checkForBeam];
}
/**************************************/
- (void)openNote
{
    noteOpen = YES;
    eventNumber++;
    currentNote = 0;
}
/**************************************/
- (void)closeNote:(ScoreView *)score
{
    lastDuration = [self buildNoteWithCurrentData:score];
    if (justOpened) {
        tieArray[tieOpen-1] = [lastNote keyNote];
        tieArray[tieOpen] = 0;
        justOpened = NO;
    }
    if (tieOpen == -1) {
        tieOpen = 0;
        [self buildTieWithCurrentData];
    }
}
/**************************************/
- (void)openRest
{
    eventNumber++;
    restOpen = YES;
}
/**************************************/
- (void)closeRest:(ScoreView *)score
{
    restOpen = NO;
    lastDuration = [self buildRestWithCurrentData:score];
    precisePos += lastDuration;
    beatPos = smartDurRound(precisePos);
    
}
/**************************************/
- (void)openChord
{
    chordOpen = YES;
}
/**************************************/
- (void)closeChord
{
    chordOpen = NO;
    precisePos += lastDuration;
    beatPos = smartDurRound(precisePos);
}
/**************************************/
- (void)openTie
{
    tieOpen++;
    justOpened = YES;
}
/**************************************/
- (void)closeTie
{
    tieOpen--;
    if (tieOpen == 0) tieOpen = -1;
}
/**************************************/
- (void)continueTie
{
}
/**************************************/
- (void)distributeValue:(int)val
{
    if (!polyOpen) return;
    if (tempermentOpen) {
        tempermentValue = val;
    }
    else if (meterOpen) {
        switch (meterWhich) {
            case 0: meterNumerator = val;
                if (currentVoice == 0) {
                    [numeratorList addObject:[NSNumber numberWithInteger:val]];
                    
                }
                
                meterWhich++;
                break;
            case 1: meterDenominator = val;
                if (currentVoice == 0) {
                    [denominatorList addObject:[NSNumber numberWithInteger:val]];
                    
                }
                meterWhich++;
                break;
        }
    }
    else if (tuplet2Open) {
        switch (tupletWhich) {
            case 0: currentTuplet2.numNotes = val;
                tupletWhich++;
                break;
            case 1: currentTuplet2.noteDur = val;
                tupletWhich++;
                break;
            case 2: currentTuplet2.inTimeNum = val;
                tupletWhich++;
                break;
            case 3: currentTuplet2.inTimeDur = val;
                tupletWhich++;
                break;
            case 4:
                if (durationOpen) {
                    currentDur = val;
                }
                else if (noteOpen) {
                    currentNote = val;
                }
        }
    }
    else if (tupletOpen) {
        switch (tupletWhich) {
            case 0: currentTuplet.numNotes = val;
                tupletWhich++;
                break;
            case 1: currentTuplet.noteDur = val;
                tupletWhich++;
                break;
            case 2: currentTuplet.inTimeNum = val;
                tupletWhich++;
                break;
            case 3: currentTuplet.inTimeDur = val;
                tupletWhich++;
                break;
            case 4:
                if (durationOpen) {
                    currentDur = val;
                }
                else if (noteOpen) {
                    currentNote = val;
                }
        }
    }
    else if (durationOpen) {
        currentDur = val;
    }
    else if (noteOpen) {
        currentNote = val;
    }
    
}
/**************************************/

- (void)doParsingWith:(NSString *)p :(ScoreView *)score
{
    int value;
    if ([p isEqualToString:@"<POLY>"]) [self openPoly];
    else if ([p isEqualToString:@"</POLY>"]) [self closePoly];
    else if ([p isEqualToString:@"<VOICE>"]) [self openVoice];
    else if ([p isEqualToString:@"</VOICE>"]) [self closeVoice];
    else if ([p isEqualToString:@"<TEMPERAMENT>"]) [self openTemperment];
    else if ([p isEqualToString:@"</TEMPERAMENT>"]) [self closeTemperment];
    else if ([p isEqualToString:@"<TEMPERMENT>"]) [self openTemperment];
    else if ([p isEqualToString:@"</TEMPERMENT>"]) [self closeTemperment];
    else if ([p isEqualToString:@"<METER>"]) [self openMeter];
    else if ([p isEqualToString:@"</METER>"]) [self closeMeter];
    else if ([p isEqualToString:@"<MEASURE>"]) [self openMeasure];
    else if ([p isEqualToString:@"</MEASURE>"]) [self closeMeasure];
    else if ([p isEqualToString:@"TS"]) [self openTie];
    else if ([p isEqualToString:@"TE"]) [self closeTie];
    else if ([p isEqualToString:@"TC"]) [self continueTie];
    else if ([p isEqualToString:@"<BR>"]) [self openBreak];
    else if ([p isEqualToString:@"<C>"]) [self openChord];
    else if ([p isEqualToString:@"</C>"])[self  closeChord];
    else if ([p isEqualToString:@"<N>"]) [self openNote];
    else if ([p isEqualToString:@"</N>"]) [self closeNote:score];
    else if ([p isEqualToString:@"<D>"]) [self openDuration];
    else if ([p isEqualToString:@"</D>"]) [self closeDuration];
    else if ([p isEqualToString:@"<R>"]) [self openRest];
    else if ([p isEqualToString:@"</R>"]) [self closeRest:score];
    else if ([p isEqualToString:@"<TP>"]) [self openTuplet];
    else if ([p isEqualToString:@"</TP>"]) [self closeTuplet:score];
    else if ([p isEqualToString:@"TS</N>"]) {
        [self openTie];
        [self closeNote:score];
    }
    else if ([p isEqualToString:@"TE</N>"]) {
        [self closeTie];
        [self closeNote:score];
    }
    else if ([p isEqualToString:@"TC</N>"]) {
        [self continueTie];
        [self closeNote:score];
    }
    else if ([self isAnInterger:p]) {
        [tf setStringValue:p];
        value = [tf intValue];
        [self distributeValue:value];
    }
    
}
/**************************************/
- (BOOL)isAnInterger:(NSString *)p
{
    int i;
    NSUInteger len = [p length];
    for (i = 0; i < len; i++) {
        if ([p characterAtIndex:i] < 48 || [p characterAtIndex:i] > 57) return NO;
    }
    return YES;
}
/**************************************/
- (void)performThePaste:(ScoreView *)score
{
    if ([pasteList count]) {
        if (includeTimeSigs) {
            NSInteger num = 0;
            int denom = 0;
            NSInteger prevNum = 0;
            int prevDenom = 0;
            int mCounter = 0;
            while ([numeratorList count] > mCounter && [denominatorList count] > mCounter) {
                num = [[numeratorList objectAtIndex:mCounter] integerValue];
                denom = OM_FULL_MEASURE / [[denominatorList objectAtIndex:mCounter] integerValue];
                
                if (mCounter < [[score mInfoList] count] - 1) {
                    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:mCounter];
                    if ([mInfo numBeats] != num || [mInfo typeBeats] != denom) {
                        [[CONTROLLER formatter] omChangeTSig:mCounter :(int)num :denom :score];
                    }
                }
                else {
                    [[CONTROLLER formatter] omChangeTSig:mCounter :(int)num :denom :score];
                }
                if (num != prevNum || denom != prevDenom) {
                    [score buildTimeSigOn:mCounter ifNot:(int)num :denom];
                    prevNum = num;
                    prevDenom = denom;
                }
                mCounter++;
            }
        }
        [UNDOER setUndoType:ADD_PASTE];
        [EDITOR exactPasteImagesFromBeginning:pasteList inScore:score]; // exact paste the data...
        [EDITOR resetStems:pasteList];
        
        [self beamAllGroups:score];
        [EDITOR adjustNestedTuplets:pasteList];
        [EDITOR setRedrawMeasures:pasteList];
    }
}
/**************************************/
- (void)beamAllGroups:(ScoreView *)score
{
    NSMutableArray *localList;
    NSEnumerator *enum1 = [beamList objectEnumerator];		
    while ((localList = [enum1 nextObject])) {
        [EDITOR doSingleBeamWith:localList inScore:score];
        [self addRestStems:localList];
        [localList removeAllObjects];     
    }
    [beamList removeAllObjects];
}
/**************************************/
- (void)addRestStems:(NSMutableArray *)noteList
{
    NSEnumerator *enum1 = [noteList objectEnumerator];		
    id image;
    while ((image = [enum1 nextObject])) {
        if (isAnyRest([image routineCode])) {
            [image toggleStems];
        }
    }
}
/**************************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/****************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
    NSLog(@"DEALLOC OMConverter\n");
#endif	
    [numeratorList removeAllObjects];
    [denominatorList removeAllObjects];
}
/****************************************/
@end
