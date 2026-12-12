/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2004  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
#import "XMLConverter.h"
#import "doXML.h"
/**************************************/

@implementation XMLConverter

/**************************************/
- init
{
    [super init];
    return self;
}
/**************************************/
- (BOOL)readXMLFile:(NSString *)fileName
{
	int res = processXML([fileName cString]);
//    NSData *dataStream;
//	gPosition = 0;
//    dataStream = [[NSData allocWithZone:[self zone]] initWithContentsOfFile:fileName];
//    if (dataStream && [dataStream length] > 0) {
//		[self convertStream:dataStream];
//	}
//	[dataStream release];
	return YES;
}
/**************************************/
- (void)convertStream:(NSData *)stream
{
	NSLog(@"CONVERT THE STREAM\n");
/*
	GlobalFileData nwData;
	PrintRecord printData;
	PageOffsetData pOff;
	PageFileData pageData;
	int saveHeight = 792;
	int saveWidth = 612;
	int i;
	int numPages = 0;
	float height, width, pHeight, pWidth;
	gPosition = 0;
	[stream getBytes:&nwData range:NSMakeRange(gPosition, sizeof(GlobalFileData))];
	[self convertGlobalData:&nwData];
	numPages = nwData.MaxPages;
	gPosition += sizeof(GlobalFileData);
	[stream getBytes:&printData range:NSMakeRange(gPosition, sizeof(PrintRecord))];
	gPosition += sizeof(PrintRecord);
	[stream getBytes:&pOff range:NSMakeRange(gPosition, sizeof(PageOffsetData))];
	pOff.PGlobalTop =  EndianU16_BtoN(pOff.PGlobalTop);
	pOff.PGlobalLeft =  EndianU16_BtoN(pOff.PGlobalLeft);
	gPosition += sizeof(PageOffsetData);
	width = round(nwData.PageWidth * 3.0 / 4.0);
	height = round(nwData.PageHeight * 3.0 / 4.0);
	[[controller scoreView]	loadNWStaffData:&nwData];
	for (i = 0; i < numPages; i++) {
		[stream getBytes:&pageData range:NSMakeRange(gPosition, sizeof(PageFileData))];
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
*/
}
/**************************************/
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
	[super dealloc];
	return;
}
/****************************************/
@end
