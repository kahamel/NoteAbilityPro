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

static int clementsIndexTable[STEPS_PER_OCTAVE] =
{2,7,12,17,22,27,32};

static int clementsTable[CLEM_TABLESIZE] = {dd1,_d1,_p1,a1,aa1,_d2,_m2,M2,a2,aa2,
    d3,m3,M3,a3,aa3,dd4,d4,_p4,a4,aa4,
    dd5,d5,_p5,a5,aa5,d6,m6,M6,a6,aa6,
    d7,m7,M7,a7,aa7,dd8,d8,p8,a8,aa8};

static int clementsAccTable[CLEM_TABLESIZE] = {-2,-1,0,1,2,-2,-1,0,1,2,
    -2,-1,0,1,2,-2,-1,0,1,2,
    -2,-1,0,1,2,-2,-1,0,1,2,
    -2,-1,0,1,2,-2,-1,0,1,2};
static int clementsStepTable[CLEM_TABLESIZE] = {0,0,0,0,0,1,1,1,1,1,
    2,2,2,2,2,3,3,3,3,3,
    4,4,4,4,4,5,5,5,5,5,
    6,6,6,6,6,7,7,7,7,7};
    

static	char *const transposeText[TRANS_TEXT_SIZE] =
{"Perfect 1","Aug 1","dim 2","minor 2","Major 2","Aug 2",
    "dim 3","minor 3","Major 3","Aug 3","dim 4","Perfect 4","Aug 4",
    "dim 5","Perfect 5","Aug 5","dim 6","minor 6","Major 6","Aug 6",
    "dim 7","minor 7","Major 7","Aug 7","Perfect 8"};

static int transTable[TRANS_TEXT_SIZE] =
{_p1,a1,_d2,_m2,M2,a2,d3,m3,M3,a3,d4,_p4,a4,d5,_p5,a5,
    d6,m6,M6,a6,d7,m7,M7,a7,p8};

static int semitoneTable[TRANS_TEXT_SIZE] =
{0,1,0,1,2,3,2,3,4,5,4,5,6,6,7,8,7,8,9,10,9,10,11,12,12};

static	char *const keyText[NUM_KEYS] =
{"Cb Major","Gb Major","Db Major","Ab Major","Eb Major","Bb Major",
    "F Major","C Major","G Major","D Major","A Major","E Major","B Major",
    "F# Major","C# Major"};

static int keyIntervals [NUM_KEYS] =
{d8,d5,_m2,m6,m3,m7,_p4,_p1,_p5,M2,M6,M3,M7,a4,a1};

/**************************/
#define MAX_MAP 13
#define M_OCTAVE 12
#define M_UP 0
#define M_DOWN 1
#define M_ELEVEN 11
#define M_TEN 10
#define M_NOT -1
#define C_KEY 7
/**************************/
static short mapFrom[MAX_MAP] = 	{M_NOT, M_NOT, M_NOT, M_NOT, M_NOT, M_NOT,
    M_NOT, M_NOT, M_NOT, M_NOT, M_NOT, M_NOT, M_NOT};
static short mapTo[MAX_MAP] = 	{M_NOT, M_NOT, M_NOT, M_NOT, M_NOT, M_NOT,
    M_NOT, M_NOT, M_NOT, M_NOT, M_NOT, M_NOT, M_NOT};
static int mapClements [M_OCTAVE] =
{_p1,_m2,M2,m3,M3,_p4,a4,_p5,m6,M6,m7,M7};
/**************************/

@implementation Transposer

@synthesize controller;
/**************************/
- (id)init
{
    self = [super init];
    if (self) {
        transDirection = UP;
        transInterval = _p1;
        fromKeyValue = C_KEY;
        toKeyValue = C_KEY;
        semitone = 0;
    }
    return self;
}
/**************************/
static int adjustQuarterTone(int acc, int qTone)
{
    if (acc == NATURAL) {
        switch (qTone){
            case 1: return ONEQ_SHARP; break;
            case -1: return ONEQ_FLAT; break;
        }
    }
    else if (acc == SHARP) {
        switch (qTone){
            case 1: return THREEQ_SHARP; break;
            case -1: return ONEQ_SHARP; break;
        }
    }
    else if (acc == FLAT) {
        switch (qTone){
            case 1: return ONEQ_FLAT; break;
            case -1: return THREEQ_FLAT; break;
        }
    }
    else if (acc == DBLFLAT) {
        switch (qTone){
            case 1: return THREEQ_FLAT; break;
            case -1: return THREEQ_FLAT; break;  // NOT CORRECT....
        }
    }
    else if (acc == DBLSHARP) {
        switch (qTone){
            case 1: return THREEQ_SHARP; break; /// NOT CORRECT....
            case -1: return THREEQ_SHARP; break;
        }
    }
    return acc;
}
/**************************/
static int adjustEighthTone(int acc, int eTone)
{
    if (acc == NATURAL) {
        switch (eTone) {
			case 3: return QSHARPU; break;  // KEYNUM CHANGED
            case 1: return NATU; break;
            case -1: return NATD; break;
            case -3: return QFLATD; break;  // KEYNUM CHANGED
        }
    }
    else if (acc == SHARP) {
        switch (eTone){
			case 3: return TQSHARPU; break;
            case 1: return SHARPU; break;
            case -1: return SHARPD; break;
            case -3: return NATU; break;  // KEYNUM CHANGED
        }
    }
    else if (acc == FLAT) {
        switch (eTone){
			case 3: return QFLATU; break;
            case 1: return FLATU; break;
            case -1: return FLATD; break;
            case -3: return TQFLATD; break; 
        }
    }
    else if (acc == DBLFLAT) {
        switch (eTone){
			case 3: return TQFLATU; break;
            case 1: return TQFLATD; break;
 //           case -1: return FLATD; break;  // REQUIRES ENHARMONIC 
//            case -3: return TQFLATD; break; // REQUIRES ENHARMONIC 
        }
    }
    else if (acc == DBLSHARP) {
        switch (eTone){
//			case 3: return TQSHARPU; break; // REQUIRES ENHARMONIC 
//            case 1: return SHARPU; break;  // REQUIRES ENHARMONIC 
            case -1: return TQSHARPU; break;
            case -3: return TQSHARPD; break;  
        }
    }
    return acc;
}
/**************************/
- (void)transpose:(id)theNote byInterval:(int)clemNum
{
    int diaSteps,newSteps,newAcc,clemValue;
    int acc = [theNote accidental];
    int quarter = 0;
	int eighth = 0;
    int clef = [theNote clef];
    if (clef == 0) clef = TREBLECLEF;
    if (acc == THREEQ_FLAT) {
        acc = FLAT;
        quarter = -1;
    }
    else if (acc == ONEQ_FLAT) {
        acc = FLAT;
        quarter = 1;
    }
    else if (acc == ONEQ_SHARP) {
        acc = SHARP;
        quarter = -1;
    }
    else if (acc == THREEQ_SHARP) {
        acc = SHARP;
        quarter = 1;
    }
	else if (acc == TQFLATD) {
        acc = FLAT;
		eighth = -3;
	}
	else if (acc == TQFLATU) {
        acc = FLAT;
		eighth = -1;
	}
	else if (acc == FLATD) {
        acc = FLAT;
		eighth = -1;
	}
	else if (acc == FLATU) {
        acc = FLAT;
		eighth = 1;
	}
	else if (acc == QFLATD) {
        acc = FLAT;
		eighth = 1;
	}
	else if (acc == QFLATU) {
        acc = FLAT;
		eighth = 3;
	}
	else if (acc == NATD || acc == NATARROWD) {
        acc = NATURAL;
		eighth = -1;
	}
	else if (acc == NATU || acc == NATARROWU) {
        acc = NATURAL;
		eighth = 1;
	}	
	else if (acc == QSHARPD) {
        acc = SHARP;
		eighth = -3;
	}
	else if (acc == QSHARPU) {
        acc = SHARP;
		eighth = -1;
	}	
	else if (acc == SHARPD) {
        acc = SHARP;
		eighth = -1;
	}
	else if (acc == SHARPU) {
        acc = SHARP;
		eighth = 1;
	}	
	else if (acc == TQSHARPD) {
        acc = SHARP;
		eighth = 1;
	}
	else if (acc == TQSHARPU) {
        acc = SHARP;
		eighth = 3;
	}	
    diaSteps = [theNote steps] + getBaseValue(clef);
    clemValue = [self clementsOfStep:diaSteps withAcc:acc];
    newAcc = [self accFromClements:clemValue+clemNum];
    newSteps = [self stepsFromClements:clemValue+clemNum];
    if (newAcc != NO_CLEM_VALUE && newSteps != NO_CLEM_VALUE) {
		if (newAcc == DBLSHARP && quarter == 1) {
			newSteps++;
			newAcc = NATURAL;
		}
		else if (newAcc == DBLFLAT && quarter == -1) {
			newSteps--;
			newAcc = NATURAL;
		}
		else if (newAcc == DBLFLAT && eighth == -1) {
			newSteps--;
			newAcc = NATURAL;
		} 	
		else if (newAcc == DBLFLAT && eighth == -3) {
			newSteps--;
			newAcc = NATURAL;
		} 	
		else if (newAcc == DBLSHARP && eighth == 1) {
			newSteps++;
			newAcc = NATURAL;
		}
		else if (newAcc == DBLSHARP && eighth ==31) {
			newSteps++;
			newAcc = NATURAL;
		}		
		[theNote setSteps:newSteps - getBaseValue(clef)];
        [theNote adjustToStaff];
        if ([theNote chord]) [[theNote chord] recalcChord];
        [theNote adjustStem];
        if (quarter) newAcc = adjustQuarterTone(newAcc, quarter);
        else if (eighth) newAcc = adjustEighthTone(newAcc, eighth);

		
        [theNote changeAccidentalTo:newAcc]; 
        [theNote newKeyNote];
    }
}
	


/**************************/
- (void)transposeOtherImage:(id)theImage byInterval:(int)clemNum :(int)dir
{
    int newSteps = 0;
    int index = [self indexFrom:clemNum];
    if (index < CLEM_TABLESIZE) newSteps = clementsStepTable[index];
    [theImage transposeSteps:newSteps * dir];
}
/**************************/
- (int)clementsOfStep:(int)diaSteps withAcc:(int)acc
{
    int index;
    int octaves = diaSteps / STEPS_PER_OCTAVE;
    int rem = diaSteps % STEPS_PER_OCTAVE;
    index = clementsIndexTable[rem] + acc;
    return (CLEM_OCTAVE * octaves) + clementsTable[index];
}
/**************************/
- (int)accFromClements:(int)clemNum
{
    int rem = clemNum % CLEM_OCTAVE;
    int accIndex = [self indexFrom:rem];
    if (accIndex > 0) return clementsAccTable[accIndex];
    accIndex = [self indexFrom:rem + ENHARMONIC];
    if (accIndex > 0) return clementsAccTable[accIndex];
    accIndex = [self indexFrom:rem - ENHARMONIC];
    if (accIndex > 0) return clementsAccTable[accIndex];
    return NO_CLEM_VALUE;
}
/**************************/
- (int)stepsFromClements:(int)clemNum
{
    int rem = clemNum % CLEM_OCTAVE;
    int octOffset = ((clemNum / CLEM_OCTAVE) * STEPS_PER_OCTAVE);
    int stepIndex = [self indexFrom:rem];
    if (stepIndex > 0) return clementsStepTable[stepIndex] + octOffset;
    stepIndex = [self indexFrom:rem + ENHARMONIC];
    if (stepIndex > 0) return clementsStepTable[stepIndex] + octOffset;
    stepIndex = [self indexFrom:rem - ENHARMONIC];
    if (stepIndex > 0) return clementsStepTable[stepIndex] + octOffset;
    return NO_CLEM_VALUE;
}
/**************************/
- (int)indexFrom:(int)clemNum
{
    register int i;
    for (i = 0; i < CLEM_TABLESIZE; i++) {
        if (clementsTable[i] == clemNum) return i;
    }
    return NO_CLEM_VALUE;
}
/**************************/
- (void)setTransDirection:sender
{
    int tempValue;
    if ([sender selectedTag] != transDirection) {
        transDirection = (int)[sender selectedTag];
        tempValue = fromKeyValue;
        fromKeyValue = toKeyValue;
        toKeyValue = tempValue;
        [[controller toKeyDisplay] setStringValue:[NSString stringWithCString:keyText[toKeyValue] encoding:NSUTF8StringEncoding]];
        [[controller fromKeyDisplay] setStringValue:[NSString stringWithCString:keyText[fromKeyValue] encoding:NSUTF8StringEncoding]];
    }
}
/**************************/
- (NSString *)getTransposeText:(int)index
{
    transInterval = transTable[index];
    semitone = semitoneTable[index];
    return [NSString stringWithCString:transposeText[index] encoding:NSUTF8StringEncoding];
}
/**************************/
- (NSString *)getKeyFromText:(int)index
{
    fromKeyValue = index;
    return [NSString stringWithCString:keyText[index] encoding:NSUTF8StringEncoding];
}
/**************************/
- (NSString *)getKeyToText:(int)index
{
    toKeyValue = index;
    return [NSString stringWithCString:keyText[index] encoding:NSUTF8StringEncoding];
}
/**************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/**************************/
- (int)transInterval
{
    return transInterval;
}
/**************************/
- (int)semitone
{
    return semitone;
}
/**************************/
- (int)transDirection
{
    return transDirection;
}
/**************************/
- (void)calcIntervalFromKey
{
    int i;
    int fromInterval = keyIntervals[fromKeyValue];
    int toInterval = keyIntervals[toKeyValue];
    if (transDirection == UP) transInterval = toInterval - fromInterval;
    else transInterval = fromInterval - toInterval;
    if (transInterval < 0) transInterval += CLEM_OCTAVE;
    for (i = 0; i < TRANS_TEXT_SIZE; i++) {
        if (transTable [i] == transInterval) {
            [[controller transposeDisplay] setStringValue:[NSString stringWithCString:transposeText[i] encoding:NSUTF8StringEncoding]];
            semitone = semitoneTable[i];
            return;
        }
    }
}
/**************************/
- (void)doPitchMap:(id)mPFrom :(id)mPTo :(id)mPDir :(NSMutableArray *)eList
{
    id image;
    int index, tDir, newP, oldP, dist, clem;
    Clavier *clavier = [controller clavier];
    NSEnumerator *enum1 = [eList objectEnumerator];
    [self parseMaps:mPFrom :mPTo];
    [UNDOER setUndoType:MOVE_IMAGE];
    [UNDOER copyEditList:eList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            oldP = [image keyNote] % M_OCTAVE;
            index = [self findPC:oldP];
            if (index != M_NOT) {
                tDir = [[mPDir cellAtRow:0 column:index] intValue];
                newP = mapTo[index];
                if (newP != M_NOT) {
                    if (tDir == M_UP) {
                        dist = newP - oldP;
                        if (dist < 0) dist += M_OCTAVE;
                        clem = mapClements[dist];
                        [self transpose:image byInterval:clem];
                    }
                    else {
                        dist = newP - oldP;
                        if (dist > 0) dist -= M_OCTAVE;
                        clem = mapClements[-dist];
                        [self transpose:image byInterval:-clem];
                    }
                    if ([clavier isBlackNote:[image keyNote]])
                        [clavier checkClavierAccidental:image];
                    if ([image accidental] == DBLSHARP)
                        [self transpose:image byInterval:ENHARMONIC];
                    else if ([image accidental] == DBLFLAT)
                        [self transpose:image byInterval:-ENHARMONIC];
                }
            }
        }
    }
    enum1 = [eList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image chord]) {
                image = [image chord];
                [image recalcChord];
            }
            if ([image isBeamed] && [image isFirstNote]) {
                [[image beam] adjustAllStems];
            }
        }
    }
}
/**************************/
- (int)findPC:(int)keyNum
{
    register int i;
    for (i = 0; i < MAX_MAP; i++) {
        if (mapFrom[i] == keyNum) return i;
    }
    return M_NOT;
}
/**************************/
- (void)setDirections:(id)mPFrom :(id)mPTo :(id)mPDir
{
    register int i;
    int from, to, downDist, upDist;
    [self parseMaps:mPFrom :mPTo];
    for (i = 0; i < MAX_MAP; i++) {
        from = mapFrom[i];
        to = mapTo[i];
        if (from != M_NOT && to != M_NOT) {
            downDist = from - to;
            upDist = to - from;
            if (downDist < 0) downDist += M_OCTAVE;
            if (upDist < 0) upDist += M_OCTAVE;
            if (upDist >= downDist) [[mPDir cellAtRow:0 column:i] setIntValue:M_DOWN];
            else [[mPDir cellAtRow:0 column:i] setIntValue:M_UP];
        }
    }
}
/**************************/
- (void)parseMaps:(id)mPFrom :(id)mPTo
{
    const char *string;
    register int i = 0;
    int counter = 0;
    string = [[mPFrom stringValue] UTF8String];
    for (i = 0; i < MAX_MAP; i++) {
        mapFrom[i] = M_NOT;
        mapTo[i] = M_NOT;
    }
    i = 0;
    while (string[i]) {
        if (string[i] == 'e') mapFrom[counter++] = M_ELEVEN;
        else if (string[i] == 'b') mapFrom[counter++] = M_ELEVEN;
        else if (string[i] == 't') mapFrom[counter++] = M_TEN;
        else if (string[i] == 'a') mapFrom[counter++] = M_TEN;
        else if (string[i] >= '0' && string[i] <= '9')
            mapFrom[counter++] = string[i] - '0';
        i++;
    }
    i = 0;
    counter = 0;
    string = [[mPTo stringValue] UTF8String];
    while (string[i]) {
        if (string[i] == 'e') mapTo[counter++] = M_ELEVEN;
        else if (string[i] == 'b') mapTo[counter++] = M_ELEVEN;
        else if (string[i] == 't') mapTo[counter++] = M_TEN;
        else if (string[i] == 'a') mapTo[counter++] = M_TEN;
        else if (string[i] >= '0' && string[i] <= '9')
            mapTo[counter++] = string[i] - '0';
        i++;
    }
}
/**************************/
@end
