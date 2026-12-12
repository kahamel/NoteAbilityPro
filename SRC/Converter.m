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
CONTENTS OF FILE:	implementation of Converter (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "qlist.h"
#import "undoCodes.h"
#import "NetConnector.h"


#define NO_KEY 1000
#define MAX_EVENTS 4096
#define TAG0 256
#define TAG1 512
#define TAG2 1024
#define TOTAL_QLIST_CONVERT 500
enum {ALL_EVENT, START_EVENT, END_EVENT, MIDDLE_EVENT=4,
    START_EVENT_1 = 257,END_EVENT_1,MIDDLE_EVENT_1=230,
    START_EVENT_2 = 513, END_EVENT_2,MIDDLE_EVENT_2=516,
START_EVENT_3 = 1025, END_EVENT_3,MIDDLE_EVENT_3=1028};

/****************************************/
char guidoString[1024];
/****************************************/
static int gVoiceFlag = NO;
static int gSystemCount = -1;
static int pNum = -1;
static float spaceCounter = 0.0;
static int gCurrentKey = NO_KEY;
static short eventTypeArray[MAX_EVENTS];
static int eventCounter = 0;
/****************************************/
//int gCurrentTS = 0;

/****************************************/
@implementation Converter
/****************************************/
/*
CONVERSION ASSUMES THAT 24 POINT NOTEABILITY IS USED, AND GENERATES
	32 POINT NOTEWRITER COORDINATES
 */
/************************************************************************/
//extern NSMutableString *gString;
//extern NSMutableData *outStream;

#define STATIC_SCORE SCORE
#define LUTE_LIST 4
/****************************************/
short staffArray[MAX_STAVES]= {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
short clefData[MAX_STAVES]= {0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
short braceType[MAX_STAVES] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
short braceData[MAX_STAVES] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
short numImages = 0;
short gStaffNum = 0;
/************************************************************************/
static BOOL qlistInclude[NUM_QLIST_TYPES] =
{YES, YES, NO, NO, NO, NO, NO, NO, NO, NO};
/************************************************************************/
#import "NWMain.c"
//#import "midifile.c"
// these are used by the CsoundConverter

/************************************************************************/
//static void KHPrintf(NSMutableString *s, char *buffer, long size)
//{
//    [s appendBytes:buffer length:size];
//}
/************************************************************************/

- (void)doConvertToNathan:(NSMutableArray *)imageList
{
    int type;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NWNote *oldImage, *newImage;
    ScoreView *score = SCORE;
    [UNDOER setUndoType:CONVERT_IMAGES];
    [UNDOER emptyCopyList];
     while ((oldImage = [enum1 nextObject])) {
         if (isANote([oldImage routineCode])) {
            type = [self nathanFromNormal:[oldImage routineCode]];
            if (type) {
                newImage = [[NWNathanNote allocWithZone:nil] init];/// KAH MAR 09/02 remove retain
                [newImage setRoutineCode:type];
                [newImage setImageID:[score nextID]];
                [newImage copyDataFrom:oldImage];
                [UNDOER saveImage:newImage andPrevious:oldImage];
                [[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]] reversibleRemoveImage:oldImage];
                [[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]]
                                        addAnyImageIfAbsent:newImage];
            }
        }
        if (isAGraceNote([oldImage routineCode])) {
            type = [self nathanFromNormal:[oldImage routineCode]];
            if (type) {
                newImage = [[NWGraceNathanNote allocWithZone:nil] init];/// KAH MAR 09/02 remove
                [newImage setRoutineCode:type];
                [newImage setImageID:[score nextID]];
                [newImage copyDataFrom:oldImage];
                [UNDOER saveImage:newImage andPrevious:oldImage];
                [[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]] reversibleRemoveImage:oldImage];
                [[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]]
                                        addAnyImageIfAbsent:newImage];
            }
        }
    }
}
/************************************************************************/
- (void)switchImages:newImage :oldImage inScore:score
{
    [[[[score voices] objectAtIndex:[newImage voiceNum]] objectAtIndex:[newImage measureNum]] reversibleRemoveImage:newImage];
    [[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]] addAnyImageIfAbsent:oldImage];
}
/************************************************************************/
- (void)doConvertFromNathan:(NSMutableArray *)imageList
{
    int type;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NWNote *oldImage, *newImage;
    ScoreView *score = SCORE;
    [UNDOER setUndoType:CONVERT_IMAGES];
    [UNDOER emptyCopyList];
    while ((oldImage = [enum1 nextObject])) {
        if (isANathanNote([oldImage routineCode])) {
            type = [self nathanFromNormal:[oldImage routineCode]];
            if (type) {
                newImage = [[NWNote allocWithZone:nil] init];
                [newImage setRoutineCode:type];
                [newImage setImageID:[score nextID]];
                [newImage copyDataFrom:oldImage];
                [UNDOER saveImage:newImage andPrevious:oldImage];
                [[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]] reversibleRemoveImage:oldImage];
                [[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]]
                                        addAnyImageIfAbsent:newImage];
            }
        }
        if (isANathanGraceNote([oldImage routineCode])) {
            type = [self nathanFromNormal:[oldImage routineCode]];
            if (type) {
                newImage = [[NWGraceNote allocWithZone:nil] init];
                [newImage setRoutineCode:type];
                [newImage copyDataFrom:oldImage];
                [newImage setImageID:[score nextID]];
                [UNDOER saveImage:newImage andPrevious:oldImage];
                [[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]] reversibleRemoveImage:oldImage];
                [[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]]
                                        addAnyImageIfAbsent:newImage];
            }
        }
    }
}
/************************************************************************/
- (int)nathanFromNormal:(int)rCode
{
    switch (rCode) {
        case DOUBLEWHOLENOTE: return N_DOUBLEWHOLENOTE;
        case WHOLENOTE: return N_WHOLENOTE;
        case HALFNOTE: return N_HALFNOTE;
        case QUARTERNOTE: return N_QUARTERNOTE;
        case EIGHTHNOTE: return N_EIGHTHNOTE;
        case SIXTEENNOTE: return N_SIXTEENNOTE;
        case THIRTYNOTE: return N_THIRTYNOTE;
        case SIXTYNOTE: return N_SIXTYNOTE;
        case N_DOUBLEWHOLENOTE: return DOUBLEWHOLENOTE;
        case N_WHOLENOTE: return WHOLENOTE;
        case N_HALFNOTE: return HALFNOTE;
        case N_QUARTERNOTE: return QUARTERNOTE;
        case N_EIGHTHNOTE: return EIGHTHNOTE;
        case N_SIXTEENNOTE: return SIXTEENNOTE;
        case N_THIRTYNOTE: return THIRTYNOTE;
        case N_SIXTYNOTE: return SIXTYNOTE;
        case N_LONGNOTE: return DOUBLEWHOLENOTE;
        case GRACEDOUBLEWHOLENOTE: return N_GRACEDOUBLEWHOLENOTE;
        case GRACEWHOLENOTE: return N_GRACEWHOLENOTE;
        case GRACEHALFNOTE: return N_GRACEHALFNOTE;
        case GRACEQUARTERNOTE: return N_GRACEQUARTERNOTE;
        case GRACEEIGHTHNOTE: return N_GRACEEIGHTHNOTE;
        case GRACESIXTEENNOTE: return N_GRACESIXTEENNOTE;
        case GRACETHIRTYNOTE: return N_GRACETHIRTYNOTE;
        case GRACESIXTYNOTE: return N_GRACESIXTYNOTE;
        case N_GRACEDOUBLEWHOLENOTE: return GRACEDOUBLEWHOLENOTE;
        case N_GRACEWHOLENOTE: return GRACEWHOLENOTE;
        case N_GRACEHALFNOTE: return GRACEHALFNOTE;
        case N_GRACEQUARTERNOTE: return GRACEQUARTERNOTE;
        case N_GRACEEIGHTHNOTE: return GRACEEIGHTHNOTE;
        case N_GRACESIXTEENNOTE: return GRACESIXTEENNOTE;
        case N_GRACETHIRTYNOTE: return GRACETHIRTYNOTE;
        case N_GRACESIXTYNOTE: return GRACESIXTYNOTE;
        case N_GRACELONGNOTE: return GRACEDOUBLEWHOLENOTE;
    }
    return 0;
}
/************************************************************************/
- (void)convertNotesToTablature:(NSMutableArray *)imageList
{
//    register int i = [imageList count];
    NSEnumerator *enum1;
    id image;
    [UNDOER setUndoType:CONVERT_IMAGES];
    [UNDOER emptyCopyList];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [self convertLute:image];
    }

}
/************************************************************************/
- (void)convertLute:(NWNote *)oldImage
{
    ScoreView *score = SCORE;
    int mNum = [oldImage measureNum];
    float bPos = [oldImage beatPos];
    int vNum = [oldImage voiceNum];
    NWLute *theImage;
	if (isANote([oldImage routineCode])) {	 
		theImage = [[NWLute allocWithZone:nil] init];
		[theImage setRoutineCode:LUTECHAR];
		[theImage setPointSize:[oldImage pointSize]];
		[theImage setNAScore:[oldImage score]];
		[theImage setImageID:[score nextID]];
		[theImage setStaffAssoc:[oldImage staffAssoc]];
		[theImage setVoiceNum:vNum];
		[theImage setBeatPos:bPos];
		[theImage setFromKeyNum:[oldImage keyNote]];
		[theImage setNADuration:[oldImage noteDuration]];
		[theImage setMeasureNum:mNum];
		[theImage setx1:[oldImage x1]];
		[theImage adjustToStaff];
		[UNDOER saveImage:theImage andPrevious:oldImage];
		[[[[score voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]] reversibleRemoveImage:oldImage];
		[[[[score voices] objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] addAnyImageIfAbsent:theImage];
	}
}
/************************************************************************/
- (void)shiftLuteNotesDown:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == LUTECHAR && [image luteType] == LUTE_NOTE) {
            if ([image steps] > 1) [image shiftLower];
        }
    }
}
/************************************************************************/
- (void)shiftLuteNotesUp:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
         if ([image routineCode] == LUTECHAR && [image luteType] == LUTE_NOTE) {
            if ([image steps] < 11) [image shiftHigher];
        }
    }
}
/************************************************************************/
int nWGrid(int origPos)
{
    return ((origPos / NWGRIDSIZE ) * NWGRIDSIZE);
}
/************************************************************************/
static int convertNWBrace(int nABrace)
{
    switch (nABrace) {
        case BRACE: return (NW_BRACE);
        case BLBRACE: return (NW_BLBRACE);
        case THINBRACE: return (NW_BLBRACE);
        case CBRACE: return (NW_CBRACE);
    }
    return (NW_BLBRACE);
}
/************************************************************************/
static int convertNWClef(int nAClef)
{
    switch (nAClef) {
        case TREBLECLEF: return (NW_TREBLE);
        case ALTOCLEF: return (NW_ALTO);
        case TENORCLEF: return (NW_TENOR);
        case BASSCLEF: return (NW_BASS);
        case SOPRANOCLEF: return (NW_TREBLE);
        case TTREBLECLEF: return (NW_TREBLE);
    }
    return (NW_NOCLEF);
}
/************************************************************************/
static int convertNWKeySig(int nAKeySig)
{
    if (nAKeySig == C_MAJOR) return NW_C_MAJOR;
    else if (nAKeySig > C_MAJOR) return nAKeySig + NW_LAST_FLAT_KEY;
    else return (NW_C_MAJOR - nAKeySig);
}
/************************************************************************/
int nWXCoord(int nAXCoord)
{
    return (nAXCoord  * NWGRIDSIZE / NAGRIDSIZE);
}
/************************************************************************/
-(int) nWYCoord:(int)nAYCoord
{
    int pHeight = (int)[[[SCORE pageList] objectAtIndex:0] pageHeight];
    if (nAYCoord == 0) return 0;
    return ((pHeight - nAYCoord)  * NWGRIDSIZE / NAGRIDSIZE);
}
/************************************************************************/
- (void)createNoteWriter:(NSMutableData *)outStream
{
    int		i;
    SizeData 	theSize;
    int 	numPages = (int)[[SCORE pageList] count];
    long	offsetPos = FIRST_PAGE_OFFSET;
    NSRange range = {offsetPos, 6};
    numImages = 0;
    ClearGlobalData(numPages);
    ClearPageData();
    [self fillStaffArray:0];
    [self fillBraceData:0];
    [self fillClefData:0];
    [self fillBraceType:0];
    [self setMargins:0];
    [self setKeySig];
    SetGlobalStaves(staffArray);
    SetGlobalBraceData(braceData);
    SetGlobalClefs(clefData);
    SetGlobalBraceType(braceType);
    WriteGlobalData(outStream);
    WritePrintData(outStream);
    WritePageOffset(outStream);
    for (i = 0; i < numPages; i++) {
        [self fillStaffArray:i];
        [self fillBraceData:i];
        [self setMargins:i];
        SetPageStaves(staffArray);
        SetPageBraceData(braceData);
        WritePageData(outStream);
        gStaffNum = 0;
        [self writeNWImagesOnPage:outStream :i];
        range.location = offsetPos;
        theSize.dataSize = (numImages * NW_DATA_SIZE) + EXTRA_SPACE;
        theSize.nImages = numImages;
#if __LITTLE_ENDIAN__
		theSize.dataSize = EndianU32_NtoB(theSize.dataSize);
		theSize.nImages = EndianU16_NtoB(theSize.nImages);
#endif
        [outStream replaceBytesInRange:range withBytes:(char *)&theSize];
        offsetPos = (long)([outStream length] + EACH_PAGE_OFFSET);
        numImages = 0;
    }
}
/**************************/
- (void)writeNWImagesOnPage:(NSMutableData *)outStream :(int)pNum
{
    id system;
    Page *page = [[SCORE pageList] objectAtIndex:pNum];
    NSEnumerator *enum1 = [[page systemList] objectEnumerator];
    while ((system = [enum1 nextObject])) {
        [system writeAllNWImages:outStream];
    }
    [[page pNumber] writeNWImage:outStream];
}
/**************************/
- (id)init
{
    if (!(self = [super init])) return nil;
    return self;
}
/**************************/
- (void)convertToNoteWriter:(NSMutableData *)outStream
{
    [self createNoteWriter:outStream];
}
/**************************/
- (void)fillClefData:(int)pNum
{
    int counter = 0;
    id clef, system;
    NSEnumerator *enum2;
    NSEnumerator *enum1 = [[[[SCORE pageList] objectAtIndex:pNum] systemList] objectEnumerator];
    while ((system = [enum1 nextObject]) && counter < MAX_STAVES) {
        enum2 = [[system clefList] objectEnumerator];
        while ((clef = [enum2 nextObject])) {
            clefData[counter++] = (short)convertNWClef( [clef routineCode]);
        }
    }
}
/**************************/
- (void)fillBraceType:(int)pNum
{
    int counter = 0;
    id brace, system;
    NSEnumerator *enum2;
    NSEnumerator *enum1 = [[[[SCORE pageList] objectAtIndex:pNum] systemList] objectEnumerator];
    while ((system = [enum1 nextObject]) && counter < MAX_STAVES) {
        enum2 = [[[system brace] braceList] objectEnumerator];
        while ((brace = [enum2 nextObject])) {
            braceType[counter++] = (short)convertNWBrace([brace routineCode]);
        }
    }
}
/*********************************/
- (void)fillBraceData:(int)pNum
{
    int counter = 0;
    int	staffCounter = 0;
    id barline, system;
    NSMutableArray *bList;
    NSEnumerator *enum2;
    NSEnumerator *enum1 = [[[[SCORE pageList] objectAtIndex:pNum] systemList] objectEnumerator];
    while ((system = [enum1 nextObject]) && counter < MAX_STAVES) {
        bList = [[system brace] braceList];
        enum2 = [bList objectEnumerator];
        while ((barline = [enum2 nextObject])) {
            braceData[counter++] = (short)([barline startStaff] + 1 + staffCounter);
            braceData[counter++] = (short)([barline endStaff] + 1 + staffCounter);
        }
        staffCounter += [[bList lastObject] endStaff] + 1;
    }
}
/*********************************/
- (void)fillStaffArray:(int)pNum
{
    int counter = 0;
    NWStaff *staff;
    System *system;
    NSEnumerator *enum2;
    NSEnumerator *enum1 = [[[[SCORE pageList] objectAtIndex:pNum] systemList] objectEnumerator];
    while ((system = [enum1 nextObject]) && counter < MAX_STAVES) {
        enum2 = [[system staffList] objectEnumerator];
        while ((staff = [enum2 nextObject])) {
            staffArray[counter++] =
            (short) nWGrid([self nWYCoord:(int)[staff top]]);
        }
    }
    SetTotalStaves(counter);
}
/*********************************/
- (void)setMargins:(int)pNum
{
    float pHeight = [[[SCORE pageList] objectAtIndex:pNum] pageHeight];
    float pWidth = [[[SCORE pageList] objectAtIndex:pNum] pageWidth];
    float lMargin = [(Page *)[[SCORE pageList] objectAtIndex:pNum] leftMargin];
    float rMargin = [(Page *)[[SCORE pageList] objectAtIndex:pNum] rightMargin];
    SetPageSize(nWGrid(nWXCoord(pHeight)),nWGrid(nWXCoord(pWidth)));
    SetPageMargins(nWGrid(nWXCoord(lMargin)),nWGrid(nWXCoord(rMargin)));
}
/*********************************/
- (void)setKeySig
{
    int kSig = [[controller setupControl] keySignature];
    SetNWKeySig(convertNWKeySig(kSig));
}
/**************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/**************************/
- (int)getNWFont:fontObj
{
    const char	*famName = [[fontObj familyName] UTF8String];
    if (!strcmp("Helvetica", famName)) return NW_HELVETICA;
    if (!strcmp("Times", famName)) return NW_TIMES;
    if (!strcmp("Courier", famName)) return NW_COURIER;
    if (!strcmp("Symbol", famName)) return NW_SYMBOL;
    if (!strcmp("Sonata", famName)) return NW_SONATA;
    if (!strcmp("Composer", famName)) return NW_SONATA;
    return NW_TIMES;
}
/**************************/
- (int)getNWFace:fontObj
{
    const char *fName = [[fontObj fontName] UTF8String];
    char  *ext = strrchr(fName, '-');
    if (!ext) return NW_PLAIN;
    if (!strcmp(ext, "-BoldItalic")) return NW_BOLDITALIC;
    if (!strcmp(ext, "-ObliqueItalic")) return NW_BOLDITALIC;
    if (!strcmp(ext, "-Bold")) return NW_BOLD;
    if (!strcmp(ext, "-Italic")) return NW_ITALIC;
    if (!strcmp(ext, "-Oblique")) return NW_ITALIC;
    return NW_PLAIN;
}
/**************************/
- (NSTextAlignment) getNWJust:textObj
{
    int nAJust = (int)[textObj alignment];
    switch (nAJust) {
        case NSTextAlignmentLeft: return NW_LEFT_JUSTIFY;
        case NSTextAlignmentRight: return NW_RIGHT_JUSTIFY;
        case NSTextAlignmentCenter: return NW_CENTRE_JUSTIFY;
        case NSTextAlignmentJustified: return NW_LEFT_JUSTIFY;
    }
    return NW_LEFT_JUSTIFY;
}
/**************************/
/* 	build a list for each measure and
use editor to sort images in each measure
write out delta time from last image
then send a message so the image builds a qlist line
*/
/**************************/
static int omConvert(int bType)
{
	switch (bType) {
		case 1: return 4096; break;
		case 2: return 2048; break;
		case 4: return 1024; break;
		case 8: return 512; break;
		case 16: return 256; break;
		case 32: return 128; break;
	}
	return 1024;
}
/*
static int omDurFrom(id note)
{
	int omDur = 1024;
	int dots = 0;
	if (isAChord([note routineCode])) note = [note mainNote];
	dots = [note dotted];
	switch ([note routineCode]) {
		case DOUBLEWHOLENOTE: 
		case DOUBLEWHOLEREST: 
			omDur = 8192; break;
		case WHOLENOTE: 
		case WHOLEREST: 
			omDur = 4096; break;
		case HALFNOTE: 
		case HALFREST: 
			omDur = 2048; break;
		case QUARTERNOTE: 
		case QUARTERREST: 
			omDur = 1024; break;
		case EIGHTHNOTE: 
		case EIGHTHREST: 
			omDur = 512; break;
		case SIXTEENNOTE: 
		case SIXTEENREST: 
			omDur = 256; break;
		case THIRTYNOTE: 
		case THIRTYREST: 
			omDur = 128; break;
		case SIXTYNOTE: 
		case SIXTYREST: 
			omDur = 64; break;
		case ONETWENTYNOTE: 
		case ONETWENTYREST: 
			omDur = 32; break;
	}
	if (dots == 1) omDur *= 1.5;
	if (dots == 2) omDur *= 1.75;
		return omDur;
}
*/
- (int) omFromFloatDur:(float)dur
{
	if (dur == 4.0) return 4096;
	else if (dur == 3.0) return 3072;
	else if (dur == 2.0) return 2048;
	else if (dur == 1.5) return 1536;
	else if (dur == 1.0) return 1024;
	else if (dur == 0.75) return 768;
	else if (dur == 0.5) return 512;
	else if (dur == 0.375) return 384;
	else if (dur == 0.25) return 256;
	else if (dur == 0.1875) return 192;
	else if (dur == 0.125) return 128;
	else if (dur == 0.09375) return 96;
	else if (dur == 0.06125) return 64;
	else return 1024;
}
/**************************/
// THIS NEEDS TO BE MORE COMPLEX AND LOOK FOR MORE OPTIONS DIFFERENT SUBDIVISONS????;
- (void)calcTupletFrom:(id )note to:(id) endTuplet :(NSMutableString *)stream
{
	MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:[endTuplet measureNum]];
	float finalPos = [endTuplet beatPos] +  [mInfo beatsFromDuration:[endTuplet noteDuration]];
	float totalDur = [[controller editor] calcDurFrom:[note measureNum] :[note beatPos] to:[endTuplet measureNum] :finalPos inScore:SCORE];
	int omTotalDur = [self omFromFloatDur:totalDur];
	[stream appendFormat:@"<TP> %d %d %d %d\n", [note tuplet], omTotalDur / [note inTimeOf], [note inTimeOf], omTotalDur / [note inTimeOf]];
}
/**************************/
- (void)convertToOM:(NSMutableString *)stream withScore:(ScoreView *)score
{
    register int i;
	int mNum = 0;
    NSEnumerator *enum1, *enum2;
    id note, aVoice;
	Measure *aMeasure;
	NSMutableArray *voiceList = [score voices];
	MeasureInfo *mInfo;
	id endTuplet = nil;
    BOOL openMeasure = NO;
    BOOL emptyMeasure = YES;
    int lastMeasure = -1;
    int mCounter = 0;
	NSMutableArray *omArray = [[NSMutableArray allocWithZone:nil] initWithCapacity:16];
    [stream appendString:@"<POLY>\n<TEMPERAMENT> 8 </TEMPERAMENT>\n"];
	for (i = 0; i < [voiceList count]; i++) {
		if ([score voiceContainsNotes:i]) {
			aVoice = [voiceList objectAtIndex:i];
			enum1 = [aVoice objectEnumerator];
			mNum = 0;
			if ([omArray count]) [omArray removeAllObjects];
            mCounter = 0;
            lastMeasure = [score lastMeasureWithNotesInVoice:aVoice];
             while ((aMeasure = [enum1 nextObject])) {
                
                if (mCounter <= lastMeasure) {
                    enum2 = [[aMeasure noteList] objectEnumerator];
                    mInfo = [[score mInfoList] objectAtIndex:mNum];
                    [omArray addObject:mInfo];
                    mNum++;
                    while ((note = [enum2 nextObject])) {
                        if (isANoteOrRest([note routineCode])) [omArray addObject:note];
                    }
                    mCounter++;
                }
			}
			[stream appendString:@"<VOICE>\n"];
			enum1 = [omArray objectEnumerator];
			mNum = 0;
 			while ((note = [enum1 nextObject])) {
				if ([note isKindOfClass:[MeasureInfo class]]) {
					if (mNum != 0) {
                        if (emptyMeasure) {
                            int inMeasure = mNum - 1;
                            if (inMeasure < 0) inMeasure = 0;
                            if (inMeasure >= (int)[[score mInfoList] count]) inMeasure = (int)[[score mInfoList] count] -1;
                            
                            MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:inMeasure];
                            
                            [stream appendString:@"<R>\n<BR>\n"];
                            [stream appendFormat:@"<D> %d  </D>\n", [mInfo omDurOfMeasure]];
                            [stream appendString:@"</R>\n"];
                        }
                        [stream appendString:@"</MEASURE>\n"];
                    }
					[stream appendString:@"<MEASURE>\n"];
                    openMeasure = YES;
                    emptyMeasure = YES;
					[stream appendFormat:@"<METER> %d %d </METER>\n", [note numBeats], omConvert([note typeBeats])];
					mNum++;
				}
				else {
					if (isANoteOrRest([note routineCode]) && [note drawsTuplet] && [note tupletImage]) {
                        emptyMeasure = NO;
						endTuplet = [[[note tupletImage] noteList] lastObject];
						[self calcTupletFrom:note to:endTuplet :stream];
						if (isANote([note routineCode])) [stream appendString:@"<C>\n"];
						else if (isARest([note routineCode])) [stream appendString:@"<R>\n"];
                        if ([note isBeamed] && ![note isFirstNote]) {}
                        else [stream appendString:@"<BR>\n"];
                        [stream appendFormat:@"<D> %d  </D>\n", [note omDuration]];
						[note buildOM:stream];
						if (isANote([note routineCode])) [stream appendString:@"</C>\n"];
						else if (isARest([note routineCode])) [stream appendString:@"</R>\n"];
						while((note = [enum1 nextObject])) {
							if ([note isKindOfClass:[MeasureInfo class]]) {
                                if (mNum != 0) [stream appendString:@"</MEASURE>\n"];   // KAH added this PS request...
								[stream appendString:@"<MEASURE>\n"];
                                openMeasure = YES;
								[stream appendFormat:@"<METER> %d %d </METER>\n", [note numBeats], omConvert([note typeBeats])];
								mNum++;
							}
							else {
								if (isANote([note routineCode])) [stream appendString:@"<C>\n"];
								else if (isARest([note routineCode])) [stream appendString:@"<R>\n"];
                                if ([note isBeamed] && ![note isFirstNote]) {}
                                else [stream appendString:@"<BR>\n"];
                                [stream appendFormat:@"<D> %d  </D>\n", [note omDuration]];
								[note buildOM:stream];
								if (isANote([note routineCode])) [stream appendString:@"</C>\n"];
								else if (isARest([note routineCode])) [stream appendString:@"</R>\n"];
                                if (note == endTuplet) {
                                    [stream appendString:@"</TP>\n"];
                                    endTuplet = nil;
                                    break;
                                }
							}
						}
					}						
					else {
						if (isANote([note routineCode])) {
                            emptyMeasure = NO;
							[stream appendString:@"<C>\n"];
                            if ([note isBeamed] && ![note isFirstNote]) {}
                            else [stream appendString:@"<BR>\n"];
							[stream appendFormat:@"<D> %d  </D>\n", [note omDuration]];
							[note buildOM:stream];
							[stream appendString:@"</C>\n"];						
						}
						if (isARest([note routineCode])) {
                            emptyMeasure = NO;
							[stream appendString:@"<R>\n<BR>\n"];
							[stream appendFormat:@"<D> %d  </D>\n", [note omDuration]];
							[note buildOM:stream];
							[stream appendString:@"</R>\n"];						
						}
					}
                    
				}
			}
            if (openMeasure) {
                if (emptyMeasure) {
                    int inMeasure = mNum - 1;
                    if (inMeasure < 0) inMeasure = 0;
                    if (inMeasure >= (int)[[score mInfoList] count]) inMeasure = (int)[[score mInfoList] count] -1;
                    
                    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:inMeasure];
                    [stream appendString:@"<R>\n<BR>\n"];
                    [stream appendFormat:@"<D> %d  </D>\n", [mInfo omDurOfMeasure]];
                    [stream appendString:@"</R>\n"];
                 }
                [stream appendString:@"</MEASURE>\n"];
            }
            openMeasure = NO;
            
			[stream appendString:@"</VOICE>\n"];
		}
    }
    [stream appendString:@"</POLY>\n"];	
}
/**************************/
- (void)setQListInclude
{
    register int i;
    id whichTypes = [controller qlistWhatOutlet];
    for (i = 0; i < NUM_QLIST_TYPES; i++) {
        qlistInclude[i] = [[whichTypes cellAtRow:i column:0] intValue];
    }
}
- (void)convertToQList:(NSMutableString *)stream
{
    register int i;
    int qCode;
    float measureStart = 0.0;
    float beatsFromStart = 0.0;
    float deltaTime = 0.0;
    float lastTime = 0.0;
    NSEnumerator *enum1, *enum2;
    NWImage *note;
    id aVoice;
    BOOL firstOne = YES;
    BOOL result = NO;
    NSMutableArray *qlistList = [[NSMutableArray alloc] initWithCapacity:SMALL_LIST];
    [self newQListHeader:stream];
    [self setQListInclude];
    for (i = 0; i < [[[SCORE voices] objectAtIndex:0] count]; i++) {
        measureStart = [[controller editor] calcDurFrom:0 :0.0 to:i :0.0 inScore:SCORE];
        enum1 = [[SCORE voices] objectEnumerator];
        while ((aVoice = [enum1 nextObject])) {
            enum2 = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
            while ((note = [enum2 nextObject])) {
                [qlistList addObject:note];
            }
        }
        if ([qlistList count] > 1) [[controller editor] sortNotes:qlistList];
        enum1 = [qlistList objectEnumerator];
        while ((note = [enum1 nextObject])) {
            if ([note routineCode] < TOTAL_QLIST_CONVERT) {
                qCode = qlistConvert[[note routineCode]];
                if (qCode != QNONE && qlistInclude[qCode]) {
                    beatsFromStart = [[[SCORE mInfoList] objectAtIndex:i]
                                            realBeat:[note beatPos]] + measureStart;
                    deltaTime = beatsFromStart - lastTime;
                    lastTime = beatsFromStart;
                    if (deltaTime > 0.01) {
                        
                        if (firstOne == YES) firstOne = NO;
                        else if (result == YES) [stream appendString:@", "];
                        
                        
                        [stream appendString:@"\"#X\", \"insert\", "];
                        [self writeDeltaTime:deltaTime to:stream];
                        [stream appendString:@", \";\", \";\""];
                        result = YES;
                     }
                    
                    if (firstOne == YES) firstOne = NO;
                    else if (result == YES) [stream appendString:@", "];  //don't include the comma if the last image wasn't written...
                    result = [note buildQList:stream];  // this needs to be altered.....
                }
            }
        }
        [qlistList removeAllObjects];
    }
    if (result == NO) [stream appendString:@"\"X\", \"insert\", 0, \";\", \";\""];
    [self newQlistTrailer:stream];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)pasteQList:imageList to:(NSMutableString *)stream
{
    int qCode;
    NSEnumerator *enum1;
    NWImage *image;
    BOOL writtenFirst = NO;
    float beatsFromStart = 0.0;
    float deltaTime = 0.0;
    float lastTime = 0.0;
    [self setQListInclude];
    if ([controller shouldGenerateExplode]) {
        [self pasteExplode:imageList to:stream];
    }
    else {
         if ([imageList count] > 1) [[controller editor] sortNotes:imageList];
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            qCode = qlistConvert[[image routineCode]];
            if (qCode != QNONE && qlistInclude[qCode]) {
                beatsFromStart = [[controller editor] countDurFrom:0 :0.0
                                                                to:image inScore:SCORE];
                deltaTime = beatsFromStart - lastTime;
                if (deltaTime > 0.01 && writtenFirst) {
                    [self writeDeltaTime:deltaTime to:stream];
                    [stream appendString:@"%s;\n"];
                }
                lastTime = beatsFromStart;
                if ([image buildQList:stream]) {
                    [stream appendString:@"%s;\n"];
                    writtenFirst = YES;
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)pasteExplode:imageList to:(NSMutableString *)stream
{
    int qCode;
    float beatsFromStart = 0.0;
    NSEnumerator *enum1;
    NWImage *image;
    if ([imageList count] > 1) [[controller editor] sortNotes:imageList];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        qCode = qlistConvert[[image routineCode]];
        if (qCode != QNONE && qlistInclude[qCode]) {
            beatsFromStart = [[controller editor] countDurFrom:0 :0.0  to:image inScore:SCORE];
            [self writeDeltaTime:beatsFromStart to:stream];
            [image buildExplode:stream];
            [stream appendString:@"%s\n"];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)writeDeltaTime:(float)dTime to:(NSMutableString *)stream
{
    float sTempo = ([controller useScoreTempo] ? [SCORE scoreTempo] : SECONDS);
    if ([controller includeQListDelta]) {
        if ([[controller qlistTimeOutlet] selectedTag] == QTIME_MSEC) {
            [stream appendFormat:@"%d ", (int)(dTime * MSEC * (SECONDS / sTempo))];
        }
        else {
            [stream appendFormat:@"%f ", (dTime * (SECONDS / sTempo))];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)convertToExplode:(NSMutableString *)stream
{
    register int i;
    int qCode;
    float measureStart = 0.0;
    float beatsFromStart = 0.0;
    float deltaTime = 0.0;
    float lastTime = 0.0;
    NSMutableArray *aVoice;
    NSEnumerator *enum1, *enum2;
    NWImage *image;
    NSMutableArray *explodeList = [[NSMutableArray alloc] initWithCapacity:SMALL_LIST];
    [self explodeHeader:stream];
    [self setQListInclude];
    for (i = 0; i < [[[SCORE voices] objectAtIndex:0] count]; i++) {
        measureStart = [[controller editor] calcDurFrom:0 :0.0 to:i :0.0 inScore:SCORE];
        enum1 = [[SCORE voices] objectEnumerator];
        while ((aVoice = [enum1 nextObject])) {
            enum2 = [[[aVoice objectAtIndex:i] noteList] objectEnumerator];
            while ((image = [enum2 nextObject])) {
                [explodeList addObject:image];
            }
        }
        if ([explodeList count] > 1) [[controller editor] sortNotes:explodeList];
        enum1 = [explodeList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            qCode = qlistConvert[[image routineCode]];
            if (qCode != QNONE && qlistInclude[qCode]) {
                beatsFromStart = [[[SCORE mInfoList] objectAtIndex:i]
                                        realBeat:[image beatPos]] + measureStart;
                deltaTime = beatsFromStart - lastTime;
                lastTime = beatsFromStart;
                if (deltaTime < 0.0) deltaTime = 0.0;
                [stream appendString:@"#X "];
                [self writeDeltaTime:deltaTime to:stream];
                [image buildExplode:stream];
                [stream appendString:@";\n"];
            }
        }
        [explodeList removeAllObjects];
    }
    [self explodeTrailer:stream];
//    [explodeList release];
}
/*---------------------------------------*/
/*---------------------------------------*/


- (void)newQListHeader:(NSMutableString *)stream
{
    [stream appendFormat: @"%s", "{\n\t\t\"patcher\" :     {\n" ];
    [stream appendFormat: @"%s", "\t\t\t\"fileversion\" : 1,\n" ];
    [stream appendFormat: @"%s", "\t\t\t\"appversion\" :\t\t\t{\n"];
    [stream appendFormat: @"%s", "\t\t\t\t\"major\" : 5,\n"];
    [stream appendFormat: @"%s", "\t\t\t\t\"minor\" : 1,\n"];
    [stream appendFormat: @"%s", "\t\t\t\t\"revision\" : 9\n"];
    [stream appendFormat: @"%s", "\t\t\t}\n"];
    [stream appendFormat: @"%s", ",\n"];
    [stream appendFormat: @"%s","\t\t\t\"rect\" : [ 298.0, 231.0, 310.0, 213.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\"bglocked\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\"defrect\" : [ 298.0, 231.0, 310.0, 213.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\"openrect\" : [ 0.0, 0.0, 0.0, 0.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\"openinpresentation\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\"default_fontsize\" : 12.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\"default_fontface\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\"default_fontname\" : \"Arial\",\n"];
    [stream appendFormat: @"%s","\t\t\t\"gridonopen\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\"gridsize\" : [ 15.0, 15.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\"gridsnaponopen\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\"toolbarvisible\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\"boxanimatetime\" : 200,\n"];
    [stream appendFormat: @"%s","\t\t\t\"imprint\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\"enablehscroll\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\"enablevscroll\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\"devicewidth\" : 0.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\"boxes\" : [             {\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :                 {\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"comment\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"text\" : \"increment\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 112.0, 24.0, 72.0, 20.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-17\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontsize\" : 12.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontname\" : \"Arial\"\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"message\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"text\" : \"next\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 123.0, 70.0, 39.0, 18.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-18\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 2,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontsize\" : 12.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"outlettype\" : [ \"\" ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontname\" : \"Arial\"\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"button\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 123.0, 42.0, 20.0, 20.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-19\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"outlettype\" : [ \"bang\" ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"comment\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"text\" : \"stop\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 69.0, 24.0, 47.0, 20.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-5\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontsize\" : 12.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontname\" : \"Arial\"\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"message\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"text\" : \"stop\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 70.0, 71.0, 39.0, 18.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-7\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 2,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontsize\" : 12.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"outlettype\" : [ \"\" ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontname\" : \"Arial\"\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"button\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 70.0, 43.0, 20.0, 20.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-8\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"outlettype\" : [ \"bang\" ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"newobj\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"text\" : \"print\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 198.0, 118.0, 44.0, 20.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-11\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontsize\" : 12.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontname\" : \"Arial\"\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"newobj\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"text\" : \"r note\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 198.0, 93.0, 43.0, 20.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-12\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontsize\" : 12.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"outlettype\" : [ \"\" ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontname\" : \"Arial\"\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"button\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 32.0, 41.0, 21.0, 21.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-13\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"outlettype\" : [ \"bang\" ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"newobj\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"text\" : \"qlist\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 32.0, 118.0, 93.0, 20.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-15\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 3,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontsize\" : 12.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"outlettype\" : [ \"\", \"bang\", \"bang\" ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontname\" : \"Arial\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"save\" : [ \"#N\", \"qlist\", \";\", "];
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)newQlistTrailer:(NSMutableString *)stream
{
    [stream appendFormat: @"%s"," ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"box\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"maxclass\" : \"comment\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"text\" : \"start\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"patching_rect\" : [ 30.0, 24.0, 39.0, 20.0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"id\" : \"obj-16\",\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numinlets\" : 1,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"numoutlets\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontsize\" : 12.0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"fontname\" : \"Arial\"\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s","],\n"];
    [stream appendFormat: @"%s","\t\t\"lines\" : [\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"patchline\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"source\" : [ \"obj-18\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"destination\" : [ \"obj-15\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"hidden\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"midpoints\" : [ 132.5, 110.0, 41.5, 110.0 ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"patchline\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"source\" : [ \"obj-19\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"destination\" : [ \"obj-18\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"hidden\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"midpoints\" : [  ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"patchline\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"source\" : [ \"obj-7\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"destination\" : [ \"obj-15\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"hidden\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"midpoints\" : [ 79.5, 107.0, 41.5, 107.0 ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"patchline\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"source\" : [ \"obj-13\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"destination\" : [ \"obj-15\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"hidden\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"midpoints\" : [  ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"patchline\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"source\" : [ \"obj-12\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"destination\" : [ \"obj-11\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"hidden\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"midpoints\" : [  ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s",",\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\"patchline\" :\t\t\t\t{\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"source\" : [ \"obj-8\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"destination\" : [ \"obj-7\", 0 ],\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"hidden\" : 0,\n"];
    [stream appendFormat: @"%s","\t\t\t\t\t\"midpoints\" : [  ]\n"];
    [stream appendFormat: @"%s","\t\t\t\t}\n"];
    [stream appendFormat: @"%s","\t\t\t}\n"];
    [stream appendFormat: @"%s","]\n"];
    [stream appendFormat: @"%s","\t}\n}\n"];
}
/**************************/
- (void)qlistHeader:(NSMutableString *)stream
{
    [stream appendString:@"max v2;\n#N vpatcher 132 278 496 503;\n#P window setfont \"Sans Serif\" 9.;\n"];
    [stream appendString:@"#P window linecount 1;\n#N vpatcher 10 59 610 459;\n#P window setfont \"Sans Serif\" 9.;\n#P window linecount 1;\n#P message 241 110 29 196617 60.;\n"];
    [stream appendString:@"#P flonum 260 169 35 9 0 0 0 3 0 0 0 221 221 221 222 222 222 0 0 0;\n#P newex 279 79 30 196617 t b f;\n#P newex 91 169 33 196617 * 1.;\n#P newex 241 131 38 196617 / 60.;\n"];
    [stream appendString:@"#P newex 279 52 67 196617 r _setTempo;\n#P newex 148 110 28 196617 t b b;\n#P newex 167 157 74 196617 s _pauseEvent;\n#P message 167 134 14 196617 1;\n#P outlet 116 244 15 0;\n"];
    [stream appendString:@"#P newex 4 104 28 196617 t b b;\n#P message 22 126 39 196617 rewind;\n#P message 4 167 27 196617 stop;\n#P outlet 58 245 15 0;\n#P message 58 219 28 196617 next;\n"];
    [stream appendString:@"%s"];
    [stream appendString:@"#P newex 58 49 35 196617 sel -1;\n#P newex 83 83 75 196617 split 1 100000;\n#P inlet 58 22 15 0;\n#P newex 58 191 32 196617 delay;\n#P newex 58 143 32 196617 t b i;\n"];
    [stream appendString:@"#P fasten 4 0 1 0 88 115 63 115;\n#P fasten 8 0 2 0 9 187 63 187;\n#P connect 1 0 2 0;\n#P connect 2 0 6 0;\n#P connect 6 0 7 0;\n#P fasten 9 0 7 0 27 238 63 238;\n"];
    [stream appendString:@"#P fasten 17 0 2 1 96 189 85 189;\n#P connect 5 1 4 0;\n#P fasten 1 1 17 0 85 166 96 166;\n#P fasten 16 0 17 1 246 185 135 185 135 152 119 152;\n#P fasten 8 0 11 0 9 213 121 213;\n"];
    [stream appendString:@"#P connect 4 1 14 0;\n#P connect 14 1 12 0;\n#P connect 12 0 13 0;\n#P fasten 18 0 20 0 284 102 246 102;\n#P connect 20 0 16 0;\n#P connect 16 0 19 0;\n"];
    [stream appendString:@"#P fasten 18 1 16 1 304 115 274 115;\n#P connect 15 0 18 0;\n#P pop;\n#P newobj 32 149 69 196617 p qController;\n"];
    [stream appendString:@"#P comment 191 25 47 196617 continue;\n#P message 190 71 28 196617 next;\n#P button 190 42 20 0;\n#P comment 146 25 39 196617 pause;\n#P comment 98 25 39 196617 reset;\n"];
    [stream appendString:@"#P message 147 71 14 196617 0;\n#P button 147 42 20 0;\n#P message 100 67 39 196617 rewind;\n#P button 100 42 20 0;\n#P newex 212 134 35 196617 print;\n"];
    [stream appendString:@"@#P newex 212 109 35 196617 r note;\n#P button 56 42 21 0;\n#P message 56 84 65 196617 rewind \\, next;\n#N qlist;\n"];
}
/**************************/
- (void)qlistTrailer:(NSMutableString *)stream
{
    [stream appendString:@"#P newobj 32 118 131 196617 qlist;\n#P comment 54 25 31 196617 start;\n#P fasten 15 0 1 0 37 176 23 176 23 112 37 112;\n#P fasten 2 0 1 0 61 105 37 105;\n#P fasten 7 0 1 0 105 105 37 105;\n#P fasten 13 0 1 0 195 105 37 105;\n#P fasten 9 0 15 0 152 141 37 141;\n#P connect 1 0 15 0;\n#P connect 3 0 2 0;\n#P connect 6 0 7 0;\n#P connect 8 0 9 0;\n#P connect 12 0 13 0;\n#P connect 4 0 5 0;\n#P pop;\n"];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)explodeHeader:(NSMutableString *)stream
{
    [stream appendString:@"max v2;\n#N vpatcher 10 60 410 360;\n#N detonate ;\n#X setparam 0 Time 1 0 999999 0 1000 200 0;\n#X setparam 1 Pitch 2 0 127 60 12 4 0;\n#X setparam 2 Vel 3 0 127 4 12 4 0;\n#X setparam 3 Dur 4 1 99999 200 800 200 0;\n#X setparam 4 Chan 0 1 16 1 8 1 0;\n#X setparam 5 Track 0 1 32 1 8 1 0;\n#X setparam 6 X1 0 0 999 0 80 20 0;\n#X setparam 7 X2 0 0 999 0 80 20 0;\n#X restore;\n"];
}
/**************************/

- (void)explodeTrailer:(NSMutableString *)stream
{
    [stream appendString:@"#X stop;\n#P newobj 158 109 178 196617 detonate;\n#P pop;\n"];
}
/**************************/
/**************************/
/********  GUIDO  *********/
/**************************/
/**************************/

static void guidoHeader(NSMutableString *stream)
{
    [stream appendString:@"%%BEGIN COMPOSITION\n{\n"];
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoTrailer(NSMutableString *stream)
{
    [stream appendString:@"}\n%%END COMPOSITION\n"];
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoHeader2(NSMutableString *stream)
{
    [stream appendString:@"%%BEGIN GUIDO COPY FRAGMENT\n{\n"];
    
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoTrailer2(NSMutableString *stream)
{
    [stream appendString:@"}\n%%END GUIDO COPY FRAGMENT\n"];
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoStartPage(NSMutableString *stream, int vNum, int pNum)
{
    float w,h,lm,tm,rm,bm;
    if ([CONTROLLER includeGuidoPageLayout] && vNum == 0) {
        [STATIC_SCORE getPageDimensions:&w:&h:&lm:&tm:&rm:&bm onPage:pNum];
        [stream appendString:@"\\newPage\n"];
        [stream appendFormat:@"\\pageFormat<w=\"%.2fpt\",h=\"%.2fpt\",lm=\"%.2fpt\",tm=\"%.2fpt\",rm=\"%.2fpt\",bm=\"%.2fpt\">\n", w ,h ,lm ,tm, rm, bm];
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

static void guidoStartSystem(NSMutableString *stream, int vNum)
{
    int ss = 1;
    int es = 1;
    int type = NOBRACE;
    float inset = 0.0;
    float dist = 0.0;
    int gLevel = [CONTROLLER guidoLevel];
    int sNum = vNum / [STATIC_SCORE voicesPerStaff];
    gSystemCount++;
    dist = [STATIC_SCORE distanceToNextSystem:gSystemCount];
    if (dist < 0.0) dist = 0.0;
    if ([STATIC_SCORE startsNewPage:gSystemCount]) {
        pNum++;
        guidoStartPage(stream, vNum, pNum);
    }
    if (gLevel >= GUIDO_ADVANCED) {
        if (vNum == 0) {
            [stream appendFormat:@"\\newSystem<dy=%.2fpt>\n", dist];
        }
    }
    if ([CONTROLLER includeGuidoSystemLayout]) {
        if (vNum == 0) {
            [STATIC_SCORE getStartEndStaves:gSystemCount:&ss:&es];
            [STATIC_SCORE getSystemInset:gSystemCount:&inset];
            [stream appendFormat:@"\\systemFormat<staves=\"%d-%d\",dx=%.2fpt>\n", ss, es, inset];
            type = [STATIC_SCORE getBraceInSystem:gSystemCount:&ss :&es :sNum];
            if (ss == es) [stream appendFormat:@"\\barFormat<style=\"staff\">\n"];
            else [stream appendFormat:@"\\barFormat<style=\"system\">\n"];
            [stream appendFormat:@"\\accol<id=%d,range=\"%d-%d\",", sNum,ss+1,es+1];
            switch(type) {
                case NOBRACE: [stream appendString:@"style=\"none\">\n"]; break;
                case CBRACE: [stream appendString:@"style=\"curlyBrace\">\n"]; break;
                case BRACE: [stream appendString:@"style=\"straightBrace\">\n"]; break;
                case THINBRACE: [stream appendString:@"style=\"thinBrace\">\n"]; break;
                default: [stream appendString:@"style=\"none\">\n"]; break;
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoSimpleStartVoice(NSMutableString *stream, int vNum)
{
    if (gVoiceFlag) {
        [stream appendFormat:@",\n%%Starting Voice %d\n[\n", vNum+1 ];
    }
    else {
        [stream appendFormat:@"\n%%Starting Voice %d\n[\n", vNum+1];
        gVoiceFlag = YES;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoSimpleEndVoice(NSMutableString *stream, int vNum)
{
    [stream appendString:@"]\n"];
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoStartVoice(NSMutableString *stream, int vNum)
{
    if (gVoiceFlag) {
        [stream appendFormat:@",\n%%Starting Voice %d\n[\n", vNum+1];
    }
    else {
        [stream appendFormat:@"\n%%Starting Voice %d\n[\n", vNum+1];
        if ([CONTROLLER guidoLevel] >= GUIDO_BASIC) {
            [stream appendFormat:@"\\tempo<\"1/4=%d\">\n",(int)[STATIC_SCORE scoreTempo]];
        }
        gVoiceFlag = YES;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoEndVoice(NSMutableString *stream, int vNum)
{
    [stream appendFormat:@"]\n"];
}
/*---------------------------------------*/
/*---------------------------------------*/

void buildFillerRest(NSMutableString *stream, float dur)
{
    int num = (int)(dur * 250.0);
    int denom = 1000;
    reduceGuidoDur(&num, &denom);
    [stream appendFormat:@"empty*%d/%d\n", num, denom];
}
/*---------------------------------------*/
/*---------------------------------------*/

void buildGraphicFillerRest(NSMutableString *stream, float dur)
{
    int num = (int)(dur * 256.0);
    int denom = 1024;
    reduceGuidoDur(&num, &denom);
    [stream appendFormat:@"empty*%d/%d\n", num, denom];
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoSpacerPos(NSMutableString *stream, float pos)
{
    if ([CONTROLLER isGuidoSpacingOn] && (pos - spaceCounter) != 0.0) {
        if ([CONTROLLER guidoLevel] >= GUIDO_ADVANCED) {
            [stream appendFormat:@"\\space<%.2fpt>\n", pos - spaceCounter];
        }
        spaceCounter = pos;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoStaff(NSMutableString *stream, int vNum)
{

    NWStaff *theStaff;
    NWClef *clef;
    int gLevel = [CONTROLLER guidoLevel];
    float dist = 0.0;  /// GET THE DISTANCE BETWEEN STAVES
    float pSize = 24.0;
    int sNum = vNum / [STATIC_SCORE voicesPerStaff];
    int whichV = vNum % [STATIC_SCORE voicesPerStaff];
    dist = [STATIC_SCORE distanceBetweenStaves:gSystemCount :sNum];
    if (gLevel >= GUIDO_ADVANCED) {
         [stream appendFormat:@"\\staff<id=%d,dy=%.2fpt>\n", sNum+1, dist];
    }
    else if (gLevel == GUIDO_BASIC) {
         [stream appendFormat:@"\\staff<id=%d>\n", sNum+1];
    }
    theStaff = [STATIC_SCORE getStaffInSystem:gSystemCount :sNum];
    pSize = [theStaff pointSize] / 8.0;
    if ([CONTROLLER includeGuidoStaffLayout]) {
        [stream appendFormat:@"\\staffFormat<style=\"standard\",size=%.2fpt>\n",pSize];
    }
    if (gLevel >= GUIDO_BASIC) {
        [theStaff buildGuido:stream];
        [stream appendFormat:@"\\beamsAuto\n"];
        switch(whichV) {
            case 0: [stream appendString:@"\\stemsAuto\n"]; break;
            case 1: [stream appendString:@"\\stemsUp\n"]; break;
            case 2: [stream appendString:@"\\stemsDown\n"]; break;
            default: [stream appendString:@"\\stemsAuto\n"]; break;
        }
    }
    if (gLevel >= GUIDO_BASIC) {
        clef = [[STATIC_SCORE firstSystem] getClefObjAt:vNum / [STATIC_SCORE voicesPerStaff]];
        guidoSpacerPos(stream, [clef x1]);
        [clef buildGuido:stream];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

static void guidoGraphicStaff(NSMutableString *stream, int sNum)
{
    NWStaff *theStaff;
    NWClef *clef;
    int gLevel = [CONTROLLER guidoLevel];
    float pSize = 24.0;
    float dist = [STATIC_SCORE distanceBetweenStaves:gSystemCount :sNum];
    if (gLevel >= GUIDO_ADVANCED) {
        [stream appendFormat:@"\\staff<id=%d,dy=%.2fpt>\n", sNum+1, dist];
    }
    else if (gLevel == GUIDO_BASIC) {
        [stream appendFormat:@"\\staff<id=%d>\n", sNum+1];
    }
    theStaff = [STATIC_SCORE getStaffInSystem:gSystemCount :sNum];
    pSize = [theStaff pointSize] / 8.0;
    if (gLevel >= GUIDO_ADVANCED) {
         [stream appendFormat:@"\\staffFormat<style=\"standard\",size=%.2fpt>\n",pSize];
    }
    if (gLevel >= GUIDO_BASIC) {
        [theStaff buildGuido:stream];
        clef = [[STATIC_SCORE firstSystem] getClefObjAt:sNum];
        guidoSpacerPos(stream, [clef x1]);
        [clef buildGuido:stream];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

static BOOL isValidGraphic(int rCode)
{
    if (rCode == MOVETIMESIG || rCode == DIMTEXT) return YES;
    if (rCode == SLUR) return YES;
    if (rCode == CRESC) return YES;
    if (rCode == FERMATAABOVE) return YES;
    if (rCode == FERMATABELOW) return YES;
    if (rCode == TURN) return YES;
    if (rCode == MORDENT) return YES;
    if (rCode == RMORDENT) return YES;
    if (rCode == MORDENT) return YES;
    if (rCode == CODA) return YES;
    if (rCode == UPBOW) return YES;
    else if (rCode == DOWNBOW) return YES;
    else if (rCode == REPEATSIGN) return YES;
    else if (rCode == PED) return YES;
    else if (rCode == PEDOFF) return YES;
    else if (isADynamic(rCode)) return YES;
    else if (rCode == LYRICS) return YES;
    return NO;
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (int)checkKeyChange:(NSMutableString *)stream :(int)mNum :(int)vNum :(int)oldKey :(BOOL)force
{
    int sNum = vNum / [SCORE voicesPerStaff];
    int type;
    float xPos;
    MeasureInfo *mInfo;
    NSMutableArray *mInfoList = [SCORE mInfoList];
    if (mNum >= [mInfoList count]) return oldKey;
    mInfo = [mInfoList objectAtIndex:mNum];
    if ([mInfo displayKeySig]) {
        xPos = [[mInfo keySigObj] startPos];
        guidoSpacerPos(stream, xPos);
        type = [mInfo keySigOn:sNum];
        if (!force && type == oldKey) return oldKey;
        else {
            if ([CONTROLLER guidoLevel] >= GUIDO_BASIC) {
                if (type > 0) [stream appendFormat:@"\\key<+%d>\n", type];
                else [stream appendFormat:@"\\key<%d>\n", type];
            }
            return type;
        }
    }
    return oldKey;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)pasteGuido:(NSMutableArray *)imageList to:(NSMutableString *)gStream
{
    [self convertToGuidoUsing:imageList into:gStream];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)convertToGuidoUsing:(NSMutableArray *)imageList into:(NSMutableString *)gStream
{
    NSInteger maxVoice;
    int i;
//    NSMutableArray *aVoice;
    float durFromStart = 0.0;
    float endDur = 0.0;
    float prevEndDur = 0.0;
    float saveStartDur = 0.0;
    NWImage *image;
    id firstImage = nil;
    NSMutableArray *salList = [[NSMutableArray alloc] initWithCapacity:16];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:16];
    NSEnumerator *enum2, *enum3;
    [EDITOR recreateChordsGuido:imageList :newList]; // CHECK IN NS version.....
    if ([newList count]) {
        maxVoice = [[SCORE voices] count];
        eventCounter = 0;
        gVoiceFlag = NO;
        guidoHeader2(gStream);
        firstImage = [EDITOR findFirstNote:newList];
        if (firstImage) saveStartDur = [EDITOR calcDurFrom:0 :0.0 to:[firstImage measureNum]
            :[firstImage beatPos] inScore:SCORE];
        for (i = 0; i < maxVoice; i++) {
            spaceCounter = [firstImage x1];
            durFromStart = saveStartDur;
            endDur = durFromStart;
            prevEndDur = durFromStart;
            [salList removeAllObjects];
            gCurrentKey = NO_KEY;
            enum2 = [newList objectEnumerator];
            while ((image = [enum2 nextObject])) {
                if ([image voiceNum] == i) {
                     if (isAnyNoteOrRest([image routineCode])) {
                            [salList addObject:image];
                    }
                }
            }
            if ([salList count] > 0) {
                guidoSimpleStartVoice(gStream, i);
                [self reorderList:salList];
                enum3 = [salList objectEnumerator];
                while ((image = [enum3 nextObject])) {
                    if (isAnyNoteOrRest([image routineCode])) {
                        endDur = durFromStart + [(NWNote *)image noteDuration];
                    }
                    else endDur = durFromStart;
                    if (durFromStart > prevEndDur) {
                        buildFillerRest(gStream, durFromStart - prevEndDur);
                    }
                    prevEndDur = endDur;
                    [self guidoSpacer:gStream :image];
                    [image buildGuido:gStream];
                }
                guidoSimpleEndVoice(gStream, i);
                [salList removeAllObjects];
            }
        }
        guidoTrailer2(gStream);
    }
    [newList removeAllObjects];
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)convertToGuido:(NSMutableString *)gStream
{
    register int i;
    NSMutableArray *aVoice;
    float durFromStart = 0.0;
    float endDur = 0.0;
    float prevEndDur = 0.0;
    NWImage *image;
    id measure;
    BOOL includeGraphics = [CONTROLLER shouldIncludeGraphics];
    int gLevel = [CONTROLLER guidoLevel];
    NWSystemBarline *sysBL;
    NSMutableArray *salList = [[NSMutableArray alloc] initWithCapacity:16];
    NSMutableArray *graphList = [[NSMutableArray alloc] initWithCapacity:8];
    NSMutableArray *voiceList = [SCORE voices];
    NSEnumerator *enum1, *enum2, *enum3;
    eventCounter = 0;
    gVoiceFlag = NO;
    guidoHeader(gStream);
    for (i = 0; i < [voiceList count]; i++) {
        [salList removeAllObjects];
        gCurrentKey = NO_KEY;
//        gCurrentTS = 0;            // for TS
        if ([SCORE voiceContainsNotes:i]) {
            aVoice = [voiceList objectAtIndex:i];
            //        THIS NOW HAS A VOICE LIST of images with i being the voiceNum
            pNum = -1;
            gSystemCount = -1;
            spaceCounter = [SCORE startOfSystem:gSystemCount+1];
            guidoStartVoice(gStream, i);
            guidoStartSystem(gStream, i);
            guidoStaff(gStream, i);
            gCurrentKey = [self checkKeyChange:gStream :0 :i :gCurrentKey :YES];
//            gCurrentTS = [self checkTSChange:gStream :0 :i :gCurrentTS :YES];
            
            enum1 = [aVoice objectEnumerator];
            while ((measure = [enum1 nextObject])){
                enum2 = [[measure noteList] objectEnumerator];
                while ((image = [enum2 nextObject])) {
                     if (isAnyNoteOrRest([image routineCode])) {
                        if (!isAnyNote([image routineCode]))
                            [salList addObject:image];
                        else [salList addObject:image];
                    }
//                    else if ([image routineCode] == LYRICS) [salList addObject:image];
                    else if ([image routineCode] == TIMESIG && gLevel >= GUIDO_BASIC) {
                        [salList addObject:image];
                        //    [graphList addObject:image];
                        //    eventTypeArray[eventCounter++] = ALL_EVENT;
                    }
                    else if (isValidGraphic([image routineCode]) && includeGraphics) {
                        if ([image routineCode] == CRESC ||
                            [image routineCode] == SLUR) {
                            [graphList addObject:image];
                            eventTypeArray[eventCounter++] = START_EVENT;
                            [graphList addObject:image];
                            eventTypeArray[eventCounter++] = END_EVENT;
                        }
                        else {
                            [graphList addObject:image];
                            eventTypeArray[eventCounter++] = ALL_EVENT;
                        }
                    }
                }
                [self reorderList:salList];
                if (gLevel >= GUIDO_BASIC) {
                    sysBL = [[SCORE spineFromMeasure:[measure measureNum]] barline];
                    [sysBL setMeasureNum:[measure measureNum]];
                    [salList addObject:sysBL];
             //     [graphList addObject:sysBL];    // add to both
             //     eventTypeArray[eventCounter++] = ALL_EVENT; REMOVED TEMPORARILY...
                }
            }
            prevEndDur = 0.0;
            durFromStart = 0.0;
            enum3 = [salList objectEnumerator];
            while ((image = [enum3 nextObject])) {
                if ([image routineCode] != TIMESIG) {
                    durFromStart = [EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:SCORE];
                }
                if (isAnyNoteOrRest([image routineCode])) {
                    endDur = durFromStart + [(NWNote *)image noteDuration];
                }
                else endDur = durFromStart;
                if (durFromStart > prevEndDur) {
                    buildFillerRest(gStream, durFromStart - prevEndDur);
                }
                prevEndDur = endDur;
                if ([image routineCode] == SYSTEMBARLINE) {
                    [self guidoSpacer:gStream :image];
                    [(NWSystemBarline *)image buildGuidoInVoice:gStream :i];
                    if (([SCORE isLastMeasureInSystem:[image measureNum]]) &&
                        ([image measureNum] < [SCORE lastMeasure] - 1)) {
                        [self guidoSpacer:gStream :image];
                        spaceCounter = [SCORE startOfSystem:gSystemCount+1];
                        guidoStartSystem(gStream, i);
                        guidoStaff(gStream, i);
                        gCurrentKey = [self checkKeyChange:gStream :[image measureNum]+1 :i :gCurrentKey :YES];
                    }
                    else gCurrentKey = [self checkKeyChange:gStream:[image measureNum]+1 :i :gCurrentKey :NO];
                }
                else {
                    [self guidoSpacer:gStream :image];
                    [image buildGuido:gStream];
                }
            }
            guidoEndVoice(gStream, i);
        }
        if (i % [SCORE voicesPerStaff] == [SCORE voicesPerStaff] - 1) {
            [self writeGraphicVoice:gStream:graphList:i / [SCORE voicesPerStaff]];
        }
    }
    [salList removeAllObjects];
    [graphList removeAllObjects];
    guidoTrailer(gStream);
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)reorderList:(NSMutableArray *)theList
{
    register int i;
    id firstImage, secondImage;
    if ([theList count] > 1) {
        for (i = 0; i < [theList count] - 1; i++) {
            firstImage = [theList objectAtIndex:i];
            secondImage = [theList objectAtIndex:i+1];
            if ([(NWImage *)firstImage routineCode] != SYSTEMBARLINE && [(NWImage *)secondImage routineCode] != SYSTEMBARLINE) {
                if ([firstImage beatPos] == [secondImage beatPos]) {
                    if ([firstImage x1] > [secondImage x1]) {
                        [theList removeObjectAtIndex:i+1];
                        [theList insertObject:secondImage atIndex:i];
                    }
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)guidoSpacer:(NSMutableString *)stream :(id)image
{
    float xPos;
    if ([controller isGuidoSpacingOn]) {
        xPos = [image x1];
        if ((xPos - spaceCounter) != 0.0) {
            [stream appendFormat:@"\\space<%.2fpt>\n", xPos - spaceCounter];
             spaceCounter = xPos;
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)writeGraphicVoice:(NSMutableString *)gStream :(NSMutableArray *)gList :(int)sNum
{
    register int i;
    float bPos;
    float durFromStart = 0.0;
    float prevEndDur = 0.0;
    NWImage *image;
    int eType;
    int vNum = sNum * [SCORE voicesPerStaff];
    if ([gList count] && [CONTROLLER shouldIncludeGraphics]) {
        gCurrentKey = NO_KEY;
        [self newSorter:gList];
        [self checkOverlaps:gList];
        if (gVoiceFlag)
            [gStream appendFormat:@",\n%%Starting Graphic Voice for Staff %d\n[\n", sNum+1];
        else
            [gStream appendFormat:@"\n%%Starting Graphic Voice for Staff %d\n[\n", sNum+1];
        gVoiceFlag = YES;
        gSystemCount = -1;
        spaceCounter = [SCORE startOfSystem:gSystemCount+1];
        guidoStartSystem(gStream, vNum);
        guidoGraphicStaff(gStream, sNum);
        gCurrentKey = [self checkKeyChange:gStream :0 :vNum :gCurrentKey :YES];
        for (i = 0; i < [gList count]; i++) {
            image = [gList objectAtIndex:i];
            bPos = [image beatPos];
            if ([image measureNum] > 0 && bPos < 0.0) {
                bPos = 0.0;
            }
            eType = eventTypeArray[i];
            if (eType == END_EVENT || eType == END_EVENT_1 ||
                eType == END_EVENT_2 || eType == END_EVENT_3) {
                if ([image routineCode] == SLUR)
                    durFromStart = [EDITOR calcDurFrom:0 :0.0 to:[(NWSlur *)image measureNum3] :[(NWSlur *)image beatPos3] inScore:SCORE];
                else durFromStart = [EDITOR calcDurFrom:0 :0.0 to:[(NWGraphics *)image measureNum2] :[(NWGraphics *)image beatPos2] inScore:SCORE];
            }
            else durFromStart = [EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :bPos inScore:SCORE];
            durFromStart = khRound64(durFromStart);
            if (durFromStart < prevEndDur) durFromStart = prevEndDur;
            if (durFromStart > prevEndDur)
                buildGraphicFillerRest(gStream, durFromStart - prevEndDur);
            prevEndDur = durFromStart;
            if (eType == START_EVENT ) {
                guidoSpacerPos(gStream, [image x1]);
                [(NWGraphics *)image buildGuidoStart:gStream :0];
            }
            else if (eType == START_EVENT_1 ) {
                guidoSpacerPos(gStream, [image x1]);
                [(NWGraphics *)image buildGuidoStart:gStream :1];
            }
            else if (eType == START_EVENT_2 ) {
                guidoSpacerPos(gStream, [image x1]);
                [(NWGraphics *)image buildGuidoStart:gStream :2];
            }
            else if (eType == START_EVENT_3 ) {
                guidoSpacerPos(gStream, [image x1]);
                [(NWGraphics *)image buildGuidoStart:gStream :3];
            }
            else if (eType == END_EVENT ) {
                if (isASlur([image routineCode])) guidoSpacerPos(gStream, [image x3]);
                else  guidoSpacerPos(gStream, [image x2]);
                [(NWGraphics *)image buildGuidoEnd:gStream :0];
            }
            else if (eType == END_EVENT_1 ) {
                if (isASlur([image routineCode])) guidoSpacerPos(gStream, [image x3]);
                else  guidoSpacerPos(gStream, [image x2]);
                [(NWGraphics *)image buildGuidoEnd:gStream :1];
            }
            else if (eType == END_EVENT_2 ) {
                if (isASlur([image routineCode])) guidoSpacerPos(gStream, [image x3]);
                else  guidoSpacerPos(gStream, [image x2]);
                [(NWGraphics *)image buildGuidoEnd:gStream :2];
            }
            else if (eType == END_EVENT_3 ) {
                if (isASlur([image routineCode])) guidoSpacerPos(gStream, [image x3]);
                else  guidoSpacerPos(gStream, [image x2]);
                [(NWGraphics *)image buildGuidoEnd:gStream :3];
            }
            else if ([image routineCode] == SYSTEMBARLINE) {
                [self guidoSpacer:gStream :image];
                [(NWSystemBarline *)image buildGuidoInVoice:gStream :vNum]; // CHANGED FROM i to VNUM
                if ([SCORE isLastMeasureInSystem:[image measureNum]] &&
                    ([image measureNum] < [SCORE lastMeasure]-1)) {
                    [self guidoSpacer:gStream :image];
                    spaceCounter = [SCORE startOfSystem:gSystemCount+1];
                    guidoStartSystem(gStream, sNum * [SCORE voicesPerStaff]);
                    guidoStaff(gStream,sNum * [SCORE voicesPerStaff]);
                    gCurrentKey = [self checkKeyChange:gStream :[image measureNum]+1 :vNum :gCurrentKey :YES];
                }
                else gCurrentKey = [self checkKeyChange:gStream :[image measureNum]+1 :vNum :gCurrentKey :NO];
            }
            else {
                [self guidoSpacer:gStream :image];
                [image buildGuido:gStream];
            }
        }
        [gList removeAllObjects];
        eventCounter = 0;
        [gStream appendString:@"]\n"];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)checkOverlaps:(NSMutableArray *)gList
{
    register int i;
    int eType, tag0Counter,tag1Counter, tag2Counter;
    id tag0 = NULL;
    id tag1 = NULL;
    id tag2 = NULL;
    NWImage *saveNote;
    int maxCount = (eventCounter > [gList count] ? (int)[gList count] : eventCounter);
    tag0Counter = tag1Counter = tag2Counter = 0;
    if (maxCount > 1) {
        for (i = 0; i < maxCount; i++) {
            saveNote = [gList objectAtIndex:i];
            if ([saveNote routineCode] == SLUR) {
                eType = eventTypeArray[i];
                if (eType == START_EVENT) {
                    if (!tag0) { tag0 = saveNote; tag0Counter = i; }
                    else if (!tag1) { tag1 = saveNote; tag1Counter = i; }
                    else {tag2 = saveNote; tag2Counter = i;}
                }
                if (eType == END_EVENT) {
                    if (saveNote == tag0) {
                        if (tag1 || tag2) {
                            eventTypeArray[i] = END_EVENT_1;
                            eventTypeArray[tag0Counter] = START_EVENT_1;
                        }
                        tag0 = NULL;
                    }
                    else if (saveNote == tag1) {
                        if (tag0 || tag2) {
                            eventTypeArray[i] =  END_EVENT_2;
                            eventTypeArray[tag1Counter] =  START_EVENT_2;
                        }
                        tag1 = NULL;
                    }
                    else if (saveNote == tag2) {
                        if (tag0 || tag1) {
                            eventTypeArray[i] =  END_EVENT_3;
                            eventTypeArray[tag2Counter] =  START_EVENT_3;
                        }
                        tag2 = NULL;
                    }
                }
            }
        }
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)newSorter:(NSMutableArray *)gList
{
    int maxCount = (eventCounter > [gList count] ? (int)[gList count] : eventCounter);
    int i,j,counter, eType, eType2, saveEvent;
    float minPos,pos;
    id saveNote,  swapNote, image, saveObj;
    if (maxCount > 1) {
        for (i = 0; i < maxCount-1; i++) {
            saveNote = [gList objectAtIndex:i];
            eType = eventTypeArray[i];
            if (eType == END_EVENT) {
                if ([(NWImage *)saveNote routineCode] == SLUR)
                    minPos = [(NWSlur *)saveNote measureNum3] * MEASURE_MULT + [(NWSlur *)saveNote beatPos3];
                else minPos = [(NWSlur *)saveNote measureNum2] * MEASURE_MULT + [(NWSlur *)saveNote beatPos2];
            }
            else
                minPos = [(NWGraphics *)saveNote measureNum] * MEASURE_MULT + [(NWGraphics *)saveNote beatPos];
            counter = i;
            for (j = i+1; j < maxCount; j++) {
                eType2 = eventTypeArray[j];
                image = [gList objectAtIndex:j];
                if (eType2 == END_EVENT) {
                    if ([(NWImage *)image routineCode] == SLUR)
                        pos = [(NWSlur *)image measureNum3] * MEASURE_MULT + [(NWSlur *)image beatPos3];
                    else pos = [(NWGraphics *)image measureNum2] * MEASURE_MULT + [(NWGraphics *)image beatPos2];
                }
                else pos = [image measureNum] * MEASURE_MULT + [image beatPos];
                if (pos < minPos) {
                    minPos = pos;
                    counter = j;
                    swapNote = image;
                }
            }
            if (counter != i) {
                saveObj = [gList objectAtIndex:i];
                [gList replaceObjectAtIndex:i withObject:[gList objectAtIndex:counter]];
                [gList replaceObjectAtIndex:counter withObject:saveObj];
                saveEvent = eventTypeArray[i];
                eventTypeArray[i] = eventTypeArray[counter];
                eventTypeArray[counter] = saveEvent;
            }
        }
    }
}
/**************************/
//#import "midiConvert.c"
// the midiconverter is not used at the moment....
/**************************/
- (void)convertAndSendBPFs:(ScoreView *)score
{
	NetConnector *nc = [[CONTROLLER player] netConnector];
	NSEnumerator *enum1, *enum2;
    NSMutableArray *aVoice;
    float durFromStart = 0.0;
	float fullDuration;
	int i;
	float tempo = 60.0;
    id image, measure;
	NSMutableArray *voiceList = [score voices];
	[[CONTROLLER player] startNetworkConnections:score];
    [nc setNetMessage:@"bpfTransfer init" onChannel:1 inScore:score];
	usleep(500);
	for (i = 0; i < [voiceList count]; i++) {
		if ([score voiceContainsNotes:i]) {
			aVoice = [voiceList objectAtIndex:i];
			enum1 = [aVoice objectEnumerator];
			while ((measure = [enum1 nextObject])) {
				enum2 = [[measure noteList] objectEnumerator];
				while ((image = [enum2 nextObject])) {
					if ([image routineCode] == IMPORT_BPF) {
						if (![image shouldPlayBPF]) {
							durFromStart = [EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score];
							fullDuration = [image calcBeatDuration];
							tempo = [score getTempoAt:[image measureNum] :0.0 :YES];
							[nc setNetMessage:[NSString stringWithFormat:@"bpfTransfer tempo %f", tempo] onChannel:1 inScore:score];
							usleep(500);						
							[nc setNetMessage:[NSString stringWithFormat:@"bpfTransfer voiceNum %d ", i / [score voicesPerStaff]]
								onChannel: 1 inScore:score];
							usleep(500);
							[nc setNetMessage:@"bpfTransfer start" onChannel:1 inScore:score];
							usleep(500);
							[nc setNetMessage:[NSString stringWithFormat:@"bpfTransfer staff %d ", i / [score voicesPerStaff]]
									onChannel: 1 inScore:score];
							usleep(500);
							[nc setNetMessage:[NSString stringWithFormat:@"bpfTransfer startPos %d ",(int)(durFromStart * 100.0)]
								onChannel: 1 inScore:score];
							usleep(500);
							[nc setNetMessage:[NSString stringWithFormat:@"bpfTransfer duration %d ",(int)(fullDuration * 100.0)]
									onChannel: 1 inScore:score];
							usleep(500);
							[nc setNetMessage:[NSString stringWithFormat:@"bpfTransfer id %d ",(int)[image bpfID]]
									onChannel: 1 inScore:score];
							usleep(500);
							[nc setNetMessage:[NSString stringWithFormat:@"bpfTransfer numLayers %d ",[image numLayers]]
									onChannel: 1 inScore:score];
							usleep(500);
							[image passDataToNetwork:nc];
							[nc setNetMessage:@"bpfTransfer stop" onChannel:1 inScore:score];
						}
					}
				}
			}
		}
	}
	[nc setNetMessage:@"bpfTransfer finish" onChannel:1 inScore:score];
}
/**************************/
- (void)convertAndSendSuiviScore:(ScoreView *)score
{
	NetConnector *nc = [[CONTROLLER player] netConnector];
	NSEnumerator *enum1, *enum2, *enum3;
    NSMutableArray *aVoice;
    float durFromStart = 0.0;
	float fullDuration;
	int i, trans;
    id image, measure, cNote;
	NSMutableArray *voiceList = [score voices];
	[[CONTROLLER player] startNetworkConnections:score];
	[nc setNetMessage:@"clearSuivi bang" onChannel:1 inScore:score];
    for (i = 0; i < [voiceList count]; i++) {
		if ([score voiceContainsNotes:i]) {
			aVoice = [voiceList objectAtIndex:i];
			trans = [score  playbackTransAt:(i / [score voicesPerStaff])];
			enum1 = [aVoice objectEnumerator];
			while ((measure = [enum1 nextObject])) {
				enum2 = [[measure noteList] objectEnumerator];
				while ((image = [enum2 nextObject])) {
					if (isAnyNoteOrRest([image routineCode])) {
						durFromStart = [EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]; 
						if (isAChord([image routineCode])) {
							enum3 = [[image noteList] objectEnumerator];
							while ((cNote = [enum3 nextObject])) {
								fullDuration = [cNote fullDuration];
								if (fullDuration > 0.0) {
										[nc setNetMessage:[NSString stringWithFormat:@"buildSuivi %d note %d %d %d", 
									(int)(durFromStart * 1000.0), [cNote keyNote] + [cNote transInterval] + trans, [(NWNote *)cNote velocity], (int)(fullDuration * 1000.0)] onChannel:1 inScore:score];
								}
							}
						}
						else if (isAnyNote([image routineCode])) {
							fullDuration = [image fullDuration];
							if (fullDuration > 0.0) {
								[nc setNetMessage:[NSString stringWithFormat:@"buildSuivi %d note %d %d %d", 
									(int)(durFromStart * 1000.0), [image keyNote] + [image transInterval] + trans, [(NWNote *)image velocity], (int)(fullDuration * 1000.0)] onChannel:1 inScore:score];
							}
						}
						else if (isAnyRest([image routineCode])) {
							[nc setNetMessage:[NSString stringWithFormat:@"buildSuivi %d rest 60 0 %d", 
								(int)(durFromStart * 1000.0), (int)([image noteDuration] * 1000.0)] onChannel:1 inScore:score];
						}
						usleep(20000);
					}
				}
			}
		}
	}
	[[CONTROLLER player] closeNetworkConnections];
}	

@end
