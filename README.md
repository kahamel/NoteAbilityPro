NoteAbilityPro Readme

NoteAbilityPro is music notation software developed by Keith Hamel.

The program has migrated from the Next Computer through OpenStep to Mac OS-X in its various iterations
and can be compile on XCode 27.2.

As a result of the core of the code being written in the 1990s it does not follow all the conventions of
the recent versions of XCode and the InterfaceBuilder.

The majority of the code is in Objective C with some C++ modules.  There is some code from David Jaffe's
MusicKit and from the MusicXML libraries from Grame.  All of these are available under GNU GPL 3 licence.

The current deployment target is macos 11.1 and while the code compiles there are a lot of warning about
deprecated methods - mostly dealing with the NSArchive (which is the original archiving mechanism) before
it was replaced with NSKeyedArchive) All NoteAbilityPro files are archived with NSArchive although there
is support for NSKeyedArchive in the IPad version of NAPro, but support for NSArchive is necessary in order
to read existing NAPro files.

Happy to provide some insights to anyone who wants to try building NoteAbilityPro or making changes to
the code.  It is definitely not a simple program to unravel.

The main Xcode project files is located in NoteAbilityIntel4.0/NoteAbilityPro/NoteAbilityPro.xcodeproj



- Keith Hamel December 2026
- 
keith.hamel@ubc.ca


