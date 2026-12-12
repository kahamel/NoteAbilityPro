/********************************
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
********************************/

#import "NWAll.h"
#import "sVArchive.h"

/*********************************/

@implementation ScoreView(Archive)



/*******************************/
#define SCOREDATA_VERSION_1 'SCD1'
#define SCOREDATA_TYPE @"scd"
#define SCOREDATA_STRING @"Load  tempo map and track configuration from file.  These settings will replace the settings in the current score."

/*******************************/
- (void)loadScoreData:(id)sender
{
    int iValue;
    NSUnarchiver *ts = NULL;
    NSData *dataStream;
    NSArray *fNames;
	NSArray *scoreDataTypes = [[NSArray alloc] initWithObjects:SCOREDATA_TYPE, nil];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
	[openReq setDirectoryURL:[NSURL fileURLWithPath:[[[[controller getPreferences] directoryOutlet] stringValue] stringByStandardizingPath]]];
    [openReq setAllowsMultipleSelection:NO];
    [openReq setAllowedFileTypes:scoreDataTypes];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
        fNames = [openReq URLs];
        
         NSAlert *alert = [[NSAlert alloc] init];
         [alert setMessageText:@"Read Score Data"];
         [alert setInformativeText:SCOREDATA_STRING];
         [alert addButtonWithTitle:@"OK"];
         [alert addButtonWithTitle:@"Cancel"];
        [alert setAlertStyle:NSAlertStyleWarning];
         NSModalResponse returnCode = [alert runModal];
         if (returnCode == NSAlertFirstButtonReturn) {
			dataStream = [[NSData alloc] initWithContentsOfFile:[fNames objectAtIndex:0]];
			if (dataStream && [dataStream length] > 0) {
                ts = [[NSUnarchiver alloc] initForReadingWithData:dataStream];
				if (ts) {
					[ts decodeValueOfObjCType:"i" at:&iValue];
					if (iValue == SCOREDATA_VERSION_1) {
						[self loadTempoDataFrom:ts];
						[self loadPerformanceDataFrom:ts];
					}
				}
			}
		}
    }
}
/*******************************/
- (void)saveScoreData:(id)sender
{
//    int i;
    int iValue;
    NSArchiver *ts = NULL;
    NSString *fileName;
    NSMutableData *data = [[NSMutableData alloc] init];
	NSArray *scoreDataTypes = [[NSArray alloc] initWithObjects:SCOREDATA_TYPE, nil];
	[controller setActivity:SAVING_FILE];
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setTitle:@"Save Score Data"];
    [saveReq setAllowedFileTypes:scoreDataTypes];
    [saveReq setAccessoryView:nil];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        fileName = [[saveReq URL] path];
        ts = [[NSArchiver alloc] initForWritingWithMutableData:data];
        if (ts) {
            iValue = SCOREDATA_VERSION_1;
            [ts encodeValueOfObjCType:"i" at:&iValue];
			[self saveTempoDataTo:ts];
			[self savePerformanceDataTo:ts];		
            [data writeToFile:fileName atomically:YES];
        }
    }
    [controller setActivity:NULL_ACTIVITY];
}
/**********************************/
- (void)saveTempoDataTo:(NSArchiver *)ts
{
	int i;
    id tData1 = [self tempoAllOutlet];
    id tData2 = [self tempoAll2Outlet];
    id tData3 = [self tempoAll3Outlet];
    for (i = 0; i < NUM_TEMPO_FIELDS / NUM_TEMPO_COLUMNS; i++) {
        tempoControl[i*NUM_TEMPO_COLUMNS] = [[tData1 cellAtRow:i column:TEMPO_M_COL] floatValue];
        tempoControl[i*NUM_TEMPO_COLUMNS+1] = roundTempo([[tData1 cellAtRow:i column:TEMPO_B_COL] floatValue]);
        tempoControl[i*NUM_TEMPO_COLUMNS+2] = [[tData1 cellAtRow:i column:TEMPO_T_COL] floatValue];
        tempoControl[(i+MAX_TEMPO_LIST)*NUM_TEMPO_COLUMNS] = [[tData2 cellAtRow:i column:TEMPO_M_COL] floatValue];
        tempoControl[(i+MAX_TEMPO_LIST)*NUM_TEMPO_COLUMNS+1] = roundTempo([[tData2 cellAtRow:i column:TEMPO_B_COL] floatValue]);
        tempoControl[(i+MAX_TEMPO_LIST)*NUM_TEMPO_COLUMNS+2] = [[tData2 cellAtRow:i column:TEMPO_T_COL] floatValue];
        tempoControl[(i+MAX_TEMPO_LIST2)*NUM_TEMPO_COLUMNS] = [[tData3 cellAtRow:i column:TEMPO_M_COL] floatValue];
        tempoControl[(i+MAX_TEMPO_LIST2)*NUM_TEMPO_COLUMNS+1] = roundTempo([[tData3 cellAtRow:i column:TEMPO_B_COL] floatValue]);
        tempoControl[(i+MAX_TEMPO_LIST2)*NUM_TEMPO_COLUMNS+2] = [[tData3 cellAtRow:i column:TEMPO_T_COL] floatValue];
    }
    for (i = 0; i < MAX_TEMPO_LIST3-1; i++) tempoMap[i] = [self getMapType:i];
    for (i = 0; i < MAX_TEMPO_LIST3; i++) tempoNoteMap[i] = [self getTempoNoteType:i];
    tempoMapOn = [(NSButton *)[self useTempoMap] state];
	[ts encodeArrayOfObjCType:"f" count:NEW_NUM_TEMPO_FIELDS at:&tempoControl];
	[ts encodeArrayOfObjCType:"i" count:MAX_TEMPO_LIST3-1 at:&tempoMap];
	[ts encodeArrayOfObjCType:"i" count:MAX_TEMPO_LIST at:&tempoNoteMap];
	[ts encodeValueOfObjCType:"c" at:&tempoMapOn];
}
/**********************************/
- (void)savePerformanceDataTo:(NSArchiver *)ts
{
    register int i;
	char *string;
	for (i = 0; i < NEW_SETUP_FORM_LENGTH; i++) {
//		midiChannels[i] = [[midiSetupForm cellAtRow:i column:MIDI_CHAN] intValue];
//		midiTranspose[i] = [[midiSetupForm cellAtRow:i column:MIDI_TRANS] intValue];
//		midiPatches[i] = [[midiSetupForm cellAtRow:i column:MIDI_PATCH] intValue];
//		dlsBanks[i] =  [[midiSetupForm cellAtRow:i column:DLS_BANK] intValue];
//		string = (char *)[[[midiSetupForm cellAtRow:i column:MIDI_BANK] stringValue] UTF8String];
		midiChannels[i] = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_CHAN] intValue];
		midiTranspose[i] = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_TRANS] intValue];
		midiPatches[i] = [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_PATCH] intValue];
		dlsBanks[i] =  [[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:DLS_BANK] intValue];
		string = (char *)[[[[midiSetupArray objectAtIndex:i] cellAtRow:0 column:MIDI_BANK] stringValue] UTF8String];
		midiBanks[i] = ((char *)string)[0];
		midiPan[i] = [[panningOutlet cellAtRow:i column:0] intValue];
		midiVolume[i] = [[midiVolumeOutlet cellAtRow:i column:0] intValue];
		strcpy((char *)qtInstrument[i], [[[qtNameForm cellAtRow:i column:0] stringValue] UTF8String]);
		strcpy((char *)qtSynth[i], [[[synthNameForm cellAtRow:i column:0] stringValue] UTF8String]);
		soundMessageData[i] = [self soundMessageAt:i];
		networkChannel[i] = [[netConnectOutlet cellAtRow:i column:0] intValue];
	}
	for (i = 0; i < NUM_NETWORK_CHANNELS; i++) {
		ipPort[i] = [[ipPortOutlet cellAtRow:i column:0] intValue];
	}
	[ts encodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiChannels];
	[ts encodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiTranspose];
	[ts encodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiPatches];
	[ts encodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&dlsBanks];
	[ts encodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiBanks];
	[ts encodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiPan];
	[ts encodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiVolume];
	[ts encodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&soundMessageData];
	[ts encodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&networkChannel];
	for (i = 0; i < NEW_SETUP_FORM_LENGTH; i++) {
		[ts encodeObject:[[qtNameForm cellAtRow:i column:0] stringValue]];
		[ts encodeObject:[[synthNameForm cellAtRow:i column:0] stringValue]];
	}
	for (i = 0; i < NUM_NETWORK_CHANNELS; i++) {
		[ts encodeObject:[[ipAddressOutlet cellAtRow:i column:0] stringValue]];
		[ts encodeObject:[[remotePatchMatrix cellAtRow:i column:0] stringValue]];
	}	
	[ts encodeArrayOfObjCType:"i" count:NUM_NETWORK_CHANNELS at:&ipPort];
}
/**********************************/
- (void)loadTempoDataFrom:(NSKeyedUnarchiver *)ts
{
	[ts decodeArrayOfObjCType:"f" count:NEW_NUM_TEMPO_FIELDS at:&tempoControl];
	[ts decodeArrayOfObjCType:"i" count:MAX_TEMPO_LIST3-1 at:&tempoMap];
	[ts decodeArrayOfObjCType:"i" count:MAX_TEMPO_LIST at:&tempoNoteMap];
	[ts decodeValueOfObjCType:"c" at:&tempoMapOn];
	[self localTransferTempoData];
}
/**********************************/
- (void)loadPerformanceDataFrom:(NSUnarchiver *)ts
{
	int i;
	NSString *readString1, *readString2;
	[ts decodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiChannels];
	[ts decodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiTranspose];
	[ts decodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiPatches];
	[ts decodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&dlsBanks];
	[ts decodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiBanks];
	[ts decodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiPan];
	[ts decodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&midiVolume];
	[ts decodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&soundMessageData];
	[ts decodeArrayOfObjCType:"i" count:NEW_SETUP_FORM_LENGTH at:&networkChannel];
	for (i = 0; i < NEW_SETUP_FORM_LENGTH; i++) {
		readString1 = [ts decodeObject];
		strcpy((char *)qtInstrument[i], [readString1 UTF8String]);
		readString2 = [ts decodeObject];
		strcpy((char *)qtSynth[i], [readString2 UTF8String]);
	}
	for (i = 0; i < NUM_NETWORK_CHANNELS; i++) {
		readString1 = [ts decodeObject];
		ipAddress[i] = [NSString stringWithString:readString1];
		readString2 = [ts decodeObject];
		remotePath[i] = [NSString stringWithString:readString2];
	}	
	[ts decodeArrayOfObjCType:"i" count:NUM_NETWORK_CHANNELS at:&ipPort];
	[self localTransferMidiSettings];
}

@end
