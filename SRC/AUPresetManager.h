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



#import <Cocoa/Cocoa.h>
#import <AudioToolbox/AudioToolbox.h>

#define AU_PRESET_DIRECTORY @"/Audio/Presets"

#define AU_PRESET_DOMAIN_PREF_KEY @"AUPresetDomain"

#define kParameterNotificationInterval (0.1)	// 1/10th second

enum {
	AUPresetDomainLocal = 0,
	AUPresetDomainUser
};

// This class is an attempt to provide an all-in-one manager for Audio Unit
// presets. It has methods to return the names of factory presets and the
// paths of all known user presets. There are simple methods to load and
// save user presets, but it also has lower-level methods if you want
// to implemented custom behaviour.

@interface AUPresetManager : NSObject <NSOpenSavePanelDelegate>
{
	IBOutlet NSPopUpButton *presetDomainPopup;
	IBOutlet NSPanel *presetNamePanel;
	IBOutlet NSTextField *presetNameField;
	BOOL _nibAvailable;
	id _delegate;
	NSWindow *_parentWindow;
	AudioUnit _audioUnit;

    AudioComponentDescription _description;
	CFArrayRef _factoryPresets;
	AUParameterListenerRef _parameterListener;
    NSArray *presetObjects;
}

- initWithAudioUnit:(AudioUnit)unit;	// desigated initialiser
- initWithGraph:(AUGraph)graph node:(AUNode)node;

// These load methods return once the load has finished.
- (BOOL)loadPresetWithPath:(NSString *)filePath;
- (BOOL)loadFactoryPresetWithName:(NSString *)presetName;
- (BOOL)loadFactoryPresetWithNumber:(NSInteger)presetNumber;
- (void)forceSave;

// These load and save methods only trigger the load or save sequence and
// then return immediately. The delegate will be sent a notification when
// the load or save has finished.
- (void)loadPreset;
- (void)savePreset;
- (void)savePresetAnywhere;

- (BOOL)ownsPresetFileWithPath:(NSString *)path;

- (NSString *)defaultSaveDirectoryWithDomain:(int)domain;
- (int)domainPreference;

- (NSString *)audioUnitName;
- (NSString *)audioUnitManufacturer;
- (const AudioComponentDescription *)audioUnitDescription;

- (CFArrayRef)factoryPresets;
- (NSArray *)factoryPresetNames;
- (NSArray *)userPresets;

- (NSInteger)presetNumberForFactoryPresetWithName:(NSString *)name;

- (NSDictionary *)classInfo;
- (BOOL)setClassInfo:(NSDictionary *)newClassInfo;

- (AUPreset)currentPreset;
- (BOOL)currentPresetIsFactory;

- (NSString *)presetName;
- (void)setPresetName:(NSString *)presetName;

- (AudioUnit)audioUnit;
- (void)setAudioUnit:(AudioUnit)unit;

- (id)delegate;
- (void)setDelegate:(id)theDelegate;

- (NSWindow *)parentWindow;
- (void)setParentWindow:(NSWindow *)parentWindow;

@end

@interface AUPresetManager (DelegateMethods)

// sent when the -savePreset or -loadPreset methods are completed
- (void)updatePresetWithManager:(AUPresetManager *)manager;

// sent when the preset is changed by whatever means
- (void)presetDidChangeForAudioUnit:(AudioUnit)unit manager:(AUPresetManager *)manager;

@end

