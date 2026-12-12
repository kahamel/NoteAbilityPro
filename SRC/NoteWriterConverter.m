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
#import "NoteWriterConverter.h"
/**************************************/

@implementation NoteWriterConverter

/**************************************/
- init
{
    if (!(self = [super init])) return nil;
    return self;
}
/**************************************/
int gPosition = 0;

- (BOOL)readNoteWriter:(NSString *)fileName
{
    NSData *dataStream;
	gPosition = 0;
    dataStream = [[NSData allocWithZone:nil] initWithContentsOfFile:fileName];
    if (dataStream && [dataStream length] > 0) {
		[self convertStream:dataStream];
	}
	return YES;
}
/**************************************/
#define OLD_VERSION_GLOBAL_SIZE 190
- (void)convertStream:(NSData *)stream
{
	int nwVersion = 1;
	GlobalFileData nwData;
	PrintRecord printData;
	PageOffsetData pOff;
	PageFileData pageData;
	NSRange myRange;
//	char testBuff[1000];
	int saveHeight = 792;
	int saveWidth = 612;
	int i;
	int numPages = 0;
	float height, width, pHeight, pWidth;
	gPosition = 0;
	[stream getBytes:&nwData range:NSMakeRange(gPosition, sizeof(GlobalFileData))];
	[self convertGlobalData:&nwData];
	if (nwData.Dummy == 1 && nwData.MSVersion == 2) {
		nwVersion = 1;
		gPosition += sizeof(GlobalFileData);
		[stream getBytes:&printData range:NSMakeRange(gPosition, sizeof(PrintRecord))];
		gPosition += sizeof(PrintRecord);
		[stream getBytes:&pOff range:NSMakeRange(gPosition, sizeof(PageOffsetData))];
		pOff.PGlobalTop =  EndianU16_NtoB(pOff.PGlobalTop);
		pOff.PGlobalLeft =  EndianU16_NtoB(pOff.PGlobalLeft);
		gPosition += sizeof(PageOffsetData);
		width = round(nwData.PageWidth * 3.0 / 4.0);
		height = round(nwData.PageHeight * 3.0 / 4.0);
		[[controller scoreView]	loadNWStaffData:&nwData];
	}
	else {
		nwVersion = 0;
		nwData.MaxPages = 1;
		gPosition += OLD_VERSION_GLOBAL_SIZE;
		width = round(nwData.PageWidth * 3.0 / 4.0);
		height = round(nwData.PageHeight * 3.0 / 4.0);
		[controller buildNWDocument:width :height :nwData.MaxPages];
		[[controller scoreView]	loadNWStaffData:&nwData];
		[[[[controller scoreView] pageList] objectAtIndex:0] oldLoadNWStaffDataFromScore];
	}
	numPages = nwData.MaxPages;
	for (i = 0; i < numPages; i++) {
		if (nwVersion == 1) {
			myRange = NSMakeRange(gPosition, sizeof(PageFileData));
			[stream getBytes:&pageData range:myRange];
			[self convertPageData:&pageData];
			pWidth = round(pageData.PageWidth * 3.0 / 4.0);
			pHeight = round(pageData.PageHeight * 3.0 / 4.0);
			if (i == 0) {
				saveHeight = pageData.PageHeight;
				saveWidth = pageData.PageWidth;
				[controller buildNWDocument:pWidth :pHeight :numPages];
			}
			else {
				pageData.PageHeight = saveHeight;
				pageData.PageWidth = saveWidth;
			}

			gPosition += sizeof(PageFileData);
			[[[[controller scoreView] pageList] objectAtIndex:i] loadNWStaffData:&pageData];
			[[controller scoreView] resetStaffCounter];
			[self loadImages:pageData.SegmentSize onPage:i from:stream];
		}
		else { 
			NSInteger maxLength = [stream length];
			while (maxLength > gPosition) {
				[self oldLoadImageFrom:stream];
			}
		}
	}
}
/**************************************/
- (void)convertNWImage:(NoteWriterImage *)image
{
	image->RoutineCode = EndianU16_NtoB(image->RoutineCode);
	image->DSSpecial.Value = EndianU16_NtoB(image->DSSpecial.Value);
	image->Mouse1.Loc.v = EndianU16_NtoB(image->Mouse1.Loc.v);
	image->Mouse1.Loc.h = EndianU16_NtoB(image->Mouse1.Loc.h);
	image->Mouse2.Loc.v = EndianU16_NtoB(image->Mouse2.Loc.v);
	image->Mouse2.Loc.h = EndianU16_NtoB(image->Mouse2.Loc.h);
	image->Mouse3.Loc.v = EndianU16_NtoB(image->Mouse3.Loc.v);
	image->Mouse3.Loc.h = EndianU16_NtoB(image->Mouse3.Loc.h);
}
/**************************************/
#define PICTHEADER_SIZE 10
#define AddDFlCode	1
#define AddFlCode	2
#define AddNCode	3
#define AddShCode	4
#define AddDShCode	5
#define AddNullCode	6

/**************************************/
static BOOL isANoteWriterNoteOld(short rCode)
{
	if (rCode == StemCode) return YES;
	else if (rCode == DWCode) return YES;
	else if (rCode == WCode) return YES;
	else if (rCode == HCode) return YES;
	else if (rCode == QCode) return YES;
	else if (rCode == ECode) return YES;
	else if (rCode == SICode) return YES;
	else if (rCode == TSecCode) return YES;
	else if (rCode == SFTCode) return YES;
	else if (rCode == XNoteCode) return YES;
	else if (rCode == DiaCode) return YES;
	else if (rCode == SDiaCode) return YES;
	else if (rCode == QFlagCode) return YES;
	else if (rCode == DFlagCode) return YES;
	else if (rCode == SFlagCode) return YES;
	else if (rCode == TFlagCode) return YES;
	else if (rCode == GBNoteCode) return YES;
	else if (rCode == GraceCode) return YES;
	else if (rCode == GFSCode) return YES;
	else if (rCode == GFDCode) return YES;
	else if (rCode == GFTCode) return YES;
	else if (rCode == GraceTSec2Code) return YES;
	else if (rCode == GraceECode) return YES;
	else if (rCode == GraceSICode) return YES;
	else if (rCode == GraceWCode) return YES;
	else if (rCode == GraceHCode) return YES;
	else if (rCode == GraceTSecCode) return YES;
	else if (rCode == GraceSi2Code) return YES;
	else if (rCode == GraceSiNSCode) return YES;
	else return NO;
}
/**************************************/
- (void)checkAccidentalConversion:(NoteWriterImage *)image
{
	if (isANoteWriterNoteOld(image->RoutineCode)) {
//		char aCode = image->DSSpecial.Bytes[0];
		char other = image->DSSpecial.Bytes[1];
		if (other) {
			if (other == 10) image->DSSpecial.Bytes[1] = other + 15;
			else if (other == 11) image->DSSpecial.Bytes[1] = other + 13;
			else image->DSSpecial.Bytes[1] = other + 10;
		}
	}
}
- (void)oldLoadImageFrom:(NSData *)stream
{
	NoteWriterImage image;
	[stream getBytes:&image range:NSMakeRange(gPosition, sizeof(NoteWriterImage))];
	gPosition += sizeof(NoteWriterImage);
	[self convertNWImage:&image];
	if (image.RoutineCode == NewTextCode) {
		[self readTextDataFrom:stream onPage:0 with:&image];
	}
	else if (image.RoutineCode == PictCode) {
		[self readPict:stream :&image];			
	}
	else {
	//
		[self checkAccidentalConversion:&image];
		[[controller chooser] importNoteWriter:&image onPage:0];
	}
}
/**************************************/
- (void)loadImages:(int)number onPage:(int)pNum from:(NSData *)stream
{
	int i;
	NoteWriterImage image;
	for (i = 0; i < number; i++) {	
		[stream getBytes:&image range:NSMakeRange(gPosition, sizeof(NoteWriterImage))];
		gPosition += sizeof(NoteWriterImage);
		[self convertNWImage:&image];
		if (image.RoutineCode == NewTextCode) {
			[self readTextDataFrom:stream onPage:pNum with:&image];
		}
		else if (image.RoutineCode == PictCode) {
			[self readPict:stream :&image];
			
		}
		else {
			[[controller chooser] importNoteWriter:&image onPage:pNum];
		}
	}
}
/**************************************/
- (void)readPict:(NSData *)stream :(NoteWriterImage *)oldImage
{
	short buffer[2];
	int size;
	[stream getBytes:&buffer range:NSMakeRange(gPosition, 2)];
	size = EndianU16_NtoB(buffer[0]) + PICTHEADER_SIZE;
	size += (size % 2 ? 1 : 0);
	gPosition += size;

}
/**************************************/
- (void)readTextDataFrom:(NSData *)stream onPage:(int)pNum with:(NoteWriterImage *)oldImage
{
	NoteWriterImage image;
	int tLength = 0;
	uint8_t buff[4096];
	[stream getBytes:&image range:NSMakeRange(gPosition, sizeof(NoteWriterImage))];
	[self convertNWImage:&image];
	gPosition += sizeof(NoteWriterImage);
	tLength = (short)image.Mouse1.Loc.h;
	[stream getBytes:(char *)buff range:NSMakeRange(gPosition, tLength)];
	buff[tLength] = 0;
	gPosition += tLength;
    NSMutableData *data = [[NSMutableData alloc] init];
    [data appendBytes:buff length:tLength];
    NSString *resultString = [[NSString alloc] initWithData:data encoding:NSMacOSRomanStringEncoding];
    
//	[[controller chooser] importNoteWriterText:oldImage :&image :(char *)buff onPage:pNum];
    [[controller chooser] newImportNoteWriterText:oldImage :&image :resultString onPage:pNum];
}
	
	
/**************************************/
- (void)convertPageData:(PageFileData *)pd
{
	int i;
	for (i = 0; i < StdArraySize+1; i++) {
		pd->StaffPosition[i] =  EndianU16_NtoB(pd->StaffPosition[i]);
	}
	for (i = 0; i < StdArraySize; i++) {
		pd->BraceData[i] =  EndianU16_NtoB(pd->BraceData[i]);
	}
	pd->CRPos =  EndianU16_NtoB(pd->CRPos);
	pd->Indent =  EndianU16_NtoB(pd->Indent);
	pd->StaffWidth =  EndianU16_NtoB(pd->StaffWidth);
	pd->TotalStaves =  EndianU16_NtoB(pd->TotalStaves);
	pd->PageWidth =  EndianU16_NtoB(pd->PageWidth);
	pd->PageHeight =  EndianU16_NtoB(pd->PageHeight);
	pd->OutsideRect.top =  EndianU16_NtoB(pd->OutsideRect.top);
	pd->OutsideRect.left =  EndianU16_NtoB(pd->OutsideRect.left);
	pd->OutsideRect.bottom =  EndianU16_NtoB(pd->OutsideRect.bottom);
	pd->OutsideRect.right =  EndianU16_NtoB(pd->OutsideRect.right);
	pd->ScrollDisplay.top =  EndianU16_NtoB(pd->ScrollDisplay.top);
	pd->ScrollDisplay.left =  EndianU16_NtoB(pd->ScrollDisplay.left);
	pd->ScrollDisplay.bottom =  EndianU16_NtoB(pd->ScrollDisplay.bottom);
	pd->ScrollDisplay.right =  EndianU16_NtoB(pd->ScrollDisplay.right);
	for (i = 0; i < StdArraySize; i++) {
		pd->GuideListH[i] =  EndianU16_NtoB(pd->GuideListH[i]);
		pd->GuideListV[i] =  EndianU16_NtoB(pd->GuideListV[i]);
	}
	pd->MaxData1 =  EndianU16_NtoB(pd->MaxData1);
	pd->MaxData =  EndianU16_NtoB(pd->MaxData);
	pd->SegmentSize =  EndianU16_NtoB(pd->SegmentSize);
	
}
/**************************************/
- (void)convertGlobalData:(GlobalFileData *)data
{
	int i;
	for (i = 0; i < StdArraySize+1; i++) {
		data->StaffPosition[i] =  EndianU16_NtoB(data->StaffPosition[i]);
	}
	for (i = 0; i < StdArraySize; i++) {
		data->BraceData[i] =  EndianU16_NtoB(data->BraceData[i]);
	}
	data->CRPos =  EndianU16_NtoB(data->CRPos);
	data->Indent =  EndianU16_NtoB(data->Indent);
	data->StaffWidth =  EndianU16_NtoB(data->StaffWidth);
	data->TotalStaves =  EndianU16_NtoB(data->TotalStaves);
	data->PageWidth =  EndianU16_NtoB(data->PageWidth);
	data->PageHeight =  EndianU16_NtoB(data->PageHeight);
	data->OutsideRect.top =  EndianU16_NtoB(data->OutsideRect.top);
	data->OutsideRect.left =  EndianU16_NtoB(data->OutsideRect.left);
	data->OutsideRect.bottom =  EndianU16_NtoB(data->OutsideRect.bottom);
	data->OutsideRect.right =  EndianU16_NtoB(data->OutsideRect.right);
	data->ScrollDisplay.top =  EndianU16_NtoB(data->ScrollDisplay.top);
	data->ScrollDisplay.left =  EndianU16_NtoB(data->ScrollDisplay.left);
	data->ScrollDisplay.bottom =  EndianU16_NtoB(data->ScrollDisplay.bottom);
	data->ScrollDisplay.right =  EndianU16_NtoB(data->ScrollDisplay.right);
	data->Dummy =  EndianU16_NtoB(data->Dummy);
	data->MSVersion =  EndianU16_NtoB(data->MSVersion);
	data->StartStaff =  EndianU16_NtoB(data->StartStaff);
	data->EndStaff =  EndianU16_NtoB(data->EndStaff);
	data->KeySignature =  EndianU16_NtoB(data->KeySignature);
	for (i = 0; i < StdArraySize+1; i++) {
		data->ClefData[i] =  EndianU16_NtoB(data->ClefData[i]);
		data->BraceType[i] =  EndianU16_NtoB(data->BraceType[i]);
	}
	data->MaxPages =  EndianU16_NtoB(data->MaxPages);
}
/**************************************/
/************************************************************************/
//static void KHRead(NSMutableData *s, char *buffer, long size)
//{
	//[decoder decodeBytesWithReturnedLength:&length], sizeof(mTime)
//    [s appendBytes:buffer length:size];
//}
/************************************************************************/
//void WriteGlobalData()
//{
//    KHWrite(outStream, (char *)&GlobalData, sizeof(GlobalFileData));
//}

/****************************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/****************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NoteWriterConverter\n");
#endif	
	return;
}
/****************************************/
@end
