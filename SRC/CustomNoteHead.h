/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import <AppKit/AppKit.h>
#import "NWAll.h"

/*********************************************************************/
@interface CustomNoteHead : NSObject
{
	NSImage *headImage;
	StemOffset upStem;
	StemOffset downStem;
	float percentage;
	BOOL upLedgerShift;
	BOOL downLedgerShift;
}
/*********************************************************************/

- (id)init;

- (void)setPercentage:(float)per;
- (void)setUpStem:(StemOffset)us;
- (void)setDownStem:(StemOffset)ds; 
- (void)setUpStemData:(int)h :(int)v;
- (void)setDownStemData:(int)h :(int)v;
- (void)setHeadImage:(NSImage *)newImage;
- (void)setUpLedgerShift:(BOOL)yesOrNo;
- (void)setDownLedgerShift:(BOOL)yesOrNo;

- (NSImage *)headImage;
- (float)percentage;
- (StemOffset)upStem;
- (StemOffset)downStem;
- (BOOL)downLedgerShift;
- (BOOL)upLedgerShift;

- (NSData *) PNGRepresentationOfImage:(NSImage *) theImage;
- (void)dealloc;

/*********************************************************************/
@end
