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


#import "AUPresetManager.h"


@interface AUPresetManager (PrivateMethods)

- (void)runPresetNamePanel;


- (BOOL)panel:(id)sender shouldShowFilename:(NSString *)filename;

- (BOOL)ensurePresetDirectoryExistsWithLibraryPath:(NSString *)libraryPath;

- (NSArray *)nameComponents;

- (void)installParameterListener;
- (void)removeParameterListener;

@end

// pass the message on to the delegate that the current preset for this
// audio unit has changed
static void PresetManager_CurrentPresetCallback(void *inRefCon, AudioUnit ci, AudioUnitPropertyID inID, AudioUnitScope inScope, AudioUnitElement inElement)
{
    AUPresetManager *manager = (__bridge AUPresetManager *)inRefCon;
	if ([manager isKindOfClass:[AUPresetManager class]])
	{
		// inform the delegate
		id delegate = [manager delegate];
		if (delegate && [delegate respondsToSelector:@selector(presetDidChangeForAudioUnit:manager:)])
		{
			[delegate presetDidChangeForAudioUnit:ci manager:manager];
		}
	}
}

// this callback just watches for the current preset to switch to an
// untitled user preset when a parameter is changed.
static void PresetManager_ParameterListenerCallback(void *inRefCon, void *inObject, const AudioUnitParameter *inParameter, Float32 inValue)
{
    AUPresetManager *manager = (__bridge AUPresetManager *)inRefCon;
	if ([manager isKindOfClass:[AUPresetManager class]])
	{
		// we don't need to watch for parameter changes for a while
		[manager removeParameterListener];
		
		// inform the delegate
		id delegate = [manager delegate];
		if (delegate && [delegate respondsToSelector:@selector(presetDidChangeForAudioUnit:manager:)])
		{
			[delegate presetDidChangeForAudioUnit:[manager audioUnit] manager:manager];
		}
	}
}

@implementation AUPresetManager

- initWithAudioUnit:(AudioUnit)unit
{
	self = [super init];
	if (self)
	{
        _audioUnit = unit;
        OSErr err = AudioComponentGetDescription((AudioComponent)unit, &_description);
        if (err)
        {
            return nil;
        }
        if (!_nibAvailable) {
            _nibAvailable = [[NSBundle mainBundle] loadNibNamed:@"PresetName" owner:self topLevelObjects:nil];
 //           [presetObjects retain];
            NSInteger domain = [[NSUserDefaults standardUserDefaults] integerForKey:AU_PRESET_DOMAIN_PREF_KEY];
            [presetDomainPopup selectItemAtIndex:[[presetDomainPopup menu] indexOfItemWithTag:domain]];
        }
        // install a property listener on the audio unit
        AudioUnitAddPropertyListener([self audioUnit], kAudioUnitProperty_CurrentPreset, PresetManager_CurrentPresetCallback, (__bridge void *)(self));
        
        // create a parameter listener object
        AUListenerCreate(PresetManager_ParameterListenerCallback, (__bridge void *)(self), NULL, NULL, kParameterNotificationInterval, &_parameterListener);

	}
  
	return self;
}

- initWithGraph:(AUGraph)graph node:(AUNode)node
{
	AudioUnit theAudioUnit;
	AUGraphNodeInfo(graph, node, NULL, &theAudioUnit);
	return [self initWithAudioUnit:theAudioUnit];
}



- (void)dealloc
{
	AudioUnitRemovePropertyListenerWithUserData([self audioUnit], kAudioUnitProperty_CurrentPreset, PresetManager_CurrentPresetCallback, NULL);
	AUListenerDispose(_parameterListener);
	if (_factoryPresets)
		CFRelease(_factoryPresets);
}

// disabled for now
- (void)installParameterListener
{
	return;
/*
	AudioUnitParameter listenParam;
	listenParam.mAudioUnit = [self audioUnit];
	listenParam.mParameterID = kAUParameterListener_AnyParameter;
	listenParam.mScope = kAUParameterListener_AnyParameter; //kAudioUnitScope_Global;
	listenParam.mElement = kAUParameterListener_AnyParameter; //0;
	AUListenerAddParameter(_parameterListener, NULL, &listenParam);
 */
}

- (void)removeParameterListener
{
	return;
/*
	AudioUnitParameter listenParam;
	listenParam.mAudioUnit = [self audioUnit];
	listenParam.mParameterID = kAUParameterListener_AnyParameter;
	listenParam.mScope = kAUParameterListener_AnyParameter; //kAudioUnitScope_Global;
	listenParam.mElement = kAUParameterListener_AnyParameter; //0;
	AUListenerRemoveParameter(_parameterListener, NULL, &listenParam);
 */
}

// make sure the preset directory for this audio unit exists,
// returning a boolean indicating if it already exists or if
// it was created successfully. the libraryPath should point
// to either the user or local Library directory.
// new directories are created with 0775 permissions.

- (BOOL)ensurePresetDirectoryExistsWithLibraryPath:(NSString *)libraryPath
{
	NSFileManager *mgr = [NSFileManager defaultManager];
	BOOL isDirectory, exists;
	NSString *path;
	NSDictionary *attr = [NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:509], NSFilePosixPermissions, nil];
	
	path = [libraryPath stringByAppendingFormat:@"/%@", AU_PRESET_DIRECTORY];
	exists = [mgr fileExistsAtPath:path isDirectory:&isDirectory];
    
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
	if ((!exists && ![mgr createDirectoryAtURL:[NSURL fileURLWithPath:path] withIntermediateDirectories:YES attributes:attr error:NULL]) || !isDirectory) return NO;
#else
  	if ((!exists && ![mgr createDirectoryAtPath:path withIntermediateDirectories:YES attributes:attr error:NULL]) || !isDirectory) return NO;   
#endif
    
	path = [path stringByAppendingFormat:@"/%@", [self audioUnitManufacturer]];
	exists = [mgr fileExistsAtPath:path isDirectory:&isDirectory];
    
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
	if ((!exists && ![mgr createDirectoryAtURL:[NSURL fileURLWithPath:path] withIntermediateDirectories:YES attributes:attr error:NULL]) || !isDirectory) return NO;
#else
 	if ((!exists && ![mgr createDirectoryAtPath:path withIntermediateDirectories:YES attributes:attr error:NULL]) || !isDirectory) return NO;
    
#endif
	path = [path stringByAppendingFormat:@"/%@", [self audioUnitName]];
	exists = [mgr fileExistsAtPath:path isDirectory:&isDirectory];
    
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
	if ((!exists && ![mgr createDirectoryAtURL:[NSURL fileURLWithPath:path] withIntermediateDirectories:YES attributes:attr error:NULL]) || !isDirectory) return NO;
#else
 	if ((!exists && ![mgr createDirectoryAtPath:path withIntermediateDirectories:YES attributes:attr error:NULL]) || !isDirectory) return NO;
#endif
    
	return YES;
}

#define kMaxPresetNameLength (127 - 9)	// 127 - ".aupreset"

/*************************/
/*************************/
/*************************/
// inspect the file to determine if it's a preset and if belongs to this audio unit
- (BOOL)ownsPresetFileWithPath:(NSString *)path
{
	const AudioComponentDescription *description = [self audioUnitDescription];
	
	NS_DURING
		if ([[path pathExtension] isEqual:@"aupreset"])
		{
			NSDictionary *dictionary = [NSDictionary dictionaryWithContentsOfFile:path];
			if (!dictionary)
				NS_VALUERETURN(NO, BOOL);
			// missing keys will throw exceptions
			NSNumber *manu = [dictionary objectForKey:@"manufacturer"];
			NSNumber *type = [dictionary objectForKey:@"type"];
			NSNumber *subtype = [dictionary objectForKey:@"subtype"];
			if (([manu intValue] == description->componentManufacturer) &
				([type intValue] == description->componentType) &
				([subtype intValue] == description->componentSubType))
				NS_VALUERETURN(YES, BOOL);
				
		}
	NS_HANDLER
		// nothing to handle; just return no
	NS_ENDHANDLER
	return NO;
}
/**********************************/
- (BOOL)panel:(id)sender shouldShowFilename:(NSString *)filename
{
	BOOL should = NO;
	NSFileManager *mgr = [NSFileManager defaultManager];
	BOOL isDir;
	if ([mgr fileExistsAtPath:filename isDirectory:&isDir] && isDir)
		should = YES; // always show directories
	else {
		should = [self ownsPresetFileWithPath:filename];
	}
	return should;
}
/**********************************/
- (void)runPresetNamePanel
{
    [NSApp runModalForWindow:presetNamePanel];
}
/**********************************/
- (void)ok:(id)sender
{
    [NSApp stopModal];
    [presetNamePanel orderOut:self];
     int domain = (int)[[presetDomainPopup selectedItem] tag];
    [[NSUserDefaults standardUserDefaults] setInteger:domain forKey:AU_PRESET_DOMAIN_PREF_KEY];
    // we've got the new preset name, now set it in the AU
    NSString *newPresetName = [presetNameField stringValue];
    [self setPresetName:newPresetName];
    
    // create a valid filename from the preset name
    NSString *presetFileName = newPresetName;
    if ([presetFileName length] > kMaxPresetNameLength)
        presetFileName = [presetFileName substringToIndex:kMaxPresetNameLength-1];
    NSRange invalidCharRange = [presetFileName rangeOfString:@"/"];
    if (invalidCharRange.location != NSNotFound)
    {
        NSMutableString *mutablePresetFileName = [presetFileName mutableCopy];
        [mutablePresetFileName replaceOccurrencesOfString:@"/" withString:@"_" options:0 range:NSMakeRange(0, [presetFileName length])];
        presetFileName = mutablePresetFileName;
    }
    
    // write classinfo to file
    NSDictionary *classInfo = [self classInfo];
    NSString *filePath = [[self defaultSaveDirectoryWithDomain:domain] stringByAppendingFormat:@"/%@.aupreset", presetFileName];
    BOOL writeResult = [classInfo writeToFile:filePath atomically:YES];
    
    if (writeResult != NO) [self installParameterListener];
//    if ([[self delegate] respondsToSelector:@selector(updatePresetWithManager:manager:)])
//        [[self delegate] updatePresetWithManager:self];
}

- (void)cancel:(id)sender
{
    [NSApp stopModal];
    [presetNamePanel orderOut:self];
}

- (NSString *)defaultSaveDirectoryWithDomain:(int)domain
{
	int domainMask;
	switch (domain)
	{
		case AUPresetDomainUser:
			domainMask = NSUserDomainMask;
			break;
		case AUPresetDomainLocal:
		default:
			domainMask = NSLocalDomainMask;
			break;
	}
	// construct default save directory path
	NSArray *libraryPaths = NSSearchPathForDirectoriesInDomains(NSLibraryDirectory, domainMask, YES);
	NSString *libraryPath = [libraryPaths objectAtIndex:0];
	if (![self ensurePresetDirectoryExistsWithLibraryPath:libraryPath])
		return nil;
	
	// write classinfo to file
	NSString *defaultDirectory = [libraryPath stringByAppendingFormat:@"%@/%@/%@", AU_PRESET_DIRECTORY, [self audioUnitManufacturer], [self audioUnitName]];
	return defaultDirectory;
}

- (int)domainPreference
{
	return (int)[[presetDomainPopup selectedItem] tag];
}

- (BOOL)loadPresetWithPath:(NSString *)filePath
{
	NSDictionary *classInfo = [NSDictionary dictionaryWithContentsOfFile:filePath];
	if (!classInfo)
		return NO;
	
	return [self setClassInfo:classInfo];
}

- (void)loadPreset
{
	
	// present open file panel
    NSArray *presetTypes = [NSArray arrayWithObjects:@"aupreset", nil];
	NSOpenPanel *panel = [NSOpenPanel openPanel];
	[panel setDelegate:self];
    NSURL *thePath = [NSURL fileURLWithPath:[self defaultSaveDirectoryWithDomain:[self domainPreference]]];

	[panel setAllowedFileTypes:presetTypes];
	[panel setDirectoryURL:thePath];
	[panel setAllowsMultipleSelection:NO];
    
    
    [panel beginSheetModalForWindow:[self parentWindow] completionHandler:^(NSInteger result) {
        if (result == NSModalResponseOK) {
            
            NSString *presetPath = [[[panel URLs] objectAtIndex:0] path];
            BOOL loadResult = [self loadPresetWithPath:presetPath];
            
            // if the load failed, act like the user cancelled the load
            if (loadResult == YES) {
//                if ([[self delegate] respondsToSelector:@selector(updatePresetWithManager:manager:)])
//                    [[self delegate] updatePresetWithManager:self];
            }
        }
        else {
            [panel close];
        }
    }];
}

- (BOOL)loadFactoryPresetWithName:(NSString *)presetName
{
	AUPreset preset;
	preset.presetNumber = (SInt32)[self presetNumberForFactoryPresetWithName:presetName];
	preset.presetName = NULL;
	if (preset.presetNumber < 0)
		return NO;
	
	UInt32 dataSize = sizeof(preset);
	ComponentResult result = AudioUnitSetProperty([self audioUnit], kAudioUnitProperty_CurrentPreset, 0, 0, &preset, dataSize);
	
	[self installParameterListener];
	
	return result == noErr;
}

- (BOOL)loadFactoryPresetWithNumber:(NSInteger)presetNumber
{
	if (presetNumber < 0)
		return NO;
	
	AUPreset preset;
	preset.presetNumber = (SInt32)presetNumber;
	preset.presetName = NULL;
	
	UInt32 dataSize = sizeof(preset);
	ComponentResult result = AudioUnitSetProperty([self audioUnit], kAudioUnitProperty_PresentPreset, 0, 0, &preset, dataSize);
	
	[self installParameterListener];
	
	return result == noErr;
}

// present the "preset name" sheet asking the user for a name for this
// new preset, then save the preset in a standard location.
- (void)savePreset
{
	// get current preset
	AUPreset current = [self currentPreset];
#ifdef DEBUG_NA
	NSLog(@"saving preset %d\n", current.presetNumber);
#endif
	if (current.presetNumber >= 0)
	{
		// the current preset is a factory preset, so we don't want to save
		return;
	}
	
	// if the preset name panel nib isn't available, revert the save file panel
	if (!_nibAvailable)
		[self savePresetAnywhere];
	
	// get new preset name
    NSString *presetName = (__bridge NSString *)current.presetName;
	[presetNameField setStringValue:presetName];
	[self runPresetNamePanel];
}

// present the standard save file sheet to allow the user to save the
// preset just like any other document.
- (void)savePresetAnywhere
{
	// get current preset
	AUPreset current = [self currentPreset];
	if (current.presetNumber >= 0)
	{
		// the current preset is a factory preset, so we don't want to save
		return;
	}
	
	// present save file panel
	NSSavePanel *panel = [NSSavePanel savePanel];
    NSArray *presetTypes = [[NSArray alloc] initWithObjects:@"aupreset", nil];
	[panel setAllowedFileTypes:presetTypes];
	[panel setDelegate:self];
    [panel beginSheetModalForWindow:[self parentWindow] completionHandler:^(NSInteger result) {
        if (result == NSModalResponseOK) {
            NSString *filePath = [[panel URL] path];
            NSString *newPresetName = [[filePath lastPathComponent] stringByDeletingPathExtension];
            [self setPresetName:newPresetName];
            
            // write classinfo to file
            NSDictionary *classInfo = [self classInfo];
            BOOL writeResult = [classInfo writeToFile:filePath atomically:YES];
            
            // if the save failed, act like the user cancelled the load
            if (writeResult == NO)
                result = NSModalResponseCancel;
            else
                [self installParameterListener];
//            if ([[self delegate] respondsToSelector:@selector(updatePresetWithManager:manager:)])
//                [[self delegate] updatePresetWithManager:self];
        }
      else {
            [panel close];
      }
    }];
}

/************/
- (void)forceSave
{
	AUPreset current = [self currentPreset];
#ifdef DEBUG_NA
	NSLog(@"saving preset %d\n", current.presetNumber);
#endif
	if (current.presetNumber >= 0)
	{
		// the current preset is a factory preset, so we don't want to save
//		NSLog(@"this should return\n");
	}
	
	// if the preset name panel nib isn't available, revert the save file panel
	if (!_nibAvailable)
		[self savePresetAnywhere];
	
	// get new preset name
    NSString *presetName = (__bridge NSString *)current.presetName;
	[presetNameField setStringValue:presetName];
	[self runPresetNamePanel];
}	
/************/
- (NSArray *)nameComponents
{
    AudioComponentDescription desc;
    OSErr err = AudioComponentGetDescription((AudioComponent)[self audioUnit], &desc);
    if (err) return nil;
    CFStringRef compName;
    err = AudioComponentCopyName((AudioComponent)[self audioUnit], &compName);
    if (err) return nil;
    
    return [(__bridge NSString *)compName componentsSeparatedByString:@": "];
}

- (NSString *)audioUnitName
{
    NSArray *names = [self nameComponents];
    if ([names count] > 1) return [names objectAtIndex:1];
    else return nil;
}

- (NSString *)audioUnitManufacturer
{
    NSArray *names = [self nameComponents];
    if ([names count] > 0) return [names objectAtIndex:0];
    else return nil;
}

- (const AudioComponentDescription *)audioUnitDescription
{
    return (const AudioComponentDescription *)&_description;
}

- (CFArrayRef)factoryPresets
{
	if (!_factoryPresets)
	{
		// get factory presets
		UInt32 dataSize = sizeof(_factoryPresets);
		ComponentResult result = AudioUnitGetProperty([self audioUnit], kAudioUnitProperty_FactoryPresets, 0, 0, &_factoryPresets, &dataSize);
		if (result != noErr)
			return nil;
	}
	return _factoryPresets;
}

- (NSArray *)factoryPresetNames
{
	// get factory presets
	CFArrayRef presets = [self factoryPresets];
	if (!presets)
		return nil;
	
	NSMutableArray *presetNames = [NSMutableArray array];
	int numPresets = (int)CFArrayGetCount(presets);
	int i;
	for (i=0; i < numPresets; ++i)
	{
		AUPreset *thisPreset = (AUPreset *)CFArrayGetValueAtIndex(presets, i);
        [presetNames addObject:[NSString stringWithString:(__bridge id)thisPreset->presetName]];
	}
	
	return [presetNames sortedArrayUsingSelector:@selector(caseInsensitiveCompare:)];
}

// scan the preset directories and return an array containing the full paths
// of all the user presets that belond to this audio unit. the returned array
// is sorted by filename.
- (NSArray *)userPresets
{
	NSFileManager *mgr = [NSFileManager defaultManager];
	NSArray *libraryPaths = NSSearchPathForDirectoriesInDomains(NSLibraryDirectory, NSUserDomainMask | NSLocalDomainMask, YES);
	NSEnumerator *pathEnum = [libraryPaths objectEnumerator];
	id iterator;
	NSMutableDictionary *pathDict = [NSMutableDictionary dictionary];
	
	// build up a dictionary of filename to file path
	while (iterator = [pathEnum nextObject])
	{
		NSString *searchPath = [iterator stringByAppendingFormat:@"%@/%@/%@", AU_PRESET_DIRECTORY, [self audioUnitManufacturer], [self audioUnitName]];
		NSDirectoryEnumerator *dirEnum = [mgr enumeratorAtPath:searchPath];
		id file;
		while (file = [dirEnum nextObject])
		{
			if ([[file pathExtension] isEqualToString:@"aupreset"])
			{
				// only add the preset file if it is for this audio unit
				NSString *filePath = [searchPath stringByAppendingFormat:@"/%@", file];
				if ([self ownsPresetFileWithPath:filePath])
					[pathDict setObject:filePath forKey:file];
			}
		}
	}
	
	// now sort the dictionary keys and build the result array
	NSArray *sortedFilenames = [[pathDict allKeys] sortedArrayUsingSelector:@selector(caseInsensitiveCompare:)];
	
	NSMutableArray *userPresets = [NSMutableArray array];
	NSEnumerator *fileEnum = [sortedFilenames objectEnumerator];
	while (iterator = [fileEnum nextObject])
	{
		// add the full path for the filename
		[userPresets addObject:[pathDict objectForKey:iterator]];
	}
	return userPresets;
}

// if the preset name doesn't match any factory preset, it becomes a user preset (-1)
- (NSInteger)presetNumberForFactoryPresetWithName:(NSString *)name
{
	CFArrayRef presets = [self factoryPresets];
	if (!presets)
		return -1;
	
	NSInteger numPresets = CFArrayGetCount(presets);
	NSInteger i;
	for (i=0; i < numPresets; ++i)
	{
		AUPreset *thisPreset = (AUPreset *)CFArrayGetValueAtIndex(presets, i);
        if ([name isEqualToString:(__bridge NSString *)thisPreset->presetName])
		{
			return thisPreset->presetNumber;
		}
	}
	
	return -1;
}

- (NSDictionary *)classInfo
{
	NSDictionary *info;
	UInt32 dataSize = sizeof(info);
	ComponentResult result = AudioUnitGetProperty([self audioUnit], kAudioUnitProperty_ClassInfo, 0, 0, &info, &dataSize);
	if (result != noErr) return nil;
	return info;
}

- (BOOL)setClassInfo:(NSDictionary *)newClassInfo
{
	// set class info
	UInt32 dataSize = sizeof(newClassInfo);
	ComponentResult result = AudioUnitSetProperty([self audioUnit], kAudioUnitProperty_ClassInfo, 0, 0, &newClassInfo, dataSize);
	[self installParameterListener];
	return result == noErr;
}

// the presetName field is retained and autoreleased for you, even
// though it is technically a CoreFoundation object and not an ObjC object.
- (AUPreset)currentPreset
{
	// get current preset
	AUPreset current;
	UInt32 dataSize = sizeof(current);
	ComponentResult result = AudioUnitGetProperty([self audioUnit], kAudioUnitProperty_PresentPreset, 0, 0, &current, &dataSize);
	if (result != noErr)
	{
		// not much else we can do with an error
		current.presetNumber = -1;
		current.presetName = CFSTR("Untitled");
	}
	return current;
}

- (BOOL)currentPresetIsFactory
{
	AUPreset current = [self currentPreset];
	return current.presetNumber >= 0;
}

// Get the name of the current preset from the audio unit
- (NSString *)presetName
{
	// get current preset
	AUPreset current = [self currentPreset];
	// the presetName was already retained and autoreleased by -currentPreset
    return (__bridge NSString *)current.presetName;
}

// this method always sets the current preset to the "user preset", preset number -1
- (void)setPresetName:(NSString *)presetName
{
	// set current preset
	AUPreset current;
	UInt32 dataSize = sizeof(current);
	current.presetNumber = -1;
    current.presetName = (__bridge CFStringRef)presetName;
	AudioUnitSetProperty([self audioUnit], kAudioUnitProperty_CurrentPreset, 0, 0, &current, dataSize);
}

- (AudioUnit)audioUnit
{
	return _audioUnit;
}

- (void)setAudioUnit:(AudioUnit)unit
{
	_audioUnit = unit;
}

- (id)delegate
{
	return _delegate;
}

- (void)setDelegate:(id)theDelegate
{
	_delegate = theDelegate;
}

- (NSWindow *)parentWindow
{
	return _parentWindow;
}

- (void)setParentWindow:(NSWindow *)parentWindow
{
	_parentWindow = parentWindow;
}

@end
