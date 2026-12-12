/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
#import "CustomNoteHead.h"

@interface CustomNoteHeadView : NSView
{
	IBOutlet NSImageView *imageWell;	
	IBOutlet NSTextField *percentageOutlet;
	IBOutlet NSMatrix *buttonMatrix;
	float percentage;
	StemOffset upStem;
	StemOffset downStem;
	IBOutlet NSButton *centreDownOutlet;
	IBOutlet NSButton *centreUpOutlet;
	IBOutlet NSTextField *numberDisplay;
	IBOutlet NSSlider *percentageSlider;
	IBOutlet NSMatrix *currentMatrix;
	IBOutlet NSScrollView *scrollView;
    IBOutlet NSTextField *saveWhichDisplay;
    IBOutlet NSSlider *numberSlider;
}
- (IBAction)updateImageNumber:(NSTextField *)sender;

- (IBAction)changePercentage:(NSSlider *)slider;
- (IBAction)shiftUpStem:(NSButton *)theButton;
- (IBAction)shiftDownStem:(NSButton *)theButton;
- (IBAction)changeNotehead:(NSMatrix *)sender;
- (IBAction)updateFromScore:(id)sender;
- (IBAction)chooseInput:(NSSlider *)slider;
- (void)setInScore:(id)sender;
- (void)loadCustomNoteheads:(id)sender;
- (void)saveCustomNoteheads:(id)sender;
- (void)updateDisplay:(id)sender;
- (void)readNoteheadFile:(NSString *)fileName;
- (void)loadData:(int)whichHead;
@end
