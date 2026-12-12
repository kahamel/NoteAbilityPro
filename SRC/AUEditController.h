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



#import <AppKit/AppKit.h>
#import <AudioUnit/AudioUnit.h>
#import <CoreAudioKit/AUGenericView.h>
#import <AudioUnit/AudioUnitCarbonView.h>

@interface AUEditController : NSWindowController
{
	AudioUnit editUnit;
//	AudioUnitCarbonView editView;
//	WindowRef carbonWindow;
//	NSView  *genericView;
    
    IBOutlet NSBox *				uiAUViewContainer;
    NSScrollView *					mScrollView;
    NSArray *                       topLevel;
	
}

+ editorForAudioUnit:(AudioUnit)unit;
+ editorForAudioUnit:(AudioUnit)unit forceGeneric:(BOOL)forceGeneric;
+ (BOOL)plugInClassIsValid:(Class) pluginClass;
- init;
- initWithAudioUnit:(AudioUnit)unit;
- initWithAudioUnit:(AudioUnit)unit forceGeneric:(BOOL)forceGeneric;
- (void)dissociateAudioUnit;

- (void)setAudioUnit:(AudioUnit)unit;
- (void)setAudioUnit:(AudioUnit)unit forceGeneric:(BOOL)forceGeneric;

- (BOOL)hasAudioUnit;

- (AudioUnit)audioUnit;
//- (AudioUnitCarbonView)editorView;

- (void)reloadEditorView;
- (void)createWindow;
- (void)setTitle:(NSString *) title;

/******************** ADDED **************/

//- (BOOL) hasCocoaView;
//- (NSView *) getCocoaView;


@end
