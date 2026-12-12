/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
/************ 
CONTENTS OF FILE:
	interface for MyPageLayout (subClass of NSObject)
*************/
/*********************************************************************/
#import <AppKit/NSPageLayout.h>
#import "LayoutView.h"

@interface MyPageLayout:NSPageLayout
{
	LayoutView *layoutView;
}

- (void)setLayoutView:(id)theView;
//- (void)pickedButton:(id)sender;
- (void)pickedLayoutList:sender;
//- (void)pickedOrientation:(id)sender;
//- (void)pickedPaperSize:(id)sender;
//- (void)pickedUnits:(id)sender;
- (void)textDidEndEditing:(NSNotification *)notification;
//- (BOOL)textShouldBeginEditing:(NSText *)textObject;
//- (void)convertOldFactor:(float *)old newFactor:(float *)newOne;


@end