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

/************
CONTENTS OF FILE:
implementation of Chooser (subClass of Object)
*************/
/*********************************************************************/

#import "NWAll.h"
#import "NWBankChange.h"
#import "NWKeySwitch.h"
#import "NWControllerData.h"
#import "NWImportBPF.h"
#import "Click1.h"
#import "NWCodes.h"
#import "NWNoteWriterStaff.h"
#import "NWNoteWriterClef.h"
#import "NWNoteWriterAcc.h"
#import "NWNoteWriterBarline.h"
#import "NWNoteWriterTimeSig.h"
#import "NWNoteWriterGraphics.h"
#import "NWNoteWriterOrnament.h"
#import "NWNoteWriterDynamics.h"
#import "NWNoteWriterRest.h"
#import "NWNoteWriterNote.h"
#import "NWNoteWriterSlur.h"
#import "NWNoteWriterCurve.h"
#import "NWNoteWriterBeam.h"
#import "NWNoteWriterMultiBeam.h"
#import "NWNoteWriterSubBeam.h"
#import "NWNoteWriterText.h"
#import "NWFwdText.h"
#import "NWPFwdText.h"
#import "NWGFwdText.h"
#import "NWLFwdText.h"
#import "NWKillFwdText.h"
#import "NWCypher.h"
#import "CypherStruct.h"
#import "CypherView.h"
#import "NWAncient.h"
#import "AncientStruct.h"
#import "AncientView.h"
#import "NWTempoText.h"

/*********************************************************************/

@implementation Chooser

/*********************************************************************/
#define SCPAGE [SCORE page]
#define COM_MAX 64
#define COMMAND_LENGTH 24
#define DOTCONV_MUL 10.0
#define ONE_P_FIVE 15
#define ONE_P_ZERO 10
#define TWO_P_FIVE 25
#define ONE_DOT_VALUE 1.5
#define TWO_DOTS_VALUE 1.75
//#define TEXT_BELOW 9.0
#define TEXT_BELOW 9.0
#define TEXT_HEIGHT 18.0
#define GRACE_RELATIVE_SIZE .70
#define ROUND_ADJUST .0002
#define FWD_ABOVE 4.0
#define FWD_BELOW 12.0


enum {RESTTYPE, NOTETYPE};
/*********************************************************************/
char curCom[COMMAND_LENGTH];
//static char command[COM_MAX];
static float remainingDuration = 0.0;
static int accidental;
static id pasteImage = nil;

static id prevLyric = nil;
static id cImage = nil;
static durData gDurData;
static int midiNoteArray[32];
static int noteCount = 0;


/*********************************************************************/
- (id)init
{
    if (!(self = [super init])) return nil;
    clearCommand = YES;
    lastQKSteps = 4;
    return self;
}
/*******************************/
- (void)inputFromMidi:(int)keyNum
{
    [self noteFromClavier:keyNum];
}
/*******************************/
- (void)midiNotes:(NSMutableArray *)noteList
{
    register int i;
    NSRect updateRect;
    NWNote *firstImage = nil;
    NWNote *lastImage = nil;
    NWNote *nextNote = nil;
    id clavier = [controller clavier];
    
    ScoreView *score = SCORE;
    noteData aNoteData;
    if (!score) score = [controller getBackgroundScore];
	if (score) {
        [self parseCommand];
        noteCount = (int)[noteList count];
        [score setPreviousPos:[score beatCounter] :[score cMeasure]];
        for (i = 0; i < [noteList count]; i++) {
            midiNoteArray[i] = [[noteList objectAtIndex:i] intValue];  // now uses NSNumber
        }
        [self parseDuration];
        if (gDurData[0].baseDur > 0.0) {
            aNoteData.gStaffNum = [score gStaffNumber];
            aNoteData.beatPos = [score beatCounter];
            aNoteData.measure = [score cMeasure];
            aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
            aNoteData.slash = NO;
            aNoteData.headType = NORMAL_HEAD;
            aNoteData.tremolo = NO_TREM;
            aNoteData.tremOffset = NO_TREM_OFFSET;
            aNoteData.artic = nil;
			aNoteData.velocity = [controller currentVel];
            //[[controller editList] removeAllObjects];
            [score clearEditListAndUpdate];
            for (i = 0; i < noteCount; i++) {
                accidental = NOACC;
                aNoteData.keyNum = midiNoteArray[i];
                 firstImage = [self buildNoteFromData:&aNoteData];
                if (firstImage) {
                    [[controller editList] addObject:firstImage];
                    if ([clavier forceAccOn] &&
                        [clavier isBlackNote:aNoteData.keyNum]) {
                        [clavier checkClavierAccidental:firstImage];
                    }
                    [[score undoer] setUndoType:ADD_IMAGE];
                    [[score undoer] setNAScore:score];
                    [[score undoer] saveScorePositions:score];
                    [[score undoer] saveSingleImage:firstImage];
                    [score insertNewNote:firstImage];
                    lastImage = [self buildTiesFrom:firstImage];
                }
            }
            if (firstImage) {
                updateRect = [firstImage getEraseRect];
                nextNote = [firstImage tiedTo];
                while (nextNote) {
                    [[controller editList] addObject:nextNote];
                    nextNote = [nextNote tiedTo];
                }
                if ([[controller clavier] forceAccOn] && [[controller clavier]
                            isBlackNote:aNoteData.keyNum] && [firstImage tiedTo]) {
                    nextNote = [firstImage tiedTo];
                    do {
                        [[controller clavier] checkClavierAccidental:nextNote];
                        updateRect = NSUnionRect(updateRect, [nextNote getEraseRect]);
                        nextNote = [nextNote tiedTo];
                    } while (nextNote);
                }
            }
        }
        if (firstImage) {
            [[score documentView] setNeedsDisplayInRect:updateRect];
            [score incrementCursorPast:(lastImage ? lastImage : firstImage)];
        }
        clearCommand = YES;
    }
}
/*******************************/
- (void)autoRest
{
    id theImage = nil;
    id lastImage = nil;
    int rCode = [self check1Click];
    if (isANote(rCode)) {
        theImage = [self createImage:rCode +
            (DOUBLEWHOLEREST - DOUBLEWHOLENOTE)];
    }
    else if (isARest(rCode)) {
        theImage = [self createImage:rCode];
    }
    if (theImage) {
        [SCORE insertNewRest :theImage];
//        [[controller editList] removeAllObjects];
        [SCORE clearEditListAndUpdate];
        [[controller editList] addObject:theImage];
        lastImage = [self buildOtherRestsFrom:theImage inScore:SCORE];
        [SCORE incrementCursorPast:(lastImage ? lastImage : theImage)] ;
    }

    clearCommand = YES;
}
/*******************************/
- (float)durationFromChar:(char)theChar
{
    switch ((int)theChar) {
        case 'd': return 8.0; break;
        case 'w': return 4.0; break;
        case 'h': return 2.0; break;
        case 'q': return 1.0; break;
        case 'e': return 0.5; break;
        case 's': return 0.25; break;
        case 't': return 0.125; break;
        case 'x': return 0.0625; break;
		case 'z': return 0.03125; break;
   }
    return 0.0;
}
/*******************************/
- (float)restDurationFromChar:(char)theChar
{
    switch ((int)theChar) {
        case 'd': return 8.0; break;
        case 'w': return [[[SCORE mInfoList] objectAtIndex:[SCORE cMeasure]] fullMeasureDur]; break;
        case 'h': return 2.0; break;
        case 'q': return 1.0; break;
        case 'e': return 0.5; break;
        case 's': return 0.25; break;
        case 't': return 0.125; break;
        case 'x': return 0.0625; break;
        case 'z': return 0.03125; break;
        case 'v': return 4.0; break;		/*  this is the 4 beat rest */
    }
    return 0.0;
}
/*******************************/
/*******************************/
- (float)fillRemainderOfMeasure:(float)fullDur :(float *)cBeat :(int *)mNum :(int *)counter
{
	float rem2Dur;
	MeasureInfo *mInfo; 
	ScoreView *score = SCORE;
	NSMutableArray *mInfoList = [score mInfoList];
	float partDur = [self remainderOfMeasure:*mNum :*cBeat inScore:score];
	float dur = fullDur - partDur;
	float endBeat = [score roundCounter:*cBeat+partDur];
	gDurData[*counter].baseDur = partDur;
	while (partDur > 0.0) {
		mInfo = [mInfoList objectAtIndex:*mNum];
		rem2Dur = [mInfo getRemainderOfBeat:*cBeat :endBeat];
		gDurData[*counter].baseDur = rem2Dur;				
		if (*counter >= 1) {
			gDurData[*counter].tuplet = gDurData[*counter-1].tuplet;
			gDurData[*counter].inTimeOf = gDurData[*counter-1].tuplet;
		}
		*cBeat = [self nextBeatPos:*cBeat :rem2Dur :mNum  inScore:score];		
		*counter = *counter + 1;
		partDur = [score roundCounter:partDur - rem2Dur];
	}
	return dur;
}
/*******************************/
- (float)fillBeginningOfMeasure:(float)fullDur :(float *)cBeat :(int *)mNum :(int *)counter
{
	float rem2Dur;
	MeasureInfo *mInfo;
	ScoreView *score = SCORE;
	NSMutableArray *mInfoList = [score mInfoList];
	float partDur = fullDur;
	float dur = fullDur - partDur; // since the full duration is contained in this measures
	float endBeat = [score roundCounter:*cBeat+partDur];
	while (partDur > 0.0) {
		mInfo = [mInfoList objectAtIndex:*mNum];
		rem2Dur = [mInfo getDurToBeat:*cBeat :endBeat];
		gDurData[*counter].baseDur = rem2Dur;				
		if (*counter >= 1) {
			gDurData[*counter].tuplet = gDurData[*counter-1].tuplet;
			gDurData[*counter].inTimeOf = gDurData[*counter-1].tuplet;
		}
		*cBeat = [self nextBeatPos:*cBeat :rem2Dur :mNum inScore:score];		
		*counter = *counter + 1;
		partDur = [score roundCounter:partDur - rem2Dur];
	}
	return dur;
}
/***************/
- (int)checkTieRule:(int)tieRule :(int)counter :(int *)mNum :(float *)bPos
{   
	ScoreView *score = SCORE;
	NSMutableArray *mInfoList = [score mInfoList];
	float dur, cBeat, beatSize, endDur;
	if (tieRule == TIE_RULE_NONE) {
		return counter++;
	}
	else if (tieRule == TIE_RULE_BARLINE) {
		dur = gDurData[counter].baseDur;
		cBeat = [[mInfoList objectAtIndex:*mNum] realBeat:*bPos]; // this is a duration
		beatSize = [[mInfoList objectAtIndex:*mNum] getBeatSize];
		while (dur > 0.0) {
			endDur = [score roundCounter:cBeat+dur];
			if (![self inSameMeasure:endDur :*mNum inScore:score]) {		
				dur = [self fillRemainderOfMeasure:dur :&cBeat :mNum :&counter];				
			}
			else {
				dur = [self fillBeginningOfMeasure:dur :&cBeat :mNum :&counter];				
				dur = 0.0;
			}
		}
	}
	return counter;
}
/*************************************/
- (float)calcCompleteDuration:(int)type
{
    register int i = 0;
	int dots;
	float countingDur = 0.0;
	float baseDur, dur;
	while (curCom[i] != 0) {
		if (type == RESTTYPE)
			dur = [self restDurationFromChar:(curCom[i++])];
		else 
			dur = [self durationFromChar:(curCom[i++])];
		if (curCom[i] == '.') {
			if (curCom[i+1] == '.') {
				dots = 2; i += 2;
			}
			else {
				dots = 1; i++;
			}
		}
		else dots = 0;
		if (dots || dur > 0.0) {
			baseDur = dur;
			if (dots == 1) baseDur *= ONE_DOT_VALUE;
			else if (dots == 2) baseDur *= TWO_DOTS_VALUE;			
			gDurData[0].dots = 0;
			if ([controller tuplet]) {
				gDurData[0].tuplet = [controller tuplet];
				gDurData[0].inTimeOf = [controller inTimeOf];
			}
			else {
				if (curCom[i] == '2') {
					gDurData[0].tuplet = 2;
					gDurData[0].inTimeOf = 3;
					i++;
				}
				else if (curCom[i] == '3') {
					gDurData[0].tuplet = 3;
					gDurData[0].inTimeOf = 2;
					i++;
				}
				else if (curCom[i] == '4') {
					gDurData[0].tuplet = 4;
					gDurData[0].inTimeOf = 3;
					i++;
				}
				else if (curCom[i] == '5') {
					gDurData[0].tuplet = 5;
					gDurData[0].inTimeOf = 4;
					i++;
				}
				else if (curCom[i] == '6') {
					gDurData[0].tuplet = 6;
					gDurData[0].inTimeOf = 4;
					i++;
				}
				else if (curCom[i] == '7') {
					gDurData[0].tuplet = 7;
					gDurData[0].inTimeOf = 4;
					i++;
				}
				else if (curCom[i] == '8') {
					gDurData[0].tuplet = 8;
					gDurData[0].inTimeOf = 6;
					i++;
				}
				else if (curCom[i] == '9') {
					gDurData[0].tuplet = 9;
					gDurData[0].inTimeOf = 8;
					i++;
				}
				else if (curCom[i] == '1' && curCom[i+1] == '0') {
					gDurData[0].tuplet = 10;
					gDurData[0].inTimeOf = 8;
					i++;
					i++;
				}
				else if (curCom[i] == '1' && curCom[i+1] == '1') {
					gDurData[0].tuplet = 11;
					gDurData[0].inTimeOf = 8;
					i++;
					i++;
				}
				else if (curCom[i] == '1' && curCom[i+1] == '2') {
					gDurData[0].tuplet = 12;
					gDurData[0].inTimeOf = 8;
					i++;
					i++;
				}
				else if (curCom[i] == '1' && curCom[i+1] == '3') {
					gDurData[0].tuplet = 13;
					gDurData[0].inTimeOf = 8;
					i++;
					i++;
				}
				else if (curCom[i] == '1' && curCom[i+1] == '4') {
					gDurData[0].tuplet = 14;
					gDurData[0].inTimeOf = 8;
					i++;
					i++;
				}
				else if (curCom[i] == '1' && curCom[i+1] == '5') {
					gDurData[0].tuplet = 15;
					gDurData[0].inTimeOf = 8;
					i++;
					i++;
				}
				else {
					gDurData[0].tuplet = 1;
					gDurData[0].inTimeOf = 1;
				}
			}
			countingDur += baseDur;
		}
	}   
	return countingDur;
}
/*************************************/
- (void)parseDuration
{
	ScoreView *score = SCORE;
    register int i = 0;
    register int counter = 0;
    float dur;
    int dots;
    int type = (curCom[0] == 'r' ? RESTTYPE : NOTETYPE);
	int tieRule = [PREFERENCES tieRule];
    float beatPos = [score beatCounter];
    int mNum = [score cMeasure];
	if (tieRule != TIE_RULE_NONE && ![controller tuplet]) { 
		dur = [self calcCompleteDuration:type]; 
		gDurData[0].baseDur = dur;
		counter = [self checkTieRule:tieRule :counter :&mNum :&beatPos];
		gDurData[counter].baseDur = 0.0;
	}
	else {
		while (curCom[i] != 0 && counter < NUM_DUR_ELEMENTS - 1) {
			if (type == RESTTYPE)
				dur = [self restDurationFromChar:(curCom[i++])];
			else 	dur = [self durationFromChar:(curCom[i++])];
			if (curCom[i] == '.') {
				if (curCom[i+1] == '.') {
					dots = 2; i += 2;
				}
				else {
					dots = 1; i++;
				}
			}
			else dots = 0;
			if (dots || dur > 0.0) {
				gDurData[counter].baseDur = dur;
				gDurData[counter].dots = dots;
				if ([controller tuplet]) {
					gDurData[counter].tuplet = [controller tuplet];
					gDurData[counter].inTimeOf = [controller inTimeOf];
				}
				else {
					if (curCom[i] == '2') {
						gDurData[counter].tuplet = 2;
						gDurData[counter].inTimeOf = 3;
						i++;
					}
					else if (curCom[i] == '3') {
						gDurData[counter].tuplet = 3;
						gDurData[counter].inTimeOf = 2;
						i++;
					}
					else if (curCom[i] == '4') {
						gDurData[counter].tuplet = 4;
						gDurData[counter].inTimeOf = 3;
						i++;
					}
					else if (curCom[i] == '5') {
						gDurData[counter].tuplet = 5;
						gDurData[counter].inTimeOf = 4;
						i++;
					}
					else if (curCom[i] == '6') {
						gDurData[counter].tuplet = 6;
						gDurData[counter].inTimeOf = 4;
						i++;
					}
					else if (curCom[i] == '7') {
						gDurData[counter].tuplet = 7;
						gDurData[counter].inTimeOf = 4;
						i++;
					}
					else if (curCom[i] == '8') {
						gDurData[counter].tuplet = 8;
						gDurData[counter].inTimeOf = 6;
						i++;
					}
					else if (curCom[i] == '9') {
						gDurData[counter].tuplet = 9;
						gDurData[counter].inTimeOf = 8;
						i++;
					}
					else if (curCom[i] == '1' && curCom[i+1] == '0') {
						gDurData[counter].tuplet = 10;
						gDurData[counter].inTimeOf = 8;
						i++;
						i++;
					}
					else if (curCom[i] == '1' && curCom[i+1] == '1') {
						gDurData[counter].tuplet = 11;
						gDurData[counter].inTimeOf = 8;
						i++;
						i++;
					}
					else if (curCom[i] == '1' && curCom[i+1] == '2') {
						gDurData[counter].tuplet = 12;
						gDurData[counter].inTimeOf = 8;
						i++;
						i++;
					}
					else if (curCom[i] == '1' && curCom[i+1] == '3') {
						gDurData[counter].tuplet = 13;
						gDurData[counter].inTimeOf = 8;
						i++;
						i++;
					}
					else if (curCom[i] == '1' && curCom[i+1] == '4') {
						gDurData[counter].tuplet = 14;
						gDurData[counter].inTimeOf = 8;
						i++;
						i++;
					}
					else if (curCom[i] == '1' && curCom[i+1] == '5') {
						gDurData[counter].tuplet = 15;
						gDurData[counter].inTimeOf = 8;
						i++;
						i++;
					}					
					else {
						gDurData[counter].tuplet = 1;
						gDurData[counter].inTimeOf = 1;
					}
				}
				counter++;
			}
			
		}
		gDurData[counter].baseDur = 0.0;
	}
}
/*******************************/
#define _PERIOD 46
#define _AMPERSAND 38
/*******************************/
- (int)searchForDots
{
    int i;
    int count = 0;
    for (i = 0; i < COMMAND_LENGTH; i++) {
        if (curCom[i] == _PERIOD) count++;
    }
    return count;
}
/*******************************/
#define MAX_NUM_SIZE 2
enum {NUM,DENOM};
/*******************************/
- (void)parseTimeSig:(int *)n :(int *)d
{
    BOOL mode = NUM;
    int tsCount = 0;
    int counter = 0;
//    int num = 0;
    int i = 0;
    char cVal[6] = {0,0,0,0,0,0};  
    while (curCom[i] && tsCount < 3) {
        if (curCom[i] == '/') {
            switch (tsCount) {
                case 0: *n = atoi(cVal); break;
                case 1: *n += atoi(cVal) * TSTWO_MULT; break;
                case 2: *n += atoi(cVal) * TSTHREE_MULT; break;
            }
            mode = DENOM;
            counter = 0;
            cVal[0] = 0;
        }
        else if (curCom[i] == '+') {
            switch (tsCount) {
                case 0: *d = atoi(cVal); break;
                case 1: *d += atoi(cVal) * TSTWO_MULT; break;
                case 2: *d += atoi(cVal) * TSTHREE_MULT; break;
            }
            mode = NUM;
            tsCount++;
            counter = 0;
            cVal[0] = 0;
        }
        else {
            cVal[counter++] = curCom[i];
            cVal[counter] = 0;
        }
        i++;
    }
    if (counter) {
        if (mode == NUM) {
            switch (tsCount) {
                case 0: *n = atoi(cVal); break;
                case 1: *n += atoi(cVal) * TSTWO_MULT; break;
                case 2: *n += atoi(cVal) * TSTHREE_MULT; break;
            }
        }
        else {
            switch (tsCount) {
                case 0: *d = atoi(cVal); break;
                case 1: *d += atoi(cVal) * TSTWO_MULT; break;
                case 2: *d += atoi(cVal) * TSTHREE_MULT; break;
            }
        }
    }
}
/*******************************/
- (int)getNumerator
{
    char num[MAX_NUM_SIZE + 1] = {0,0,0};
    int counter, i;
    counter = 0;
    for (i = 0; i < COMMAND_LENGTH; i++) {
        if (counter >= MAX_NUM_SIZE || curCom[i] == '/' || curCom[i] == 0)
            return atoi(num);
        else if (curCom[i] >= '0' && curCom[i] <= '9')
            num[counter++] = curCom[i];
    }
    return atoi(num);
}
/*******************************/
- (int)getDenominator
{
    char num[MAX_NUM_SIZE + 1] = {0,0,0};
    int i, j, counter;
    i = counter = 0;
    while (curCom[i] != 0 && curCom[i] != '/') i++;
    if (curCom[i] == 0) return 0;
    for (j = i; j < COMMAND_LENGTH; j++) {
        if (counter >= MAX_NUM_SIZE || curCom[j] == 0) return atoi(num);
        else if (curCom[j] >= '0' && curCom[j] <= '9')
            num[counter++] = curCom[j];
    }
    return atoi(num);
}
/*******************************/
- (int)check1Click
{
    [self parseCommand];
    if (curCom[0] > ' ' && curCom[0] < _DEL) {
        return (*click1Array[curCom[0] - ' '])();
    }
    return 0;
}
/*******************************/
- (void)passCommand:(NSString *)addCommand
{
    if (clearCommand) [self setCommand:addCommand];
    else [self addCommand:addCommand];
}
/*******************************/
- (void)addCommand:(NSString *)newCommand
{
    NSMutableString *oldString = [NSMutableString stringWithString:[[controller commandOutlet] stringValue]];
    [oldString appendString:newCommand];
    [[controller commandOutlet] setStringValue:oldString];
    [self parseCommand];
    clearCommand = NO;
}
/*******************************/
- (void)setCommand:(NSString *)newCommand
{
    [[controller commandOutlet] setStringValue:newCommand];
    [self parseCommand];
    clearCommand = NO;
}
/*******************************/
static int saveMod;
/*******************************/
- (void)processKey:(NSEvent *)theEvent
{
	NSString *eventString = [theEvent characters];
    int theChar = 0;
    int modChar = 0;
    if ([eventString length]) theChar = [eventString characterAtIndex:0];
    modChar = [[theEvent charactersIgnoringModifiers] characterAtIndex:0];
    NSString *currentString;
    NSString *newString;
    if (clearCommand && theChar != _SPACE && theChar != _TAB && theChar != _CR 
        && theChar != _ESC) {   
        [[controller commandOutlet] setStringValue:@""];        
    }
    currentString = [[controller commandOutlet] stringValue];
    if ((theChar == _BS) || (theChar == _DEL)) {
        if ([currentString length] > 0) {
            [[controller commandOutlet] setStringValue:
            [currentString substringToIndex:[currentString length] - 1]];
        }
    }
    else if (theChar == _CR) [self processReturn];
    else if (theChar == _TAB) [self processTab];
    else if (theChar == _ESC) [controller incrementVoice];
    else if (theChar == _SPACE && !([theEvent modifierFlags] & NSEventModifierFlagOption) && !([theEvent modifierFlags] & NSEventModifierFlagCommand)){
        if ([theEvent modifierFlags] & NSEventModifierFlagShift)
            [SCORE scoreNextSubBeat:ARROW_UP];
        else
            [SCORE scoreNextSubBeat:ARROW_DOWN];
        return;
    }
    else if (theChar == 0 && [theEvent modifierFlags] & NSEventModifierFlagOption) {
        saveMod = modChar;
    }
    else {
        if (saveMod) {
            newString = [currentString stringByAppendingString:[self createAccentString:theChar]];
        }
        else {
            newString = [currentString stringByAppendingString:eventString];
            if ([newString length] == 1) [controller setPalette:newString];
            else if ([newString length] == 2) [controller setPalette2:newString];
            else [controller clearPalette];
        }
        saveMod = 0;
        [[controller commandOutlet] setStringValue:newString];
        [self parseCommand];
        clearCommand = NO;
    }
    if ([controller cypherView]) [[controller cypherView] passMessage:&(curCom[0])];
}
/*******************************/
- (NSString *)createAccentString:(int)theChar
{
/*
 if (saveMod == 'e') {
        switch (theChar) {
            case 'e': return @"é";
            case 'i': return @"í";
            case 'u': return @"ú";
            case 'o': return @"ó";
            case 'a': return @"á";
            case 'E': return @"É";
            case 'I': return @"Í";
            case 'U': return @"Ú";
            case 'O': return @"Ó";
            case 'A': return @"Á";
            default: return [NSString stringWithFormat:@"%c%c",'´',theChar];
        }
    }
    else if (saveMod == 'i') {
	switch (theChar) {
            case 'e': return @"ê";
            case 'i': return @"î";
            case 'u': return @"û";
            case 'o': return @"ô";
            case 'a': return @"â";
            case 'E': return @"Ê";
            case 'I': return @"Î";
            case 'U': return @"Û";
            case 'O': return @"Ô";
            case 'A': return @"Â";
            default: return [NSString stringWithFormat:@"%c%c",'ˆ',theChar];
        }
    }
    else if (saveMod == 'u') {
	switch (theChar) {
            case 'e': return @"ë";
            case 'i': return @"ï";
            case 'u': return @"ü";
            case 'o': return @"ö";
            case 'a': return @"ä";
            case 'y': return @"ÿ";
            case 'E': return @"Ë";
            case 'I': return @"Ï";
            case 'U': return @"Ü";
            case 'O': return @"Ö";
            case 'A': return @"Ä";
            case 'Y': return @"Ÿ";
           default: return [NSString stringWithFormat:@"%c%c",'¨',theChar];
        }
    }
    else if (saveMod == '`') {
	switch (theChar) {
            case 'e': return @"è";
            case 'i': return @"ì";
            case 'u': return @"ù";
            case 'o': return @"ò";
            case 'a': return @"à";
            case 'E': return @"È";
            case 'I': return @"Ì";
            case 'U': return @"Ù";
            case 'O': return @"Ò";
            case 'A': return @"À";
            default: return [NSString stringWithFormat:@"%c%c",'`',theChar];
        }
    }
    else if (saveMod == 'n') {
	switch (theChar) {
            case 'n': return @"ñ";
            case 'a': return @"ã";
            case 'o': return @"õ";
            case 'N': return @"Ñ";
            case 'O': return @"Õ";
            case 'A': return @"Ã";
            default: return [NSString stringWithFormat:@"%c%c",'˜',theChar];
        }
    }
*/
    return [NSString stringWithFormat:@"%c",theChar];
}
/*******************************/
- (void)processReturn
{
    NSString *cString = [[controller commandOutlet] stringValue];
    [self parseCommand];
    if ([cString characterAtIndex:0] == 0) {
        [self processTab];
    }
    else if ([SCORE whatFlag] == INSERT_LYRICS) {
        [self createLyricFrom:cString];
        [self processTab];
    }
    else if ([cString characterAtIndex:0] == 'L') {
        [self createLyricFrom:[cString substringFromIndex:1]];
        [self processTab];
    }
    else if ([cString characterAtIndex:0] == 'F') {
        [self createFiguredBassFrom:[cString substringFromIndex:1]];
        [self processTab];
    }
    clearCommand = YES;
}
/*******************************/
- (void)processTab
{
    if ([controller shouldMoveToGraphicNotes]) [SCORE moveToNextGraphicNote];
    else [SCORE moveToNextNote];
}
/*******************************/
- (void)parseCommand
{
    int i;
//    const char *current = [[[controller commandOutlet] stringValue] cString];
	NSString *current = [[controller commandOutlet] stringValue];
    for (i = 0; i < COMMAND_LENGTH; i++) curCom[i] = 0;
    if (current && [current length] > 0) {
        for (i = 0; i < COMMAND_LENGTH && i < [current length]; i++) {
            curCom[i] = (char)[current characterAtIndex:i];
        }
    }
}
/*******************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/*******************************/
- (void)setQKSteps:(int)newValue
{
    lastQKSteps = newValue;
}
/*******************************/

// set arrow editing in editor to update lastQKSteps
// cause - and + keys to alter the accidentals (- decrements + increments)
// also setup a preference to enable/disable quickkeys
/*
    if (process == PLAYSCORE) [[score controller] playScore:self];
    else if (process == ADDFLAT) [[score editor] editAddAccidental:-1];
    else if (process == ADDNATURAL) [[score editor] editAddAccidental:0];
    else if (process == ADDSHARP) [[score editor] editAddAccidental:1];
*/
- (void)enterQuickKey:(int)kCode :(NSEvent *)theEvent
{
    int steps = 0;
    if (kCode >= 83 && kCode <= 92) {
        steps = kCode - 83;
        if (steps > 7) steps--;
        if ([theEvent modifierFlags] & NSEventModifierFlagShift) steps = -steps;       
        lastQKSteps += steps;
        [self noteFromQuickKeys:lastQKSteps];
    }
    else if (kCode == 82) [self autoRest];
    else if (kCode == 78) [[controller editor] rotateAccidental:-1];
    else if (kCode == 69) [[controller editor] rotateAccidental:1];
}
/*******************************/
- (void)noteFromQuickKeys:(int)newSteps
{
    noteData aNoteData;
    NSRect updateRect;
    NWNote *firstImage = nil;
    NWNote *lastImage = nil;
    NWNote *nextNote;
    ScoreView *score = SCORE;
    float saveBeatPos = [score beatCounter];
    int saveMeasure = [score cMeasure];
    NSPoint quickLocation;
    NWStaff *cStaff;
    int keyNum = 0;
#ifdef NA_VERSION_2
    if ([controller alignmentOn]) {
#else
    if ([score alignmentOn]) {
#endif
        cStaff = [[score vABar] currentStaff];
        quickLocation.x = [[score vABar] vAPosX];
        quickLocation.y = [cStaff y1] + (newSteps * [cStaff staffSpace]);
        [self collectPoints:quickLocation];
        accidental = NOACC;
        [self parseDuration];
        if (gDurData[0].baseDur > 0.0) {
            aNoteData.gStaffNum = [score gStaffNumber];
            aNoteData.keyNum = 0;
            aNoteData.velocity = [controller currentVel];
            aNoteData.beatPos = [score beatCounter];
            aNoteData.measure = [score cMeasure];
            aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
            aNoteData.slash = NO;
            aNoteData.headType = NORMAL_HEAD;
            aNoteData.tremolo = NO_TREM;
            aNoteData.tremOffset = NO_TREM_OFFSET;
            aNoteData.artic = nil;
            firstImage = [self buildNoteFromData:&aNoteData];
            if (firstImage) {
                keyNum = [firstImage keyNote];
                [[controller player] playSingleNote:keyNum for:0.25 inScore:score];
                [score clearEditListAndUpdate];
                [[controller editList] addObject:firstImage];
                [[score undoer] setUndoType:ADD_IMAGE];
                [[score undoer] setNAScore:score];
                [[score undoer] saveScorePositions:score];
                [[score undoer] saveSingleImage:firstImage];
                [score insertNewNote:firstImage];
                updateRect = [firstImage getEraseRect];
                lastImage = [self buildTiesFrom:firstImage];
                [score setPreviousPos:saveBeatPos :saveMeasure];
                nextNote = [firstImage tiedTo];
                while (nextNote) {
                    [[controller editList] addObject:nextNote];
                    nextNote = [nextNote tiedTo];
                }
            }
        }
        if (firstImage) {
            [[score documentView] setNeedsDisplayInRect:updateRect];
            [score incrementCursorPast:(lastImage ? lastImage : firstImage)];
            clearCommand = YES;
//            if (keyNum) [[controller player] lastNoteOffInScore:score];
        }
    }
}
/*******************************/
- (int)graceTypeFromDuration:(float)duration
{
	if (duration >= 4.0) return GRACEWHOLENOTE;
	else if (duration >= 2.0) return GRACEHALFNOTE;
	else if (duration >= 1.0) return GRACEQUARTERNOTE;
	else if (duration >= 0.5) return GRACEEIGHTHNOTE;
	else if (duration >= 0.25) return GRACESIXTEENNOTE;
	else if (duration >= 0.125) return GRACETHIRTYNOTE;
	else if (duration >= 0.0625) return GRACESIXTYNOTE;
	else return GRACEONETWENTYNOTE;
}
/*******************************/
- (int)graceRestTypeFromDuration:(float)duration
{
	if (duration >= 4.0) return GRACEWHOLEREST;
	else if (duration >= 2.0) return GRACEHALFREST;
	else if (duration >= 1.0) return GRACEQUARTERREST;
	else if (duration >= 0.5) return GRACEEIGHTHREST;
	else if (duration >= 0.25) return GRACESIXTEENREST;
	else if (duration >= 0.125) return GRACETHIRTYREST;
	else if (duration >= 0.0625) return GRACESIXTYREST;
	else return GRACEONETWENTYREST;
}
/*******************************/
- (int)restTypeFromDuration:(float)duration
{
	if (duration >= 4.0) return WHOLEREST;
	else if (duration >= 2.0) return HALFREST;
	else if (duration >= 1.0) return QUARTERREST;
	else if (duration >= 0.5) return EIGHTHREST;
	else if (duration >= 0.25) return SIXTEENREST;
	else if (duration >= 0.125) return THIRTYREST;
	else if (duration >= 0.0625) return SIXTYREST;
	else return ONETWENTYREST;
}
/*******************************/
- (void)addExternalText:(float)bPos :(int)sNum :(NSString *)textString
{
    ScoreView *score = SCORE;
	NWStaff *wStaff;
	NWLyric *theImage = nil;
	int mNum, x1, vNum;
	Page *page;
	float beatPos;
	if (!score) score = [controller getBackgroundScore];
	if (score) {
		mNum = 0;
		beatPos = [[controller editor] calcNewPos:&mNum with:bPos];
		x1 =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
		wStaff = [score findGStaffOfMeasure:mNum:sNum];
		theImage = [[NWLyric allocWithZone:nil] init];
		[theImage setRoutineCode:LYRICS];
		[theImage setx1:x1];
		[theImage setStaffAssoc:wStaff];
		[theImage setNAScore:score];
		[theImage setImageID:[score nextID]];
		page = [score findPageOfMeasure:mNum];
		[theImage setPageNum:[page pageNumber]];
		[theImage setLyricVerse:0];
		[theImage sety1:[page lyricPositionOnStaff:[theImage staffAssoc]]];
		[theImage setLyricText:textString];
		[theImage setMeasureNum:mNum];
		vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
		[theImage setVoiceNum:vNum];
		[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:theImage :beatPos];
		[score addLyric:theImage];
		[[score documentView] setNeedsDisplayInRect:[theImage getEraseRect]];
	}	
}
/*******************************/
- (void)addLyricNote:(float)bPos :(float)duration :(NSString *)lyricString
{
    ScoreView *score = SCORE;
    noteData aNoteData;
	float beatPos;
	int rCode, vNum;
    NWNote *firstImage = nil;
	NWLyric *theImage;
	NWStaff *wStaff;
	Page *page;
	int mNum = 0;
	if (!score) score = [controller getBackgroundScore];
	if (score) {
		beatPos = [[controller editor] calcNewPos:&mNum with:bPos];
		mouseLoc.x =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
		wStaff = [score findGStaffOfMeasure:mNum :0];  // we need a staff number.... indexed from 0
		rCode = [self graceTypeFromDuration:duration];
		accidental = NOACC;
		aNoteData.duration = duration;
		aNoteData.inTimeOf = 1;
		aNoteData.tuplet = 1;
		aNoteData.gStaffNum = 0;
		aNoteData.keyNum = 72;
		aNoteData.velocity = 80;
		aNoteData.beatPos = bPos;
		aNoteData.measure = mNum;
		aNoteData.voiceOnStaff = 0;
		aNoteData.slash = NO;
		aNoteData.headType = NORMAL_HEAD;
		aNoteData.tremolo = NO_TREM;
		aNoteData.tremOffset = NO_TREM_OFFSET;
		aNoteData.artic = nil;
		firstImage = [self createGraceNote:rCode fromData:&aNoteData inScore:score];
		if (firstImage) {
			[firstImage setRelDuration:1.0];
			[firstImage setBeatPos:beatPos];
			[[[[score voices] objectAtIndex:[firstImage voiceNum]] objectAtIndex:[firstImage measureNum]] addImage:firstImage :beatPos];
			[[score documentView] setNeedsDisplayInRect:[firstImage getEraseRect]];
		}
		theImage = [[NWLyric allocWithZone:nil] init];
		[theImage setRoutineCode:LYRICS];
		[theImage setx1:[firstImage x1]];
		[theImage setStaffAssoc:[firstImage staffAssoc]];
		[theImage setNAScore:score];
		[theImage setImageID:[score nextID]];
		page = [score findPageOfMeasure:mNum];
		[theImage setPageNum:[page pageNumber]];
		[theImage setLyricVerse:0];
		[theImage sety1:[page lyricPositionOnStaff:[theImage staffAssoc]]];
		[theImage setLyricText:lyricString];
		[theImage setMeasureNum:mNum];
		vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
		[theImage setVoiceNum:vNum];
/*
		if (curCom[strlen(curCom)-1] == '_') {
			[theImage setUnderscoreTo:[score findNextNote]];
			[theImage setHasUnderscore:YES];
		}
		if (prevLyric && [prevLyric hasDash]) {
			[prevLyric setDashTo:theImage];
		}
*/
		[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:theImage :beatPos];
		[score addLyric:theImage];
//		prevLyric = theImage;
//		[self setImageAsSelected:theImage];
//		[self imageToUndoer:theImage];
	}
}	
/*******************************/
- (void)networkRest:(NetworkNote *)netNote
{
    ScoreView *score = SCORE;
	float beatPos;
	int mNum, rCode, voiceNum;
    NWRest *firstImage = nil;
	NWStaff *wStaff;
 	if (netNote->duration > 0.05) {
		if (!score) score = [controller getBackgroundScore];
		if (score) {
			mNum = 0;
			rCode = [self restTypeFromDuration:netNote->duration];
			beatPos = [[controller editor] calcNewPos:&mNum with:netNote->beatPos];
			mouseLoc.x =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
			wStaff = [score findGStaffOfMeasure:mNum:netNote->staff];
			firstImage = [[NWRest allocWithZone:nil] init];
			[firstImage setRoutineCode:rCode];
			[firstImage setNADuration:netNote->duration];
			[firstImage setPointSize:[score currentImageSize]];
			[firstImage setx1:mouseLoc.x];
			[firstImage sety1:[wStaff midLine]];
			[firstImage setSteps:4];
			[firstImage setBeatPos:beatPos];			
			[firstImage setNAScore:score];
			[firstImage setImageID:[score nextID]];
			[firstImage setStaffAssoc:wStaff];
			[firstImage setFivosID:netNote->noteID];
			voiceNum = ([[firstImage staffAssoc] gStaffNum] * [score voicesPerStaff]) + netNote->voiceOnStaff;
			[firstImage setDefaultStem];
			if (firstImage) {
				[[[[score voices] objectAtIndex:[firstImage voiceNum]] objectAtIndex:[firstImage measureNum]] addImage:firstImage :beatPos];
				[[score documentView] setNeedsDisplayInRect:[firstImage getEraseRect]];
			}
		}
	}
}
/*******************************/
- (void)networkGraceRest:(NetworkNote *)netNote
{
    ScoreView *score = SCORE;
	NWStaff *wStaff;
	float beatPos;
	int rCode, voiceNum;
    NWGraceRest *firstImage = nil;
	int mNum = 0;
	if (netNote->duration > 0.05) {
		if (!score) score = [controller getBackgroundScore];
		if (score) {
			rCode = [self graceRestTypeFromDuration:netNote->duration];
			beatPos = [[controller editor] calcNewPos:&mNum with:netNote->beatPos];
			mouseLoc.x =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
			wStaff = [score findGStaffOfMeasure:mNum:netNote->staff];
			firstImage = [[NWGraceRest allocWithZone:nil] init];
			[firstImage setRoutineCode:rCode];
			[firstImage setNADuration:netNote->duration];
			[firstImage setPointSize:[score currentImageSize]];
			[firstImage setx1:mouseLoc.x];
			[firstImage sety1:[wStaff midLine]];
			[firstImage setSteps:4];
			[firstImage setBeatPos:beatPos];			
			[firstImage setNAScore:score];
			[firstImage setImageID:[score nextID]];
			[firstImage setStaffAssoc:wStaff];
			[firstImage setFivosID:netNote->noteID];
			voiceNum = ([[firstImage staffAssoc] gStaffNum] * [score voicesPerStaff]) + netNote->voiceOnStaff;
			[firstImage setDefaultStem];
			if (firstImage) {
				[[[[score voices] objectAtIndex:[firstImage voiceNum]] objectAtIndex:[firstImage measureNum]] addImage:firstImage :beatPos];
				[[score documentView] setNeedsDisplayInRect:[firstImage getEraseRect]];
			}
		}	
	}	
}
#define DEFAULT_DYNAMIC_LOC 16.0
/*******************************/
- (void)addDynamic:(NetworkNote *)netNote
{
    ScoreView *score = SCORE;
	NWStaff *staffAssoc;
	float beatPos;
	int rCode, voiceNum;
	int mNum = 0;
	if (!score) score = [controller getBackgroundScore];
	if (score) {
		rCode = [self getDynamicFromVelocity:netNote->velocity];
		beatPos = [[controller editor] calcNewPos:&mNum with:netNote->beatPos];
		mouseLoc.x =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
		staffAssoc = [score findGStaffOfMeasure:mNum:netNote->staff];
		cImage = [[NWDynamics allocWithZone:nil] init];
		[cImage setRoutineCode:rCode];
		[cImage setPointSize:[score currentImageSize]];
		[cImage setx1:[score getXPosFromBeatPos:beatPos inMeasure:mNum]];
		[cImage setMeasureNum:mNum];
		staffAssoc = [score findGStaffOfMeasure:mNum :netNote->staff];
		[cImage sety1:[staffAssoc y1] - DEFAULT_DYNAMIC_LOC];
		[cImage setNAScore:score];
		[cImage setImageID:[score nextID]];
		[cImage countSteps];
		[cImage setStaffAssoc:staffAssoc];
		voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) + netNote->voiceOnStaff;
		[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
			 addImage:cImage :beatPos];
		[[score documentView] setNeedsDisplayInRect:[cImage getEraseRect]];
	}
}
/*******************************/
- (int)getDynamicFromVelocity:(int)vel
{
	if (vel <= 30) return PPP;
	else if (vel <= 40) return PP;
	else if (vel <= 50) return PIANO;
	else if (vel <= 60) return MP;
	else if (vel <= 75) return MF;
	else if (vel <= 90) return FORTE;
	else if (vel <= 105) return FF;
	else if (vel <= 115) return FF;
	else return FFF;
}	
/*******************************/
- (void)insertDynamicMark:(int)vel atTime:(float)startTime onStaffNum:(int)whichStaff inVoice:(int)cVoice
{
	ScoreView *score = SCORE;
	int mNum = 0;
	int voiceNum;
	float beatPos = 0.0;
	NWDynamics *cImage;
	NWStaff *staffAssoc;
	if (!score) score = [controller getBackgroundScore];
	if (score) {
		beatPos = [[controller editor] calcNewPos:&mNum with:startTime];
		cImage = [[NWDynamics allocWithZone:nil] init];
		[cImage setRoutineCode:[self getDynamicFromVelocity:vel]];
		[cImage setPointSize:[score currentImageSize]];
		[cImage setx1:[score getXPosFromBeatPos:beatPos inMeasure:mNum]];
		[cImage setMeasureNum:mNum];
		staffAssoc = [score findGStaffOfMeasure:mNum :whichStaff];
		[cImage sety1:[staffAssoc y1] - DEFAULT_DYNAMIC_LOC];
		[cImage setNAScore:score];
		[cImage setImageID:[score nextID]];
		[cImage countSteps];
		[cImage setStaffAssoc:staffAssoc];
		voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
		[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
			 addImage:cImage :beatPos];
	}
}
/*******************************/
- (int)insertGraphicNote:(int)keyNum :(int)vel :(float)dur atTime:(float)startTime onStaffNum:(int)whichStaff inVoice:(int)cVoice
{
	ScoreView *score = SCORE;
    noteData aNoteData;
	int pitch = keyNum;
	int rCode = [self graceTypeFromDuration:dur];
//	int accidental = NOACC;
	int mNum = 0;
	float beatPos = 0.0;
    NWNote *firstImage = nil;
	
//	NSLog(@"graphic note pitch:%d vel:%d", keyNum, vel);
	if (!score) score = [controller getBackgroundScore];
	if (score) {
		beatPos = [[controller editor] calcNewPos:&mNum with:startTime];
		mouseLoc.x =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
		aNoteData.duration = dur;
		aNoteData.inTimeOf = 1;
		aNoteData.tuplet = 1;
		aNoteData.gStaffNum = whichStaff;
		aNoteData.keyNum = pitch;
		aNoteData.velocity = vel;
		aNoteData.beatPos = beatPos;
		aNoteData.measure = mNum;
		aNoteData.voiceOnStaff = cVoice;
		aNoteData.slash = NO;
		aNoteData.headType = NORMAL_HEAD;
		aNoteData.tremolo = NO_TREM;
		aNoteData.tremOffset = NO_TREM_OFFSET;
		aNoteData.artic = nil;
		firstImage = [self createGraceNote:rCode fromData:&aNoteData inScore:score];
		if (firstImage) {
			[[[[score voices] objectAtIndex:[firstImage voiceNum]] objectAtIndex:[firstImage measureNum]] addImage:firstImage :beatPos];
		}
	}
	return mNum;
}
/*******************************/

- (void)networkNote2:(NetworkNote *)netNote :(int)graceType withColor:(BOOL)hasColor
{
    ScoreView *score = SCORE;
    noteData aNoteData;
	float beatPos, gray;
	int rCode, pitch;
	float alterInterval = 0.0; 
	NSColor *noteColor;
    NWNote *firstImage = nil;
	int mNum = 0;
	if (!score) score = [controller getBackgroundScore];
	if (score) {
		if (fmod(netNote->pitch, 1.0) == 0.0) {
			pitch = (int)netNote->pitch;
			alterInterval = 0.0; 			
		}
		else {
			pitch = (int)netNote->pitch;
			alterInterval = ((float)(iRound((netNote->pitch - pitch) * 4.0))) / 4.0;
		}
		if (netNote->duration > 0.05) {
			rCode = [self graceTypeFromDuration:netNote->duration];
			accidental = NOACC;
			beatPos = [[controller editor] calcNewPos:&mNum with:netNote->beatPos];
			mouseLoc.x =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
			aNoteData.duration = netNote->duration;
			aNoteData.inTimeOf = 1;
			aNoteData.tuplet = 1;
			aNoteData.gStaffNum = netNote->staff;
			aNoteData.keyNum = pitch;
			aNoteData.velocity = netNote->velocity;
			aNoteData.beatPos = beatPos;
			aNoteData.measure = mNum;
			aNoteData.voiceOnStaff = netNote->voiceOnStaff;
			aNoteData.slash = NO;
			aNoteData.headType = NORMAL_HEAD;
			aNoteData.tremolo = NO_TREM;
			aNoteData.tremOffset = NO_TREM_OFFSET;
			aNoteData.artic = nil;
			firstImage = [self createGraceNote:rCode fromData:&aNoteData inScore:score];
			if (hasColor) {
				
				gray = 1.0 - (netNote->velocity / 60.0);
				if (gray < 0.0) gray = 0.0;
				if (gray > 0.5) gray = 0.5;
				noteColor = [NSColor colorWithCalibratedRed:1.0 green:gray blue:gray alpha:1.0];
				[firstImage setImageColor:noteColor];
			}
			if (firstImage) {
				[firstImage setFivosID:netNote->noteID];
				[firstImage setRelDuration:1.0];
				[firstImage setBeatPos:beatPos];
				if (alterInterval != 0.0) [firstImage adjustEightTone:alterInterval];
				[(NWGraceNote *)firstImage setGraceNoteType:graceType];
				[[[[score voices] objectAtIndex:[firstImage voiceNum]] objectAtIndex:[firstImage measureNum]] addImage:firstImage :beatPos];
				[[score documentView] setNeedsDisplayInRect:[firstImage getEraseRect]];
			}
		}
		else {
			rCode = GRACESIXTEENNOTE;
			accidental = NOACC;
			beatPos = [[controller editor] calcNewPos:&mNum with:netNote->beatPos];
			mouseLoc.x =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
			aNoteData.duration = netNote->duration;
			aNoteData.inTimeOf = 1;
			aNoteData.tuplet = 1;
			aNoteData.gStaffNum = netNote->staff;
			aNoteData.keyNum = pitch;
			aNoteData.velocity = netNote->velocity;
			aNoteData.beatPos = beatPos;
			aNoteData.measure = mNum;
			aNoteData.voiceOnStaff = netNote->voiceOnStaff;
			aNoteData.slash = YES;
			aNoteData.headType = NORMAL_HEAD;
			aNoteData.tremolo = NO_TREM;
			aNoteData.tremOffset = NO_TREM_OFFSET;
			aNoteData.artic = nil;
			firstImage = [self createGraceNote:rCode fromData:&aNoteData inScore:score];
			if (firstImage) {
				[firstImage setFivosID:netNote->noteID];
				[firstImage setRelDuration:1.0];
				[firstImage setBeatPos:beatPos];
				if (alterInterval != 0.0) [firstImage adjustEightTone:alterInterval];
				[firstImage setPointSize:[score currentImageSize] * GRACE_RELATIVE_SIZE];				
				[(NWGraceNote *)firstImage setGraceNoteType:REGULAR_GRACENOTE];
				[[[[score voices] objectAtIndex:[firstImage voiceNum]] objectAtIndex:[firstImage measureNum]] addImage:firstImage :beatPos];
				[[score documentView] setNeedsDisplayInRect:[firstImage getEraseRect]];
			}
		}
	}
}
static float roundToTwoDec(float value)
{
	return (round(value * 100.0)) / 100.0;
}

/*******************************/
- (void)findTupletFromDuration:(noteData *)aNoteData
{
	double dur = aNoteData->duration;
	if (roundToTwoDec(dur * 3.0) == 1.0) {
		aNoteData->tuplet = 3;
		aNoteData->inTimeOf = 2;
	}
}
/*******************************/
- (void)networkNote:(NetworkNote *)netNote withDurationBar:(BOOL)yesOrNo
{
    ScoreView *score = SCORE;
    noteData aNoteData;
    NSRect updateRect;
	float beatPos;
	float alterInterval = 0.0;
    NWNote *firstImage = nil;
	NWNote *lastImage = nil;
	int mNum = 0;
	int rCode, pitch;
	if (!score) score = [controller getBackgroundScore];
    if (score) {
		if (fmod(netNote->pitch, 1.0) == 0.0) {
			pitch = (int)netNote->pitch;
			alterInterval = 0.0; 			
		}
		else {
			pitch = (int)netNote->pitch;
			alterInterval = ((float)(iRound((netNote->pitch - pitch) * 4.0))) / 4.0;
		}
		if (netNote->duration > 0.05) {
			beatPos = [[controller editor] calcNewPos:&mNum with:netNote->beatPos];
			accidental = NOACC;
			
			
			aNoteData.duration = netNote->duration;
			aNoteData.inTimeOf = 1;
			aNoteData.tuplet = 1;
			
//			[self findTupletFromDuration:&aNoteData];
			
			aNoteData.gStaffNum = netNote->staff;
			aNoteData.keyNum = pitch;
			aNoteData.velocity = netNote->velocity;
			aNoteData.beatPos = beatPos;
			aNoteData.measure = mNum;
			aNoteData.voiceOnStaff = netNote->voiceOnStaff;
			aNoteData.slash = NO;
			aNoteData.headType = NORMAL_HEAD;
			aNoteData.tremolo = NO_TREM;
			aNoteData.tremOffset = NO_TREM_OFFSET;
			aNoteData.artic = nil;
			firstImage = [self createNoteFromData:&aNoteData inScore:score];
			if (firstImage) {
				[firstImage setFivosID:netNote->noteID];
				[firstImage setDrawsDuration:yesOrNo];
				[firstImage calculateDuration];
				if (alterInterval != 0.0) [firstImage adjustEightTone:alterInterval];
				[score insertNewNote:firstImage];
				lastImage = [self createTiedNotes:firstImage inScore:score];
				updateRect = [firstImage getEraseRect];
				[[score documentView] setNeedsDisplayInRect:updateRect];
			}
		}
		else {
			rCode = GRACESIXTEENNOTE;
			accidental = NOACC;
			beatPos = [[controller editor] calcNewPos:&mNum with:netNote->beatPos];
			mouseLoc.x =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
			aNoteData.duration = netNote->duration;
			aNoteData.inTimeOf = 1;
			aNoteData.tuplet = 1;
			aNoteData.gStaffNum = netNote->staff;
			aNoteData.keyNum = pitch;
			aNoteData.velocity = netNote->velocity;
			aNoteData.beatPos = beatPos;
			aNoteData.measure = mNum;
			aNoteData.voiceOnStaff = netNote->voiceOnStaff;
			aNoteData.slash = YES;
			aNoteData.headType = NORMAL_HEAD;
			aNoteData.tremolo = NO_TREM;
			aNoteData.tremOffset = NO_TREM_OFFSET;
			aNoteData.artic = nil;
			firstImage = [self createGraceNote:rCode fromData:&aNoteData inScore:score];
			if (firstImage) {
				[firstImage setFivosID:netNote->noteID];
				[firstImage setRelDuration:1.0];
				[firstImage setBeatPos:beatPos];
				[firstImage setPointSize:[score currentImageSize] * GRACE_RELATIVE_SIZE];				
				if (alterInterval != 0.0) [firstImage adjustEightTone:alterInterval];
				[(NWGraceNote *)firstImage setGraceNoteType:REGULAR_GRACENOTE];
				[firstImage setDrawsDuration:yesOrNo];
				[firstImage calculateDuration];
				[firstImage setForceDirection:UP];
				[[[[score voices] objectAtIndex:[firstImage voiceNum]] objectAtIndex:[firstImage measureNum]] addImage:firstImage :beatPos];
				[[score documentView] setNeedsDisplayInRect:[firstImage getEraseRect]];
			}
		}
	}		
}
/********************************/
- (void)networkNote:(NetworkNote *)netNote withDurationBar:(BOOL)yesOrNo andColor:(NSColor *)color
{
    ScoreView *score = SCORE;
    noteData aNoteData;
    NSRect updateRect;
    float beatPos;
    float alterInterval = 0.0;
    NWNote *firstImage = nil;
    NWNote *lastImage = nil;
    int mNum = 0;
    int rCode, pitch;
    if (!score) score = [controller getBackgroundScore];
    if (score) {
        if (fmod(netNote->pitch, 1.0) == 0.0) {
            pitch = (int)netNote->pitch;
            alterInterval = 0.0;
        }
        else {
            pitch = (int)netNote->pitch;
            alterInterval = ((float)(iRound((netNote->pitch - pitch) * 4.0))) / 4.0;
        }
        if (netNote->duration > 0.05) {
            beatPos = [[controller editor] calcNewPos:&mNum with:netNote->beatPos];
            accidental = NOACC;
            
            
            aNoteData.duration = netNote->duration;
            aNoteData.inTimeOf = 1;
            aNoteData.tuplet = 1;
            aNoteData.gStaffNum = netNote->staff;
            aNoteData.keyNum = pitch;
            aNoteData.velocity = netNote->velocity;
            aNoteData.beatPos = beatPos;
            aNoteData.measure = mNum;
            aNoteData.voiceOnStaff = netNote->voiceOnStaff;
            aNoteData.slash = NO;
            aNoteData.headType = NORMAL_HEAD;
            aNoteData.tremolo = NO_TREM;
            aNoteData.tremOffset = NO_TREM_OFFSET;
            aNoteData.artic = nil;
            firstImage = [self createNoteFromData:&aNoteData inScore:score];
            if (firstImage) {
                [firstImage setFivosID:netNote->noteID];
                [firstImage setDrawsDuration:yesOrNo];
                [firstImage calculateDuration];
                if (alterInterval != 0.0) [firstImage adjustEightTone:alterInterval];
                [score insertNewNote:firstImage];
                lastImage = [self createTiedNotes:firstImage inScore:score];
                updateRect = [firstImage getEraseRect];
                [firstImage setImageColor:color];
                if (lastImage) [lastImage setImageColor:color];
                [[score documentView] setNeedsDisplayInRect:updateRect];
            }
        }
        else {
            rCode = GRACESIXTEENNOTE;
            accidental = NOACC;
            beatPos = [[controller editor] calcNewPos:&mNum with:netNote->beatPos];
            mouseLoc.x =  [score getXPosFromBeatPos:beatPos inMeasure:mNum];
            aNoteData.duration = netNote->duration;
            aNoteData.inTimeOf = 1;
            aNoteData.tuplet = 1;
            aNoteData.gStaffNum = netNote->staff;
            aNoteData.keyNum = pitch;
            aNoteData.velocity = netNote->velocity;
            aNoteData.beatPos = beatPos;
            aNoteData.measure = mNum;
            aNoteData.voiceOnStaff = netNote->voiceOnStaff;
            aNoteData.slash = YES;
            aNoteData.headType = NORMAL_HEAD;
            aNoteData.tremolo = NO_TREM;
            aNoteData.tremOffset = NO_TREM_OFFSET;
            aNoteData.artic = nil;
            firstImage = [self createGraceNote:rCode fromData:&aNoteData inScore:score];
            if (firstImage) {
                [firstImage setFivosID:netNote->noteID];
                [firstImage setRelDuration:1.0];
                [firstImage setBeatPos:beatPos];
                [firstImage setPointSize:[score currentImageSize] * GRACE_RELATIVE_SIZE];				
                if (alterInterval != 0.0) [firstImage adjustEightTone:alterInterval];
                [(NWGraceNote *)firstImage setGraceNoteType:REGULAR_GRACENOTE];
                [firstImage setDrawsDuration:yesOrNo];
                [firstImage calculateDuration];
                [firstImage setForceDirection:UP];
                [firstImage setImageColor:color];		
                [[[[score voices] objectAtIndex:[firstImage voiceNum]] objectAtIndex:[firstImage measureNum]] addImage:firstImage :beatPos];
                [[score documentView] setNeedsDisplayInRect:[firstImage getEraseRect]];
            }
        }
    }		
}
/*******************************/
- (void)noteFromClavier:(int)keyNum
{
    noteData aNoteData;
    NSRect updateRect;
    NWNote *firstImage = nil;
    NWNote *lastImage = nil;
    NWNote *nextNote;
    ScoreView *score = SCORE;
    float saveBeatPos;
    int saveMeasure;
    if (score) {
        saveBeatPos = [score beatCounter];
        saveMeasure = [score cMeasure];
        accidental = NOACC;
        [self parseDuration];
        if (gDurData[0].baseDur > 0.0) {
            aNoteData.gStaffNum = [score gStaffNumber];
            aNoteData.keyNum = keyNum;
            aNoteData.velocity = [controller currentVel];
            aNoteData.beatPos = [score beatCounter];
            aNoteData.measure = [score cMeasure];
            aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
            aNoteData.slash = NO;
            aNoteData.headType = NORMAL_HEAD;
            aNoteData.tremolo = NO_TREM;
            aNoteData.tremOffset = NO_TREM_OFFSET;
            aNoteData.artic = nil;
            firstImage = [self buildNoteFromData:&aNoteData];
            if (firstImage) {
                [score clearEditListAndUpdate];
                [[controller editList] addObject:firstImage];
                if ([[controller clavier] forceAccOn] &&
                    [[controller clavier] isBlackNote:keyNum]) {
                    [[controller clavier] checkClavierAccidental:firstImage];
                }
                [[score undoer] setUndoType:ADD_IMAGE];
                [[score undoer] setNAScore:score];
                [[score undoer] saveScorePositions:score];
                [[score undoer] saveSingleImage:firstImage];
                [score insertNewNote:firstImage];
                updateRect = [firstImage getEraseRect];
                lastImage = [self buildTiesFrom:firstImage];
                [score setPreviousPos:saveBeatPos :saveMeasure];
                nextNote = [firstImage tiedTo];
                while (nextNote) {
                    [[controller editList] addObject:nextNote];
                    nextNote = [nextNote tiedTo];
                }
                if ([[controller clavier] forceAccOn] &&
                    [[controller clavier] isBlackNote:keyNum] && [firstImage tiedTo]) {
                    nextNote = [firstImage tiedTo];
                    do {
                        [[controller clavier] checkClavierAccidental:nextNote];
                        updateRect = NSUnionRect(updateRect, [nextNote getEraseRect]);
                        nextNote = [nextNote tiedTo];
                    } while (nextNote);
                }
            }
        }
        if (firstImage) {
            [[score documentView] setNeedsDisplayInRect:updateRect];
            [score incrementCursorPast:(lastImage ? lastImage : firstImage)];
        }
        clearCommand = YES;
    }
}
/*******************************/
- (NWNote *)alterNote:(NWNote *)oldImage to:(float)newDur
{
    int nType;
    noteData theData;
    theData.duration = newDur;
    theData.tuplet = [oldImage tuplet];
    theData.inTimeOf = [oldImage inTimeOf];
    nType = [self calcNoteTypeFromData:&theData];
    [oldImage setRoutineCode:nType];
    [oldImage setNADuration:theData.duration];
    [oldImage setTupletValue:theData.tuplet];
    [oldImage setInTimeOf:theData.inTimeOf];
    [oldImage setDotted:calcDots((theData.duration),
                                 (durTable[nType-DOUBLEWHOLENOTE] * (float)theData.inTimeOf / (float)theData.tuplet))];
    if ([oldImage beam]) [[oldImage beam] recalcBeam];
    return oldImage;
}
/*******************************/
- (NWRest *)alterRest:(NWRest *)oldImage to:(float)newDur
{
    int rType;
    noteData theData;
    theData.duration = newDur;
    theData.tuplet = [oldImage tuplet];
    theData.inTimeOf = [oldImage inTimeOf];
    rType = [self calcRestTypeFromData :&theData];
    [oldImage setRoutineCode:rType];
    [oldImage setNADuration:theData.duration];
    [oldImage setTupletValue:theData.tuplet];
    [oldImage setInTimeOf:theData.inTimeOf];
    [oldImage setDotted:calcDots((theData.duration),
                                 (durRestTable[rType-DOUBLEWHOLEREST] * (float)theData.inTimeOf /
                                  (float)theData.tuplet))];
    if ([oldImage beam]) [[oldImage beam] recalcBeam];
    return oldImage;
}
/*******************************/
// THIS WAS MODIFIED TO DEAL WITH TUPLETS PROPERLY
/*******************************/
- (void)noteFromRecorder:(noteData *)theData;
{
    NWNote *theImage;
    ScoreView *score = SCORE;
    if (score) {	
        theImage = [self createNoteFromData:theData];
		[[score undoer] addNextImage:theImage];
        [score insertNewNote:theImage];
        theImage = [self createTiedNotes:theImage inScore:score];
    }
}
/*******************************/
- (void)scrawlImage:(int)rCode
{
    NWNote *firstImage, *lastImage;
    NWRest *firstRImage, *lastRImage;
    NWImage *anyImage;
    noteData aNoteData;
    ScoreView *score = SCORE;
    if (score) {
//    [[controller editList] removeAllObjects];
        [score clearEditListAndUpdate];
        if (isANote(rCode)) {
            [[score undoer] setUndoType:ADD_IMAGE];
            [[score undoer] saveScorePositions:score];
            [[score undoer] setNAScore:score];
            aNoteData.duration = [self durationForNoteType:rCode];
            [self checkForTuplet:&aNoteData];
            aNoteData.duration = aNoteData.duration * (float)aNoteData.inTimeOf /
                (float)aNoteData.tuplet;
            aNoteData.gStaffNum = [score gStaffNumber];
            aNoteData.keyNum = 0;
            aNoteData.velocity = [controller currentVel];
            aNoteData.beatPos = [score beatCounter];
            aNoteData.measure = [score cMeasure];
            aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
            aNoteData.slash = NO;
            aNoteData.headType = NORMAL_HEAD;
            aNoteData.tremolo = NO_TREM;
            aNoteData.tremOffset = NO_TREM_OFFSET;
            aNoteData.artic = nil;
            firstImage = [self createNoteFromData:&aNoteData];
            [[controller player] playSingleNote:[firstImage keyNote] for:0.25 inScore:score];
            [[score undoer] saveSingleImage:firstImage];
            [score insertNewNote:firstImage];
            [[controller editList] addObject:firstImage];
            lastImage = [self createTiedNotes:firstImage inScore:score];
            [score incrementCursorPast:(lastImage ? lastImage : firstImage)];
        }
        else if (isARest(rCode)) {
            [[score undoer] setUndoType:ADD_IMAGE];
            [[score undoer] saveScorePositions:score];
            [[score undoer] setNAScore:score];
            aNoteData.duration = [self durationForRestType:rCode];
            [self checkForTuplet:&aNoteData];
            aNoteData.duration = aNoteData.duration * (float)aNoteData.inTimeOf /
                (float)aNoteData.tuplet;
            aNoteData.gStaffNum = [score gStaffNumber];
            aNoteData.keyNum = 0;
            aNoteData.beatPos = [score beatCounter];
            aNoteData.measure = [score cMeasure];
            aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
            aNoteData.artic = nil;
            firstRImage = [self createRestFromData:&aNoteData inScore:score];
            [[score undoer] saveSingleImage:firstRImage];
            [score insertNewRest:firstRImage];
            [[controller editList] addObject:firstRImage];
            lastRImage = [self createOtherRests:firstRImage inScore:score];
            [score incrementCursorPast:(lastRImage ? lastRImage : firstRImage)];
        }
        else {
            anyImage = [self createImage:rCode];
    //        [score imageToCache:anyImage];
        }
    }
}
/*******************************/
// this routine does not seem to be used any more

- (int)countSteps:(int)keyNum :(int)clefType :(int)kSig
{
    int octave, semitones, steps, baseIndex;
	if (clefType == 0) clefType = TREBLECLEF;
    baseIndex = (kSig + FLAT_KEYS) * SEMITONES_PER_OCTAVE;
    octave = keyNum / SEMITONES_PER_OCTAVE;
    semitones = keyNum % SEMITONES_PER_OCTAVE;
	
	steps = (octave * STEPS_PER_OCTAVE) + (stepTable[baseIndex + semitones]);
	accidental = accTable[baseIndex + semitones];
    return steps - getBaseValue(clefType);
}
/*******************************/
- (NWImage *)chooseImage
{
    int rCode = [self check1Click];
    if (rCode) return [self createImage:rCode];
    else return nil;
}
/*******************************/
- (float)adjustToGrid:(float)pos
{
    float units;
    float gridSize = ([[controller scoreView] currentImageSize] / 8);
    units = khRound (pos / gridSize);
    return (gridSize * units);
}
/*******************************/
/*******************************/
/**** THIS MAY NOT BE CORRECT UNDER 4.0 **********/
/*******************************/
/*******************************/
- (void)adjustToGridXY:(NSPoint)thePoint
{
    thePoint.x = [self adjustToGrid:thePoint.x];
    thePoint.y = [self adjustToGrid:thePoint.y];
}
/*******************************/
- (void)collectPoints:(NSPoint)thePoint
{
    //	[self adjustToGridXY:thePoint];
    mouseLoc.x = [self adjustToGrid:thePoint.x];
    mouseLoc.y = [self adjustToGrid:thePoint.y];
}
/*******************************/
- (NWImage *)setupImage:(int)imageCode :(float)x1Pos :(float)y1Pos :(float)pSize
{
    mouseLoc.x = x1Pos;
    mouseLoc.y = y1Pos;
    cImage = [self whichImage:imageCode :NO :pSize];
    return cImage;
}
/*******************************/
- (NWImage *)setup2Image:(int)imageCode :(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos :(float)pSize
{
    mouseLoc.x = x1Pos;
    mouseLoc.y = y1Pos;
    mouseLoc2.x = x2Pos;
    mouseLoc2.y = y2Pos;
    cImage = [self whichImage:imageCode :NO :pSize];
    return cImage;
}
/*******************************/
- (void)imageToUndoer:(NWImage *)image
{
    ScoreView *score = SCORE;
    if (score) {
        [[score undoer] setUndoType:ADD_IMAGE];
        [[score undoer] saveScorePositions:score];
        [[score undoer] saveSingleImage:image];
    }
}
/*******************************/
- (NWImage *)createImage:(int)rCode
{
    ScoreView *score = SCORE;
    if (score) {
        [[score undoer] setUndoType:ADD_IMAGE];
        [[score undoer] saveScorePositions:score];
        cImage = [self whichImage:rCode :YES :[score currentImageSize]];
        if (!isANoteOrRest([cImage routineCode])) {
            [[score undoer] saveSingleImage:cImage];
        }
        clearCommand = YES;
        return cImage;
    }
    return nil;
}
/*******************************/
- (NWImage *)whichImage:(int)imageCode :(BOOL)addFlag :(float)pSize
{
    return [self addImage:imageCode :addFlag :pSize :[SCORE cMeasure]
                                       :[SCORE beatCounter] :[SCORE gStaffNumber]];
}
/*******************************/
- (NWMoveableClef *)addClef:(int)rCode :(float) pSize :(int)mNum :(float) bPos :(int)gNum
{
    int voiceNum;
    if (isAMoveableClef(rCode)) {
        if (bPos == 0.0 && mNum > 0) {
            mNum--;
            bPos = (float)[[[SCORE mInfoList] objectAtIndex:mNum] numBeats];
        }
        cImage = [[NWMoveableClef allocWithZone:nil] init];
        [cImage setRoutineCode:rCode];
        [cImage setNAScore:SCORE];
        [cImage setImageID:[SCORE nextID]];
        [cImage setPointSize:pSize];
        [cImage setStaffAssoc:[SCORE findGStaffOfMeasure:mNum :gNum]];
        [cImage sety1:[[cImage staffAssoc] midLine]];
        [cImage setx1:[SCORE getXPosFromBeatPos:bPos inMeasure:mNum]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]);
        [cImage drawImage];
        [[[[SCORE voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :bPos];
        return cImage;
    }
    else return nil;
}
/*******************************/
- (NWMoveableClef *)addClef:(int)rCode :(float) pSize :(int)mNum :(float) bPos :(int)gNum inScore:(ScoreView *)score
{
    int voiceNum;
    if (isAMoveableClef(rCode)) {
        if (bPos == 0.0 && mNum > 0) {
            mNum--;
            bPos = (float)[[[score mInfoList] objectAtIndex:mNum] numBeats];
        }
        cImage = [[NWMoveableClef allocWithZone:nil] init];
        [cImage setRoutineCode:rCode];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [cImage setPointSize:pSize];
        [cImage setStaffAssoc:[score findGStaffOfMeasure:mNum :gNum]];
        [cImage sety1:[[cImage staffAssoc] midLine]];
        [cImage setx1:[score getXPosFromBeatPos:bPos inMeasure:mNum]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :bPos];
        return cImage;
    }
    else return nil;
}

/*******************************/
// KAH main addImage routine....
- (NWImage *)addImage:(int)imageCode :(BOOL)addFlag :(float)pSize :(int)mNum :(float)bPos :(int)gNum
{
    noteData aNoteData;
    int numerator = 0;
    int denominator = 0;
    ScoreView *score = SCORE;
    int voiceNum = [score cVoice];
	int mNum2;
    pasteImage = nil; // we are not pasting
    if (isAClef(imageCode)) {
        cImage = [[NWClef allocWithZone:nil] init]; 
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
    }
    else if (isAMoveableClef(imageCode)) {
        if (bPos == 0.0 && mNum > 0) {
            mNum--;
            bPos = (float)[[[score mInfoList] objectAtIndex:mNum] numBeats];
        }
        cImage = [[NWMoveableClef allocWithZone:nil] init]; // retain removed April 28
        [cImage setRoutineCode:imageCode];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x
                                                                                  inMeasure:mNum]];
    }
    else if (isADynamic(imageCode)) {
        cImage = [[NWDynamics allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaffAbove:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        if ([CONTROLLER shouldAlignDynamics])
            [cImage sety1:[[cImage staffAssoc] getDynamicLine]];
        [cImage drawImage];
         [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (isAMoveAcc(imageCode)) {
        cImage = [[NWMoveableAcc allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaffAbove:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (imageCode == PATCHCHANGE) {
        cImage = [[NWPatchChange allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [(NWPatchChange *)cImage setNumber:atoi(&curCom[1])];
        [cImage setIsVisible:YES];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaffAbove:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
	else if (imageCode == BANKCHANGE) {
        cImage = [[NWBankChange allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [(NWBankChange *)cImage setNumber:atoi(&curCom[1])];
        [cImage setIsVisible:YES];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaffAbove:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
		[score whichStemButton];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
		 addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
	else if (imageCode == CONTROLLERDATA) {
        cImage = [[NWControllerData allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [cImage parseDataFrom:&curCom[1]];
        [cImage setIsVisible:YES];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaffAbove:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
		[score whichStemButton];
		[cImage adjustToNewPoint:mouseLoc];
		[cImage calcOffsets];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
		 addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
	else if (imageCode == KEYSWITCH) {
        cImage = [[NWKeySwitch allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [cImage setHexDataFrom:&curCom[1]];
        [cImage setIsVisible:YES];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaffAbove:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
		[score whichStemButton];
		[cImage adjustToNewPoint:mouseLoc];
		[cImage calcOffsets];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
		 addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
	else if (imageCode == PEDALCHANGE) {
        cImage = [[NWPedalChange allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
		[cImage setStaffAssoc:[score closestStaffAbove:mouseLoc.y]];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
		if ([[score pageView] gShift]) [cImage setIsDown:NO];
		else [cImage setIsDown:YES];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
         voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (imageCode == LUTECHAR) {
        cImage = [[NWLute allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        [cImage setChar:curCom[1]];
        [cImage setTypeAndPitch:100 :100];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (isAnOrnament(imageCode)) {
        cImage = [[NWOrnament allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [cImage setPointSize:pSize];
        if (imageCode == TREMOLO) [cImage setNumTrem:(int)strlen(&curCom[0])];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (isAMoveBarline(imageCode)) {
        cImage = [[NWMoveableBarline allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage setx2:mouseLoc.x];
        [cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        [cImage sety1:[[cImage staffAssoc] top]];
        [cImage sety2:[[cImage staffAssoc] bottom]];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [cImage countSteps2];
        mNum = [score findMeasureFromCoords:mouseLoc.x:[cImage y1]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (imageCode == SYSTEMDIVIDER) {
        cImage = [self createSystemDivider:mouseLoc.x :mouseLoc.y
                                                               :mouseLoc.x + (pSize * SYSTEMDIV_LENGTH):mouseLoc.y];
    }
    else if (isABrace(imageCode)) {
        cImage = [self createBrace:imageCode :mouseLoc.x :mouseLoc.y
                                                       :mouseLoc.y + pSize];
    }
    else if (imageCode == MOVETIMESIG) {
        cImage = [[NWMoveableTimeSig allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:[[cImage staffAssoc] midLine]];
        [self parseTimeSig:&numerator :&denominator];
        [cImage setNum:numerator];
        [cImage setTSType:denominator];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        mNum = [score findMeasureFromCoords:mouseLoc.x:[cImage y1]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (imageCode == CUTTIME || imageCode == COMMONTIME) {
        cImage = [[NWMoveableTimeSig allocWithZone:nil] init];
        [cImage setRoutineCode:MOVETIMESIG];
        [cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:[[cImage staffAssoc] midLine]];
        if (imageCode == CUTTIME) {
            [cImage setNum:NEW_CUT_CODE];
            [cImage setTSType:CUT_VALUE];
        }
        else if (imageCode == COMMONTIME) {
            [cImage setNum:NEW_COMMON_CODE];
            [cImage setTSType:COMMON_VALUE];
        }
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        mNum = [score findMeasureFromCoords:mouseLoc.x:[cImage y1]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (isAnArticulation(imageCode)) {
        cImage = [[NWArticulation allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaffAbove:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        if (addFlag) {
            [cImage drawImage];
            [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                                addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
        }
    }
    else if (isAFermata(imageCode)) {
        cImage = [[NWFermata allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaffAbove:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        if (addFlag) {
            [cImage drawImage];
            [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                                addImage:cImage :[score getBeatPosFromX:mouseLoc.x
                                inMeasure:mNum]];
        }
    }
    else if (isAMoveArtic(imageCode)) {
        cImage = [[NWMoveableArtic allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (imageCode == MOVEKEYSIG) {
        cImage = [[NWMoveableKeySig allocWithZone:nil] init];
        [cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:[[cImage staffAssoc] midLine]];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [(NWMoveableKeySig *)cImage setKeySig:parseKeySig()];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        bPos = [score getBeatPosFromX:mouseLoc.x inMeasure:mNum];
        [cImage setKSClefType:[[[score mInfoList] objectAtIndex:mNum]
                        clefOn:gNum at:bPos]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (imageCode >= DOUBLEWHOLENOTE && imageCode <= ONETWENTYNOTE) {
        accidental = NOACC;
        [self parseDuration];
        aNoteData.gStaffNum = gNum;
        aNoteData.keyNum = 0;
        aNoteData.velocity = [controller currentVel];
        aNoteData.beatPos = bPos;
        aNoteData.measure = mNum;
        aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
        aNoteData.artic = nil;
        aNoteData.slash = NO;
        aNoteData.headType = NORMAL_HEAD;
        aNoteData.tremolo = NO_TREM;
        aNoteData.tremOffset = NO_TREM_OFFSET;
		cImage = [self buildNoteFromData:&aNoteData];
		[[score undoer] saveSingleImage:cImage];
        [cImage drawImage];
    }
    else if (imageCode >= GRACEDOUBLEWHOLENOTE && imageCode <= GRACEONETWENTYNOTE) {
        accidental = NOACC;
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        bPos = [score getBeatPosFromX:mouseLoc.x inMeasure:mNum];
        aNoteData.duration = [self durationForGraceNoteType:imageCode];
        aNoteData.inTimeOf = 1;
        aNoteData.tuplet = 1;
        aNoteData.gStaffNum = [[score closestStaff:mouseLoc.y] gStaffNum];
        aNoteData.keyNum = 0;
        aNoteData.beatPos = 0.0;
        aNoteData.velocity = [controller currentVel];
        aNoteData.measure = mNum;
        aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
        aNoteData.artic = nil;
        aNoteData.slash = NO;
        aNoteData.headType = NORMAL_HEAD;
        aNoteData.tremolo = NO_TREM;
        aNoteData.tremOffset = NO_TREM_OFFSET;
        cImage = [self createGraceNote:imageCode fromData:&aNoteData];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:[cImage voiceNum]] objectAtIndex:[cImage measureNum]] addImage:cImage :bPos];
    }
    else if (imageCode >= N_GRACEDOUBLEWHOLENOTE && imageCode <= N_GRACELONGNOTE) {
        accidental = NOACC;
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        bPos = [score getBeatPosFromX:mouseLoc.x inMeasure:mNum];
        aNoteData.duration = [self durationForNatGraceNoteType:imageCode];
        aNoteData.inTimeOf = 1;
        aNoteData.tuplet = 1;
        aNoteData.gStaffNum = [[score closestStaff:mouseLoc.y] gStaffNum];
        aNoteData.keyNum = 0;
        aNoteData.beatPos = 0.0;
		aNoteData.velocity = [controller currentVel];
        aNoteData.measure = mNum;
        aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
        aNoteData.artic = nil;
        aNoteData.slash = NO;
        aNoteData.headType = NORMAL_HEAD;
        aNoteData.tremolo = NO_TREM;
        aNoteData.tremOffset = NO_TREM_OFFSET;
        cImage = [self createNatGraceNote:imageCode fromData:&aNoteData];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:[cImage voiceNum]] objectAtIndex:[cImage measureNum]] addImage:cImage :bPos];
    }
    else if (imageCode >= DOUBLEWHOLEREST && imageCode <= FOURBEATREST) {
        [self parseDuration];
        aNoteData.gStaffNum = gNum;
        aNoteData.keyNum = 0;
        aNoteData.beatPos = bPos;
        aNoteData.measure = mNum;
        aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
        aNoteData.artic = nil;
        cImage = [self buildRestFromData:&aNoteData inScore:score];
//        [[score undoer] setUndoType:ADD_IMAGE];
        [[score undoer] saveSingleImage:cImage];
        [cImage drawImage];
    }
    else if (isAGraceRest(imageCode)) {
        cImage = [[NWGraceRest allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
         mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        [cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
        [cImage setDefaultStem];
        [cImage setNADuration:[self durationForGraceRestType:imageCode]];
        [cImage setDotted:[self searchForDots]];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }
    else if (imageCode >= N_DOUBLEWHOLENOTE && imageCode <= N_LONGNOTE) {
        accidental = NOACC;
        aNoteData.duration = [self durationForNatNoteType:imageCode];
        aNoteData.gStaffNum = gNum;
        aNoteData.keyNum = 0;
        aNoteData.velocity = [controller currentVel];
        aNoteData.beatPos = bPos;
        aNoteData.measure = mNum;
        aNoteData.voiceOnStaff = [score cVoice] % [score voicesPerStaff];
        aNoteData.artic = nil;
        aNoteData.slash = NO;
        aNoteData.headType = NORMAL_HEAD;
        aNoteData.tremolo = NO_TREM;
        aNoteData.tremOffset = NO_TREM_OFFSET;
        aNoteData.tuplet = 1;
        aNoteData.inTimeOf = 1;
        cImage = [self createNatNote:imageCode fromData:&aNoteData];
        [cImage drawImage];
        [self imageToUndoer:cImage];
    }
    else if (imageCode == STAFF) {
        cImage  =  [[NWStaff allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setx2:mouseLoc2.x];
        [cImage sety2:mouseLoc2.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [cImage setStaffAssoc:cImage];
        if (addFlag) {
            [cImage drawImage];
            [[[[score voices] objectAtIndex:[score cVoice]] objectAtIndex:mNum]
                                addImage:cImage :[score getBeatPosFromX:mouseLoc.x
                                                                                          inMeasure:mNum]];
        }
    }
    else if (imageCode == BARLINE) {
        cImage = [[NWBarline allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setx2:mouseLoc2.x];
        [cImage sety2:mouseLoc2.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [cImage setStaffAssoc:[SCPAGE staffFromMeasure:mNum
                                                                        num:[score staffNumber]]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
        if (addFlag) {
            [cImage drawImage];
            [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                                addImage:cImage :[score getBeatPosFromX:mouseLoc.x
                                                                                          inMeasure:mNum]];
        }
    }
    else if  (imageCode == LYRICS) {
		// IS THIS BEING USED???
        cImage = [self createLyricFrom:[NSString stringWithCString:&(curCom[1]) encoding:NSUTF8StringEncoding]];
		// IS THIS BEING USED???
    }
    else if  (imageCode == FIGUREDBASS) {
        cImage = [self createFiguredBassFrom:[NSString stringWithCString:&(curCom[1]) encoding:NSUTF8StringEncoding]];
    }
    else if (imageCode == NULLIMAGE) {
        cImage = [[NWNull allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
        [cImage setPointSize:pSize];
        [cImage setStaffAssoc:[SCPAGE staffFromMeasure:mNum
                                                                        num:[score staffNumber]]];
        voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
        if (addFlag) {
            [cImage drawImage];
            [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                                addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
        }
    }
	else if (imageCode == NW_STAFF) {
        cImage = [[NWNoteWriterStaff allocWithZone:nil] init];
        [cImage setRoutineCode:imageCode];
        [cImage setPointSize:pSize];
		[cImage setStaffAssoc:[score closestStaff:mouseLoc.y]];
        [cImage setx1:mouseLoc.x];
        [cImage sety1:mouseLoc.y];
		[cImage setx2: [SCPAGE rightMargin]];
        mNum = [score findMeasureFromCoords:mouseLoc.x:mouseLoc.y];
        mNum2 = [score findMeasureFromCoords:[cImage x2] :mouseLoc.y];
        [cImage setNAScore:score];
        [cImage setImageID:[score nextID]];
		[cImage setStaffNum:[SCORE getStaffCounter]+100];
		[cImage setGStaffNum:[cImage staffNum]];
		[SCORE incStaffCounter];		
		[cImage countSteps];
		[cImage countSteps2];
		[(NWNoteWriterStaff *)cImage setMeasureNum2:mNum2];
		[cImage setBeatPos2:[SCORE getBeatPosFromX:[cImage x2] inMeasure:mNum2]];		
		voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
            [score whichStemButton];
		[[[SCORE pageList] objectAtIndex:mNum] addNWStaff:cImage];
        [cImage drawImage];
        [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                        addImage:cImage :[score getBeatPosFromX:mouseLoc.x inMeasure:mNum]];
    }	
    return cImage;
}
/*******************************/
- (int)realClef:(int)imageCode
{
    return imageCode - (MOVETREBLECLEF - TREBLECLEF);
}
/********************************/
#define TEXT_DEF_WIDTH 100.0
#define T_OFFSET 12.0
/********************************/
// this has been altered to transfer rich text data...
- (void)transferText:tField :(BOOL)isBelow
{
    NSRect bounds;
    NSData *richTextData;
    NWDimText *theImage;
    NSColor *color;
    int vNum;
    float tHeight = [[tField font] pointSize];
    int mNum = [SCORE cMeasure];
    id pageView = [SCORE pageView];
    float xPos = [[SCORE vABar] vAPosX];
    float yPos = (isBelow ? ([[SCORE vABar] staffBottom] - tHeight) - T_OFFSET
                          : [[SCORE vABar] staffTop] + T_OFFSET);
    bounds.origin.y = yPos;
    bounds.origin.x = xPos;
    bounds.size.width = TEXT_DEF_WIDTH;
    bounds.size.height = tHeight;
    theImage = [[[NWDimText allocWithZone:nil] init] initTextFrame:bounds inView:pageView];
    [theImage setRoutineCode:DIMTEXT];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setx1:xPos];
    [theImage sety1:yPos];
    [theImage setx2:xPos + bounds.size.width];
    [theImage sety2:yPos + bounds.size.height];
    [theImage setCoords];
    [theImage setPageNum:[SCORE cPage]];
    [theImage setPageView:[SCORE pageView]];
    [theImage setStaffAssoc:[[SCORE vABar] currentStaff]];
    [theImage setMeasureNum:mNum];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setBeatPos:[SCORE beatCounter]];
    [theImage countSteps];
 
    richTextData = [tField RTFDFromRange:(NSRange){0, [[tField string] length]}];
    [[theImage text] replaceCharactersInRange:(NSRange){0, 0} withRTFD:richTextData];
    [[theImage text] setSelectedRange:(NSRange){0,0}];
   
//    [[theImage text] setString:[tField stringValue]];
//    [[theImage text] setFont:[tField font]];
    
    color = [controller getTextColor];
    [theImage setTextFillColor:color];
    [theImage resetCoords];
    [SCORE addText:theImage];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:theImage];
    [SCORE imageToCache:theImage];    
}
/*******************************/
- (NWGraphics *)createSystemDivider:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    int vNum;
    int mNum = [SCORE findMeasureFromCoords:x1:y1];
    int mNum2 = [SCORE findMeasureFromCoords:x2:y2];
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    [theImage setRoutineCode:SYSTEMDIVIDER];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x2 inMeasure:mNum2]];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
//    [SCORE imageToCache:theImage];
    return theImage;
}
/*******************************/
- (NWGraphics *)createBrace:(int)imageCode :(float)x1 :(float)y1 :(float)y2
{
    int mNum = [SCORE findMeasureFromCoords:x1:y1];
    int mNum2 = mNum;
    int vNum;
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    [theImage setRoutineCode:imageCode];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x1];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x1 inMeasure:mNum2]];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
//    [SCORE imageToCache:theImage];
    return theImage;
}
/*******************************/
- (NWGraphics *)createLine:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    int vNum;
    int mNum = [SCORE findMeasureFromCoords:x1:y1];
    int mNum2 = [SCORE findMeasureFromCoords:x2:y2];
    NSColor *color;
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    [theImage setRoutineCode:LINE];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
	int lType = [controller lineType];
	if (lType == PED_DOWN_UP || lType == PED_START || lType == PED_END || lType == BRACKET_SINGLE_UP || lType == BRACKET_SINGLE_LEFT || lType == PED_MID_END) 
		 [theImage setStaffAssoc:[SCORE closestStaffAbove:y1]];
	else [theImage setStaffAssoc:[SCORE closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x2 inMeasure:mNum2]];
    [theImage setLineWidth:[controller lineWidth]];
    color = [controller lineColor];
    [theImage setLineColor:color];
    [theImage setTheLineType:[controller lineType]];
    [theImage setIsDottedLine:[controller isSolidOrDashed]];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
//    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (NWGraphics *)createOval:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    int vNum;
    int mNum = [SCORE findMeasureFromCoords:x1:y1];
    int mNum2 = [SCORE findMeasureFromCoords:x2:y2];
    NSColor *color;
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    [theImage setRoutineCode:OVAL];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x2 inMeasure:mNum2]];
    [theImage setStaffAssoc:[SCORE closestStaff:(((y2 - y1) / 2) + y1)]];
    [theImage setLineWidth:[controller lineWidth]];
    color = [controller lineColor];
    [theImage setLineColor:color];
    color = [controller fillColor];
    [theImage setFillColor:color];
    [theImage setFillMethod:[controller fillMethod]];
    [theImage setForceSize:[controller rectHasFixedSize]];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
//    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (NWGraphics *)createRect:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    int mNum = [SCORE findMeasureFromCoords:x1:y1];
    int mNum2 = [SCORE findMeasureFromCoords:x2:y2];
    int vNum;
    NSColor *color;
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    [theImage setRoutineCode:RECTANGLE];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE closestStaff:(((y2 - y1) / 2) + y1)]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setVoiceNum:[SCORE cVoice]];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x2 inMeasure:mNum2]];
    [theImage setLineWidth:[controller lineWidth]];
    color = [controller lineColor];
    [theImage setLineColor:color];
    color = [controller fillColor];
    [theImage setFillColor:color];
    [theImage setFillMethod:[controller fillMethod]];
    [theImage setStaffAssoc:[SCORE closestStaff:y1]];
    [theImage setForceSize:[controller rectHasFixedSize]];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
          addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
  
//    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (NWGraphics *)createCresc:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(BOOL)withShift

{
    int mNum = [SCORE findMeasureFromCoords:x1:y1];
    int mNum2 = [SCORE findMeasureFromCoords:x2:y2];
    int vNum;
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    [theImage setRoutineCode:CRESC];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE closestStaffAbove:y1]];
   
    
    if ([CONTROLLER shouldAlignDynamics]) {
        float yPos = [[theImage staffAssoc] getDynamicLine];
        float height = y2 - y1;
        [theImage setx1:x1];
        [theImage setx2:x2];
        [theImage sety1:yPos];
        [theImage sety2:yPos + height];
        [theImage setCrescMidY:yPos];      
    }
    else {
        [theImage setx1:x1];
        [theImage setx2:x2];
        [theImage sety1:y1];
        [theImage sety2:y2];
        [theImage setCrescMidY:y1];
    }
	
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
	if (withShift) [theImage setHasNiente:YES];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x2 inMeasure:mNum2]];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
//    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/**************************/
#define LUTE_BASS 6
- (NWLute *)enterLute:(int)row :(int)col :(float)dur
{
    NWLute *theImage = [[NWLute allocWithZone:nil] init];
    int mNum = [SCORE cMeasure];
    float bPos = [SCORE beatCounter];
    int vNum;
    [SCORE setPreviousPos:bPos :mNum];
    [theImage setRoutineCode:LUTECHAR];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE findGStaffOfMeasure:mNum
                                                                    :[SCORE gStaffNumber]]];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setBeatPos:bPos];
    if (row == LUTE_BASS)
        [theImage setSteps:(((LUTE_COURSES - 1) - row) * 2) - 1];
    else [theImage setSteps:((LUTE_COURSES - 1) - row) * 2];
	if (row == LUTE_BASS) [theImage setCharacter:col + LUTE_BASS_CODE];
    else [theImage setCharacter:col];
    [theImage setTypeAndPitch:row :col];
    [theImage setNADuration:dur];
    [theImage setMeasureNum:mNum];
    [theImage setx1:[SCORE getXPosFromBeatPos:bPos inMeasure:mNum]];
    [theImage adjustToStaff];  		/* sets y2 */
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :bPos];
    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    if (![controller luteChordOn] && col < LUTE_FLAG_CODE)
        [SCORE incrementCursorBy:[controller luteIncrement]];
    return theImage;
}

/**************************/
 - (NWSlur5 *)createSlur5:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(float)x4 :(float)y4 :(float)x5 :(float)y5
{
    float temp;
    id system;
    NWSlur5 *theImage = [[NWSlur5 allocWithZone:nil] init];
    int mNum,mNum2,mNum3,mNum4, mNum5, vNum;
    if (x3 < x1) {
        temp = x1; x1 = x3; x3 = temp;
        temp = y1; y1 = y3; y3 = temp;
    }
    mNum = [SCORE findMeasureFromCoords:x1:y1];
    system = [SCORE findSystemFromMeasure:mNum];
    mNum2 = [SCORE findMeasureFrom:x2 onSystem:system];
    mNum3 = [SCORE findMeasureFrom:x3 onSystem:system];
    mNum4 = [SCORE findMeasureFrom:x4 onSystem:system];
    mNum5 = [SCORE findMeasureFrom:x5 onSystem:system];
    [theImage setRoutineCode:DOUBLESLUR];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setx3:x3];
    [theImage setx4:x4];
    [theImage setx5:x5];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage sety3:y3];
    [theImage sety4:y4];
    [theImage sety5:y5];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE closestStaff:y1]];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
    [SCORE whichStemButton];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    [theImage setMeasureNum3:mNum3];
    [theImage setMeasureNum4:mNum4];
    [theImage setMeasureNum5:mNum5];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage countSteps3];
    [theImage countSteps4];
    [theImage countSteps5];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x2 inMeasure:mNum2]];
    [theImage setBeatPos3:[SCORE getBeatPosFromX:x3 inMeasure:mNum3]];
    [theImage setBeatPos4:[SCORE getBeatPosFromX:x4 inMeasure:mNum4]];
    [theImage setBeatPos5:[SCORE getBeatPosFromX:x5 inMeasure:mNum5]];
    if ([CONTROLLER getSlurType]) [theImage setIsDottedLine:DASH1];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
     addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
    [self imageToUndoer:theImage];
    return theImage;
}
/*************************************/
- (NWSlur *)createSlur:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3
{
    float temp;
    id system;
    NWSlur *theImage = [[NWSlur allocWithZone:nil] init];
    int mNum,mNum2,mNum3,vNum;
    if (x3 < x1) {
        temp = x1; x1 = x3; x3 = temp;
        temp = y1; y1 = y3; y3 = temp;
    }
    mNum = [SCORE findMeasureFromCoords:x1:y1];
    system = [SCORE findSystemFromMeasure:mNum];
    mNum2 = [SCORE findMeasureFrom:x2 onSystem:system];
    mNum3 = [SCORE findMeasureFrom:x3 onSystem:system];
    [theImage setRoutineCode:SLUR];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setx3:x3];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage sety3:y3];
    
    
	[theImage setx4:x1];
	[theImage sety4:y1];
	[theImage setx5:x3];
	[theImage sety5:y3];

    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE closestStaff:y1]];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    [theImage setMeasureNum3:mNum3];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage countSteps3];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x2 inMeasure:mNum2]];
    [theImage setBeatPos3:[SCORE getBeatPosFromX:x3 inMeasure:mNum3]];
	if ([CONTROLLER getSlurType]) [theImage setIsDottedLine:DASH1];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
//    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/**************************/
- (NWCurve *)createCurve:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(BOOL)hasArrow
{
    float temp;
    NWCurve *theImage = [[NWCurve allocWithZone:nil] init];
    int mNum = [SCORE findMeasureFromCoords:x1:y1];
    int mNum2 = [SCORE findMeasureFromCoords:x2:y2];
    int mNum3 = [SCORE findMeasureFromCoords:x3:y3];
    int vNum;
    if (x3 < x1) {
        temp = x1; x1 = x3; x3 = temp;
        temp = y1; y1 = y3; y3 = temp;
    }
    [theImage setRoutineCode:CURVE];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setx3:x3];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage sety3:y3];
    
	[theImage setx4:x1];
	[theImage sety4:y1];
	[theImage setx5:x3];
	[theImage sety5:y3];

    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE closestStaff:y1]];
	[theImage setHasArrow:hasArrow];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    [theImage setMeasureNum3:mNum3];
    [theImage setVoiceNum:vNum];
    [theImage setLineWidth:[controller lineWidth]];
    [theImage setLineGray:[controller lineGray]];
    [theImage setIsDottedLine:[controller isSolidOrDashed]];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage countSteps3];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x2 inMeasure:mNum2]];
    [theImage setBeatPos3:[SCORE getBeatPosFromX:x3 inMeasure:mNum3]];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
//    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (NWSlur *)createAutoSlur:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(NWImage *)firstImage
{
    NWSlur *theImage = [[NWSlur allocWithZone:nil] init];
    int mNum = [firstImage measureNum];
    ScoreView *score = SCORE;
    id system = [score findSystemFromMeasure:mNum];
    int mNum2 = [score findMeasureFrom:x2 onSystem:system];
    int mNum3 = [score findMeasureFrom:x3 onSystem:system];
    int vNum;
    [theImage setRoutineCode:SLUR];
    [theImage setPointSize:[firstImage pointSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setx3:x3];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage sety3:y3];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setStaffAssoc:[firstImage staffAssoc]];
    vNum = [firstImage voiceNum];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    [theImage setMeasureNum3:mNum3];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage countSteps3];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
    [theImage setBeatPos3:[score getBeatPosFromX:x3 inMeasure:mNum3]];
	if ([CONTROLLER getSlurType]) [theImage setIsDottedLine:DASH1];

    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum]];
    [[score undoer] addNextImage:theImage];
    return theImage;
}
/*******************************/
- (NWGraphics *)createMRest:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(BOOL)fixed
{
    ScoreView *score = SCORE;
    int mNum = [score findMeasureFromCoords:x1:y1];
    int mNum2 = [score findMeasureFromCoords:x2:y2];
    int vNum;
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    if (fixed) [theImage setRoutineCode:MRESTFIXED];
    else [theImage setRoutineCode:MREST];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setStaffAssoc:[score closestStaff:y1]];
    vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    [theImage setVoiceNum:vNum];
    [theImage setNumber:atoi(curCom)];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum]];
    [self imageToUndoer:theImage];
    clearCommand = YES;
    return theImage;
}
/*******************************/
- (NWGraphics *)buildMRestInScore:(id)theScore :(float)x1 :(float)y1 :(float)x2 :(float)y2 :(int)num :(float)pSize :(float)bPos :(float)bPos2 :(int)mNum :(int)mNum2
{
    int vNum;
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init] ;
    [theImage setRoutineCode:MREST];
    [theImage setPointSize:pSize];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:theScore];
    [theImage setImageID:[theScore nextID]];
    [theImage setStaffAssoc:[theScore closestStaff:y1]];
    vNum = ([[theImage staffAssoc] gStaffNum] * [theScore voicesPerStaff]);
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos:bPos];
    [theImage setBeatPos2:bPos2];
    [theImage setNumber:num];
    [[[[theScore voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :bPos];
    [[theScore undoer] addNextImage:theImage];
    return theImage;
}
/*******************************/
- (NWGraphics *)createTrill:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    int vNum;
    ScoreView *score = SCORE;
    int mNum = [score findMeasureFromCoords:x1:y1];
    int mNum2 = [score findMeasureFromCoords:x2:y2];
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    [theImage setRoutineCode:TRILL];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setStaffAssoc:[score closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum]];
//    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (NWMoveableBeam *)createMoveableBeam:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    int vNum;
    ScoreView *score = SCORE;
    int mNum = [score findMeasureFromCoords:x1:y1];
    int mNum2 = [score findMeasureFromCoords:x2:y2];
    NWMoveableBeam *theImage = [[NWMoveableBeam allocWithZone:nil] init];
    [theImage setRoutineCode:MOVEBEAM];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setStaffAssoc:[score closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setNumBeams:atoi(curCom)];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum]];
 //   [score imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (NWGraphics *)createArp:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    int vNum;
    ScoreView *score = SCORE;
    int mNum = [score findMeasureFromCoords:x1:y1];
    int mNum2 = [score findMeasureFromCoords:x2:y2];
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    [theImage setRoutineCode:ARPEGGIO];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setStaffAssoc:[score closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum]];
//    [score imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (NWGraphics *)createOct:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(int)direction;
{
    int vNum;
    ScoreView *score = SCORE;
    int mNum = [score findMeasureFromCoords:x1:y1];
    int mNum2 = [score findMeasureFromCoords:x2:y2];
    NWGraphics *theImage = [[NWGraphics allocWithZone:nil] init];
    [theImage setRoutineCode: (direction == UP ? OCTAVA : OCTAVAB)];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setStaffAssoc:[score closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum]];
//    [score imageToCache:theImage];
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (NWMoveableTuplet *)createTuplet:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(int)direction;
{
    int vNum;
    ScoreView *score = SCORE;
    int mNum = [score findMeasureFromCoords:x1:y1];
    int mNum2 = [score findMeasureFromCoords:x2:y2];
    NWMoveableTuplet *theImage = [[NWMoveableTuplet allocWithZone:nil] init];
    [theImage setRoutineCode: MOVETUPLET];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setTupletDirection:direction];
    [self setTupletValues:theImage];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setStaffAssoc:[score closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum]];
//    [score imageToCache:theImage];
    [self imageToUndoer:theImage];
    clearCommand = YES;
    return theImage;
}
/*******************************/
- (void)setTupletValues:(NWMoveableTuplet *)image
{
    const char  *inTime;
    [image setTupletValue:atoi(curCom)];
    inTime = strrchr(curCom, ':');
    if (inTime && strlen(inTime) > 1) {
        [image setInTimeOf:atoi(&(inTime[1]))];
        [image toggleShowRatio];
    }
}
/*******************************/
/* the X and Y coordinates are set on initialization by the bounds */
/*******************************/
- (NWImportGraphic *)locateImportGraphic:(NWImportGraphic *)importImage
{
    int vNum;
    ScoreView *score = SCORE;
    int mNum = [score cMeasure];
    [importImage setRoutineCode:IMPORT_GRAPHIC];
    [importImage setNAScore:score];
    [importImage setImageID:[score nextID]];
    [importImage setStaffAssoc:[SCPAGE staffFromMeasure:[score cMeasure]
                                                                  num:[score staffNumber]]];
    [importImage setPointSize:[score currentImageSize]];
    [importImage setMeasureNum:mNum];
    [importImage setBeatPos:[score beatCounter]];
    vNum = ([[importImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [importImage setVoiceNum:vNum];
    [importImage setSteps:0];
    [importImage setx1:[score getXPosFromBeatPos:[score beatCounter]
                                                     inMeasure:mNum]];
    [importImage adjustToStaff];
    [importImage setCoordsFromBounds];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:importImage];
    [score doCache:[importImage bounds]];
    [self imageToUndoer:importImage];
    return importImage;
}
/*******************************/
- (NWImportGraphic *)placeImportGraphic:(NWImportGraphic *)importImage at:(NSPoint)pos inScore:(id)theScore
{
    int mNum, vNum;
    float xPos = pos.x - ([importImage imageWidth] / 2);
    float yPos = pos.y - ([importImage imageHeight] / 2);
  

    if ([SCORE multiPageDisplay]) {
        PageView *thisPage = [SCORE findPageViewInMulti:pos];
        if ([SCORE cPage] != [thisPage pageNumber]) {
            [SCORE shiftPage:[thisPage pageNumber]];
        }
        xPos -= [[SCORE cPageView] multiPageStartX];
        
    }
    
    [importImage setRoutineCode:IMPORT_GRAPHIC];
    [importImage setNAScore:theScore];
    [importImage setImageID:[theScore nextID]];
    [importImage setx1:xPos];
    [importImage sety1:yPos];
    mNum = [theScore findMeasureFromCoords:xPos :yPos];
    [importImage setStaffAssoc:[theScore closestStaff:yPos]];
    [importImage setMeasureNum:mNum];
    vNum = ([[importImage staffAssoc] gStaffNum] * [theScore voicesPerStaff]) +
        [theScore whichStemButton];
    [importImage setVoiceNum:vNum];
    [importImage setPointSize:[theScore currentImageSize]];
    [importImage setMeasureNum:mNum];
    [importImage setBeatPos:[theScore getBeatPosFromX:xPos
                                                          inMeasure:mNum]];
    [importImage countSteps];
    [importImage setCoordsFromBounds];
    [[[[theScore voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:importImage];
    [theScore doCache:[importImage bounds]];
    return importImage;
}
/*******************************/
- (NWDimText *)locateImportText:(NWDimText *)importImage
{
    ScoreView *score = SCORE;
    int mNum = [score cMeasure];
    int vNum;
    NSColor *color;
    float width = [importImage x2];
    float height = [importImage y2];
    [importImage setRoutineCode:DIMTEXT];
    [importImage setNAScore:score];
    [importImage setImageID:[score nextID]];
    [importImage setPageNum:[score cPage]];
    [importImage setPageView:[score pageView]];
    [importImage setStaffAssoc:[SCPAGE staffFromMeasure:[score cMeasure]
                                                                  num:[score staffNumber]]];
    [importImage setMeasureNum:mNum];
    [importImage setBeatPos:[score beatCounter]];
    vNum = ([[importImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [importImage setVoiceNum:vNum];
    [importImage setPointSize:[[importImage staffAssoc] pointSize]];
    [importImage setx1:[score getXPosFromBeatPos:[score beatCounter]
                                                     inMeasure:mNum]];
    [importImage setx2:[importImage x1] + width];
    [importImage sety1:[[importImage staffAssoc] y1]];
    [importImage sety2:[importImage y1] + height];
    [importImage setCoords];
    [importImage countSteps];
    [score addText:importImage];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:importImage];
    color = [controller getTextColor];
    [[importImage text] setTextColor:color];
    [importImage setTextFillColor:color];
    [score doCache:[importImage getEraseRect]];
//    [[score window] makeFirstResponder:[importImage text]];
    return importImage;
}
/*******************************/
- (NWDimText *)placeImportText:(NWDimText *)importImage at:(NSPoint)pos inScore:(id)theScore
{
    int mNum, vNum;
    NSColor *color;
    float xPos = pos.x - ([importImage width] / 2);
    float yPos = pos.y - ([importImage height] / 2);
    
    if ([SCORE multiPageDisplay]) {
        PageView *thisPage = [SCORE findPageViewInMulti:pos];
        if ([SCORE cPage] != [thisPage pageNumber]) {
            [SCORE shiftPage:[thisPage pageNumber]];
        }
        xPos -= [[SCORE cPageView] multiPageStartX];
        
    }
    [importImage setRoutineCode:DIMTEXT];
    [importImage setNAScore:theScore];
    [importImage setImageID:[theScore nextID]];
    [importImage setx1:xPos];
    [importImage sety1:yPos];
    [importImage setx2:xPos + [importImage width]];
    [importImage sety2:yPos + [importImage height]];
    [importImage setCoords];
    [importImage setPageNum:[theScore cPage]];
    [importImage setPageView:[theScore pageView]];
    mNum = [theScore findMeasureFromCoords:xPos :yPos];
    [importImage setStaffAssoc:[theScore closestStaff:yPos]];
    [importImage setMeasureNum:mNum];
    vNum = ([[importImage staffAssoc] gStaffNum] * [theScore voicesPerStaff]) +
        [theScore whichStemButton];
    [importImage setVoiceNum:vNum];
    [importImage setPointSize:[theScore currentImageSize]];
    [importImage setBeatPos:[theScore getBeatPosFromX:xPos inMeasure:mNum]];
    [importImage countSteps];
    [theScore addText:importImage];
    [[[[theScore voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:importImage];
    color = [controller getTextColor];
    [[importImage text] setTextColor:color];
    [importImage setTextFillColor:color];
    [theScore doCache:[importImage getEraseRect]];
    return importImage;
}
/*******************************/
- (NWText *)createTextWith:(NSPoint)MLoc inView:(id)pageView
{
    NSRect bounds;
    NSColor *color;
    int vNum;
    int	mNum = [SCORE findMeasureFromCoords:MLoc.x :MLoc.y];
    bounds.origin = MLoc;
    if (NSAppKitVersionNumber < NSAppKitVersionNumber10_6) bounds.origin.y -= TEXT_BELOW;
    else     bounds.origin.y += TEXT_BELOW;
    bounds.size.width = bounds.size.height = TEXT_HEIGHT;
    cImage = [[[NWText allocWithZone:nil] init] initTextFrame:bounds inView:pageView];
    [SCORE endEditingInText];
    [cImage setRoutineCode:TEXT];
    [cImage setNAScore:SCORE];
    [cImage setImageID:[SCORE nextID]];
    [cImage setPageNum:[SCORE cPage]];
    [cImage setCoords];
    [SCORE addTitleText:cImage];
    [cImage setStaffAssoc:[SCORE closestStaff:NSMidY(bounds)]];
    [cImage setPointSize:[[cImage staffAssoc] pointSize]];
    [cImage countSteps];
    [cImage setBeatPos:[SCORE getBeatPosFromX:bounds.origin.x
                                    inMeasure:mNum]];
    vNum = ([[cImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
    [SCORE whichStemButton];
    [cImage setVoiceNum:vNum];
    color = [controller getTextColor];
    [[(NWText *)cImage text] setTextColor:color];
    [cImage setTextFillColor:color];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
     addImage:cImage :[SCORE getBeatPosFromX:bounds.origin.x
                                   inMeasure:mNum]];
    [[SCORE window] makeFirstResponder:(NSResponder *)[cImage text]];
    [self setImageAsSelected:cImage];
    [self imageToUndoer:cImage];
    return cImage;
}
/*******************************/
   
- (void)createDimTextWith:(NSPoint)MLoc inView:(id)pageView
{
    NSRect bounds;
    NSColor *color;
    ScoreView *score = SCORE;
    int vNum;
    int mNum = [score findMeasureFromCoords:MLoc.x :MLoc.y];
    bounds.origin = MLoc;	
	if (NSAppKitVersionNumber < NSAppKitVersionNumber10_6) bounds.origin.y -= TEXT_BELOW;
	else     bounds.origin.y += TEXT_BELOW;
    bounds.size.width = bounds.size.height = TEXT_HEIGHT;
    cImage = [[[NWDimText allocWithZone:nil] init] initTextFrame:bounds inView:pageView];
    [score endEditingInText];
    [cImage setRoutineCode:DIMTEXT];
    [cImage setNAScore:score];
    [cImage setImageID:[score nextID]];
    [cImage setPageNum:[score cPage]];
    [cImage setCoords];
    [score addText:cImage];
    [cImage setStaffAssoc:[score closestStaff:NSMidY(bounds)]];
    vNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [cImage setVoiceNum:vNum];
    [cImage setPointSize:[[cImage staffAssoc] pointSize]];
    [cImage countSteps];
    color = [controller getTextColor];
    [[(NWText *)cImage text] setTextColor:color];
    [cImage setTextFillColor:color];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
       addImage:cImage :[score getBeatPosFromX:bounds.origin.x
                                                            inMeasure:mNum]];
    [[score window] makeFirstResponder:(NSResponder *)[cImage text]];
    [self setImageAsSelected:cImage];
    [self imageToUndoer:cImage];
}
/*******************************/
- (void)createMaxTextWith:(NSPoint)MLoc inView:(id)pageView
{
    NSRect bounds;
    int vNum;
    NSColor *color;
    ScoreView *score = SCORE;
    int mNum = [score findMeasureFromCoords:MLoc.x :MLoc.y];
    float pSize = [score currentImageSize];   
    bounds.origin = MLoc;
	if (NSAppKitVersionNumber < NSAppKitVersionNumber10_6) bounds.origin.y -= TEXT_BELOW;
	else     bounds.origin.y += TEXT_BELOW;
    bounds.size.width = pSize * MAXTEXT_MIN_WIDTH;
    bounds.size.height = pSize * MAXTEXT_MIN_HEIGHT;
    cImage = [[[NWMaxText allocWithZone:nil] init] initTextFrame:bounds inView:pageView];
    [score endEditingInText];
    [cImage setRoutineCode:MAXTEXT];
    [cImage setNAScore:score];
    [cImage setImageID:[score nextID]];
    [cImage setPageNum:[score cPage]];
    [[(NWText *)cImage text] setRichText:NO];
    [cImage setCoords];
    [score addText:cImage];
    [cImage setStaffAssoc:[score closestStaff:NSMidY(bounds)]];
    vNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
        [score whichStemButton];
    [cImage setVoiceNum:vNum];
    [cImage countSteps];
    color = [controller getTextColor];
    [[(NWText *)cImage text] setTextColor:color];
    [cImage setTextFillColor:color];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:cImage :[score getBeatPosFromX:bounds.origin.x
                                                            inMeasure:mNum]];
    [[score window] makeFirstResponder:(NSResponder *)[cImage text]];
    [self setImageAsSelected:cImage];
    [self imageToUndoer:cImage];
}
/*******************************/
- (float)findClosestBeatInMeasure:(int)mNum :(float)xPos
{
	MSpine *mSpine = [SCORE spineFromMeasure:mNum];
	return [mSpine closestBeatTo:xPos];
}
/*******************************/
- (void)createFWDTextWith:(NSPoint)MLoc inView:(id)pageView
{
	NSRect bounds;
	int vNum;
	NSColor *color;
	ScoreView *score = SCORE;
	int mNum = [score findMeasureFromCoords:MLoc.x :MLoc.y];
	float pSize = [score currentImageSize];  
	bounds.origin.x = [self findClosestBeatInMeasure:mNum :MLoc.x];
	if (NSAppKitVersionNumber < NSAppKitVersionNumber10_6) bounds.origin.y = MLoc.y - FWD_BELOW;
	else     bounds.origin.y = MLoc.y  + FWD_ABOVE;
	bounds.size.width = pSize * MAXTEXT_MIN_WIDTH;
	bounds.size.height = pSize * MAXTEXT_MIN_HEIGHT;
	cImage = [[[NWFwdText allocWithZone:nil] init] initTextFrame:bounds inView:pageView];
	[score endEditingInText];
	[cImage setRoutineCode:AS_FWDTEXT];
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage setPageNum:[score cPage]];
	[[(NWText *)cImage text] setRichText:NO];
	[cImage setCoords];
	[score addText:cImage];
	[cImage setStaffAssoc:[score closestStaff:NSMidY(bounds)]];
	vNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
	[score whichStemButton];
	[cImage setVoiceNum:vNum];
	[cImage setMeasureNum:mNum];
	[(NWFwdText *)cImage setMeasureNum2:mNum];
	[cImage countSteps];
	color = [controller getTextColor];
	[[(NWText *)cImage text] setTextColor:color];
	[cImage setTextFillColor:color];
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
	 addImage:cImage :[score getBeatPosFromX:bounds.origin.x
								   inMeasure:mNum]];
	[[score window] makeFirstResponder:[(NWText *)cImage text]];
	[self setImageAsSelected:cImage];
	[self imageToUndoer:cImage];
}
/*******************************/
- (void)createPFWDTextWith:(NSPoint)MLoc inView:(id)pageView
{
	NSRect bounds;
	int vNum;
	NSColor *color;
	ScoreView *score = SCORE;
	int mNum = [score findMeasureFromCoords:MLoc.x :MLoc.y];
	float pSize = [score currentImageSize];  
	bounds.origin.x = [self findClosestBeatInMeasure:mNum :MLoc.x];
	bounds.origin.y = MLoc.y + 4.0;
	bounds.size.width = pSize * MAXTEXT_MIN_WIDTH;
	bounds.size.height = pSize * MAXTEXT_MIN_HEIGHT;
	cImage = [[[NWPFwdText allocWithZone:nil] init] initTextFrame:bounds inView:pageView];
	[score endEditingInText];
	[cImage setRoutineCode:AS_PFWDTEXT];
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage setPageNum:[score cPage]];
	[[(NWText *)cImage text] setRichText:NO];
	[cImage setCoords];
	[score addText:cImage];
	[cImage setStaffAssoc:[score closestStaff:NSMidY(bounds)]];
	vNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
	[score whichStemButton];
	[cImage setVoiceNum:vNum];
	[cImage setMeasureNum:mNum];
	[(NWPFwdText *)cImage setMeasureNum2:mNum];
	[cImage countSteps];
	color = [controller getTextColor];
	[[(NWText *)cImage text] setTextColor:color];
	[cImage setTextFillColor:color];
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
	 addImage:cImage :[score getBeatPosFromX:bounds.origin.x
								   inMeasure:mNum]];
	[[score window] makeFirstResponder:(NSResponder *)[cImage text]];
	[self setImageAsSelected:cImage]; 
	[self imageToUndoer:cImage];
}	
/*******************************/

- (void)createGFWDTextWith:(NSPoint)MLoc inView:(id)pageView
{
	NSRect bounds;
	int vNum;
	NSColor *color;
	ScoreView *score = SCORE;
	int mNum = [score findMeasureFromCoords:MLoc.x :MLoc.y];
	float pSize = [score currentImageSize];  
	bounds.origin.x = [self findClosestBeatInMeasure:mNum :MLoc.x];	
	if (NSAppKitVersionNumber < NSAppKitVersionNumber10_6) bounds.origin.y = MLoc.y - FWD_BELOW;
	else     bounds.origin.y = MLoc.y  + FWD_ABOVE;
	bounds.size.width = pSize * MAXTEXT_MIN_WIDTH;
	bounds.size.height = pSize * MAXTEXT_MIN_HEIGHT;
	cImage = [[[NWGFwdText allocWithZone:nil] init] initTextFrame:bounds inView:pageView];
	[score endEditingInText];
	[cImage setRoutineCode:AS_GFWDTEXT];
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage setPageNum:[score cPage]];
	[[(NWText *)cImage text] setRichText:NO];
	[cImage setCoords];
	[score addText:cImage];
	[cImage setStaffAssoc:[score closestStaff:NSMidY(bounds)]];
	vNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
	[score whichStemButton];
	[cImage setVoiceNum:vNum];
	[cImage setMeasureNum:mNum];
	[(NWGFwdText *)cImage setMeasureNum2:mNum];
	[cImage countSteps];
	color = [controller getTextColor];
	[[(NWText *)cImage text] setTextColor:color];
	[cImage setTextFillColor:color];
	[cImage initGFWDButton];
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
	 addImage:cImage :[score getBeatPosFromX:bounds.origin.x
								   inMeasure:mNum]];
	[[score window] makeFirstResponder:[(NWText *)cImage text]];
	[self setImageAsSelected:cImage]; 
	[self imageToUndoer:cImage];
}
/*******************************/
- (void)createLFWDTextWith:(NSPoint)MLoc inView:(id)pageView
{
	NSRect bounds;
	int vNum;
	NSColor *color;
	ScoreView *score = SCORE;
	int mNum = [score findMeasureFromCoords:MLoc.x :MLoc.y];
	float pSize = [score currentImageSize];  
	bounds.origin.x = [self findClosestBeatInMeasure:mNum :MLoc.x];
	if (NSAppKitVersionNumber < NSAppKitVersionNumber10_6) bounds.origin.y = MLoc.y - FWD_BELOW;
	else     bounds.origin.y = MLoc.y  + FWD_ABOVE;
	bounds.size.width = pSize * MAXTEXT_MIN_WIDTH;
	bounds.size.height = pSize * MAXTEXT_MIN_HEIGHT;
	cImage = [[[NWLFwdText allocWithZone:nil] init] initTextFrame:bounds inView:pageView];
	[score endEditingInText];
	[cImage setRoutineCode:AS_LFWDTEXT];
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage setPageNum:[score cPage]];
	[[(NWText *)cImage text] setRichText:NO];
	[cImage setCoords];
	[score addText:cImage];
	[cImage setStaffAssoc:[score closestStaff:NSMidY(bounds)]];
	vNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
	[score whichStemButton];
	[cImage setVoiceNum:vNum];
	[cImage setMeasureNum:mNum];
	[(NWLFwdText *)cImage setMeasureNum2:mNum];
	[cImage countSteps];
	color = [controller getTextColor];
	[[(NWText *)cImage text] setTextColor:color];
	[cImage setTextFillColor:color];
	[cImage initGFWDButton];
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
	 addImage:cImage :[score getBeatPosFromX:bounds.origin.x
								   inMeasure:mNum]];
	[[score window] makeFirstResponder:[(NWText *)cImage text]];
	[self setImageAsSelected:cImage];
	[self imageToUndoer:cImage];
}	
/*******************************/
- (void)createKillFWDTextWith:(NSPoint)MLoc inView:(id)pageView
{
	NSRect bounds;
	int vNum;
	NSColor *color;
	ScoreView *score = SCORE;
	int mNum = [score findMeasureFromCoords:MLoc.x :MLoc.y];
	float pSize = [score currentImageSize];  
	bounds.origin.x = [self findClosestBeatInMeasure:mNum :MLoc.x];
	if (NSAppKitVersionNumber < NSAppKitVersionNumber10_6) bounds.origin.y = MLoc.y - FWD_BELOW;
	else     bounds.origin.y = MLoc.y  + FWD_ABOVE;
	bounds.size.width = pSize * MAXTEXT_MIN_WIDTH;
	bounds.size.height = pSize * MAXTEXT_MIN_HEIGHT;
	cImage = [[[NWKillFwdText allocWithZone:nil] init] initTextFrame:bounds inView:pageView];
	[score endEditingInText];
	[cImage setRoutineCode:AS_KILLFWDTEXT];
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage setPageNum:[score cPage]];
	[[(NWText *)cImage text] setRichText:NO];
	[cImage setCoords];
	[score addText:cImage];
	[cImage setStaffAssoc:[score closestStaff:NSMidY(bounds)]];
	vNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
	[score whichStemButton];
	[cImage setVoiceNum:vNum];
	[cImage setMeasureNum:mNum];
	[cImage countSteps];
	color = [controller getTextColor];
	[[(NWText *)cImage text] setTextColor:color];
	[cImage setTextFillColor:color];
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum]
	 addImage:cImage :[score getBeatPosFromX:bounds.origin.x
								   inMeasure:mNum]];
	[[score window] makeFirstResponder:[(NWText *)cImage text]];
	[self setImageAsSelected:cImage];
	[self imageToUndoer:cImage];
}	
/*******************************/
- (NWFiguredBass *)createFiguredBassFrom:(NSString *)text
{
    int vNum;
    NWFiguredBass *theImage = [[NWFiguredBass allocWithZone:nil] init];
    ScoreView *score = SCORE;
    [score setPreviousPos:[score scoreCursorPos] :[score cMeasure]];
    [theImage setRoutineCode:FIGUREDBASS];
    [theImage setx1:[score scoreCursorPos]];
    [theImage setStaffAssoc:[SCPAGE staffFromMeasure:[score cMeasure]
                                                               num:[score staffNumber]]];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setPageNum:[score cPage]];
    [theImage sety1:[[score page] lyricPositionOnStaff:[theImage staffAssoc]]];
    [theImage setFBText:text];
    [theImage setMeasureNum:[score cMeasure]];
    vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
    [theImage setVoiceNum:vNum];
    if (prevLyric && [prevLyric hasDash]) {
        [prevLyric setDashTo:theImage];
    }
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:[score cMeasure]]
                addImage:theImage :[score beatCounter]];
    [score addLyric:theImage];
    prevLyric = theImage;
    [score imageToCache:theImage];  // in this case we do have to draw the image...
    [self setImageAsSelected:theImage]; 
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (NWLyric *)createLyricFrom:(NSString *)text
{
    int vNum;
    NWLyric *theImage = [[NWLyric allocWithZone:nil] init];
    ScoreView *score = SCORE;
    [score setPreviousPos:[score scoreCursorPos] :[score cMeasure]];
    [theImage setRoutineCode:LYRICS];
    [theImage setx1:[score scoreCursorPos]];
    [theImage setStaffAssoc:[SCPAGE staffFromMeasure:[score cMeasure]
                                                               num:[score staffNumber]]];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setPageNum:[score cPage]];
    [theImage setLyricVerse:[score cVerse]];
    [theImage setLyricFont:[score lyricFont]];
    [theImage sety1:[[score page] lyricPositionOnStaff:[theImage staffAssoc]]];
    [theImage setLyricText:text];
    [theImage setMeasureNum:[score cMeasure]];
    vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
    [theImage setVoiceNum:vNum];
    if (curCom[strlen(curCom)-1] == '_') {
        if ([controller shouldMoveToGraphicNotes])
            [theImage setUnderscoreTo:[score findNextNoteIncludingGraphicNotes]];
        else [theImage setUnderscoreTo:[score findNextNote]];
        [theImage setHasUnderscore:YES];
    }
    if (prevLyric && [prevLyric hasDash]) {
        [prevLyric setDashTo:theImage];
    }
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:[score cMeasure]]
                addImage:theImage :[score beatCounter]];
    [score addLyric:theImage];
    prevLyric = theImage;
    [self setImageAsSelected:theImage];
//    [score imageToCache:theImage];	// in this case we do need to draw the image...
    [self imageToUndoer:theImage];
    return theImage;
}
/*******************************/
- (void)setImageAsSelected:(id)theImage
{
    NSRect oldRect;
    ScoreView *score = SCORE;
    oldRect = [score clearEditList];
	if ([score multiPageDisplay]) {
		if (!NSIsEmptyRect(oldRect))
			[[score cPageView] setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getEraseRect])];
		else [[score cPageView] setNeedsDisplayInRect:[theImage getEraseRect]];
	}
    else {
		if (!NSIsEmptyRect(oldRect))
        [[score documentView] setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getEraseRect])];
		else [[score documentView] setNeedsDisplayInRect:[theImage getEraseRect]];
	}
    [[[score controller] editList] addObject:theImage];
    [theImage setIsSelected:YES];
}
/*******************************/
- (void)checkPrevLyric:(NWLyric *)lyricImage
{
    if (lyricImage == prevLyric) prevLyric = nil;
}
/*******************************/
- (void)clearPrevLyric
{
    prevLyric = nil;
}
/*******************************/
- (float)durationForNoteType:(int)noteType
{
    if (noteType < DOUBLEWHOLENOTE || noteType > ONETWENTYNOTE) return 0.0;
    return durTable[noteType-DOUBLEWHOLENOTE];
}
/*******************************/
- (float)durationForNatNoteType:(int)noteType
{
    if (noteType < N_DOUBLEWHOLENOTE || noteType > N_LONGNOTE) return 0.0;
    if (noteType == N_LONGNOTE) return 8.0;
    return durTable[noteType-N_DOUBLEWHOLENOTE];
}
/*******************************/
- (float)durationForNatGraceNoteType:(int)rCode
{
    if (rCode < N_GRACEDOUBLEWHOLENOTE || rCode > N_GRACELONGNOTE) return 0.0;
    if (rCode == N_GRACELONGNOTE) return 8.0;
    return durTable[rCode-N_GRACEDOUBLEWHOLENOTE];
}
/*******************************/
- (float)durationForGraceNoteType:(int)rCode
{
	if (rCode < GRACEDOUBLEWHOLENOTE || rCode > GRACECHORD) return 0.0;
    return durTable[rCode - GRACEDOUBLEWHOLENOTE];
}
/*******************************/
/*******************************/
/*
all of these routines take DURATION values rather than BEAT values.
 */
/*******************************/
- (BOOL)inSameBeat :(float)startBeat :(float)endBeat :(float)bSize
{
    if ((int)(startBeat / bSize) == (int)((endBeat / bSize)-.0001))
        return YES;
    else return NO;
}
/*******************************/
- (BOOL)inHalfMeasure:(float)startDur :(float)endDur :(int)mNum inScore:(ScoreView *)score
{
    int startHalf,endHalf;
    float alterDur = endDur -.001;
    float maxDur = [[[score mInfoList] objectAtIndex:mNum] fullMeasureDur];
    if ([[[score mInfoList] objectAtIndex:mNum] allowsHalfMeasure]) {
        startHalf = (startDur < maxDur / 2.0 ? 1 : 2);
        endHalf = (alterDur < maxDur / 2.0 ? 1 : 2);
        if (startHalf == endHalf) {
            if ((int)((endDur - startDur) * 4.0) == 7) {
                if (startDur == 0.25) return NO;
                else if (endDur == 4.0) return NO;
                else return YES;
            }
            else return NO;
        }
        else return NO;
    }
    else return NO;
}
/*******************************/
- (BOOL)checkDottedQuarter:(float)startDur :(float)endDur :(int)mNum inScore:(ScoreView *)score
{
    float bSize = [[[score mInfoList] objectAtIndex:mNum] getBeatSize];
    int timeSig = [[[score mInfoList] objectAtIndex:mNum] numBeats];
    if (timeSig == 3) {
        if (startDur == 0.0 && (int)(endDur * DOTCONV_MUL / bSize) ==
            ONE_P_FIVE) return YES;
        else if ((int)(startDur * DOTCONV_MUL / bSize) == ONE_P_ZERO &&
                 (int)(endDur * DOTCONV_MUL / bSize) == TWO_P_FIVE) return YES;
    }

    return NO;
}
/*******************************/
- (BOOL)inSameMeasure:(float)endDur :(int)mNum  inScore:(ScoreView *)score
{
    if (endDur > [[[score mInfoList] objectAtIndex:mNum] fullMeasureDur])
        return NO;
    else return YES;
}
/*******************************/
- (BOOL)bothOnBeat:(float)startDur :(float)endDur :(float)bSize
{
    if ((startDur - endDur) == (bSize * 2)) return YES;
    if ((startDur - endDur) == (bSize * 4)) return YES;
    if ((fmod(bSize, 1.0) == 0.0) && ((startDur - endDur) == (bSize * 3)))
        return YES;
    return NO;
}
/*******************************/
- (BOOL)isOnSixteenth :(float)startDur :(float)endDur :(float)bSize
{
    float rem1 = fmod(startDur, bSize);
    float rem2 = fmod(endDur, bSize);
	if (bSize != 1.0) return NO;
	if (fmod(startDur, 0.25) != 0.0 || fmod(endDur, 0.25) != 0.0) return NO;
    if ((rem1 == 0.5 || rem1 == 0.0) && (rem2 == 0.5 || rem2 == 0.0)) return NO;
    else return YES;
}
/*******************************/
- (BOOL)isComplexDur:(float)startDur :(float)endDur :(float)bSize
{
	float dur = endDur - startDur;
	if (dur == 0.625) return YES;
	if (dur == 1.125) return YES;
	if (dur == 1.375) return YES;
	if (dur == 1.625) return YES;
	if (dur == 1.875) return YES;
	if (dur == 1.25) return YES;
	if (dur == 2.25) return YES;
	if (dur == 2.50) return YES;
	if (dur == 2.75) return YES;
	if (dur == 3.25) return YES;
	if (dur == 3.50) return YES;
	if (dur == 3.75) return YES;
	if (dur == 4.25) return YES;
	if (dur == 4.50) return YES;
	if (dur == 4.75) return YES;
	if (dur == 5.00) return YES;
	if (dur == 5.25) return YES;
	if (dur == 5.50) return YES;
	if (dur == 5.75) return YES;
	if (dur == 6.25) return YES;
	if (dur == 6.50) return YES;
	if (dur == 6.75) return YES;
	if (dur == 7.00) return YES;
	if (dur == 7.25) return YES;
	if (dur == 7.50) return YES;
	if (dur == 7.75) return YES;
	return NO;
}
/*******************************/
- (BOOL)crossesSmallBeat:(float)startDur :(float)endDur :(float)bSize
{
	int b1 = (int) startDur / bSize;
    int b2 = (int) endDur / bSize;
	if ((fmod(endDur, bSize) != 0.0) && b1 != b2) return YES;
	else return NO;
}
/*******************************/
/* returns DURATION OF REST OF MEASURE */
/*******************************/
- (float)remainderOfMeasure:(int)mNum :(float)durPos inScore:(ScoreView *)score
{
    return [[[score mInfoList] objectAtIndex:mNum] fullMeasureDur] - durPos;
}
/*******************************/
/* returns DURATION OF REST OF BEAT */
/*******************************/
- (float)remainderOfBeat:(float)bPos :(float)bSize :(float)dur :(int)mNum inScore:(ScoreView *)score
{
    float measureRem;
    float beatRem = (bSize - fmod(bPos, bSize));
	if (dur < beatRem) beatRem = dur;
    if (beatRem == bSize) {
        measureRem = [self remainderOfMeasure:mNum :bPos inScore:score];
        if (MIN(measureRem,dur) >= 4 * bSize) return 4 * bSize;
        else if (MIN(measureRem,dur) >= 3 * bSize &&
                 fmod(bSize, 1.0) == 0.0) return 3 * bSize;
        else if (MIN(measureRem,dur) >= 2 * bSize) return 2 * bSize;
        else return bSize;
    }
/* what are the conditions underwhich these can be used..
		- the the 
		
	if (dur == 0.625) return 0.125;
	if (dur == 1.125) return 0.125;
	if (dur == 1.375) return 0.375;
	if (dur == 1.625) return 0.125;
	if (dur == 1.875) return 0.375;
	if (dur == 1.25) return 0.25;
	if (dur == 1.75) return 0.75;
	if (dur == 2.25) return 0.25;
	if (dur == 2.50) return 0.5;
	if (dur == 2.75) return 0.75;
	if (dur == 3.25) return 0.25;
	if (dur == 3.50) return 0.5;
	if (dur == 3.75) return 0.75;
*/
	if (bSize == 1.5) {
		if (fmod(bPos, 0.5) == 0.0) return (floor(beatRem/0.5) * 0.5);
		else return beatRem;
	}
	else if (bSize == 3.0) {
		if (dur == 0.625) return 0.125;
		if (dur == 0.75) return 0.25;
		if (fmod(bPos, 1.0) == 0.0) return (floor(beatRem/1.0) * 1.0);
		else return beatRem;
	}
	else if (bSize == 0.75) {
		if (fmod(bPos, 0.25) == 0.0) return (floor(beatRem/0.25) * 0.25);
		else return beatRem;
	}
	else if (bSize == 0.375) {

		if (fmod(bPos, 0.125) == 0.0) return (floor(beatRem/0.125) * 0.125);
		else return beatRem;
	}
	if (bSize == 1.0) {
		if (dur == 0.625) return 0.125;
		if (fmod(bPos, 0.25) == 0.0) return (floor(beatRem/0.25) * 0.25);
		else return beatRem;
	}
	else if (bSize == 2.0 || bSize == 4.0) {
		if (fmod(bPos, 0.5) == 0.0) return (floor(beatRem/0.5) * 0.5);
		else return beatRem;
	}
	else if (bSize == 0.5) {
		if (fmod(bPos, 0.125) == 0.0) return (floor(beatRem/0.125) * 0.125);
		else return beatRem;
	}
    return beatRem;
}
/*******************************/
- (float)restRemainderOfBeat:(float)bPos :(float)bSize :(float)dur :(int)mNum inScore:(ScoreView *)score
{
    float measureRem;
    float beatRem = (bSize - fmod(bPos, bSize));
	if (dur < beatRem) beatRem = dur;
    if (beatRem == bSize) {
        measureRem = [self remainderOfMeasure:mNum :bPos inScore:score];
        if (bPos == 0.0 && dur == [[[score mInfoList] objectAtIndex:mNum]
            fullMeasureDur]) return measureRem;
        else if (MIN(measureRem,dur) >= 4 * bSize && fmod(bSize, 1.0) == 0.0) return 4 * bSize;
        else if (MIN(measureRem,dur) >= 3 * bSize && fmod(bSize, 1.0) == 0.0  && bSize != 1.0) return 3 * bSize;
        else if (MIN(measureRem,dur) >= 2 * bSize && bPos != 1.0) return 2 * bSize;
        else return bSize;
    }
/*
	if (dur == 0.625) return 0.125;
	if (dur == 1.125) return 0.125;
	if (dur == 1.375) return 0.375;
	if (dur == 1.625) return 0.125;
	if (dur == 1.875) return 0.375;
	if (dur == 1.25) return 0.25;
	if (dur == 1.75) return 0.75;
	if (dur == 2.25) return 0.25;
	if (dur == 2.50) return 0.5;
	if (dur == 2.75) return 0.75;
	if (dur == 3.25) return 0.25;
	if (dur == 3.50) return 0.5;
	if (dur == 3.75) return 0.75;
*/
	if (bSize == 1.5) {
		if (fmod(bPos, 0.5) == 0.0) return (floor(beatRem/0.5) * 0.5);
		else return beatRem;
		//		else return (0.5 - fmod(bPos, 0.5));
	}
	else if (bSize == 3.0) {
		if (dur == 0.625) return 0.125;
		if (dur == 0.75) return 0.25;
		if (fmod(bPos, 1.0) == 0.0) return (floor(beatRem/1.0) * 1.0);
		else return beatRem;
		//		else return (1.0 - fmod(bPos, 1.0));
	}
	else if (bSize == 0.75) {
		if (fmod(bPos, 0.25) == 0.0) return (floor(beatRem/0.25) * 0.25);
		else return beatRem;
		//		else return (0.25 - fmod(bPos, 0.25));
	}
	else if (bSize == 0.375) {
		if (fmod(bPos, 0.125) == 0.0) return (floor(beatRem/0.125) * 0.125);
		else return beatRem;
		//		else return (0.125 - fmod(bPos, 0.125));
	}
	if (bSize == 1.0) {
		if (fmod(bPos, 0.25) == 0.0) return (floor(beatRem/0.25) * 0.25);
		else return beatRem;
		//		else return (0.25 - fmod(bPos, 0.25));
	}
	else if (bSize == 2.0 || bSize == 4.0) {
		if (fmod(bPos, 0.5) == 0.0) return (floor(beatRem/0.5) * 0.5);
		else return beatRem;
		//		else return (0.5 - fmod(bPos, 0.5));
	}
	else if (bSize == 0.5) {
		if (fmod(bPos, 0.125) == 0.0) return (floor(beatRem/0.125) * 0.125);
		else return beatRem;
		//		else return (0.125 - fmod(bPos, 0.125));
	}
    return beatRem;
}
/*******************************/
- (int)typeFromDur:(float)dur
{
    dur = dur + ROUND_ADJUST;
    if (dur >= DOUBLEWHOLE_DUR)		return DOUBLEWHOLENOTE;
    else if (dur >= WHOLE_DUR) 		return WHOLENOTE;
    else if (dur >= HALF_DUR) 		return HALFNOTE;
    else if (dur >= QUARTER_DUR) 	return QUARTERNOTE;
    else if (dur >= EIGHTH_DUR) 	return EIGHTHNOTE;
    else if (dur >= SIXTEEN_DUR) 	return SIXTEENNOTE;
    else if (dur >= THIRTY_DUR) 	return THIRTYNOTE;
    else if (dur >= SIXTY_DUR) 		return SIXTYNOTE;
    else if (dur >= ONETWENTY_DUR) 	return ONETWENTYNOTE;
    else return 0;
}
/*******************************/
- (NWNote *)pasteNote:(NWNote *)theImage
{
    noteData theData;
    accidental = [theImage accidental];
    pasteImage = theImage;
    theData.inTimeOf = [theImage inTimeOf];
    theData.tuplet = [theImage tuplet];
    theData.duration = [theImage noteDuration];
    theData.gStaffNum = [[theImage staffAssoc] gStaffNum];
    theData.keyNum = [theImage keyNote];
    theData.velocity = [theImage velocity];
    theData.beatPos = [theImage beatPos];
    theData.measure = [theImage measureNum];
    theData.voiceOnStaff = [theImage voiceNum] % [SCORE voicesPerStaff];
    theData.artic = [theImage articulation];
    theData.slash = [theImage hasSlash];
    theData.headType = [theImage headType];
    theData.tremolo = [theImage tremolo];
    theData.tremOffset = [theImage tremOffset];
    if (isAGraceNote([theImage routineCode]))
        return [self pasteGraceNote:theImage fromData:&theData];
    else if (isANathanNote([theImage routineCode]))
        return [self pasteNatNote:theImage fromData:&theData];
    else if (isANathanGraceNote([theImage routineCode]))
        return [self pasteNatGraceNote:theImage fromData:&theData];
    return [self createNoteFromData:&theData];
}
/*******************************/
- (NWRest *)pasteRest:(NWRest *)theImage
{
    noteData theData;
    theData.inTimeOf = [theImage inTimeOf];
    theData.tuplet = [theImage tuplet];
    theData.duration = [theImage noteDuration];
    theData.gStaffNum = [[theImage staffAssoc] gStaffNum];
    theData.beatPos = [theImage beatPos];
    theData.measure = [theImage measureNum];
    theData.voiceOnStaff = [theImage voiceNum] % [SCORE voicesPerStaff];
    theData.artic = nil;
    return [self createRestFromData:&theData inScore:SCORE];
}
/************************************/
- (NWNote *)createNoteFromData:(noteData *)theData
{
    ScoreView *score = SCORE;
    float dur = (*theData).duration;
    float cBeat = [[[score mInfoList] objectAtIndex:(*theData).measure]
                realBeat:(*theData).beatPos];
    float beatSize = [[[score mInfoList] objectAtIndex:(*theData).measure]
        getBeatSize];
    float endBeat = [score roundCounter:cBeat+dur];
    NWNote *theImage;
    if (dur == 0.0) {
        pasteImage = nil;
        return nil;
    }
    if (![self inSameMeasure:endBeat :(*theData).measure inScore:score])
        theImage = [self startTie:cBeat :dur :beatSize :theData inScore:score];
    else if ([self inHalfMeasure:cBeat :endBeat :(*theData).measure inScore:score])
        theImage = [self insertNoteFromData:theData inScore:score];
    else if ([self checkDottedQuarter:cBeat :endBeat :(*theData).measure inScore:score])
        theImage = [self insertNoteFromData:theData inScore:score];
    else if ([self crossesSmallBeat:cBeat :endBeat :beatSize])
		theImage = [self startTie :cBeat :dur :beatSize :theData inScore:score];
	else if ([self isComplexDur:cBeat :endBeat :beatSize]) 
        theImage = [self startTie :cBeat :dur :beatSize :theData inScore:score];
    else if ([self isOnSixteenth:cBeat :endBeat :beatSize])
        theImage = [self startTie :cBeat :dur :beatSize :theData inScore:score];
    else if ([self inSameBeat:cBeat :endBeat :beatSize])
        theImage = [self insertNoteFromData:theData inScore:score];
    else if (dur > beatSize) {
        if ([self bothOnBeat :cBeat :endBeat :beatSize])
            theImage = [self insertNoteFromData:theData inScore:score];
        else theImage = [self startTie:cBeat :dur :beatSize :theData inScore:score];
    }
    else theImage = [self insertNoteFromData:theData inScore:score];
    pasteImage = nil;
    return theImage;
}
/************************************/
/************************************/
/************************************/
/** 	THIS IS THE NEW ROUTINE WHICH TAKES THE EXPLICIT COMMAND
AND BUILDS THE SPECIFIED NOTES REGARDLESS OF THEIR BEAT POSITIONS
**/
/************************************/
// SCORE BASED VERSION FOR BACKGROUND SCORES.....
/************************************/
/************************************/
- (NWNote *)createNoteFromData:(noteData *)theData inScore:(ScoreView *)score
{
	float dur = (*theData).duration;
	float cBeat = [[[score mInfoList] objectAtIndex:(*theData).measure]
				   realBeat:(*theData).beatPos];
	float beatSize = [[[score mInfoList] objectAtIndex:(*theData).measure]
					  getBeatSize];
	float endBeat = [score roundCounter:cBeat+dur];
	NWNote *theImage;
	if (dur == 0.0) {
		pasteImage = nil;
		return nil;
	}
	if (![self inSameMeasure:endBeat :(*theData).measure inScore:score])
		theImage = [self startTie:cBeat :dur :beatSize :theData inScore:score];
	else if ([self inHalfMeasure:cBeat :endBeat :(*theData).measure inScore:score])
		theImage = [self insertNoteFromData:theData];
	else if ([self checkDottedQuarter:cBeat :endBeat :(*theData).measure inScore:score])
		theImage = [self insertNoteFromData:theData];
	else if ([self crossesSmallBeat:cBeat :endBeat :beatSize])
		theImage = [self startTie :cBeat :dur :beatSize :theData inScore:score];
	else if ([self isComplexDur:cBeat :endBeat :beatSize]) 
		theImage = [self startTie :cBeat :dur :beatSize :theData inScore:score];
	else if ([self isOnSixteenth:cBeat :endBeat :beatSize])
		theImage = [self startTie :cBeat :dur :beatSize :theData inScore:score];
	else if ([self inSameBeat:cBeat :endBeat :beatSize])
		theImage = [self insertNoteFromData:theData inScore:score];
	else if (dur > beatSize) {
		if ([self bothOnBeat :cBeat :endBeat :beatSize])
			theImage = [self insertNoteFromData:theData inScore:score];
		else theImage = [self startTie:cBeat :dur :beatSize :theData inScore:score];
	}
	else theImage = [self insertNoteFromData:theData inScore:score];
	pasteImage = nil;
	return theImage;
}
/************************************/
- (NWNote *)buildNoteFromData:(noteData *)theData inScore:(ScoreView *)score
{
	NWNote *firstImage = nil;
	int counter = 0;
	if (gDurData[counter].baseDur != 0.0) {
		(*theData).duration = gDurData[counter].baseDur;
		if (gDurData[counter].dots == 1) (*theData).duration *= ONE_DOT_VALUE;
		else if (gDurData[counter].dots == 2) (*theData).duration *= TWO_DOTS_VALUE;
		(*theData).duration = (*theData).duration * gDurData[counter].inTimeOf
		/ gDurData[counter].tuplet;
		(*theData).tuplet = gDurData[counter].tuplet;
		(*theData).inTimeOf = gDurData[counter].inTimeOf;
		firstImage = [self insertNoteFromData:theData inScore:score];
	}
	return firstImage;
}	
/************************************/
/*******************************/
- (NWNote *)createTiedNotes:(NWNote *)lastNote inScore:(ScoreView *)score
{
	NWNote *theImage = nil;
	int mNum;
	float bPos;
	float rPos = [[[score mInfoList] objectAtIndex:[lastNote measureNum]]
				  realBeat:[lastNote beatPos]];
	if (remainingDuration > 0.0) {
		if ([self remainderOfMeasure:[lastNote measureNum] :rPos inScore:score] <= [lastNote noteDuration]) {
			mNum = [lastNote measureNum] + 1;
			if (mNum >= [[score mInfoList] count]) [score addANewPage];
			bPos = 0.0;
		}
		else {
			mNum = [lastNote measureNum];
			bPos = [lastNote beatPos] + [[[score mInfoList] objectAtIndex:mNum] beatsFromDuration:[lastNote noteDuration]];
		}
		theImage = [self makeTie :[[[score mInfoList] objectAtIndex:mNum] realBeat:bPos] :remainingDuration
								 :[[[score mInfoList] objectAtIndex:mNum] getBeatSize] :lastNote :mNum inScore:score];
	}
	remainingDuration = 0.0;
	return theImage;
}
/*******************************/
/*******************************/
- (NWNote *)insertNoteFromData:(noteData *)theData inScore:(ScoreView *)score
{
	NWStaff *wStaff = [score findGStaffOfMeasure:(* theData).measure
												:(* theData).gStaffNum];
	int gNum = (* theData).gStaffNum;
	int wClef = [[[score mInfoList] objectAtIndex:(* theData).measure]
				 clefOn:gNum at:(* theData).beatPos];
	int kSig = [[[score mInfoList] objectAtIndex:(*theData).measure] keySigOn:gNum];
	NWNote *theImage;
	NWArticulation *aImage;
	int noteType = [self calcNoteTypeFromData :theData];
	theImage = [[NWNote allocWithZone:nil] init];
	[theImage setRoutineCode:noteType];
	[theImage setPointSize:[score currentImageSize]];
	[theImage setStaffAssoc:wStaff];
	if (!(*theData).keyNum) {
		[theImage sety1:mouseLoc.y];
		[theImage countSteps];
	}
	else {
		if (pasteImage && accidental != NOACC) {
			[theImage setSteps:[pasteImage steps]];
			[theImage setAccidental:[pasteImage accidental]];
		}
		else {
			[theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
		}
		[theImage setY1FromSteps:[theImage steps]];
	}
	if (pasteImage) [theImage setSaveID:[pasteImage saveID]];	
	[theImage setLastSteps];
	lastQKSteps = [theImage steps];
	[theImage setClef:wClef];
	[theImage setNAScore:score];
	[theImage setImageID:[score nextID]];
	[theImage setx1:[score getXPosFromBeatPos:(*theData).beatPos
									inMeasure:(*theData).measure]];
	[theImage setx2:[theImage x1]];
	[theImage setAccidental:accidental];
	[theImage setTupletValue:(*theData).tuplet];
	[theImage setInTimeOf:(*theData).inTimeOf];
	[theImage setBeatPos:(*theData).beatPos];
	[theImage setNADuration:(*theData).duration];
	[theImage setDotted:calcDots(((*theData).duration),
								 (durTable[noteType-DOUBLEWHOLENOTE] * (float)(*theData).inTimeOf /
								  (float)(*theData).tuplet))];
	[theImage setMeasureNum:(*theData).measure];
	[theImage setVoiceNum:(*theData).voiceOnStaff + (gNum *[score voicesPerStaff])];
	[theImage setForceDirection:[self calcStemForceFrom:(*theData).voiceOnStaff]];
	[theImage setHasSlash:(*theData).slash];
	[theImage setHeadType:(*theData).headType];
	[theImage setTremolo:(*theData).tremolo];
	[theImage setTremOffset:(*theData).tremOffset];
	[theImage calcAccidental:kSig];
	[theImage calcKeyNote:kSig];
	[theImage chooseStemDirection];
	[theImage setDefaultStem];
	if ((*theData).velocity) [theImage setNoteVelocity:(*theData).velocity];
	else [theImage setNoteVelocity:[controller currentVel]];
	if ([controller shouldUseFicta]) [theImage setFicta:YES];
	if ((*theData).artic) {
		aImage = [[NWArticulation allocWithZone:nil] init];
		[aImage setRoutineCode:[(*theData).artic routineCode]];
		[aImage setNoteAssoc:theImage];
		[aImage setNAScore:score];
		[aImage setImageID:[score nextID]];
		[aImage setPointSize:[(NWArticulation *)((*theData).artic) pointSize]];
		[aImage setBeatPos:[theImage beatPos]];
		[aImage setMeasureNum:[theImage measureNum]];
		[aImage setVoiceNum:[theImage voiceNum]];
		[aImage setXOffset:[(*theData).artic xOffset]];
		[aImage setRelativePos:[(*theData).artic relativePos]];
		[aImage setStepsFrom:[(*theData).artic stepsFrom]];
		[theImage addArticulationImage:aImage];
		(*theData).artic = nil;
	}
	if (pasteImage) {
		if (isAnyNote([pasteImage routineCode])) {
			[theImage setNoteVelocity:[(NWNote *)pasteImage velocity]];
			[theImage setRelDuration:[pasteImage relDur]];
		}
	}
	return theImage;
}
/************************************/
/************************************/
- (NWNote *)buildTiesFrom:(NWNote *)prevImage inScore:(ScoreView *)score
{
	int mNum;
	int counter = 1;
	noteData theData;
	NWNote *nextImage = nil;
	float dPos;
	while (gDurData[counter].baseDur != 0.0) {
		theData.duration = gDurData[counter].baseDur;
		if (gDurData[counter].dots == 1) theData.duration *= ONE_DOT_VALUE;
		else if (gDurData[counter].dots == 2) theData.duration *= TWO_DOTS_VALUE;
		theData.duration = theData.duration * (float)gDurData[counter].inTimeOf / (float)gDurData[counter].tuplet;
		theData.tuplet = gDurData[counter].tuplet;
		theData.inTimeOf = gDurData[counter].inTimeOf;
		mNum = [prevImage measureNum];
		dPos = [[[score mInfoList] objectAtIndex:[prevImage measureNum]]
				realBeat:[prevImage beatPos]];
		dPos = [self nextBeatPos:dPos :[prevImage noteDuration] :&mNum inScore:score];
		theData.beatPos = [[[score mInfoList] objectAtIndex:mNum]
						   beatsFromDuration:dPos];
		theData.measure = mNum;
		nextImage = [self tieWithNoteData:&theData from:prevImage];
		prevImage = nextImage;
		counter++;
	}
	return nextImage;
}
/************************************/
- (NWNote *)createGraceNote:(int)noteType fromData:(noteData *)theData inScore:(ScoreView *)score
{
	NWStaff *wStaff = [score findGStaffOfMeasure:(*theData).measure:(*theData).gStaffNum];
	int gNum = (*theData).gStaffNum;
	int wClef = [[[score mInfoList] objectAtIndex:(*theData).measure] clefOn:gNum at:(*theData).beatPos];
	int kSig = [[[score mInfoList] objectAtIndex:(*theData).measure] keySigOn:gNum];
	NWNote *theImage = [[NWGraceNote allocWithZone:nil] init];
	[theImage setRoutineCode:noteType];
	[theImage setPointSize:[score currentImageSize]];
//	(*theData).slash = NO;
	[theImage setStaffAssoc:wStaff];
	[theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
	[theImage setY1FromSteps:[theImage steps]];
	[theImage setLastSteps];
	lastQKSteps = [theImage steps];	// save the last steps;
	[theImage setClef:wClef];
	[theImage setNAScore:score];
	[theImage setImageID:[score nextID]];
	
	[theImage setx1:mouseLoc.x];
	
	[theImage setx2:[theImage x1]];
	[theImage setAccidental:accidental];
	[theImage setTupletValue:(*theData).tuplet];
	[theImage setInTimeOf:(*theData).inTimeOf];
	[theImage setNADuration:(*theData).duration];
	[theImage setMeasureNum:(*theData).measure];
	[theImage setVoiceNum:(*theData).voiceOnStaff + (gNum *[score voicesPerStaff])];
	[theImage setHasSlash:(*theData).slash];
	[theImage setHeadType:(*theData).headType];
	[theImage setTremolo:(*theData).tremolo];
	[theImage setTremOffset:(*theData).tremOffset];
	[theImage setForceDirection:[self calcStemForceFrom:(*theData).voiceOnStaff]];
	[theImage chooseStemDirection];
	[theImage setDefaultStem];
	[theImage calcAccidental:kSig];
	[theImage calcKeyNote:kSig];
	if ((*theData).velocity) [theImage setNoteVelocity:(*theData).velocity];
	else [theImage setNoteVelocity:[controller currentVel]];
	if ([controller shouldUseFicta]) [theImage setFicta:YES];
	if ((*theData).artic) {
		[theImage addArticulationImage:(*theData).artic];
		(*theData).artic = nil;
	}
	return theImage;
}
/************************************/
/************************************/
/************************************/
/************************************/	
/************************************/
- (NWNote *)buildNoteFromData:(noteData *)theData
{
    NWNote *firstImage = nil;
    int counter = 0;
    if (gDurData[counter].baseDur != 0.0) {
        (*theData).duration = gDurData[counter].baseDur;
        if (gDurData[counter].dots == 1) (*theData).duration *= ONE_DOT_VALUE;
        else if (gDurData[counter].dots == 2) (*theData).duration *= TWO_DOTS_VALUE;
        (*theData).duration = (*theData).duration * (float)gDurData[counter].inTimeOf
            / (float)gDurData[counter].tuplet;
        (*theData).tuplet = gDurData[counter].tuplet;
        (*theData).inTimeOf = gDurData[counter].inTimeOf;
        firstImage = [self insertNoteFromData:theData];
    }
    return firstImage;
}
/************************************/
/************************************/
- (NWNote *)buildTiesFrom:(NWNote *)prevImage
{
    int mNum;
    int counter = 1;
    noteData theData;
    NWNote *nextImage = nil;
    float dPos;
    ScoreView *score = SCORE;
    while (gDurData[counter].baseDur != 0.0) {
        theData.duration = gDurData[counter].baseDur;
        if (gDurData[counter].dots == 1) theData.duration *= ONE_DOT_VALUE;
        else if (gDurData[counter].dots == 2) theData.duration *= TWO_DOTS_VALUE;
        theData.duration = theData.duration * (float)gDurData[counter].inTimeOf
            / (float)gDurData[counter].tuplet;
        theData.tuplet = gDurData[counter].tuplet;
        theData.inTimeOf = gDurData[counter].inTimeOf;
        mNum = [prevImage measureNum];
        dPos = [[[score mInfoList] objectAtIndex:[prevImage measureNum]]
                realBeat:[prevImage beatPos]];
        dPos = [self nextBeatPos:dPos :[prevImage noteDuration] :&mNum inScore:score];
        theData.beatPos = [[[score mInfoList] objectAtIndex:mNum]
                        beatsFromDuration:dPos];
        theData.measure = mNum;
        nextImage = [self tieWithNoteData:&theData from:prevImage];
        prevImage = nextImage;
        counter++;
    }
    return nextImage;
}
/************************************/
/************************************/
- (NWNote *)tieWithNoteData:(noteData *)theData from:(NWNote *)lastNote
{
    NWNote *nextNote;
    ScoreView *score = SCORE;
    (*theData).keyNum = [lastNote keyNote];
    (*theData).gStaffNum = [[lastNote staffAssoc] gStaffNum];
    (*theData).voiceOnStaff = [lastNote voiceNum] % [score voicesPerStaff];
    (*theData).artic = nil;
    (*theData).slash = [lastNote hasSlash];
    (*theData).headType = [lastNote headType];
    (*theData).tremolo = [lastNote tremolo];
    (*theData).tremOffset = [lastNote tremOffset];
    (*theData).velocity = [lastNote velocity];
    nextNote = [self insertNoteFromData:theData];
    [[score undoer] addNextImage:nextNote];
    if ([nextNote staffAssoc]) {
        [lastNote setTiedTo:nextNote];
        [nextNote setTiedFrom:lastNote];
        [lastNote setStartsTie:YES];
        [nextNote setEndsTie:YES];
        [nextNote setAccOn:NO];
		[lastNote setDottedTie:[CONTROLLER getTieType]];
//        [score imageToCache:lastNote];
        [score insertNewNote:nextNote];
    }
    return nextNote;
}
/************************************/
/************************************/
/************************************/
- (NWNote *)createGraceNote:(int)noteType fromData:(noteData *)theData
{
    ScoreView *score = SCORE;
    NWStaff *wStaff = [score findGStaffOfMeasure:(*theData).measure
                                                              :(*theData).gStaffNum];
    int gNum = (*theData).gStaffNum;
    int wClef = [[[score mInfoList] objectAtIndex:(*theData).measure]
                        clefOn:gNum at:(*theData).beatPos];
    int kSig = [[[score mInfoList] objectAtIndex:(*theData).measure] keySigOn:gNum];
    NWNote *theImage = [[NWGraceNote allocWithZone:nil] init];
    [theImage setRoutineCode:noteType];
    if (curCom[0] == _AMPERSAND) {
        [theImage setPointSize:[score currentImageSize]];
        (*theData).slash = NO;
    }
    else {
		(*theData).duration = THIRTY_DUR;
        [theImage setPointSize:[score currentImageSize] * GRACE_RELATIVE_SIZE];
        (*theData).slash = YES;
    }
    [theImage setStaffAssoc:wStaff];
    if (!(*theData).keyNum) {
        [theImage sety1:mouseLoc.y];
        [theImage countSteps];
    }
    else {
        if (pasteImage && accidental != NOACC) {
            [theImage setSteps:[pasteImage steps]];
            [theImage setAccidental:[pasteImage steps]];
        }
        else {
            [theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
        }
        [theImage setY1FromSteps:[theImage steps]];
    }
#ifdef SMART_SLUR
	if (pasteImage) [theImage setSaveID:[pasteImage saveID]];
#endif
    [theImage setLastSteps];
    lastQKSteps = [theImage steps];	// save the last steps;
    [theImage setClef:wClef];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setx1:mouseLoc.x];
    [theImage setx2:[theImage x1]];
    [theImage setAccidental:accidental];
    [theImage setTupletValue:(*theData).tuplet];
    [theImage setInTimeOf:(*theData).inTimeOf];
    [theImage setBeatPos:[score getBeatPosFromX:mouseLoc.x
                                                                  inMeasure:(* theData).measure]];
    [theImage setNADuration:(*theData).duration];
    [theImage setMeasureNum:(*theData).measure];
    [theImage setVoiceNum:(*theData).voiceOnStaff + (gNum *
                                                     [score voicesPerStaff])];
    [theImage setHasSlash:(*theData).slash];
    [theImage setHeadType:(*theData).headType];
    [theImage setTremolo:(*theData).tremolo];
    [theImage setTremOffset:(*theData).tremOffset];
    if (curCom[0] == _AMPERSAND) [theImage setForceDirection:
        [self calcStemForceFrom:(*theData).voiceOnStaff]];
    else [theImage setForceDirection:UP];
    [theImage chooseStemDirection];
    [theImage setDotted:[self searchForDots]];
    [theImage setDefaultStem];
    [theImage calcAccidental:kSig];
    [theImage calcKeyNote:kSig];
    if ((*theData).velocity) [theImage setNoteVelocity:(*theData).velocity];
	else [theImage setNoteVelocity:[controller currentVel]];
    if ([controller shouldUseFicta]) [theImage setFicta:YES];
    if ((*theData).artic) {
        [theImage addArticulationImage:(*theData).artic];
        (*theData).artic = nil;
    }
    return theImage;
}
/*******************************/
- (NWNote *)pasteGraceNote:(NWNote *)image fromData:(noteData *)theData
{
    NWArticulation *aImage;
    ScoreView *score = SCORE;
    NWStaff *wStaff = [score findGStaffOfMeasure:(*theData).measure
                                                              :(*theData).gStaffNum];
    int gNum = (*theData).gStaffNum;
    int wClef = [[[score mInfoList] objectAtIndex:(*theData).measure]
                        clefOn:gNum at:(*theData).beatPos];
    int kSig = [[[score mInfoList] objectAtIndex:(*theData).measure] keySigOn:gNum];
    NWNote *theImage = [[NWGraceNote allocWithZone:nil] init] ;
    accidental = [image accidental];
    pasteImage = image;
    [theImage setRoutineCode:[image routineCode]];
    [theImage setPointSize:[image pointSize]];
    [theImage setStaffAssoc:wStaff];
    if (!(*theData).keyNum) {
        [theImage sety1:mouseLoc.y];
        [theImage countSteps];
    }
    else {
        if (pasteImage && accidental != NOACC) {
            [theImage setSteps:[pasteImage steps]];
            [theImage setAccidental:[pasteImage accidental]];
        }
        else {
            [theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
        }
        [theImage setY1FromSteps:[theImage steps]];
    }
#ifdef SMART_SLUR
	if (pasteImage) [theImage setSaveID:[pasteImage saveID]];
#endif
    [theImage setLastSteps];
    [theImage setClef:wClef];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setx1:[score getXPosFromBeatPos:(*theData).beatPos
                                                  inMeasure:(*theData).measure]];
    [theImage setx2:[theImage x1]];
    [theImage setAccidental:accidental];
    [theImage setTupletValue:(*theData).tuplet];
    [theImage setInTimeOf:(*theData).inTimeOf];
    [theImage setBeatPos:(*theData).beatPos];
    [theImage setNADuration:(*theData).duration];
    [theImage setMeasureNum:(*theData).measure];
    [theImage setHasSlash:(*theData).slash];
    [theImage setHeadType:(*theData).headType];
    [theImage setTremolo:(*theData).tremolo];
    [theImage setTremOffset:(*theData).tremOffset];
    [theImage setVoiceNum:(*theData).voiceOnStaff + (gNum *
                                                     [score voicesPerStaff])];
    [theImage setForceDirection:[image forceDirection]];
    [theImage chooseStemDirection];
    [theImage setDefaultStem];
    [theImage calcAccidental:kSig];
    [theImage calcKeyNote:kSig];
    if ((*theData).velocity) [theImage setNoteVelocity:(*theData).velocity];
	else [theImage setNoteVelocity:[controller currentVel]];
    if ([controller shouldUseFicta]) [theImage setFicta:YES];
    if ((*theData).artic) {
        aImage = [[NWArticulation allocWithZone:nil] init];
        [aImage setRoutineCode:[(*theData).artic routineCode]];
        [aImage setNoteAssoc:theImage];
        [aImage setNAScore:score];
        [aImage setImageID:[score nextID]];
        [aImage setPointSize:[(NWArticulation *)((*theData).artic) pointSize]];
        [aImage setBeatPos:[theImage beatPos]];
        [aImage setMeasureNum:[theImage measureNum]];
        [aImage setVoiceNum:[theImage voiceNum]];
        [aImage setXOffset:[(*theData).artic xOffset]];
        [aImage setRelativePos:[(*theData).artic relativePos]];
        [aImage setStepsFrom:[(*theData).artic stepsFrom]];
        [theImage addArticulationImage:aImage];
        (*theData).artic = nil;
    }
    pasteImage = nil;
    return theImage;
}
/************************************/
/************************************/
/************************************/
/***   NATHAN NOTES   ***************/
/************************************/
/************************************/
- (NWNote *)createNatNote:(int)noteType fromData:(noteData *)theData
{
    ScoreView *score = SCORE;
    NWStaff *wStaff = [score findGStaffOfMeasure:(*theData).measure
                                                              :(*theData).gStaffNum];
    int gNum = (*theData).gStaffNum;
    int wClef = [[[score mInfoList] objectAtIndex:(*theData).measure]
                        clefOn:gNum at:(*theData).beatPos];
    int kSig = [[[score mInfoList] objectAtIndex:(*theData).measure] keySigOn:gNum];
    NWNote *theImage = [[NWNathanNote allocWithZone:nil] init];
    [theImage setRoutineCode:noteType];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setStaffAssoc:wStaff];
    if (!(*theData).keyNum) {
        [theImage sety1:mouseLoc.y];
        [theImage countSteps];
    }
    else {
        if (pasteImage && accidental != NOACC) {
            [theImage setSteps:[pasteImage steps]];
            [theImage setAccidental:[pasteImage steps]];
        }
        else {
            [theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
        }
        [theImage setY1FromSteps:[theImage steps]];
    }
#ifdef SMART_SLUR
	if (pasteImage) [theImage setSaveID:[pasteImage saveID]];
#endif
    [theImage setLastSteps];
    lastQKSteps = [theImage steps];	// save the last steps;
    [theImage setClef:wClef];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setx1:[score getXPosFromBeatPos:(*theData).beatPos
                                                  inMeasure:(*theData).measure]];
    [theImage setx2:[theImage x1]];
    [theImage setAccidental:accidental];
    [theImage setTupletValue:(*theData).tuplet];
    [theImage setInTimeOf:(*theData).inTimeOf];
    [theImage setBeatPos:(*theData).beatPos];
    [theImage setDotted:[self searchForDots]];
    if ([theImage dotted] == 1)(*theData).duration *= ONE_DOT_VALUE;
    else if ([theImage dotted] == 2) (*theData).duration *= TWO_DOTS_VALUE;
    [theImage setNADuration:(*theData).duration];
    [theImage setMeasureNum:(*theData).measure];
    [theImage setVoiceNum:(*theData).voiceOnStaff + (gNum *
                                                     [score voicesPerStaff])];
    [theImage setHasSlash:(*theData).slash];
    [theImage setHeadType:(*theData).headType];
    [theImage setTremolo:(*theData).tremolo];
    [theImage setTremOffset:(*theData).tremOffset];
    [theImage setForceDirection:[self calcStemForceFrom:(*theData).voiceOnStaff]];
    [theImage chooseStemDirection];
    [theImage setDefaultStem];
    [theImage calcAccidental:kSig];
    [theImage calcKeyNote:kSig];
    if ((*theData).velocity) [theImage setNoteVelocity:(*theData).velocity];
	else [theImage setNoteVelocity:[controller currentVel]];
    if ([controller shouldUseFicta]) [theImage setFicta:YES];
    if ((*theData).artic) {
        [theImage addArticulationImage:(*theData).artic];
        (*theData).artic = nil;
    }
    return theImage;
}
/*******************************/
-(NWNote *)pasteNatNote:(NWNote *)image fromData:(noteData *)theData
{
    NWArticulation *aImage;
    ScoreView *score = SCORE;
    float bDur;
    id wStaff = [score findGStaffOfMeasure:(*theData).measure
                                                        :(*theData).gStaffNum];
    int gNum = (*theData).gStaffNum;
    int wClef = [[[score mInfoList] objectAtIndex:(*theData).measure]
                        clefOn:gNum at:(*theData).beatPos];
    int kSig = [[[score mInfoList] objectAtIndex:(*theData).measure] keySigOn:gNum];
    NWNote *theImage = [[NWNathanNote allocWithZone:nil] init];
    accidental = [image accidental];
    pasteImage = image;
    [theImage setRoutineCode:[image routineCode]];
    [theImage setPointSize:[image pointSize]];
    [theImage setStaffAssoc:wStaff];
        if (!(*theData).keyNum) {
        [theImage sety1:mouseLoc.y];
        [theImage countSteps];
    }
    else {
        if (pasteImage && accidental != NOACC) {
            [theImage setSteps:[pasteImage steps]];
            [theImage setAccidental:[pasteImage steps]];
        }
        else {
            [theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
        }
        [theImage setY1FromSteps:[theImage steps]];
    }
#ifdef SMART_SLUR
		if (pasteImage) [theImage setSaveID:[pasteImage saveID]];
#endif
	[theImage setLastSteps];
    [theImage setClef:wClef];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setx1:[score getXPosFromBeatPos:(*theData).beatPos
                                                  inMeasure:(*theData).measure]];
    [theImage setx2:[theImage x1]];
    [theImage setAccidental:accidental];
    [theImage setTupletValue:(*theData).tuplet];
    [theImage setInTimeOf:(*theData).inTimeOf];
    [theImage setBeatPos:(*theData).beatPos];
    [theImage setNADuration:(*theData).duration];
    bDur = [self durationForNatNoteType:[theImage routineCode]];
    [theImage setDotted:calcDots(((*theData).duration),
                                 bDur * (float)(*theData).inTimeOf / (float)(*theData).tuplet)];
    [theImage setMeasureNum:(*theData).measure];
    [theImage setVoiceNum:(*theData).voiceOnStaff + (gNum * [score voicesPerStaff])];
    [theImage setForceDirection:[image forceDirection]];
    [theImage chooseStemDirection];
    [theImage setDefaultStem];
    [theImage calcAccidental:kSig];
    [theImage calcKeyNote:kSig];
    if ((*theData).velocity) [theImage setNoteVelocity:(*theData).velocity];
	else [theImage setNoteVelocity:[controller currentVel]];
    if ([controller shouldUseFicta]) [theImage setFicta:YES];
    if ((*theData).artic) {
        aImage = [[NWArticulation allocWithZone:nil] init];
        [aImage setRoutineCode:[(*theData).artic routineCode]];
        [aImage setNoteAssoc:theImage];
        [aImage setNAScore:score];
        [aImage setImageID:[score nextID]];
        [aImage setPointSize:[(NWArticulation *)((*theData).artic) pointSize]];
        [aImage setBeatPos:[theImage beatPos]];
        [aImage setMeasureNum:[theImage measureNum]];
        [aImage setVoiceNum:[theImage voiceNum]];
        [aImage setXOffset:[(*theData).artic xOffset]];
        [aImage setRelativePos:[(*theData).artic relativePos]];
        [aImage setStepsFrom:[(*theData).artic stepsFrom]];
        [theImage addArticulationImage:aImage];
        (*theData).artic = nil;
    }
    pasteImage = nil;
    return theImage;
}
/************************************/
/************************************/
- (NWNote *)createNatGraceNote:(int)noteType fromData:(noteData *)theData
{
    ScoreView *score = SCORE;
    NWStaff *wStaff = [score findGStaffOfMeasure:(*theData).measure
                                                              :(*theData).gStaffNum];
    int gNum = (*theData).gStaffNum;
    int wClef = [[[score mInfoList] objectAtIndex:(*theData).measure]
                        clefOn:gNum at:(*theData).beatPos];
    int kSig = [[[score mInfoList] objectAtIndex:(*theData).measure] keySigOn:gNum];
    NWNote  *theImage = [[NWGraceNathanNote allocWithZone:nil] init];
    [theImage setRoutineCode:noteType];
    [theImage setPointSize:[score currentImageSize]];
    (*theData).slash = NO;
    [theImage setStaffAssoc:wStaff];
    if (!(*theData).keyNum) {
        [theImage sety1:mouseLoc.y];
        [theImage countSteps];
    }
    else {
        if (pasteImage && accidental != NOACC) {
            [theImage setSteps:[pasteImage steps]];
            [theImage setAccidental:[pasteImage steps]];
        }
        else {
            [theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
        }
        [theImage setY1FromSteps:[theImage steps]];
    }
#ifdef SMART_SLUR
	if (pasteImage) [theImage setSaveID:[pasteImage saveID]];
#endif
    [theImage setLastSteps];
    lastQKSteps = [theImage steps];	// save the last steps;
    [theImage setClef:wClef];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setx1:mouseLoc.x];
    [theImage setx2:[theImage x1]];
    [theImage setAccidental:accidental];
    [theImage setTupletValue:(*theData).tuplet];
    [theImage setInTimeOf:(*theData).inTimeOf];
    [theImage setBeatPos:[score getBeatPosFromX:mouseLoc.x
                                                                  inMeasure:(* theData).measure]];
    [theImage setNADuration:(*theData).duration];
    [theImage setMeasureNum:(*theData).measure];
    [theImage setVoiceNum:(*theData).voiceOnStaff + (gNum *
                                                     [score voicesPerStaff])];
    [theImage setHasSlash:(*theData).slash];
    [theImage setHeadType:(*theData).headType];
    [theImage setTremolo:(*theData).tremolo];
    [theImage setTremOffset:(*theData).tremOffset];
    [theImage setForceDirection:[self calcStemForceFrom:(*theData).voiceOnStaff]];
    [theImage chooseStemDirection];
    [theImage setDotted:[self searchForDots]];
    [theImage setDefaultStem];
    [theImage calcAccidental:kSig];
    [theImage calcKeyNote:kSig];
    if ((*theData).velocity) [theImage setNoteVelocity:(*theData).velocity];
	else [theImage setNoteVelocity:[controller currentVel]];
    if ([controller shouldUseFicta]) [theImage setFicta:YES];
    if ((*theData).artic) {
        [theImage addArticulationImage:(*theData).artic];
        (*theData).artic = nil;
    }
    return theImage;
}
/*******************************/
- (NWNote *)pasteNatGraceNote:(NWNote *)image fromData:(noteData *)theData
{
    NWArticulation *aImage;
    ScoreView *score = SCORE;
    NWStaff *wStaff = [score findGStaffOfMeasure:(*theData).measure
                                                              :(*theData).gStaffNum];
    int gNum = (*theData).gStaffNum;
    int wClef = [[[score mInfoList] objectAtIndex:(*theData).measure]
                        clefOn:gNum at:(*theData).beatPos];
    int kSig = [[[score mInfoList] objectAtIndex:(*theData).measure] keySigOn:gNum];
    NWNote *theImage = [[NWGraceNathanNote allocWithZone:nil] init];
    pasteImage = image;
    accidental = [image accidental];
    [theImage setRoutineCode:[image routineCode]];
    [theImage setPointSize:[image pointSize]];
    [theImage setStaffAssoc:wStaff];
    if (!(*theData).keyNum) {
        [theImage sety1:mouseLoc.y];
        [theImage countSteps];
    }
    else {
        if (pasteImage && accidental != NOACC) {
            [theImage setSteps:[pasteImage steps]];
            [theImage setAccidental:[pasteImage steps]];
        }
        else {
            [theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
        }
        [theImage setY1FromSteps:[theImage steps]];
    }
#ifdef SMART_SLUR
	if (pasteImage) [theImage setSaveID:[pasteImage saveID]];
#endif
    [theImage setLastSteps];
    [theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
    [theImage setY1FromSteps:[theImage steps]];
    [theImage setLastSteps];
    [theImage setClef:wClef];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setx1:[score getXPosFromBeatPos:(*theData).beatPos
                                                  inMeasure:(*theData).measure]];
    [theImage setx2:[theImage x1]];
    [theImage setAccidental:accidental];
    [theImage setTupletValue:(*theData).tuplet];
    [theImage setInTimeOf:(*theData).inTimeOf];
    [theImage setBeatPos:(*theData).beatPos];
    [theImage setNADuration:(*theData).duration];
    [theImage setMeasureNum:(*theData).measure];
    [theImage setHasSlash:(*theData).slash];
    [theImage setHeadType:(*theData).headType];
    [theImage setTremolo:(*theData).tremolo];
    [theImage setTremOffset:(*theData).tremOffset];
    [theImage setVoiceNum:(*theData).voiceOnStaff + (gNum *
                                                     [score voicesPerStaff])];
    [theImage setForceDirection:[image forceDirection]];
    [theImage chooseStemDirection];
    [theImage setDefaultStem];
    [theImage calcAccidental:kSig];
    [theImage calcKeyNote:kSig];
    if ((*theData).velocity) [theImage setNoteVelocity:(*theData).velocity];
	else [theImage setNoteVelocity:[controller currentVel]];
    if ([controller shouldUseFicta]) [theImage setFicta:YES];
    if ((*theData).artic) {
        aImage = [[NWArticulation allocWithZone:nil] init];
        [aImage setRoutineCode:[(*theData).artic routineCode]];
        [aImage setNoteAssoc:theImage];
        [aImage setNAScore:score];
        [aImage setImageID:[score nextID]];
        [aImage setPointSize:[(NWArticulation *)((*theData).artic) pointSize]];
        [aImage setBeatPos:[theImage beatPos]];
        [aImage setMeasureNum:[theImage measureNum]];
        [aImage setVoiceNum:[theImage voiceNum]];
        [aImage setXOffset:[(*theData).artic xOffset]];
        [aImage setRelativePos:[(*theData).artic relativePos]];
        [aImage setStepsFrom:[(*theData).artic stepsFrom]];
        [theImage addArticulationImage:aImage];
        (*theData).artic = nil;
    }
    pasteImage = nil;
    return theImage;
}
/************************************/
- (void)fixComplexDuration:(float *)cDur :(float *)rDur
{
	if (*rDur == 0.0) {
		if (*cDur == 0.3125) {
			*cDur = 0.25;
			*rDur = 0.0625;
		}
		if (*cDur == 0.625) {
			*cDur = 0.5;
			*rDur = 0.125;
		}
		else if (*cDur == 1.125) {
			*cDur = 1.0;
			*rDur = 0.125;
		}
		else if (*cDur == 1.25) {
			*cDur = 1.0;
			*rDur = 0.25;
		}
		else if (*cDur == 1.625) {
			*cDur = 1.0;
			*rDur = 0.625;
		}
		else if (*cDur == 1.875) {
			*cDur = 1.0;
			*rDur = 0.875;
		}
		else if (*cDur == 2.25) {
			*cDur = 2.0;
			*rDur = 0.25;
		}
		else if (*cDur == 2.50) {
			*cDur = 2.0;
			*rDur = 0.50;
		}
		else if (*cDur == 2.75) {
			*cDur = 2.0;
			*rDur = 0.75;
		}
		else if (*cDur == 3.25) {
			*cDur = 3.0;
			*rDur = 0.25;
		}
	}
}
/************************************/
- (NWNote *)startTie:(float)bPos :(float)dur :(float)bSize :(noteData *)theData inScore:(ScoreView *)score
{
	float curDur = [self remainderOfBeat:bPos :bSize :dur :(*theData).measure inScore:score];
	remainingDuration = dur - curDur;
	if (remainingDuration == 0.0) {
		[self fixComplexDuration:&curDur :&remainingDuration];
	}
	(*theData).duration = curDur;
	return [self insertNoteFromData:theData inScore:score];
}
	
/************************************/
/************************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (NWNote *)makeTie:(float)bPos :(float)dur :(float)bSize :(NWNote *)lastNote :(int)mNum inScore:(ScoreView *)score
{
    noteData theData;
    float curDur;
    NWNote *nextNote;
    accidental = [lastNote accidental];
    pasteImage = lastNote;
    while (remainingDuration > 0.0) {
		if (remainingDuration > bSize || [self isComplexDur:bPos :bPos+remainingDuration :bSize]) 
			curDur = [self remainderOfBeat:bPos :bSize :remainingDuration :mNum inScore:score];
        else curDur = remainingDuration;
		if (remainingDuration == 0.0) {
			[self fixComplexDuration:&curDur :&remainingDuration];
		}
        theData.keyNum = [lastNote keyNote];
        theData.measure = mNum;
        theData.beatPos = [[[score mInfoList] objectAtIndex:mNum]
                        beatsFromDuration:bPos];
        theData.gStaffNum = [[lastNote staffAssoc] gStaffNum];
        theData.voiceOnStaff = [lastNote voiceNum] % [score voicesPerStaff];
        theData.duration = curDur;
        theData.artic = nil;
        theData.slash = [lastNote hasSlash];
        theData.headType = [lastNote headType];
        theData.tremolo = [lastNote tremolo];
        theData.tremOffset = [lastNote tremOffset];
		theData.velocity = [lastNote velocity];
        [self checkForTuplet:&theData];
        nextNote = [self insertNoteFromData:&theData];
        [[score undoer] addNextImage:nextNote];
        if ([nextNote staffAssoc]) {
            [lastNote setTiedTo:nextNote];
            [nextNote setTiedFrom:lastNote];
            [lastNote setStartsTie:YES];
            [nextNote setEndsTie:YES];
			[lastNote setDottedTie:[CONTROLLER getTieType]];
            [nextNote setAccOn:NO];
 //           [score imageToCache:lastNote];
            lastNote = nextNote;
            [score insertNewNote:nextNote];
            bPos = [self nextBeatPos:bPos :curDur :&mNum inScore:score];
            remainingDuration -= curDur;
        }
        else remainingDuration = 0.0;		/** DON'T DO ANY MORE **/
    }
    pasteImage = nil;
    return lastNote;
}
/*******************************/
/*******************************/
- (float)nextBeatPos:(float)bPos :(float)dur :(int *)mNum inScore:(ScoreView *)score
{
    float maxDur = [[[score mInfoList] objectAtIndex:*mNum] fullMeasureDur];
    dur += bPos;
    while (dur >= maxDur-.001) {
        *mNum = *mNum + 1;
        dur -= maxDur;
        if (*mNum >= [[score mInfoList] count]) [score addANewPage];
        maxDur = [[[score mInfoList] objectAtIndex:*mNum] fullMeasureDur];
    }
    return dur;
}
/*******************************/
/*    this one should be passed the articulation or nil */
- (NWNote *)insertNoteFromData:(noteData *)theData 
{
    ScoreView *score = [controller scoreView];
    NWStaff *wStaff = [score findGStaffOfMeasure:(* theData).measure
                                                              :(* theData).gStaffNum];
    int gNum = (* theData).gStaffNum;
    int wClef = [[[score mInfoList] objectAtIndex:(* theData).measure]
                        clefOn:gNum at:(* theData).beatPos];
    int kSig = [[[score mInfoList] objectAtIndex:(*theData).measure] keySigOn:gNum];
//	int vel = theData->velocity;
    NWNote *theImage;
    NWArticulation *aImage;
    int noteType = [self calcNoteTypeFromData :theData];
    theImage = [[NWNote allocWithZone:nil] init];
    [theImage setRoutineCode:noteType];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setStaffAssoc:wStaff];
    if (!(*theData).keyNum) {
        [theImage sety1:mouseLoc.y];
        [theImage countSteps];
    }
    else {
        if (pasteImage && accidental != NOACC) {
            [theImage setSteps:[pasteImage steps]];
            [theImage setAccidental:[pasteImage accidental]];
        }
        else {
            [theImage setSteps:[self countSteps:(*theData).keyNum :wClef :kSig]];
        }
        [theImage setY1FromSteps:[theImage steps]];
    }
#ifdef SMART_SLUR
	if (pasteImage) [theImage setSaveID:[pasteImage saveID]];
#endif		
    [theImage setLastSteps];
    lastQKSteps = [theImage steps];	// save the last steps;
    [theImage setClef:wClef];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setx1:[score getXPosFromBeatPos:(*theData).beatPos
                                                  inMeasure:(*theData).measure]];
    [theImage setx2:[theImage x1]];
    [theImage setAccidental:accidental];
    [theImage setTupletValue:(*theData).tuplet];
    [theImage setInTimeOf:(*theData).inTimeOf];
    [theImage setBeatPos:(*theData).beatPos];
    [theImage setNADuration:(*theData).duration];
    [theImage setDotted:calcDots(((*theData).duration),
                                 (durTable[noteType-DOUBLEWHOLENOTE] * (float)(*theData).inTimeOf /
                                  (float)(*theData).tuplet))];
    [theImage setMeasureNum:(*theData).measure];
    [theImage setVoiceNum:(*theData).voiceOnStaff + (gNum *
                                                     [score voicesPerStaff])];
    [theImage setForceDirection:
        [self calcStemForceFrom:(*theData).voiceOnStaff]];
    [theImage setHasSlash:(*theData).slash];
    [theImage setHeadType:(*theData).headType];
    [theImage setTremolo:(*theData).tremolo];
    [theImage setTremOffset:(*theData).tremOffset];
    [theImage calcAccidental:kSig];
    [theImage calcKeyNote:kSig];
    [theImage chooseStemDirection];
    [theImage setDefaultStem];
    if ((*theData).velocity) [theImage setNoteVelocity:(*theData).velocity];
	else [theImage setNoteVelocity:[controller currentVel]];
    if ([controller shouldUseFicta]) [theImage setFicta:YES];
    if ((*theData).artic) {
        aImage = [[NWArticulation allocWithZone:nil] init];
        [aImage setRoutineCode:[(*theData).artic routineCode]];
        [aImage setNoteAssoc:theImage];
        [aImage setNAScore:score];
        [aImage setImageID:[score nextID]];
        [aImage setPointSize:[(NWArticulation *)((*theData).artic) pointSize]];
        [aImage setBeatPos:[theImage beatPos]];
        [aImage setMeasureNum:[theImage measureNum]];
        [aImage setVoiceNum:[theImage voiceNum]];
        [aImage setXOffset:[(*theData).artic xOffset]];
        [aImage setRelativePos:[(*theData).artic relativePos]];
        [aImage setStepsFrom:[(*theData).artic stepsFrom]];
        [theImage addArticulationImage:aImage];
        (*theData).artic = nil;
    }
    if (pasteImage) {
        if (isAnyNote([pasteImage routineCode])) {
            [theImage setNoteVelocity:[(NWNote *)pasteImage velocity]];
            [theImage setRelDuration:[pasteImage relDur]];
        }
    }
    return theImage;
}
/*******************************/
- (int)calcStemForceFrom:(int)vNum
{
    switch (vNum) {
        case 1: return UP;
        case 2: return DOWN;
        default: return BOTH;
    }
}
/*******************************/
- (float)durationForRestType:(int)restType
{
    if (restType < DOUBLEWHOLEREST || restType > FOURBEATREST) return 0.0;
    else if (restType == WHOLEREST) return [[[SCORE mInfoList] objectAtIndex:[SCORE cMeasure]] fullMeasureDur];
    else
        return durRestTable[restType-DOUBLEWHOLEREST];
}
/*******************************/
- (float)durationForGraceRestType:(int)restType
{
    if (restType < GRACEWHOLEREST || restType > GRACESIXTYREST) return 0.0;
    else return durRestTable[restType-GRACEWHOLEREST+1];
}
/*******************************/
- (int)restTypeFromDur:(float)dur
{
    dur = dur +  ROUND_ADJUST;
    if (dur >= DOUBLEWHOLE_DUR) 	return DOUBLEWHOLEREST;
    else if (dur >= WHOLE_DUR) 	return FOURBEATREST;
    else if (dur >= HALF_DUR) 		return HALFREST;
    else if (dur >= QUARTER_DUR) 	return QUARTERREST;
    else if (dur >= EIGHTH_DUR) 	return EIGHTHREST;
    else if (dur >= SIXTEEN_DUR) 	return SIXTEENREST;
    else if (dur >= THIRTY_DUR) 	return THIRTYREST;
    else if (dur >= SIXTY_DUR) 		return SIXTYREST;
    else if (dur >= ONETWENTY_DUR) 	return ONETWENTYREST;
    else return 0;
}
/************************************/
/*********** RESTS ******************/
/************************************/
- (void)insertWholeRest:(int)mNum :(int)gNum :(int)vNum :(float)dur :(float)bPos
                       inScore:(id)theScore
{
    id wStaff = [theScore findGStaffOfMeasure:mNum :gNum];
    id theImage = nil;
    int restType = WHOLEREST;
    theImage = [[NWRest allocWithZone:nil] init];
    [theImage setRoutineCode:restType];
    [theImage setStaffAssoc:wStaff];
    [theImage setMeasureNum:mNum];
    [theImage setVoiceNum:vNum];
    [theImage setNAScore:theScore];
    [theImage setImageID:[theScore nextID]];
    [theImage setx1:[theScore getXPosFromBeatPos:bPos inMeasure:mNum]];
    [theImage setTupletValue:1];
    [theImage setInTimeOf:1];
    [theImage setBeatPos:bPos];
    [theImage sety1:[[theImage staffAssoc] midLine]];
    [theImage setPointSize:[theScore currentImageSize]];
    [theImage setDefaultStem];
    [theImage countSteps];
    [theImage setNADuration:dur];
    [theImage setDotted:0];
    [theScore insertNewRest:theImage];
}
/************************************/
- (void)insertRest:(int)mNum :(int)gNum :(int)vNum :(float)dur :(float)bPos
{
    ScoreView *score = SCORE;
    NWRest *theImage;
    noteData aNoteData;	
	if (dur > 0.05) {
		aNoteData.duration = dur;
		aNoteData.keyNum = 0;
		aNoteData.measure = mNum;
		aNoteData.gStaffNum = gNum;
		aNoteData.voiceOnStaff = vNum % [score voicesPerStaff];
		aNoteData.beatPos = bPos;
		aNoteData.tuplet = 1;
		aNoteData.inTimeOf = 1;
		aNoteData.artic = nil;
		aNoteData.slash = NO;
		theImage = [self createRestFromData:&aNoteData inScore:score];
		[score insertNewRest:theImage];
		[[score undoer] addNextImage:theImage];
		theImage = [self createOtherRests:theImage inScore:score];
	}
}
/************************************/
- (NWRest *)buildRestFromData:(noteData *)theData inScore:(ScoreView *)score
{
    NWRest *firstImage = nil;
    int counter = 0;
    if (gDurData[counter].baseDur != 0.0) {
        (*theData).duration = gDurData[counter].baseDur;
        if (gDurData[counter].dots == 1) (*theData).duration *= ONE_DOT_VALUE;
        else if (gDurData[counter].dots == 2) (*theData).duration *= TWO_DOTS_VALUE;
        (*theData).duration = (*theData).duration * (float)gDurData[counter].inTimeOf
            / (float)gDurData[counter].tuplet;
        (*theData).tuplet = gDurData[counter].tuplet;
        (*theData).inTimeOf = gDurData[counter].inTimeOf;
        firstImage = [self insertRestFromData:theData inScore:score];
    }
    return firstImage;
}
/************************************/
/************************************/
- (NWRest *)buildOtherRestsFrom:(NWRest *)prevImage inScore:(ScoreView *)score
{
    int mNum;
    int counter = 1;
    noteData theData;
    NWRest *nextImage = nil;
    float dPos;
    while (gDurData[counter].baseDur != 0.0) {
        theData.duration = gDurData[counter].baseDur;
        if (gDurData[counter].dots == 1) theData.duration *= ONE_DOT_VALUE;
        else if (gDurData[counter].dots == 2) theData.duration *= TWO_DOTS_VALUE;
        theData.duration = theData.duration * (float)gDurData[counter].inTimeOf
            / (float)gDurData[counter].tuplet;
        theData.tuplet = gDurData[counter].tuplet;
        theData.inTimeOf = gDurData[counter].inTimeOf;
        mNum = [prevImage measureNum];
        dPos = [[[score mInfoList] objectAtIndex:[prevImage measureNum]]
                        realBeat:[prevImage beatPos]];
        dPos = [self nextBeatPos:dPos :[prevImage noteDuration] :&mNum inScore:score];
        theData.beatPos = [[[score mInfoList] objectAtIndex:mNum] beatsFromDuration:dPos];
        theData.measure = mNum;
        theData.keyNum = 0;
        theData.gStaffNum = [[prevImage staffAssoc] gStaffNum];
        theData.voiceOnStaff = [prevImage voiceNum] % [score voicesPerStaff];
        theData.artic = nil;
        nextImage = [self insertRestFromData:&theData inScore:score];
        [nextImage setY1FromSteps:[prevImage steps]];
        [[score undoer] addNextImage:nextImage];
//        [score imageToCache:nextImage];
        [score insertNewRest:nextImage];
        prevImage = nextImage;
        counter++;
    }
    return nextImage;
}
/*******************************/
- (NWRest *)insertRestFromData:(noteData *)theData inScore:(ScoreView *)score
{
	NWStaff *wStaff = [score findGStaffOfMeasure:(*theData).measure
												:(* theData).gStaffNum];
	NWRest *theImage = nil;
	int restType = [self calcRestTypeFromData :theData];
	if (restType) {
		theImage = [[NWRest allocWithZone:nil] init];
		[theImage setRoutineCode:restType];
		[theImage setStaffAssoc:wStaff];
		[theImage setMeasureNum:(*theData).measure];
		[theImage setVoiceNum:(*theData).voiceOnStaff + ([wStaff gStaffNum] *
														 [score voicesPerStaff])];
		[theImage setNAScore:score];
		[theImage setImageID:[score nextID]];
		[theImage setx1:[score getXPosFromBeatPos:(*theData).beatPos
										inMeasure:(* theData).measure]];
		[theImage setTupletValue:(*theData).tuplet];
		[theImage setInTimeOf:(*theData).inTimeOf];
		[theImage setBeatPos:(*theData).beatPos];
		[theImage sety1:[[theImage staffAssoc] midLine]];
		[theImage setPointSize:[score currentImageSize]];
		[theImage setDefaultStem]; /* needed later for beaming */
		[theImage countSteps];
		[theImage setNADuration:(*theData).duration];
		[theImage setDotted:calcDots(((*theData).duration),
									 (durRestTable[restType-DOUBLEWHOLEREST] * (float)(*theData).inTimeOf /
									  (float)(*theData).tuplet))];
	}
	return theImage;
}
	
/*******************************/
- (NWRest *)createRestFromData:(noteData *)theData inScore:(ScoreView *)score
{
     float cBeat = [[[score mInfoList] objectAtIndex:(*theData).measure]
                realBeat:(*theData).beatPos];
    float beatSize = [[[score mInfoList] objectAtIndex:(*theData).measure]
        getBeatSize];
    float dur = (*theData).duration;
    float endBeat = [score roundCounter:cBeat + dur];
    NWRest *theImage;
    if (dur == 0.0) return nil;
    if (![self inSameMeasure:endBeat :(*theData).measure inScore:score])
        theImage = [self firstRest:cBeat :dur :beatSize :theData inScore:score];
    else if ([self inHalfMeasure:cBeat :endBeat :(*theData).measure inScore:score])
        theImage = [self insertRestFromData:theData inScore:score];
    else if ([self checkDottedQuarter:cBeat :endBeat :(*theData).measure inScore:score])
        theImage = [self insertRestFromData:theData inScore:score];
    else if ([self crossesSmallBeat:cBeat :endBeat :beatSize])
		theImage = [self firstRest :cBeat :dur :beatSize :theData inScore:score];
	else if ([self isComplexDur:cBeat :endBeat :beatSize]) 
        theImage = [self firstRest :cBeat :dur :beatSize :theData inScore:score];
    else if ([self isOnSixteenth:cBeat :endBeat :beatSize])
        theImage = [self firstRest :cBeat :dur :beatSize :theData inScore:score];
    else if ([self inSameBeat:cBeat :endBeat :beatSize])
        theImage = [self insertRestFromData:theData inScore:score];
    else if (dur > beatSize) {
        if ([self bothOnBeat :cBeat :endBeat :beatSize])
            theImage = [self insertRestFromData:theData inScore:score];
        else theImage = [self firstRest:cBeat :dur :beatSize :theData inScore:score];
    }
    else theImage = [self insertRestFromData:theData inScore:score];
    return theImage;
}
/*******************************/
- (NWRest *)firstRest:(float)bPos :(float)dur :(float)bSize :(noteData *)theData inScore:(ScoreView *)score
{
    float curDur = [self restRemainderOfBeat:bPos :bSize :dur
                                                          :(*theData).measure inScore:score];
    remainingDuration = dur - curDur;
    (*theData).duration = curDur;
    return [self insertRestFromData:theData inScore:score];
}
/*******************************/
- (NWRest *)createOtherRests:(NWRest *)prevImage inScore:(ScoreView *)score
{
    NWRest *theImage = nil;
    int mNum;
    float bPos;
    float rPos = [[[score mInfoList] objectAtIndex:[prevImage measureNum]]
                realBeat:[prevImage beatPos]];
    if (remainingDuration > 0.0) {
        mNum = [prevImage measureNum];
        bPos = [self nextBeatPos:rPos :[prevImage noteDuration] :&mNum inScore:score];
        theImage = [self makeNextRest:bPos :remainingDuration
                :[[[score mInfoList] objectAtIndex:mNum] getBeatSize] :prevImage :mNum];
    }
    remainingDuration = 0.0;
    return theImage;
}
/*******************************/
- (NWRest *)makeNextRest:(float)bPos :(float)dur :(float)bSize :(id)prevImage :(int)mNum
{
    noteData theData;
    float curDur;
    NWRest *theImage = nil;
    ScoreView *score = SCORE;
    while (remainingDuration > 0.0) {
        if (remainingDuration > bSize || [self isComplexDur:bPos :bPos+remainingDuration :bSize]) 
			curDur = [self restRemainderOfBeat:bPos :bSize :remainingDuration :mNum inScore:score];
        else curDur = remainingDuration;
        theData.keyNum = 0;
        theData.duration = curDur;
        theData.gStaffNum = [[prevImage staffAssoc] gStaffNum];
        theData.measure = mNum;
        theData.beatPos = [[[score mInfoList] objectAtIndex:mNum]
                        beatsFromDuration:bPos];
        theData.voiceOnStaff = [prevImage voiceNum] % [score voicesPerStaff];
        theData.artic = nil;
        theData.tuplet = 1;
        theData.inTimeOf = 1;
        theImage = [self insertRestFromData:&theData inScore:score];
        if (theImage) {
            [theImage setY1FromSteps:[prevImage steps]];
            [score insertNewRest:theImage];
            [[score undoer] addNextImage:theImage];
            bPos = [self nextBeatPos:bPos :curDur :&mNum inScore:score];
            remainingDuration -= curDur;
        }
        else remainingDuration = 0.0;
    }
    return theImage;
}
/*******************************/
- (void)makeBeamNoAdjust:(NSMutableArray *)beamList
{
	NSEnumerator *enum1 = [beamList objectEnumerator];
	id note;
	NSRect bounds;
	if ([beamList count] > 1) {
		NWBeam *theImage = [[NWBeam allocWithZone:nil] init];
		ScoreView *score = SCORE;
		[theImage setRoutineCode:BEAM];
		[theImage setPointSize :[(NWNote *)[beamList objectAtIndex:0] pointSize]];
		[theImage setStartNote:[beamList objectAtIndex:0]];
		[theImage setEndNote:[beamList lastObject]];
		[theImage setNAScore:score];
		[theImage setImageID:[score nextID]];
		while ((note = [enum1 nextObject])) {
			[note setIsBeamed:YES];
			[note setBeam:theImage];
			[theImage insertNoteInList:note];
			if (isAnyRest([note routineCode])) [note setStemOn:YES];
		}
		[[beamList objectAtIndex:0] setIsFirstNote:YES];
		
		if (fabs([(NWNote *)[beamList objectAtIndex:0] height]) < 6.0) {
			[theImage smartBeam:beamList];
		}

		[theImage buildBeamsFromNoteList];
		[theImage checkForStraightBeam];
		[theImage clipAllStems];
		
		enum1 = [beamList objectEnumerator];
		while ((note = [enum1 nextObject])) bounds = [note getExtendedEraseRect];	
	}
}
/*******************************/
- (void)makeBeamNoDraw:(NSMutableArray *)beamList
{
    NSEnumerator *enum1 = [beamList objectEnumerator];
    id note;
    NSRect bounds;
    NWBeam *theImage = [[NWBeam allocWithZone:nil] init];
    ScoreView *score = SCORE;
    [theImage setRoutineCode:BEAM];
    [theImage setPointSize :[(NWNote *)[beamList objectAtIndex:0] pointSize]];
    [theImage setStartNote:[beamList objectAtIndex:0]];
    [theImage setEndNote:[beamList lastObject]];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    while ((note = [enum1 nextObject])) {
        [note setIsBeamed:YES];
        [note setBeam:theImage];
        [theImage insertNoteInList:note];
  		if (isAnyRest([note routineCode])) [note setStemOn:YES];
  }
    [[beamList objectAtIndex:0] setIsFirstNote:YES];
    [theImage smartBeam:beamList];
    [theImage buildBeamsFromNoteList];
    enum1 = [beamList objectEnumerator];
    while ((note = [enum1 nextObject])) bounds = [note getExtendedEraseRect];

}
/*******************************/
- (void)makeBeamNoDraw:(NSMutableArray *)beamList inScore:(ScoreView *)score
{
    NSEnumerator *enum1 = [beamList objectEnumerator];
    id note;
    NSRect bounds;
    NWBeam *theImage = [[NWBeam allocWithZone:nil] init];
    [theImage setRoutineCode:BEAM];
    [theImage setPointSize :[(NWNote *)[beamList objectAtIndex:0] pointSize]];
    [theImage setStartNote:[beamList objectAtIndex:0]];
    [theImage setEndNote:[beamList lastObject]];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    while ((note = [enum1 nextObject])) {
        [note setIsBeamed:YES];
        [note setBeam:theImage];
        [theImage insertNoteInList:note];
        if (isAnyRest([note routineCode])) [note setStemOn:YES];
    }
    [[beamList objectAtIndex:0] setIsFirstNote:YES];
    [theImage smartBeam:beamList];
    [theImage buildBeamsFromNoteList];
    enum1 = [beamList objectEnumerator];
    while ((note = [enum1 nextObject])) bounds = [note getExtendedEraseRect];
    
}
    
/*******************************/
- (void)makeBeam:(NSMutableArray *)beamList
{
    NSEnumerator *enum1 = [beamList objectEnumerator];
    id note;
    NSRect eRect, bounds;
    NWBeam *theImage = [[NWBeam allocWithZone:nil] init];
    ScoreView *score = SCORE;
    [theImage setRoutineCode:BEAM];
    [theImage setPointSize :[(NWNote *)[beamList objectAtIndex:0] pointSize]];
    [theImage setStartNote:[beamList objectAtIndex:0]];
    [theImage setEndNote:[beamList lastObject]];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    while ((note = [enum1 nextObject])) {
        [note setIsBeamed:YES];
        [note setBeam:theImage];
        [theImage insertNoteInList:note];
 		if (isAnyRest([note routineCode])) [note setStemOn:YES];
   }
    enum1 = [beamList objectEnumerator];
    note = [enum1 nextObject];
    eRect = [note getEraseRect];
    while ((note = [enum1 nextObject]))
        eRect = NSUnionRect(eRect, [note getEraseRect]);
    [[score documentView] setNeedsDisplayInRect:eRect];
    [[beamList objectAtIndex:0] setIsFirstNote:YES];
    [theImage smartBeam:beamList];
    [theImage buildBeamsFromNoteList];
    enum1 = [beamList objectEnumerator];
    while ((note = [enum1 nextObject])) bounds = [note getExtendedEraseRect];
    [[score documentView] setNeedsDisplayInRect:[theImage getGroupEraseRect]];
}
/*******************************/
- (void)makeTupletNoDraw:(NSMutableArray *)tupletList;
{
    NWTuplet *theImage, *prevTuplet;
    NSEnumerator *enum1 = [tupletList objectEnumerator];
    ScoreView *score = SCORE;
    id note;
    if ([tupletList count] < 2) return;
    theImage = [[NWTuplet allocWithZone:nil] init];
    [theImage setRoutineCode:TUPLET];
    [theImage setPointSize :[(NWNote *)[tupletList objectAtIndex:0] pointSize]];
    [theImage setStartNote:[tupletList objectAtIndex:0]];
    [theImage setEndNote:[tupletList lastObject]];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [[score undoer] saveList:tupletList];
    while ((note = [enum1 nextObject])) {
        if ([note tupletImage] && [note drawsTuplet]) {
            prevTuplet = [note tupletImage];
            [prevTuplet removeTuplet];
        }
        [note setTupletImage:theImage];
        [theImage insertNoteInList:note];
    }
    [theImage calcTupletValue];
    note = [tupletList objectAtIndex:0];
    [theImage setVoiceNum:[note voiceNum]];
    [theImage setMeasureNum:[note measureNum]];
    [theImage setBeatPos:[note beatPos]];
    [theImage setStaffAssoc:[note staffAssoc]];
    [note setDrawsTuplet:YES];
}
/*******************************/
- (void)makeTuplet:(NSMutableArray *)tupletList;
{
    NSEnumerator *enum1 = [tupletList objectEnumerator];
    id note;
    NWTuplet *theImage = [[NWTuplet allocWithZone:nil] init];
    ScoreView *score = SCORE;
    [theImage setRoutineCode:TUPLET];
    [theImage setPointSize :[(NWNote *)[tupletList objectAtIndex:0] pointSize]];
    [theImage setStartNote:[tupletList objectAtIndex:0]];
    [theImage setEndNote:[tupletList lastObject]];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    while ((note = [enum1 nextObject])) {
        [note setTupletImage:theImage];
        [theImage insertNoteInList:note];
    }
    [theImage calcTupletValue];
    note = [tupletList objectAtIndex:0];
    [theImage setVoiceNum:[note voiceNum]];
    [theImage setMeasureNum:[note measureNum]];
    [theImage setBeatPos:[note beatPos]];
    [theImage setStaffAssoc:[note staffAssoc]];
    [note setDrawsTuplet:YES];
    [score doCache:[theImage getExtendedEraseRect]];
}
/*******************************/
- (void)setClearCommand:(BOOL)newVal
{
    clearCommand = newVal;
}
/*******************************/
- (void)checkForTuplet:(noteData *)theData
{
    if ([controller tuplet]) {
        (*theData).tuplet = [controller tuplet];
        (*theData).inTimeOf = [controller inTimeOf];
    }
    else {
        (*theData).tuplet = 1;
        (*theData).inTimeOf = 1;
    }
}
/*******************************/
/*
	Check to see if the tuplet and duration add up.
	If not, check to see if a single dot makes them add up:
	If still not
 */
/*******************************/
- (int)calcNoteTypeFromData :(noteData *)theData
{
    int noteType = [self typeFromDur:durRound((*theData).duration *
                                              (float)(*theData).tuplet / (float)(*theData).inTimeOf)];
    if ((*theData).tuplet == 1) {
        if ([self checkDurationAgainstTuplet :theData :durTable[noteType-DOUBLEWHOLENOTE]])
            noteType = [self typeFromDur:durRound((*theData).duration *
                                                  (float)(*theData).tuplet / (float)(*theData).inTimeOf)];
    }
    return noteType;
}
/*******************************/
- (int)calcRestTypeFromData :(noteData *)theData
{
    int restType;
    float mDur = [[[SCORE mInfoList] objectAtIndex:(*theData).measure]
        fullMeasureDur];
    if ((*theData).duration == mDur && (*theData).duration > 1.0) {
        if (mDur == DOUBLEWHOLE_DUR) return DOUBLEWHOLEREST;
        else return WHOLEREST;
    }
    else {
        restType = [self restTypeFromDur:durRound((*theData).duration *
                                                  (float)(*theData).tuplet / (float)(*theData).inTimeOf)];
        if ((*theData).tuplet == 1) {
            if ([self checkDurationAgainstTuplet :theData :durRestTable[restType-DOUBLEWHOLEREST]])
                restType = [self restTypeFromDur:durRound((*theData).duration *
                                                          (float)(*theData).tuplet / (float)(*theData).inTimeOf)];
        }
    }
    return restType;
}
/*******************************/
- (BOOL)checkDurationAgainstTuplet:(noteData *)theData :(float)baseDur
{
    float calcDur = durRound(baseDur * (float)(*theData).inTimeOf / (float)(*theData).tuplet);
    if (durRound((*theData).duration) == calcDur) return NO;
    if (durRound((*theData).duration * ONE_DOT_VALUE) == calcDur) return NO;
    else [self calcTupletFromDur:theData :(*theData).duration :baseDur];
    return YES;
}
/*******************************/
#define TIMEOF_ARRAYSIZE 3
int timeOfArray[TIMEOF_ARRAYSIZE] = {2,4,8};
- (void)calcTupletFromDur:(noteData *)theData :(float)dur :(float)bDur
{
    int i, j;
    bDur = bDur * 2;
    for (i = 0; i < TIMEOF_ARRAYSIZE; i++) {
        for (j = 2; j < 12; j++) {
            if (durRound(dur) == durRound(bDur * timeOfArray[i] / j)) {
                (*theData).tuplet = j;
                (*theData).inTimeOf = timeOfArray[i];
                return;
            }
        }
    }
}
/*******************************/
/**************************/
- (NWTab *)enterDulcimer:(int)pitch :(int)string :(const char *)str :(float)dur :(int)stemOption :(int)tabType;
{
    NWTab *theImage = [[NWTab allocWithZone:nil] init];
    int mNum = [SCORE cMeasure];
    float bPos = [SCORE beatCounter];
    int vNum;
    [SCORE setPreviousPos:bPos :mNum];
    [theImage setRoutineCode:TABCHAR];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE findGStaffOfMeasure:mNum :[SCORE gStaffNumber]]];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setBeatPos:bPos];
    [theImage setSteps:(string-1) * 4];
    [theImage setTabChar:str];
    [theImage setString:string andPitch:pitch];
    [theImage setNADuration:dur];
    [theImage setMeasureNum:mNum];
    [theImage setTabType:tabType];
    [theImage setx1:[SCORE getXPosFromBeatPos:bPos inMeasure:mNum]];

    if (stemOption == TAB_STEM_DOWN) [theImage setXOffset:[theImage pointSize] * .25];
    else [theImage setXOffset:[theImage pointSize] * .5];
    [theImage adjustToStaff];  		/* sets y2 */
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :bPos];
    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    clearCommand = YES;
    return theImage;
}
/**************************/
- (NWTab *)enterGuitar:(int)pitch :(int)string :(const char *)str :(float)dur :(int)stemOption :(int)tabType;
{
    NWTab *theImage = [[NWTab allocWithZone:nil] init];
    int mNum = [SCORE cMeasure];
    float bPos = [SCORE beatCounter];
    int vNum;
    [SCORE setPreviousPos:bPos :mNum];
    [theImage setRoutineCode:TABCHAR];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE findGStaffOfMeasure:mNum :[SCORE gStaffNumber]]];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
        [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setBeatPos:bPos];
    [theImage setSteps:(6-string) * 2];
    [theImage setTabChar:str];
    [theImage setString:string andPitch:pitch];
    [theImage setNADuration:dur];
    [theImage setMeasureNum:mNum];
    [theImage setTabType:tabType];
    [theImage setx1:[SCORE getXPosFromBeatPos:bPos inMeasure:mNum]];
    if (stemOption == TAB_STEM_DOWN) [theImage setXOffset:[theImage pointSize] * .25];
    else [theImage setXOffset:[theImage pointSize] * .5];
    [theImage adjustToStaff];  		/* sets y2 */
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
                addImage:theImage :bPos];
    [SCORE imageToCache:theImage];
    [self imageToUndoer:theImage];
    clearCommand = YES;
    return theImage;
}
/**********************************************/
static int dulcimerRhythm[10] =
{WHOLENOTE, HALFNOTE, HALFNOTE, QUARTERNOTE, QUARTERNOTE, EIGHTHNOTE, EIGHTHNOTE, SIXTEENNOTE, SIXTEENNOTE, THIRTYNOTE};

- (void)enterTabStem:(int)stemOption :(int)nValue  :(float)originalDur :(int)steps 
{
    NWNote *theImage;
    noteData aNoteData;
    NWStaff *wStaff;
    ScoreView *score = SCORE;
    int dots = 0;
    int rCode = dulcimerRhythm[nValue];
    int gNum, wClef, kSig;
    if (score) {
        if (nValue == 1 || nValue == 3 || nValue == 5 || nValue == 7) dots = 1;
        aNoteData.duration = originalDur;
        if (isANote(rCode)) {
//            [[score undoer] setUndoType:ADD_IMAGE]; /// 
//            [[score undoer] saveScorePositions:score];
//            [[score undoer] setNAScore:score];
            aNoteData.duration = originalDur;
            [self checkForTuplet:&aNoteData];
            aNoteData.duration = aNoteData.duration * (float)aNoteData.inTimeOf / (float)aNoteData.tuplet;
            aNoteData.gStaffNum = [score gStaffNumber];
            aNoteData.keyNum = 0;
			aNoteData.velocity = 0;
            aNoteData.beatPos = [score beatCounter];
            aNoteData.measure = [score cMeasure];
            if (stemOption == TAB_STEM_DOWN)
                aNoteData.voiceOnStaff = 2;
            else if (stemOption == TAB_STEM_UP)
                aNoteData.voiceOnStaff = 1;
            aNoteData.slash = NO;
            aNoteData.headType = NORMAL_HEAD;
            aNoteData.tremolo = NO_TREM;
            aNoteData.tremOffset = NO_TREM_OFFSET;
            aNoteData.artic = nil;
            wStaff = [score findGStaffOfMeasure:[score cMeasure] :[score gStaffNumber]];
            theImage = [[NWNote allocWithZone:nil] init];
            [theImage setRoutineCode:rCode];
            [theImage setPointSize:[score currentImageSize]];
            [theImage setStaffAssoc:wStaff];
            gNum = [score gStaffNumber];
            wClef = [[[score mInfoList] objectAtIndex:[score cMeasure]]
                                clefOn:gNum at:[score beatCounter]];
            kSig = [[[score mInfoList] objectAtIndex:[score cMeasure]] keySigOn:gNum];
            theImage = [[NWNote allocWithZone:nil] init];
            [theImage setRoutineCode:rCode];
            [theImage setPointSize:[score currentImageSize]];
            [theImage setStaffAssoc:wStaff];
            [theImage setSteps:steps];
            [theImage setAccidental:NOACC];
            [theImage setY1FromSteps:[theImage steps]];
            [theImage setClef:wClef];
            [theImage setNAScore:score];
            [theImage setImageID:[score nextID]];
            [theImage setx1:[score getXPosFromBeatPos:[score beatCounter] inMeasure:[score cMeasure]]];
            [theImage setx2:[theImage x1]];
            [theImage setTupletValue:aNoteData.tuplet];
            [theImage setInTimeOf:aNoteData.inTimeOf];
            [theImage setBeatPos:aNoteData.beatPos];
            [theImage setNADuration:aNoteData.duration];
            [theImage setDotted:dots];
            [theImage setMeasureNum:[score cMeasure]];
            [theImage setVoiceNum:aNoteData.voiceOnStaff + (gNum *[score voicesPerStaff])];
            [theImage setForceDirection:[self calcStemForceFrom:aNoteData.voiceOnStaff]];
            [theImage setHeadType:NO_HEAD];
            [theImage chooseStemDirection];
            [theImage setDefaultStem];
            [theImage calcKeyNote:kSig];
            [theImage setNoteVelocity:0];
            [theImage setIsMuted:YES];
            [theImage setLedgersOn:NO];
			[theImage setAccForce:NO];
            [theImage setAccOn:NO];

//            [[controller editList] addObject:firstImage];
            [[score undoer] addNextImage:theImage];
            [score insertNewNote:theImage];  //causes the beaming...
        }
    }
}
/*******************************/
/*******************************/
#ifdef IIMPE_VERSION_1_0
- (NWImportBPF *)placeImportBPF:(NWImportBPF *)importImage at:(NSPoint)pos inScore:(id)theScore
{
    int mNum, mNum2, vNum;
	float x2Pos, y2Pos;
    float xPos = pos.x;
    float yPos = pos.y;
    
    if ([SCORE multiPageDisplay]) {
        PageView *thisPage = [SCORE findPageViewInMulti:pos];
        if ([SCORE cPage] != [thisPage pageNumber]) {
            [SCORE shiftPage:[thisPage pageNumber]];
        }
        xPos -= [[SCORE cPageView] multiPageStartX];
        
    }
    [importImage setRoutineCode:IMPORT_BPF];
    [importImage setNAScore:theScore];
    [importImage setImageID:[theScore nextID]];
    [importImage setStaffAssoc:[theScore closestStaff:yPos]];
	yPos = [[importImage staffAssoc] y1];
    [importImage setx1:xPos];
    [importImage sety1:yPos];
    mNum = [theScore findMeasureFromCoords:xPos :yPos];
    [importImage setMeasureNum:mNum];
    vNum = ([[importImage staffAssoc] gStaffNum] * [theScore voicesPerStaff]) +
        [theScore whichStemButton];
    [importImage setVoiceNum:vNum];
    [importImage setPointSize:[theScore currentImageSize]];
    [importImage setMeasureNum:mNum];
    [importImage setBeatPos:[theScore getBeatPosFromX:xPos inMeasure:mNum]];
	x2Pos = xPos + BPF_BOX_WIDTH;
	y2Pos = yPos + BPF_BOX_HEIGHT;
	[importImage setx2:x2Pos];
	[importImage sety2:y2Pos];
	mNum2 = [theScore findMeasureFromCoords:x2Pos :yPos];
	[importImage setBeatPos2:[theScore getBeatPosFromX:x2Pos inMeasure:mNum2]];
	[importImage setMeasureNum2:mNum2];
	[importImage setBPFHeight:BPF_BOX_HEIGHT];
    [importImage countSteps];
	[importImage countSteps2];
//	[importImage setX2FromWidth];
//	[importImage setY2FromHeight];
//	[importImage setX2FromBeatPos];
	[importImage autoAdjustAfterInsert];
	[importImage setbpfID:[theScore nextID]];
	[importImage initLockButton];
    [[[[theScore voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:importImage];
	[importImage calcOffsets];
    [theScore doCache:[importImage getEraseRect]];
	[theScore addBPF:importImage];
    return importImage;
}
/*******************************/
/*******************************/
- (NWImportSound *)placeImportSound:(NWImportSound *)importImage at:(NSPoint)pos inScore:(id)theScore
{
    int mNum, vNum;
    float xPos = pos.x;
    float yPos = pos.y;
    
    if ([SCORE multiPageDisplay]) {
        PageView *thisPage = [SCORE findPageViewInMulti:pos];
        if ([SCORE cPage] != [thisPage pageNumber]) {
            [SCORE shiftPage:[thisPage pageNumber]];
        }
        xPos -= [[SCORE cPageView] multiPageStartX];
        
    }
    [importImage setRoutineCode:IMPORT_SOUND];
    [importImage setNAScore:theScore];
    [importImage setImageID:[theScore nextID]];
    [importImage setx1:xPos];
    [importImage sety1:yPos];
    mNum = [theScore findMeasureFromCoords:xPos :yPos];
    [importImage setStaffAssoc:[theScore closestStaff:yPos]];
    [importImage setMeasureNum:mNum];
    vNum = ([[importImage staffAssoc] gStaffNum] * [theScore voicesPerStaff]) +
        [theScore whichStemButton];
    [importImage setVoiceNum:vNum];
    [importImage setPointSize:[theScore currentImageSize]];
    [importImage setMeasureNum:mNum];
    [importImage setBeatPos:[theScore getBeatPosFromX:xPos
											inMeasure:mNum]];
    [importImage countSteps];
	[importImage setX2FromWidth];
	[importImage setY2FromHeight];
    [importImage setCoordsFromBounds];
	[importImage initSliderWithValue:80.0];
	[importImage attachSlider];
	[importImage calcDuration];
    [[[[theScore voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:importImage];
    [theScore doCache:[importImage getEraseRect]];
    return importImage;
}
#endif
/*******************************/
/*******************************/
/***** NOTEWRITER ROUTINES *****/
/*******************************/
/*******************************/
/*******************************/
static NWNoteWriterMultiBeam *lastBeam = nil;
static void convertNWPoint(NSPoint *pt, float pHeight)
{
	pt->x = round(pt->x * 3.0 / 4.0);
	pt->y = round(pHeight - (pt->y * 3.0 / 4.0));
}
/*******************************/
- (void)createNWStaff:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum, mNum2;
	ScoreView *score = SCORE;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NSPoint mouse2 = NSMakePoint(image->Mouse2.Loc.h, image->Mouse2.Loc.v);	
	NWNoteWriterStaff *cImage = [[NWNoteWriterStaff allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	[cImage setRoutineCode:NW_STAFF];
	if (image->RoutineCode == SmallStaffCode) 
		[cImage setPointSize:18.0];
	else if (image->RoutineCode == LuteStaffCode) {
		[cImage setPointSize:32.0];
		[cImage setRoutineCode:SIX_LINE_STAFF];
	}
	else {
		[cImage setPointSize:DEFAULT_PTSIZE];
	}
	[cImage setStaffNum:[SCORE getStaffCounter]+100];
	[cImage setGStaffNum:[cImage staffNum]];
	[SCORE incStaffCounter];
	[cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	[cImage setx2:mouse2.x];
	mNum = pNum;
	mNum2 = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	[cImage countSteps2];
	[cImage setMeasureNum2:mNum2];
	[cImage setBeatPos2:[score getBeatPosFromX:[cImage x2] inMeasure:mNum2]];
	
	[[[SCORE pageList] objectAtIndex:pNum] addNWStaff:cImage];
	
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];
	lastBeam = nil;
}
/*******************************/
- (void)createNWBarline:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum;
	ScoreView *score = SCORE;
	NWNoteWriterStaff *nwStaff = nil;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NSPoint mouse2 = NSMakePoint(image->Mouse2.Loc.h, image->Mouse2.Loc.v);	
	NWNoteWriterBarline *cImage = [[NWNoteWriterBarline allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	[cImage setRoutineCode:image->RoutineCode + NW_BASE];
	[cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	[cImage setx2:mouse1.x];
	[cImage sety2:mouse2.y];
	mNum = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	[cImage countSteps2];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWClef:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum;
	ScoreView *score = SCORE;
	NWNoteWriterStaff *nwStaff = nil;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NWNoteWriterClef *cImage = [[NWNoteWriterClef allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	[cImage setRoutineCode:image->RoutineCode + NW_BASE];
	[cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	mNum = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWAcc:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum;
	ScoreView *score = SCORE;
	NWNoteWriterStaff *nwStaff = nil;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NWNoteWriterAcc *cImage = [[NWNoteWriterAcc allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	[cImage setRoutineCode:image->RoutineCode + NW_BASE];
	switch([cImage routineCode]) {
		case NW_TQDFLAT:	
		case NW_TQFLAT:
		case NW_TQNATURAL:
		case NW_TQSHARP:	
		case NW_TQDSHARP:
			[cImage setPointSize:DEFAULT_PTSIZE * .75];
			break;
		case NW_GDF:
		case NW_GDS:
		case NW_GFL:
		case NW_GN:
		case NW_GS:
			[cImage setPointSize:DEFAULT_PTSIZE * .6];
			break;
		default:
			[cImage setPointSize:DEFAULT_PTSIZE];
			break;
	}
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	mNum = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWOrnament:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum;
	ScoreView *score = SCORE;
	NWNoteWriterStaff *nwStaff = nil;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NWNoteWriterOrnament *cImage = [[NWNoteWriterOrnament allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	[cImage setRoutineCode:image->RoutineCode + NW_BASE];
	if ([cImage routineCode] == NW_LUTECHAR) {
		image->Mouse3.Loc.v = EndianU16_NtoB(image->Mouse3.Loc.v);
		image->Mouse3.Loc.h = EndianU16_NtoB(image->Mouse3.Loc.h);			
		[cImage setChar:image->Mouse3.Bytes[0]];
	}
	if ([cImage routineCode] == NW_DOT) {
		[cImage setNumDots:image->DSSpecial.Value];
	}
	if ([cImage routineCode] == NW_LEDGERD || [cImage routineCode] == NW_LEDGERU) 
		[cImage setNumDots:image->DSSpecial.Value];
	[cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	mNum = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWDynamics:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum;
	ScoreView *score = SCORE;
	NWNoteWriterStaff *nwStaff = nil;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NWNoteWriterDynamics *cImage = [[NWNoteWriterDynamics allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	[cImage setRoutineCode:image->RoutineCode + NW_BASE];
	[cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	mNum = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
#define ASCII_ZERO 48
- (void)createNWTimeSig:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum;
	int tNum = 0;
	NWNoteWriterStaff *nwStaff = nil;
	ScoreView *score = SCORE;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NWNoteWriterTimeSig *cImage = [[NWNoteWriterTimeSig allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	[cImage setRoutineCode:NW_TIMESIG];
	[cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	mNum = pNum;
	if (image->RoutineCode == CutTimeCode) [cImage setNum:CUT_CODE];
	else if (image->RoutineCode == CommonTimeCode) [cImage setNum:COMMON_CODE];
	else if (image->RoutineCode == NumCode) {
		image->Mouse3.Loc.v = EndianU16_NtoB(image->Mouse3.Loc.v);
		image->Mouse3.Loc.h = EndianU16_NtoB(image->Mouse3.Loc.h);
		if (isANumber(image->Mouse3.Bytes[0]))
			tNum = image->Mouse3.Bytes[0] - ASCII_ZERO;
		if (isANumber(image->Mouse3.Bytes[1])) 
			tNum = (tNum * 10) + (image->Mouse3.Bytes[1] - ASCII_ZERO);
		if (isANumber(image->Mouse3.Bytes[2])) 
			tNum = (tNum * 10) + (image->Mouse3.Bytes[2] - ASCII_ZERO);
		if (isANumber(image->Mouse3.Bytes[3])) 
			tNum = (tNum * 10) + (image->Mouse3.Bytes[3] - ASCII_ZERO);	
		[cImage setNum:tNum];
		[cImage setTSType:0];
	}
	else {
		[cImage setNum:image->Mouse3.Loc.v];
		[cImage setTSType:image->Mouse3.Loc.h];
	}
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWGraphics:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum, mNum2, num, i;
	ScoreView *score = SCORE;
	NWNoteWriterStaff *nwStaff = nil;
	char string[4] = {0,0,0,0};
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NSPoint mouse2 = NSMakePoint(image->Mouse2.Loc.h, image->Mouse2.Loc.v);	
	NWNoteWriterGraphics *cImage = [[NWNoteWriterGraphics allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	[cImage setRoutineCode:image->RoutineCode + NW_BASE];
	[cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	[cImage setx2:mouse2.x];
	[cImage sety2:mouse2.y];
	if ([cImage routineCode] == NW_DRAWLINE || [cImage routineCode] == NW_DRAWOVAL || [cImage routineCode] == NW_DRAWRECT) {
		[cImage setLineWidthNW:image->DSSpecial.Value];
	}
	if ([cImage routineCode] == NW_PIPE || [cImage routineCode] == NW_DASH || [cImage routineCode] == NW_BACKSLASH) {
		[cImage setLineWidth:(float)image->DSSpecial.Value];
	}
	if ([cImage routineCode] == NW_PIPEDOT || [cImage routineCode] == NW_DASHDOT ) {
		[cImage setIsDashed:YES];
		[cImage setLineWidth:(float)image->DSSpecial.Value];
	}
	if ([cImage routineCode] == NW_MEREST) {
		image->Mouse3.Loc.v = EndianU16_NtoB(image->Mouse3.Loc.v);
		image->Mouse3.Loc.h = EndianU16_NtoB(image->Mouse3.Loc.h);			
		for (i = 0; i < 3; i++) string[i] = image->Mouse3.Bytes[i];			
		num = atoi((char *)string);
		[cImage setNumber:num];
	}
	if ([cImage routineCode] == NW_BRACKETA || [cImage routineCode] == NW_BRACKETB) {
		[cImage setTupletValue:image->DSSpecial.Value];
	}
	if ([cImage routineCode] == NW_SLASH) [cImage setLineWidth:1.0];
	mNum = pNum;
	mNum2 = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	[cImage countSteps2];
	[cImage setMeasureNum2:mNum2];
	[cImage setBeatPos2:[score getBeatPosFromX:[cImage x2] inMeasure:mNum2]];
	if ([cImage routineCode] == NW_X || [cImage routineCode] == NW_Y || [cImage routineCode] == NW_XY)
		voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]) + 1;
	else voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWRest:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum;
	ScoreView *score = SCORE;
	NWNoteWriterStaff *nwStaff = nil;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NWNoteWriterRest *cImage = [[NWNoteWriterRest allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	[cImage setRoutineCode:image->RoutineCode + NW_BASE];
	if (image->DSSpecial.Value == AddDotCode) {
		[cImage setDotted:1];
	}
	[cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	mNum = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWNote:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum;
	int accValue;
	NWNoteWriterStaff *nwStaff = nil;
	int staffNum = 0;
	ScoreView *score = SCORE;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NSPoint mouse2 = NSMakePoint(image->Mouse2.Loc.h, image->Mouse2.Loc.v);
	NWNoteWriterNote *cImage = [[NWNoteWriterNote allocWithZone:nil] init];
	image->DSSpecial.Value = EndianU16_NtoB(image->DSSpecial.Value);			
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	[cImage setRoutineCode:image->RoutineCode + NW_BASE];
	accValue = image->DSSpecial.Bytes[0]; 
	staffNum = image->Mouse3.Loc.h;
	if (staffNum == 0) [cImage setLedgersOn:NO];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaffOnLoad:staffNum];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setNWAcc:accValue];
	if (image->DSSpecial.Bytes[1] == AddDotCode) { 
		[cImage setDotted:1];
	}
	[cImage setPointSize:DEFAULT_PTSIZE];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	[cImage setx2:mouse1.x];
	[cImage sety2:mouse2.y];
	if ([cImage routineCode] == NW_STEM) {
		[cImage setRoutineCode:NW_STEM];
		[cImage setHeadType:NO_HEAD];
	}
	if ([cImage routineCode] == NW_SDIA) {
		[cImage setRoutineCode:NW_Q];
		[cImage setHeadType:SDIAMOND_HEAD];
	}
	if ([cImage routineCode] == NW_DIA) {
		[cImage setRoutineCode:NW_Q];
		[cImage setHeadType:DIAMOND_HEAD];
	}
	if ([cImage routineCode] == NW_XNOTE) {
		[cImage setRoutineCode:NW_Q];
		[cImage setHeadType:X_HEAD];
	}
	if ([cImage routineCode] == NW_QFLAG) {
		[cImage setHeadType:NO_HEAD];
	}
	if ([cImage routineCode] == NW_SFLAG) {
		[cImage setHeadType:NO_HEAD];
	}
	if ([cImage routineCode] == NW_DFLAG) {
		[cImage setHeadType:NO_HEAD];
	}
	if ([cImage routineCode] == NW_TFLAG) {
		[cImage setHeadType:NO_HEAD];
	}
	if ([cImage routineCode] == NW_GBNOTE) {
		[cImage setRoutineCode:NW_Q];
		[cImage setPointSize:DEFAULT_PTSIZE * .75];
	}
	if ([cImage routineCode] == NW_GRACE) {
		[cImage setRoutineCode:NW_Q];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GRACE) {
		[cImage setRoutineCode:NW_Q];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GFS) {
		[cImage setRoutineCode:NW_E];
		[cImage setForceDirection:UP];
		[cImage sety2:[cImage y1]+(DEFAULT_PTSIZE * .6)];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
		[cImage setHasSlash:YES];
	}
	if ([cImage routineCode] == NW_GFD) {
		[cImage setRoutineCode:NW_E];
		[cImage setForceDirection:UP];
		[cImage sety2:[cImage y1]+(DEFAULT_PTSIZE * .6)];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GFT) {
		[cImage setRoutineCode:NW_TSEC];
		[cImage setForceDirection:UP];
		[cImage sety2:[cImage y1]+(DEFAULT_PTSIZE * .6)];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
		[cImage setHasSlash:YES];
	}
	if ([cImage routineCode] == NW_GRACESI2) {
		[cImage setRoutineCode:NW_SI];
		[cImage setForceDirection:UP];
		[cImage sety2:[cImage y1]+(DEFAULT_PTSIZE * .6)];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GRACESINS) {
		[cImage setRoutineCode:NW_SI];
		[cImage setForceDirection:UP];
		[cImage sety2:[cImage y1]+(DEFAULT_PTSIZE * .6)];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GRACETSEC2) {
		[cImage setRoutineCode:NW_TSEC];
		[cImage setForceDirection:UP];
		[cImage sety2:[cImage y1]+(DEFAULT_PTSIZE * .6)];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GRACEW) {
		[cImage setRoutineCode:NW_W];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GRACEH) {
		[cImage setRoutineCode:NW_HALF];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GRACEE) {
		[cImage setRoutineCode:NW_E];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GRACESI) {
		[cImage setRoutineCode:NW_SI];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	if ([cImage routineCode] == NW_GRACETSEC) {
		[cImage setRoutineCode:NW_TSEC];
		[cImage setPointSize:DEFAULT_PTSIZE * .6];
	}
	mNum = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWSlur:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum, mNum2, mNum3;
	ScoreView *score = SCORE;
	NWNoteWriterStaff *nwStaff = nil;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NSPoint mouse2 = NSMakePoint(image->Mouse2.Loc.h, image->Mouse2.Loc.v);	
	NSPoint mouse3 = NSMakePoint(image->Mouse3.Loc.h, image->Mouse3.Loc.v);	
	NWNoteWriterSlur *cImage = [[NWNoteWriterSlur allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	convertNWPoint(&mouse3, [score height]);
	[cImage setRoutineCode:NW_SLUR];
	[cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	[cImage setx2:mouse2.x];
	[cImage sety2:mouse2.y];
	[cImage setx3:mouse3.x];
	[cImage sety3:mouse3.y];
	mNum = pNum;
	mNum2 = pNum;
	mNum3 = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	[cImage countSteps2];
	[cImage countSteps3];
	[cImage setMeasureNum2:mNum2];
	[cImage setMeasureNum3:mNum3];
	[cImage setBeatPos2:[score getBeatPosFromX:[cImage x2] inMeasure:mNum2]];
	[cImage setBeatPos3:[score getBeatPosFromX:[cImage x3] inMeasure:mNum3]];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWCurve:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum, mNum2, mNum3;
	NWNoteWriterStaff *nwStaff = nil;
	ScoreView *score = SCORE;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NSPoint mouse2 = NSMakePoint(image->Mouse2.Loc.h, image->Mouse2.Loc.v);	
	NSPoint mouse3 = NSMakePoint(image->Mouse3.Loc.h, image->Mouse3.Loc.v);	
	NWNoteWriterCurve *cImage = [[NWNoteWriterCurve allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	convertNWPoint(&mouse3, [score height]);
	[cImage setRoutineCode:NW_CURVE];
	[cImage setPointSize:DEFAULT_PTSIZE];
	[cImage setLineWidthNW:image->DSSpecial.Value];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	[cImage setx2:mouse2.x];
	[cImage sety2:mouse2.y];
	[cImage setx3:mouse3.x];
	[cImage sety3:mouse3.y];
	mNum = pNum;
	mNum2 = pNum;
	mNum3 = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	[cImage countSteps2];
	[cImage countSteps3];
	[cImage setMeasureNum2:mNum2];
	[cImage setMeasureNum3:mNum3];
	[cImage setBeatPos2:[score getBeatPosFromX:[cImage x2] inMeasure:mNum2]];
	[cImage setBeatPos3:[score getBeatPosFromX:[cImage x3] inMeasure:mNum3]];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWOldText:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum, i;
	ScoreView *score = SCORE;
    NSRect bounds;
	NWNoteWriterStaff *nwStaff = nil;
    NWNoteWriterText *theImage;
    NSColor *color;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
    float tHeight;
	char str[9]={0,0,0,0,0,0,0,0,0};
	float xPos1, yPos1, xPos2, yPos2;
    id pageView = [[score pageViewList] objectAtIndex:pNum];
	tHeight = (image->DSSpecial.Value * 3.0 / 4.0);
	mNum = pNum;
	
	convertNWPoint(&mouse1, [score height]);
	
	
	xPos1 = mouse1.x + 1.0;
	xPos2 = mouse1.x + TEXT_DEF_WIDTH;
	yPos1 = mouse1.y - (tHeight * .25);
	yPos2 = mouse1.y + tHeight;
    bounds.origin.y = yPos1;
    bounds.origin.x = xPos1;
    bounds.size.width = xPos2 - xPos1;
    bounds.size.height = yPos2 - yPos1;
	
	image->Mouse3.Loc.v = EndianU16_NtoB(image->Mouse3.Loc.v);
	image->Mouse3.Loc.h = EndianU16_NtoB(image->Mouse3.Loc.h);			
	image->Mouse2.Loc.v = EndianU16_NtoB(image->Mouse2.Loc.v);
	image->Mouse2.Loc.h = EndianU16_NtoB(image->Mouse2.Loc.h);			
	for (i = 0; i < 4; i++) str[i] = image->Mouse3.Bytes[i];			
	for (i = 0; i < 4; i++) str[i+4] = image->Mouse2.Bytes[i];			
    theImage = [[[NWNoteWriterText allocWithZone:nil] init] initTextFrameForNW:bounds inView:pageView withJust:0 string:(char *)str  :NW_TIMES :NW_PLAIN :tHeight];
	
    [theImage setRoutineCode:NW_NEWTEXT];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setPageNum:pNum];
    [theImage setPageView:pageView];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
    [theImage setMeasureNum:mNum];
    voiceNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
    [theImage setVoiceNum:voiceNum];
    [theImage setPointSize:DEFAULT_PTSIZE];
    [theImage countSteps];
    [theImage resetCoords];
    color = [controller getTextColor];
    [theImage setTextFillColor:color];
    [theImage resetCoords];
    [score addText:theImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:theImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
    [score imageToCache:theImage];    	
	lastBeam = nil;
}
/*******************************/
- (void)importNoteWriterText:(NoteWriterImage *)image1 :(NoteWriterImage *)image2 :(char *)str onPage:(int)pNum
{
	int voiceNum, mNum;
	NWNoteWriterStaff *nwStaff = nil;
	ScoreView *score = SCORE;
	int tJust, tFace, fNum;
    NSRect bounds;
    NWNoteWriterText *theImage;
    NSColor *color;
	NSPoint mouse1 = NSMakePoint(image1->Mouse1.Loc.h, image1->Mouse2.Loc.v); // reverse the Y positions
	NSPoint mouse2 = NSMakePoint(image1->Mouse2.Loc.h, image1->Mouse1.Loc.v); // reverse the Y positions
    float tHeight;
	float xPos1, yPos1, xPos2, yPos2;
    id pageView = [[score pageViewList] objectAtIndex:pNum];
	tHeight = (image2->Mouse3.Loc.h * 3.0 / 4.0);
	fNum = image2->Mouse2.Loc.v;
	tFace = image2->Mouse2.Loc.h;
	tJust = image2->Mouse1.Loc.v;
	mNum = pNum;
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	xPos1 = mouse1.x + 4.0;
	xPos2 = mouse2.x + 8.0;
	yPos1 = mouse1.y + 4.0;
	yPos2 = mouse2.y + 4.0;
	if (yPos2 - yPos1 < tHeight * 1.5) { 
		yPos1 = yPos2 - (tHeight *  1.25);
	}
    bounds.origin.y = yPos1;
    bounds.origin.x = xPos1;
    bounds.size.width = xPos2 - xPos1;
    bounds.size.height = yPos2 - yPos1;
    theImage = [[[NWNoteWriterText allocWithZone:nil] init] initTextFrameForNW:bounds inView:pageView withJust:tJust string:str  :fNum :tFace :tHeight];
    [theImage setRoutineCode:NW_NEWTEXT];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setPageNum:pNum];
    [theImage setPageView:pageView];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[theImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [theImage setStaffAssoc:[score topStaffOnPage:pNum]];
    [theImage setMeasureNum:mNum];
    voiceNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
    [theImage setVoiceNum:voiceNum];
    [theImage setPointSize:DEFAULT_PTSIZE];
    [theImage countSteps];
//	[self setFontFor:theImage using:fNum :tFace :tHeight];
    [theImage resetCoords];
    color = [controller getTextColor];
    [theImage setTextFillColor:color];
    [score addText:theImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:theImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
    [score imageToCache:theImage];    	
	lastBeam = nil;
}
    /*******************************/
- (void)newImportNoteWriterText:(NoteWriterImage *)image1 :(NoteWriterImage *)image2 :(NSString *)str onPage:(int)pNum
{
    int voiceNum, mNum;
    NWNoteWriterStaff *nwStaff = nil;
    ScoreView *score = SCORE;
    int tJust, tFace, fNum;
    NSRect bounds;
    NWNoteWriterText *theImage;
    NSColor *color;
    NSPoint mouse1 = NSMakePoint(image1->Mouse1.Loc.h, image1->Mouse2.Loc.v); // reverse the Y positions
    NSPoint mouse2 = NSMakePoint(image1->Mouse2.Loc.h, image1->Mouse1.Loc.v); // reverse the Y positions
    float tHeight;
    float xPos1, yPos1, xPos2, yPos2;
    id pageView = [[score pageViewList] objectAtIndex:pNum];
    tHeight = (image2->Mouse3.Loc.h * 3.0 / 4.0);
    fNum = image2->Mouse2.Loc.v;
    tFace = image2->Mouse2.Loc.h;
    tJust = image2->Mouse1.Loc.v;
    mNum = pNum;
    convertNWPoint(&mouse1, [score height]);
    convertNWPoint(&mouse2, [score height]);
    xPos1 = mouse1.x + 4.0;
    xPos2 = mouse2.x + 8.0;
    yPos1 = mouse1.y + 4.0;
    yPos2 = mouse2.y + 4.0;
    if (yPos2 - yPos1 < tHeight * 1.5) {
        yPos1 = yPos2 - (tHeight *  1.25);
    }
    bounds.origin.y = yPos1;
    bounds.origin.x = xPos1;
    bounds.size.width = xPos2 - xPos1;
    bounds.size.height = yPos2 - yPos1;
    theImage = [[[NWNoteWriterText allocWithZone:nil] init] newInitTextFrameForNW:bounds inView:pageView withJust:tJust string:str  :fNum :tFace :tHeight];
    [theImage setRoutineCode:NW_NEWTEXT];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    [theImage setPageNum:pNum];
    [theImage setPageView:pageView];
    nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
    if (nwStaff) {
        [theImage setStaffAssoc:(NWStaff *)nwStaff];
    }
    else [theImage setStaffAssoc:[score topStaffOnPage:pNum]];
    [theImage setMeasureNum:mNum];
    voiceNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
    [theImage setVoiceNum:voiceNum];
    [theImage setPointSize:DEFAULT_PTSIZE];
    [theImage countSteps];
//    [self setFontFor:theImage using:fNum :tFace :tHeight];
    [theImage resetCoords];
    color = [controller getTextColor];
    [theImage setTextFillColor:color];
    [score addText:theImage];
    [[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
                    addImage:theImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];
    [score imageToCache:theImage];
    lastBeam = nil;
}
/*******************************/

/*******************************/
- (void)createNWBeam:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum, mNum2, dir, dot, numBeams;
	ScoreView *score = SCORE;
	NWNoteWriterStaff *nwStaff = nil;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NSPoint mouse2 = NSMakePoint(image->Mouse2.Loc.h, image->Mouse2.Loc.v);	
	NWNoteWriterBeam *cImage = [[NWNoteWriterBeam allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	[cImage setRoutineCode:NW_BEAMU];
	if (image->RoutineCode == GBCode || image->RoutineCode == GBDCode)
		[cImage setPointSize:DEFAULT_PTSIZE * .667];
	else [cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	[cImage setx2:mouse2.x];
	[cImage sety2:mouse2.y];
	numBeams = image->DSSpecial.Value;
	if (!numBeams) numBeams = 1;
	[cImage setNumBeams:numBeams];
	dir = image->Mouse3.Loc.h;
	dot = image->Mouse3.Loc.v;
	if (image->RoutineCode == SBCode || image->RoutineCode == SACode || image->RoutineCode == SZCode)
		[cImage setBeamDirection:UP];
	else if (dir > 0) [cImage setBeamDirection:DOWN];
	else [cImage setBeamDirection:UP];
	if (dot) [cImage setShortBeamFlag:dot];
	mNum = pNum;
	mNum2 = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	[cImage countSteps2];
	[cImage setMeasureNum2:mNum2];
	[cImage setBeatPos2:[score getBeatPosFromX:[cImage x2] inMeasure:mNum2]];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
					addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];	
	lastBeam = nil;
}
/*******************************/
- (void)createNWMultiBeam:(NoteWriterImage *)image onPage:(int)pNum
{
	int voiceNum, mNum, mNum2, dir;
	NWNoteWriterStaff *nwStaff = nil;
	ScoreView *score = SCORE;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NSPoint mouse2 = NSMakePoint(image->Mouse2.Loc.h, image->Mouse2.Loc.v);	
	NWNoteWriterMultiBeam *cImage;
	cImage = [[NWNoteWriterMultiBeam allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	[cImage setRoutineCode:NW_MULTBEAM];
	[cImage setPointSize:DEFAULT_PTSIZE];
	nwStaff = [[[score pageList] objectAtIndex:pNum] findNWStaff:(int)mouse1.y];
	if (nwStaff) {
		[cImage setStaffAssoc:(NWStaff *)nwStaff];
	}
	else [cImage setStaffAssoc:[score topStaffOnPage:pNum]];
	[cImage setx1:mouse1.x];
	[cImage sety1:mouse1.y];
	[cImage setx2:mouse2.x];
	[cImage sety2:mouse2.y];
	[cImage setNumBeams:image->DSSpecial.Value];
	dir = image->Mouse3.Loc.h;
	if (dir > 0) [cImage setBeamDirection:DOWN];
	else [cImage setBeamDirection:UP];
	mNum = pNum;
	mNum2 = pNum;
	[cImage setNAScore:score];
	[cImage setImageID:[score nextID]];
	[cImage countSteps];
	[cImage countSteps2];
	[cImage setMeasureNum2:mNum2];
	[cImage setBeatPos2:[score getBeatPosFromX:[cImage x2] inMeasure:mNum2]];
	voiceNum = ([[cImage staffAssoc] gStaffNum] * [score voicesPerStaff]);
	[cImage drawImage];
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:mNum]
				addImage:cImage :[score getBeatPosFromX:mouse1.x inMeasure:mNum]];
	lastBeam = cImage;
}
/*******************************/
- (void)createNWSubBeam:(NoteWriterImage *)image onPage:(int)pNum
{
	int  dir;
	ScoreView *score = SCORE;
	NSPoint mouse1 = NSMakePoint(image->Mouse1.Loc.h, image->Mouse1.Loc.v);
	NSPoint mouse2 = NSMakePoint(image->Mouse2.Loc.h, image->Mouse2.Loc.v);	
	NWNoteWriterSubBeam *cImage;
	if (!lastBeam) [self createNWMultiBeam:image onPage:pNum];
	cImage = [[NWNoteWriterSubBeam allocWithZone:nil] init];
	convertNWPoint(&mouse1, [score height]);
	convertNWPoint(&mouse2, [score height]);
	[cImage setSBCoords:mouse1.x :mouse1.y : mouse2.x : mouse2.y];
	[cImage setNumBeams:image->DSSpecial.Value];
	dir = image->Mouse3.Loc.h;
	if (dir > 0) [cImage setBeamDirection:DOWN];
	else [cImage setBeamDirection:UP];
	[lastBeam addSubBeam:cImage];

	
}
/*******************************/
- (void)importNoteWriter:(NoteWriterImage *)image onPage:(int)pNum
{
	switch (image->RoutineCode) {
		case StaffCode:
		case SmallStaffCode:
		case LuteStaffCode:
			[self createNWStaff:image onPage:pNum];
			break;
		case ACLCode:
		case BCCode:
		case TCCode:
		case TNCCode:
		case STCCode:
		case SACCode:
		case STNCCode:
		case SBCCode:
			[self createNWClef:image onPage:pNum]; break;
		case BLCode:	
		case DBLCode:
		case RepeatFCode:
		case RepeatBCode:
			[self createNWBarline:image onPage:pNum]; break;
		case NumCode:
		case TimeSigCode:	
		case CutTimeCode:
		case CommonTimeCode:
			[self createNWTimeSig:image onPage:pNum]; break;
		case DFLCode:
		case DSHCode:
		case SHCode:
		case SH1Code:
		case SH3Code:
		case FLCode:	
		case FL1Code:
		case NCode:
		case GDFCode:
		case GDSCode:
		case GFLCode:
		case GNCode:
		case GSCode:
		case TQDFlatCode:	
		case TQFlatCode:
		case TQNaturalCode:
		case TQSharpCode:	
		case TQDSharpCode:
			[self createNWAcc:image onPage:pNum]; break;	
		case CBrace1Code:
		case CBrace2Code:	
		case CBrace3Code:
		case BraceCode:
		case CrescCode:
		case DrawRectCode:
		case DrawOvalCode:
		case DrawLineCode:			
		case PipeCode:
		case PipeDotCode:
		case BackSlashCode:
		case DashCode:
		case DashDotCode:			
		case ArpCode:
		case XCode:
		case XYCode:
		case YCode:
		case BracketACode:
		case BracketBCode:
		case OctACode:
		case OctBCode:
		case MeRestCode:
		case TrillCode:
		case SlashCode:
			[self createNWGraphics:image onPage:pNum]; break;				
		case SignaCode:
		case RepeatCode:
		case CommaCode:
		case PedOffCode:
		case Trem1Code:
		case Trem2Code:
		case Trem3Code:
		case DBCode:
		case CodaCode:
		case FermCode:
		case FermuCode:
		case LVCode:
		case MordCode:
		case PedCode:
		case TurnCode:
		case DotCode:	
		case UBCode:
		case ACCode:	
		case AC2Code:
		case HatCode:
		case Hat2Code:
		case TenutoCode:
		case DotTenutoCode:
		case TenutoDotCode:
		case OCode:
		case SpikeCode:
		case SpikeRCode:
		case LuteCharCode:
		case GBRCode:
		case GTRCode:			
		case LedgerUCode:
		case LedgerDCode:
			[self createNWOrnament:image onPage:pNum]; break;				
		case FCode:
		case FFCode:
		case FFFCode:
		case FFFFCode:
		case FPCode:
		case MPCode:
		case MFCode:	
		case PCode:
		case PPCode:
		case PPPCode:
		case PPPPCode:	
		case SFCode:
		case SFZCode:
			[self createNWDynamics:image onPage:pNum]; break;	
		case RWCode:
		case RHCode:
		case RQCode:	
		case RECode:	
		case RSICode:
		case RTSCode:
		case RSFCode:
		case RWDCode:
		case RHDCode:	
			[self createNWRest:image onPage:pNum]; break;	
		case StemCode:
		case DWCode:
		case WCode:
		case HCode:
		case QCode:
		case ECode:
		case SICode:
		case TSecCode:
		case SFTCode:
		case XNoteCode:
		case DiaCode:
		case SDiaCode:
		case QFlagCode:
		case DFlagCode:
		case SFlagCode:
		case TFlagCode:
		case GBNoteCode:
		case GraceCode:
		case GFSCode:
		case GFDCode:
		case GFTCode:
		case GraceTSec2Code:
		case GraceECode:
		case GraceSICode:
		case GraceWCode:
		case GraceHCode:
		case GraceTSecCode:
		case GraceSi2Code:
		case GraceSiNSCode:
			[self createNWNote:image onPage:pNum]; break;		
		case SlurCode:
		case TieCode:
			[self createNWSlur:image onPage:pNum]; break;		
		case CurveCode:
			[self createNWCurve:image onPage:pNum]; break;		
		case OldTextCode:
			[self createNWOldText:image onPage:pNum]; break;
			
		case BeamUCode:
		case BeamDCode:
		case GBCode:
		case GBDCode:
		case SBCode:
		case SACode:
		case SZCode:
			[self createNWBeam:image onPage:pNum]; break;
		case MultBeamCode:
			[self createNWMultiBeam:image onPage:pNum]; break;
		case SubBeamCode:
			[self createNWSubBeam:image onPage:pNum]; break;
		case PictCode:
			
		default:
			break;
	}
}
/*******************************/
/*******************************/
/*******************************/
- (NWFreeGraphic *)createFreehand:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(int)whichType
{
    int lType = STRAIGHT_LINE;
    int vNum;
    int mNum = [SCORE findMeasureFromCoords:x1:y1];
    int mNum2 = [SCORE findMeasureFromCoords:x2:y2];
    NSColor *color;
    NWFreeGraphic *theImage = [[NWFreeGraphic allocWithZone:nil] init];
    [theImage setRoutineCode:FREEGRAPHIC];
    [theImage setGraphicsType:whichType];
    [theImage setPointSize:[SCORE currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage sety1:y1];
    [theImage sety2:y2];
    [theImage setNAScore:SCORE];
    [theImage setImageID:[SCORE nextID]];
    [theImage setStaffAssoc:[SCORE closestStaff:y1]];
    [theImage setMeasureNum:mNum];
    [theImage setMeasureNum2:mNum2];
    vNum = ([[theImage staffAssoc] gStaffNum] * [SCORE voicesPerStaff]) +
    [SCORE whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage countSteps];
    [theImage countSteps2];
    [theImage setBeatPos2:[SCORE getBeatPosFromX:x2 inMeasure:mNum2]];
    [theImage setLineWidth:[controller lineWidth]];
    color = [controller lineColor];
    [theImage setLineColor:color];
    color = [controller fillColor];
    [theImage setFillColor:color];
    [theImage setTheLineType:lType];
    [theImage setIsDottedLine:[controller isSolidOrDashed]];
    [[[[SCORE voices] objectAtIndex:vNum] objectAtIndex:mNum]
     addImage:theImage :[SCORE getBeatPosFromX:x1 inMeasure:mNum]];
    [self imageToUndoer:theImage];
    return theImage;
}
/**************************/
- (NWAncient *)enterAncient:(AncientStruct *)ancient :(float)dur :(int)tupletValue :(int)inTimeOf
    {
        ScoreView *score = SCORE;
        if (score) {
            int pitch = [ancient pitch];
            NWAncient *theImage = [[NWAncient allocWithZone:nil] init];
            int mNum = [score cMeasure];
            float bPos = [score beatCounter];
            int vNum;
            [score setPreviousPos:bPos :mNum];
            [theImage setRoutineCode:ANCIENT];
            [theImage setPointSize:[score currentImageSize] * .75];
            [theImage setNAScore:score];
            [theImage setImageID:[score nextID]];
            [theImage setStaffAssoc:[score findGStaffOfMeasure:mNum :[SCORE gStaffNumber]]];
            vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
            [theImage setSteps:MID_STAFF_STEPS];
            [theImage setVoiceNum:vNum];
            [theImage setBeatPos:bPos];
            [theImage setPitch:[ancient pitch]];
            [theImage setNADuration:dur * (float)inTimeOf / (float)tupletValue];
            [theImage setMeasureNum:mNum];
            [theImage setTupletValue:tupletValue];
            [theImage setInTimeOf:inTimeOf];
            [theImage setx1:[score getXPosFromBeatPos:bPos inMeasure:mNum]];
            [theImage setAncient:ancient];
            [theImage adjustToStaff];
            [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:theImage :bPos];
            [score imageToCache:theImage];
            
            [self imageToUndoer:theImage];
            clearCommand = YES;
            [score incrementCursorPast:theImage];
            int addAcc =  ([ancient ancientAccidental] == NOACC ? 0 : [ancient ancientAccidental]);
            if (pitch > 0) [[controller player] playSingleNote:pitch+addAcc for:0.5 inScore:score];
            [theImage getExtendedEraseRect];
            [self setImageAsSelected:theImage];
            
            return theImage;
        }
        return nil;
    }

/**************************/
- (NWCypher *)enterCypher:(CypherStruct *)cypher :(float)dur :(int)tupletValue :(int)inTimeOf :(int)chordOff :(int)pitch :(BOOL)hasDur :(int)nSize
{
    ScoreView *score = SCORE;
    if (score) {
        NWCypher *theImage = [[NWCypher allocWithZone:nil] init];
        int mNum = [score cMeasure];
        float bPos = [score beatCounter];
        int vNum;
        [score setPreviousPos:bPos :mNum];
        [theImage setRoutineCode:CYPHER];
        [theImage setPointSize:[score currentImageSize] * .75];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        [theImage setStaffAssoc:[score findGStaffOfMeasure:mNum :[SCORE gStaffNumber]]];
        vNum = ([[theImage staffAssoc] gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
        [theImage setSteps:MID_STAFF_STEPS - (chordOff * VERTICAL_STEPS)];
        [theImage setVoiceNum:vNum];
        [theImage setBeatPos:bPos];
        [theImage setPitch:pitch];
        [theImage setNADuration:dur * (float)inTimeOf / (float)tupletValue];
        [theImage setMeasureNum:mNum];
        [theImage setTupletValue:tupletValue];
        [theImage setInTimeOf:inTimeOf];
        [theImage setx1:[score getXPosFromBeatPos:bPos inMeasure:mNum]];
        [theImage setCypher:cypher];
        [[theImage cypher] setDurationBar:hasDur];
        [[theImage cypher] setNoteSize:nSize];
        [theImage adjustToStaff];
        [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:theImage :bPos];
        [score imageToCache:theImage];
        
        [self imageToUndoer:theImage];
        clearCommand = YES;
        [score incrementCursorPast:theImage];
        if (pitch > 0) [[controller player] playSingleNote:pitch for:0.5 inScore:score];
        [theImage getExtendedEraseRect];
        [self setImageAsSelected:theImage];

        return theImage;
    }
    return nil;
}
/**************************/
- (NWNote *)createNewNoteUsing:(NWCypher *)image
{
    ScoreView *score = SCORE;
    noteData aNoteData;
    NWNote *firstImage = nil;
    NWRest *restImage = nil;
    NWNote *lastImage = nil;
    int pitch = [image pitch];
    
    float dur = [image midiDuration];  // try this...
    int mNum = [image measureNum];
    int vNum = [image voiceNum];
    float beatPos = [image beatPos];
    if (!score) score = [controller getBackgroundScore];
    if (score) {
        if (pitch == -1) return nil;
        else if (pitch == 0) {
            aNoteData.duration = dur;
            aNoteData.keyNum = 0;
            aNoteData.measure = mNum;
            aNoteData.gStaffNum = [[image staffAssoc] gStaffNum];
            aNoteData.voiceOnStaff = vNum % [score voicesPerStaff];
            aNoteData.beatPos = beatPos;
            aNoteData.tuplet = [image tupletValue];
            aNoteData.inTimeOf = [image inTimeOf];
            aNoteData.artic = nil;
            aNoteData.slash = NO;
            restImage = [self createRestFromData:&aNoteData inScore:score];
            [score insertNewRest:restImage];
            return (NWNote *)restImage;
        }
        else {
            accidental = NOACC;
            aNoteData.duration = dur;
            aNoteData.inTimeOf = [image tupletValue];
            aNoteData.tuplet = [image inTimeOf];
            aNoteData.gStaffNum = [[image staffAssoc] gStaffNum];
            aNoteData.keyNum = pitch;
            aNoteData.velocity = [controller currentVel];
            aNoteData.beatPos = beatPos;
            aNoteData.measure = mNum;
            aNoteData.voiceOnStaff = vNum % [score voicesPerStaff];
            aNoteData.slash = NO;
            aNoteData.headType = NORMAL_HEAD;
            aNoteData.tremolo = NO_TREM;
            aNoteData.tremOffset = NO_TREM_OFFSET;
            aNoteData.artic = nil;
            firstImage = [self createNoteFromData:&aNoteData inScore:score];
            if (firstImage) {
                [score insertNewNote:firstImage];
                lastImage = [self createTiedNotes:firstImage inScore:score];
            }
            return firstImage;
        }
    }
    return nil;
}
/**************************/
- (NWNote *)createNewNoteFromAncientUsing:(NWAncient *)image
{
    ScoreView *score = SCORE;
    noteData aNoteData;
    NWRest *restImage = nil;
    NWNote *firstImage = nil;
    NWNote *lastImage = nil;
    int pitch = [image pitch];
    if ([image routineCode] == ANCIENT) {
    int addAcc =  ([[image ancient] ancientAccidental] == NOACC ? 0 : [[image ancient] ancientAccidental]);
        float dur = [image midiDuration];
        int mNum = [image measureNum];
        int vNum = [image voiceNum];
        float beatPos = [image beatPos];
        if (!score) score = [controller getBackgroundScore];
        if (score) {
            if (pitch == 0) {
                aNoteData.duration = dur;
                aNoteData.keyNum = 0;
                aNoteData.measure = mNum;
                aNoteData.gStaffNum = [[image staffAssoc] gStaffNum];
                aNoteData.voiceOnStaff = vNum % [score voicesPerStaff];
                aNoteData.beatPos = beatPos;
                aNoteData.tuplet = [image tupletValue];
                aNoteData.inTimeOf = [image inTimeOf];
                aNoteData.artic = nil;
                aNoteData.slash = NO;
                restImage = [self createRestFromData:&aNoteData inScore:score];
                [score insertNewRest:restImage];
                return (NWNote *)restImage;
            }
            accidental = [[image ancient] ancientAccidental];
            aNoteData.duration = dur;
            aNoteData.inTimeOf = [image tupletValue];
            aNoteData.tuplet = [image inTimeOf];
            aNoteData.gStaffNum = [[image staffAssoc] gStaffNum];
            aNoteData.keyNum = pitch + addAcc;
            aNoteData.velocity = [controller currentVel];
            aNoteData.beatPos = beatPos;
            aNoteData.measure = mNum;
            aNoteData.voiceOnStaff = vNum % [score voicesPerStaff];
            aNoteData.slash = NO;
            aNoteData.headType = NORMAL_HEAD;
            aNoteData.tremolo = NO_TREM;
            aNoteData.tremOffset = NO_TREM_OFFSET;
            aNoteData.artic = nil;
            firstImage = [self createNoteFromData:&aNoteData inScore:score];
            if (firstImage) {
                [score insertNewNote:firstImage];
                lastImage = [self createTiedNotes:firstImage inScore:score];
            }
            if ([[image ancient] ancientAccidental] == FLAT && [firstImage accidental] == SHARP) {
                [[[controller editor] transposer] transpose:firstImage byInterval:ENHARMONIC*UP];
                if (lastImage) {
                    [[[controller editor] transposer] transpose:lastImage byInterval:ENHARMONIC*UP];
                }
            }
            else if ([[image ancient] ancientAccidental] == SHARP && [firstImage accidental] == FLAT) {
                [[[controller editor] transposer] transpose:firstImage byInterval:ENHARMONIC*DOWN];
                if (lastImage) {
                    [[[controller editor] transposer] transpose:lastImage byInterval:ENHARMONIC*DOWN];
                    
                }
            }
            return firstImage;
        }
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/
#define TEMPO_START_X_OFFSET 16.0
#define TEMPO_TEXT_ABOVE 40.0
    
- (NWTempoText *)createTempoTextWith:(int)mNum :(float)bPos text:(NSString *)string
{
    NWTempoText *tImage;
    CGRect bounds;
    int vNum;
    ScoreView *score = SCORE;
    PageView *pageView = [score findPageViewOfMeasure:mNum];
    float pSize = [score currentImageSize];
    float x1 = [score getXPosFromBeatPos:bPos inMeasure:mNum];
    float y1 = [[[[score findSystemFromMeasure:mNum] staffList] objectAtIndex:0] topLine] + TEMPO_TEXT_ABOVE;
    bounds.origin = NSMakePoint(x1, y1);
    bounds.origin.x += TEMPO_START_X_OFFSET;
    bounds.size.width = pSize * MAXTEXT_MIN_WIDTH;
    bounds.size.height = pSize * MAXTEXT_MIN_HEIGHT;
    tImage = [[[NWTempoText alloc] init] initTextFrame:bounds inView:pageView];
    [[tImage text] setString:[NSString stringWithString:string]];
    [tImage setRoutineCode:TEMPO_TEXT];
    [tImage setNAScore:score];
    [tImage setImageID:[score nextID]];
    [(NWTempoText *)tImage setPageNum:[[score findPageOfMeasure:mNum] pageNumber]];
    [(NWTempoText *)tImage setCoords];
    [(NWTempoText *)tImage setTempoType:TEMPO_Q]; // 5 is a quarter note
    [score addText:tImage];
    [tImage setStaffAssoc:[score closestStaff:CGRectGetMidY(bounds)]];
    [tImage setFont:[NSFont fontWithName:@"Helvetica" size:14.0]];

    vNum = ([[tImage staffAssoc] gStaffNum] * [score voicesPerStaff]) +
    [score whichStemButton];
    [tImage setVoiceNum:vNum];
    [tImage countSteps];
    [[(NWMaxText *)tImage text] setTextColor:[NSColor blackColor]];
    [(NWTempoText *)tImage setTextFillColor:[NSColor blackColor]];
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:tImage :[score getBeatPosFromX:bounds.origin.x inMeasure:mNum]];
    [self imageToUndoer:tImage];  // this needs to be altered
    [tImage insertNewTempo];
    return (NWTempoText *)tImage;
}


    
@end
