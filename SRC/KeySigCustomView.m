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
#import "KeySigCustomView.h"
#import "localStrings.h"

#define POINT_SIZE 24.0
#define STEP 3.0
#define SHARP_UP STEP*4
#define SHARP_DOWN STEP*-3
#define FLAT_UP STEP*3
#define FLAT_DOWN STEP*-4
#define ASHARP 3
#define CLEF_OFFSET POINT_SIZE * 1.75
#define SHARP_WIDTH (POINT_SIZE * .3)
#define FLAT_WIDTH (POINT_SIZE * .3)
/*****************************/
@implementation KeySigCustomView
/*****************************/
static float midX,midY;
#define KEYSIG_VERSION_1 'KSV1'

/*****************************/
- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        customKeySig = [[CustomKeySig alloc] init];
    }
    return self;
}
/*****************************/
- (void)drawKeySig:(id)sender
{
	if ([positionOutlet selectedTag] >= 0) 
		[textDisplay setStringValue:[NSString stringWithFormat:@"editing accidental %d", (int)[positionOutlet selectedTag] + 1]];
	else 
		[textDisplay setStringValue:@""];
	[self display];
}
/*****************************/
- (void)setKeyTo:(int)newKey
{
	keySig = newKey;
}
/*****************************/
- (void)drawRect:(NSRect)rects
{
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRect([self bounds]);
    [DRAWER setMusicFont:POINT_SIZE];
    midX = NSMidX([self bounds]);
    midY = NSMidY([self bounds]);
    [DRAWER PSStaff:midX-(POINT_SIZE*2) : midY-(POINT_SIZE/2) : midX+(POINT_SIZE*2) : POINT_SIZE];
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : midX-CLEF_OFFSET :midY-(POINT_SIZE/2) : POINT_SIZE];
	[self drawCustomKeySig];
}
/*****************************/
- (void)drawCustomKeySig
{
	int pos = 0;
	int pitch = NO_CUSTOM_PITCH;
	int type = NO_CUSTOM_ACC;    
	CustomAccArray *accArray = [customKeySig getAccArray];
	[[NSColor blackColor] set];
	while ((*accArray)[pos].accType != NO_CUSTOM_ACC) {
		pitch = (*accArray)[pos].accPitch;
		type = (*accArray)[pos].accType;
		[self drawAcc:type :pos :pitch];
		pos++;
	}
	if ([positionOutlet selectedTag] >= pos) {
		[[NSColor redColor] set];
		[self drawAcc:(int)[whichAccOutlet selectedTag] :(int)[positionOutlet selectedTag] :[pitchSliderOutlet intValue]];
	}
}
/*****************************/
- (void)drawAcc:(int)whichAcc :(int)hPos :(int)vPos
{
    float yPos = midY - (POINT_SIZE * .625);
	float xPos = midX - POINT_SIZE;
	yPos += (vPos * (POINT_SIZE / 8.0));
	xPos += (hPos * FLAT_WIDTH);
	switch (whichAcc) {
		case CUSTOM_DFL:
			[DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 :  xPos : yPos : POINT_SIZE];
			break;
		case CUSTOM_FL:
			[DRAWER placeMusicCharCodeAt:CG_FLAT : 1 :  xPos : yPos : POINT_SIZE];
			break;
		case CUSTOM_NAT:
			[DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 :  xPos : yPos : POINT_SIZE];
			break;
		case CUSTOM_SH:
			[DRAWER placeMusicCharCodeAt:CG_SHARP : 1 :  xPos : yPos : POINT_SIZE];
			break;
		case CUSTOM_DSH:
			[DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 :  xPos : yPos : POINT_SIZE];
			break;
		case CUSTOM_TQFL:
			[DRAWER placeMusicCharCodeAt:CG_TQFLAT : 1 :  xPos : yPos : POINT_SIZE];
			break;
		case CUSTOM_QFL:
			[DRAWER placeMusicCharCodeAt:CG_QFLAT : 1 :  xPos : yPos : POINT_SIZE];
			break;
		case CUSTOM_QSH:
			[DRAWER placeMusicCharCodeAt:CG_QSHARP : 1 :  xPos : yPos : POINT_SIZE];
			break;
		case CUSTOM_TQSH:
             [DRAWER placeMusicCharCodeAt:CG_TQSHARP : 1 :  xPos : yPos :POINT_SIZE];
			break;
		default: break;
	}
}
/*****************************/
- (int)keySig
{
	return keySig;
}
/*****************************/
#define MID_PITCH 5
- (void)clearKeySig:(id)sender
{
	[customKeySig clearAccArray];
	[pitchSliderOutlet setIntValue:MID_PITCH];
	[positionOutlet selectCellAtRow:0 column:0];
	[[positionOutlet cellAtRow:0 column:0] setState:NO];
	[whichAccOutlet selectCellAtRow:0 column:1];
	[self display];
	[textDisplay setStringValue:@"clearing Custom Key Signature"];

}
/*****************************/
- (void)setInScore:(id)sender
{
	ScoreView *score = SCORE;
	if (score) {
		[score setCustomKeySig:customKeySig :(int)[(NSButton *)sender tag]];
	}
	[textDisplay setStringValue:[NSString stringWithFormat:@"setting Custom Key Signature #%ld", (long)[(NSButton *)sender tag] + 1]];
}
/*****************************/
- (void)loadKeySig:(id)sender
{
    NSArray *ksTypes = [[NSArray alloc] initWithObjects:@"nks", nil];
	[textDisplay setStringValue:@"loading Custom Key Signature from file..."];
    NSOpenPanel *openReq = [NSOpenPanel openPanel];
	[openReq setAllowedFileTypes:ksTypes];
	[openReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
	[openReq setAllowsMultipleSelection:NO];
    NSInteger result = [openReq runModal];
    if (result == NSModalResponseOK) {
         [self readKeySig:[[[openReq URLs] objectAtIndex:0] path]];
    }
}
/********************************/
- (void)readKeySig:(NSString *)fileName
{
    int iValue, pitch, type, i;
    BOOL success = NO;
    NSUnarchiver *ts = NULL;
    NSData *dataStream = [[NSData alloc] initWithContentsOfFile:fileName];
	CustomAccArray *accArray = [customKeySig getAccArray];
    if (dataStream && [dataStream length] > 0) {
		[self clearKeySig:self];
        ts = [[NSUnarchiver alloc] initForReadingWithData:dataStream];
        if (ts) {
            [ts decodeValueOfObjCType:"i" at:&iValue];
            if (iValue == KEYSIG_VERSION_1) {
				for (i = 0; i < NUM_CUSTOM_ACCS; ++i) {
					[ts decodeValueOfObjCType:"i" at:&pitch];
					[ts decodeValueOfObjCType:"i" at:&type];
					(*accArray)[i].accPitch = pitch;
					(*accArray)[i].accType = type;
				}
				success = YES;
			}
        }
    }
    if (!success) {
        NSAlert *alert = [[NSAlert alloc] init];
        [alert setMessageText:@"Alert"];
        [alert setInformativeText:CANTOPENTK_STRING];
        [alert addButtonWithTitle:OK_STRING];
        [alert setAlertStyle:NSAlertStyleWarning];
        NSModalResponse returnCode = [alert runModal];
        if (returnCode == NSAlertFirstButtonReturn) {}
    }
	[self display];
}
/*******************************/
- (void)saveKeySig:(id)sender
{
	NSArchiver *ts = NULL;
    NSString *fileName;
    NSArray *ksTypes = [[NSArray alloc] initWithObjects:@"nks", nil];
	CustomAccArray *accArray = [customKeySig getAccArray];
	int i, pitch, type, iValue;
    NSMutableData *data = [[NSMutableData alloc] init];
	[textDisplay setStringValue:@"saving Custom Key Signature to file..."];
    [CONTROLLER setActivity:SAVING_FILE];
    NSSavePanel *saveReq = [NSSavePanel savePanel];
    [saveReq setTitle:@"NoteAbility Save Custom Key Signature"];
	[saveReq setAllowedFileTypes:ksTypes];
	[saveReq setDirectoryURL:[NSURL fileURLWithPath:NSHomeDirectory()]];
    NSInteger result = [saveReq runModal];
    if (result == NSModalResponseOK) {
        fileName = [[saveReq URL] path];
        ts = [[NSArchiver alloc] initForWritingWithMutableData:data];
        if (ts) {
            iValue = KEYSIG_VERSION_1;			
			[ts encodeValueOfObjCType:"i" at:&iValue];
			for (i = 0; i < NUM_CUSTOM_ACCS; ++i) {
				pitch = (*accArray)[i].accPitch;
				type = (*accArray)[i].accType;
				[ts encodeValueOfObjCType:"i" at:&pitch];
				[ts encodeValueOfObjCType:"i" at:&type];
			}
            [data writeToFile:fileName atomically:YES];
        }
    }
	[CONTROLLER setActivity:NULL_ACTIVITY];
}
/*****************************/
- (void)moveAccPitch:(id)sender
{
	[self display];
}
/*****************************/
- (void)setThisKeySig:(id)sender
{
	int pos = (int)[positionOutlet selectedTag];
	int whichAcc = (int)[whichAccOutlet selectedTag];
	int pitch = [pitchSliderOutlet intValue];
	if (pos >= 0) {
		[customKeySig setAccArrayAt:pos :whichAcc :pitch];
	}
	[textDisplay setStringValue:[NSString stringWithFormat:@"setting accidental %ld", (long)[positionOutlet selectedTag] + 1]];
	[self display];
}
/*****************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC KeySigCustomView\n");
#endif
}
/*****************************/
@end
