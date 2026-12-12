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

#import <stdio.h>
#import "NWAll.h"

/*******************************/

@implementation NAApp


extern int defaultFont;
extern Boolean gListenToMe;

/********************************************************/
/*******************************/
#define NUM_PS_SETTINGS 5
#define NEW_PS_SETTINGS 7

static float slurTArray[NEW_PS_SETTINGS] = {.1, .066, .083, .117, .133, .15, .166};
static float beamSArray[NEW_PS_SETTINGS] = {.25, .2, .225, .275, .325, .35, .375};
static float beamTArray[NEW_PS_SETTINGS] = {.175, .125, .15,  .20, .225, .25, .275};
static float staffTArray[NUM_PS_SETTINGS+1] = {.0104167, .013888, .0208333, .0277792, .031250, .041667};
static int noteAbilityVersion = 21090;
/*
THE PROGRAM VERSION IS USED FOR REGISTRATION- IT SHOULD BE UPDATED EVERY TIME A NEW VERSION OF THE PROGRAM IS
CREATED SO IT CORRESPONDS TO THE VALUE THAT IS DISPLAYED IN THE INFO PANEL
*/
    NSArray *topLevel;

/*******************************/
+ (void)initialize
{
    return;
}
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        [self registerForServicesMenu];
//        prevSize = 24.0;
//        musicFont = [[NSFont fontWithName:@"Scriabin" size:24.0] retain];
    }
    return self;
}
/*******************************/
- (void)openDocument:sender
{
    [(Controller *)[self delegate] openDocument:sender];
}
/*******************************/
- (NSMenuItem *)rulerMenu
{
    return rulerMenu;
}
/*******************************/
- (void)showRuler:sender
{
    ScoreView *scrollView = [(Controller *)[self delegate] scoreView];
    if ([scrollView isKindOfClass:[ScoreView class]]) {
        if ([scrollView hasVerticalRuler]) {
			if ([scrollView multiPageDisplay]) [[scrollView documentView] removeRulers];
            else [[scrollView documentView] removeRulers];
            [rulerMenu setTitle:@"Show Rulers"];
			[[CONTROLLER showRulerButton] setState:NO];
        }
        else {
            if ([scrollView multiPageDisplay]) [[scrollView documentView] createRulers];
			else 
				[[scrollView documentView] createRulers];
            [rulerMenu setTitle:@"Hide Rulers"];
			[[CONTROLLER showRulerButton] setState:YES];
        }
    }
}
/*******************************/
- (void)registerForServicesMenu
{
    static BOOL registered = NO;
    NSArray *sendTypes = [[NSArray alloc] initWithObjects: NSPasteboardTypeString, nil];
    if (!registered) {
        registered = YES;
        [NSApp registerServicesMenuSendTypes:sendTypes returnTypes:sendTypes];
    }
}
/*******************************/
- (id)validRequestorForSendType:(NSString *)sendType returnType:(NSString *)returnType
{
    return ([sendType isEqualToString:NSPasteboardTypeString] && (!returnType || [returnType isEqualToString:@""])) ?
self : nil;
}
/*******************************/

- (BOOL)writeSelectionToPasteboard:pboard types:(NSArray *)types
{
   	NSInteger typeCount = [types count];
    int index = 0;
    while (index < typeCount) {
        NSString *currType = [types objectAtIndex:index];
        if ([currType isEqual:NSPasteboardTypeString]) break;
        index++;
    }
    if (index < typeCount) {
        [pboard declareTypes:[NSArray arrayWithObject:NSPasteboardTypeString] owner:self];
        return YES;
    }
   	return NO;
}

BOOL commandKeyBoot = NO;

- (void)sendEvent:(NSEvent *)event
{
   	NSString *chars;
    if (event && [event type] < NSEventTypeAppKitDefined) {
        if ([event type] == NSEventTypeFlagsChanged) {
            if ([event modifierFlags] & NSEventModifierFlagCommand) {
				if ([event modifierFlags] & NSEventModifierFlagOption && ([[(Controller *)[self delegate] scoreView] whatFlag] != SELECT)) {
					[[(Controller *)[self delegate] scoreView] setCursorInMode:QUICKSCRAWL];
				}
				else [[(Controller *)[self delegate] scoreView] setCursorInMode:PLACE_CURSOR];
            }
            else if ([event modifierFlags] & NSEventModifierFlagOption) {
				[[(Controller *)[self delegate] scoreView] setCursorInMode:SELECT];
            }
            else {
                [[(Controller *)[self delegate] scoreView] setCursorFromMode];
            }
        }
        if ([event type] == NSEventTypeKeyDown) {
            if (([event modifierFlags] & NSEventModifierFlagCommand) ||
				([event modifierFlags] & NSEventModifierFlagControl)) {
                chars = [event charactersIgnoringModifiers];
                if ([chars characterAtIndex:0] == _SPACE) {
                    [(Controller *)[self delegate] hotAction:self];
                    return;
                }
            }
        }
        else if ([event type] == NSEventTypeLeftMouseDown) {
        }
        else if ([event type] == NSEventTypeLeftMouseUp) {
        }
	}
    else if (event && [event type] == NSEventTypeScrollWheel) {
		if ([(Controller *)[self delegate] shouldTransportScroll:[event deltaY]]) return;
	}
    [super sendEvent:event];
}

- (float)slurThickness
{
    int index = [[(Controller *)[self delegate] getPreferences] getSlurThickness];
    return slurTArray[index];
}
/*******************************/
- (float)beamThickness
{
    int index = [[(Controller *)[self delegate] getPreferences] getBeamThickness];
    return beamTArray[index];
}
/*******************************/
- (float)beamSpacing
{
    int index = [[(Controller *)[self delegate] getPreferences] getBeamSpacing];
    return beamSArray[index];
}
/*******************************/
- (float)staffThickness
{
    int index = [[(Controller *)[self delegate] getPreferences] getStaffThickness];
    return staffTArray[index];
}
/*******************************/
- (int)noteAbilityVersion
{
    return noteAbilityVersion;
}
/*******************************/
- (void)showHelp:sender
{
    [[NSWorkspace sharedWorkspace] openURL:[NSURL fileURLWithPath:@"/Library/Documentation/Help/NoteAbilityProHelp.help/Contents/Resources/English.lproj/NoteAbilityProHelp.htm"]];
/*
 NSURL *filePath = [NSURL fileURLWithPath:@"/Library/Documentation/Help/NoteAbilityProHelp.help"];
    NSURL *appPath = [NSURL fileURLWithPath:@"/System/Library/CoreServices/HelpViewer.app"];
    NSWorkspaceOpenConfiguration *conf = [NSWorkspaceOpenConfiguration configuration];
    conf.environment = @{@"activates" : @"YES"};
    
    [[NSWorkspace sharedWorkspace] openURLs:[NSArray arrayWithObject:filePath] withApplicationAtURL:appPath configuration:conf completionHandler:nil];
 */
 }
/*******************************/
- (void)showToolBar:sender
{
    [(Controller *)[self delegate] showToolBar:sender];
}
/*******************************/
- (void)showGuidoPanel:sender
{
    [(Controller *)[self delegate] showGuidoPanel:sender];
}
/*******************************/
- (void)refresh:sender
{
    [(Controller *)[self delegate] refreshPage:sender];
}
/*******************************/
/*******************************/
- (int)flagType
{
    return [[(Controller *)[self delegate] getPreferences] flagType];
}
/*******************************/
- (void)changeFont:(id)sender
{
     [(Controller *)[self delegate] changeFont:sender];
}
@end

