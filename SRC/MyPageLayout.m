/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
/************
CONTENTS OF FILE:	implementation of MyPageLayout (subClass of PageLayout)
*************/
/*********************************************************************/
#import <stdio.h>
#import "NWAll.h"
extern int measurementUnit;
static int unitType;
/***************************************/
@implementation MyPageLayout
/***************************************/
- (id)init
{
    [super init];
    unitType = measurementUnit;
    return self;
}
- (void)writePrintInfo
{
    [[[super printInfo] dictionary] setObject:[NSNumber numberWithFloat:[[NSApp delegate] getPrintScale]] forKey:NSPrintScalingFactor];
    [[NSApp delegate] updatePrintInfoWith:[super printInfo]];
}
/***************************************/
- (void)readPrintInfo
{
     [super readPrintInfo];
}
/***************************************/
- (id)printInfo
{
    return [super printInfo];
}
/***************************************/
//- (void)pickedButton:(id)sender
//{
//   [super pickedButton:sender];
//}
/***************************************/
- (void)pickedLayoutList:sender		// PROBABLY REDUNDANT NOW
{
    [layoutView updateView:self];
}
/*************************************
- (void)pickedOrientation:(id)sender
{
    NSPrintInfo *pInfo = [NSPrintInfo sharedPrintInfo];
    int or = [sender selectedColumn];
    [pInfo setOrientation:or];
    [layoutView updateWith:self];
    [super pickedOrientation:sender];
}
*************************************
- (void)pickedPaperSize:(id)sender
{

    NSPrintInfo *pInfo = [NSPrintInfo sharedPrintInfo];
    NSRect paper;
    NSString *paperName;
    NSSize paperSize = [pInfo paperSize];
    float theWidth = paperSize.width;
    float theHeight = paperSize.height;
    [super pickedPaperSize:sender];
    if ([sender isKindOfClass:[NSPopUpButton class]]) {
        paperName = [sender titleOfSelectedItem];
        if (![paperName isEqualToString:@"Other"] ) {
            paperSize = [NSPrintInfo sizeForPaperName:paperName];
            paper = NSMakeRect(0.0, 0.0, paperSize.width, paperSize.height);
        }
        else {
            paper = NSMakeRect(0.0, 0.0, theWidth, theHeight);
        }
        [pInfo setPaperSize:paper.size];
    }
    [layoutView updateWith:self];
}
************************************
- (void)pickedUnits:(id)sender
{

    unitType = [sender indexOfSelectedItem];
   	[[NSApp delegate] setMeasureUnits:unitType];
        [super pickedUnits:sender];
}
*************************************/
- (void)textDidEndEditing:(NSNotification *)notification
{

    NSPrintInfo *pInfo = [NSPrintInfo sharedPrintInfo];
    NSSize page = [pInfo paperSize];
    float height = page.height;
    float width = page.width;
    NSRect paper;
    paper = NSMakeRect(0.0, 0.0, width * measureDiv[measurementUnit], height *  measureDiv[measurementUnit]);
    [pInfo setPaperSize:paper.size];
    [layoutView updateWith:self];
}
/**************************************
- (void)convertOldFactor:(float *)old newFactor:(float *)newOne
{
    [super convertOldFactor:old newFactor:newOne];
}
*************************************/
- (void)setLayoutView:(id)theView
{
    layoutView = theView;
}
/***************************************/
@end
