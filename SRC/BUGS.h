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


VERSION 1.905 

- control points were not drawing in NWGraphics - FIXED
- CRASH when doc is doubleclicked and saved - FIXED
- pasting tied notes (LEO)  FIXED
- add scroll page shortcut< > FIXED
- link lyrics	FIXED
- text frame (look at global text...) FIXED

VERSION 1.906
- noteheads X etc are offset when stems are down. FIXED
- save MIDI settings with file... FIXED
- extra selection rectangles.. FIXED
- multiple page selection problem... FIXED
- which windows are open preference... FIXED

VERSION 1.907
- printing methods reworked and stabilized
- save to EPS added.
- copy as EPS added - there may not be any receivers at the moment
- drag of ASCII, RTF and RTFD files implemented
- text drag of ASCII, RTF and RTFD selections implemented 
- Change TS to Measure...
- Change Clef command - second clef not inserted
- insert sometimes causes a crash

VERSION 1.908
- MIDI improvements and stabilitization (no screen updates)
- Hung notes eliminated
- Midi recorder improvements (click track etc.)
- Midi/Quicktime setup panel redesigned - now includes QT names
- QuickKeys implemented (preference item added)
- Refresh Page menu engaged - now is command-L
- Fill Down and Fill Across pane added.
- modal sheets added for most panels (drop down from score window)
- text oddities with rulers (green lines)
- text selection problems
- header text print error (not on current page)

VERSION 1.909
- new page sizes added to Page Setup dialog
- page size display added to Page Setup dialog
- fonts Maestro and Maestro Wide were added the the preferences panel

VERSION 1.910 
- PRINT BUG FIXED (after Cancel)
- fixed toolpanel highlights
- change TS on last measure (beyond BOUNDS) FIXED
- TOOL BAR added and Control panel altered

VERSION 1.911 FOR OS-10.1 release
- left/right margins offset - FIXED
- bits missing from flags
- partial measures in extraction (copy and paste)
- retaining selected objects (redraw problem)
- check articulations and grace notes and tuplet numbers
- grace note size when staff size changes...
- fix 6/8 short flag bug 

- delete gliss (check (also for ties))
- copy and paste gliss (exact...)

gliss across systems (only if in last measure..)
gliss distance increase to 5 or 6 measures.
gliss multiple - dont join to same beat pos...

VERSION 1.921
- gliss start and end positions can be altered with Gliss pane
- text problem fixed (incorrect wrapping of text when docs are opened)
- page setup altered so that paper size and orientation along with print reduction size is specified (image size is no longer set from page setup since this was not a good way to set up a score)
- preference for default paper size can be set in the preferences.
- option for short angled flags (as is used in some scores of contemporary music) was added as a preference setting (in Other Settings... panel of preferences).
  
VERSION 1.923
- editFilter
- Midi Recorder fixes
- GUIDO enhancements and fixes
- beamview allows edit of larger groups
- 0 added to QK for rest

VERSION 1.924 
- scriabin6 font not used...
VERSION 1.925
- MIDI problems
- Print text problems FIXED...
- Header Text problems (moving)
- .MID .MIDI support FIXED
- shift images problems...
- Beam methods...
- notes -> rests
- rests -> notes
- merge rests...
- remember window location... FIXED
- image view size added as a tool bar option... FIXED

VERSION 1.926-->1.930
- text library altered so that it can include multiple fonts and sizes within each field.  The text can be edited, fonts changed by selecting the text and using the Font panel, and colour can be dragged onto selected text.  As well graphics (PDF, TIFF, etc.) can be dragged into the text field.  Each library can be saved or loaded using the Text Library panel
- midi connected to QT and midi recorder will drive QT
- imported graphics can be made global so they are extracted in parts.
- NoteWriter file types
- MIDI insert working better - beaming and rests.
- click track corrected.
- metronome fixed
- playback scroll flash measure and tempo update reinstaed
- edit filter engaged..
allows selected images to be restricted to only images of a certain type.  Select images first, then choose the restrictions you want and click on the Filter Images button to remove all images except those you want.  The perform the desired editing procedure.
- import graphics can be made global so that they extract with all parts...
- sffp added

MIDI - checkRests (converts to noteDur)
    - click track should not be quantized...
    - click track should be turned on or off (and should not play when off)
    - check both MIDI and QT once complete.
    - check object allocation
    - check MIDI datareply error...
    
Version 1.933
- Fermata pane..
- Merge Notes altered to include rests after notes
- more MusicKit allocation clean up...
- QT patch changes with patch change images...
- Quick Keys now sound as notes are played...
- bug closing new docs unsaved.... fixed
- midi port in preferences panel...
- hanging notes when QT playing... fixed....
- text entry fixed.. (and paste)
- playback MIDI syncronized better with scrolling measures
- two new notehead types added.

1.934
- fixed keysigtype bug on release
- fixed arrows so that they appear on earlier docs
- fixed keys sig measure num

1.935
- tuplets redraw area....
- text settings in preferences are not working....

1.936
- font error (double flats fixed)
- measure numbers drawn below at correct dist
- added menu shortcuts....
 1.937
- problem with having to reenter the license code was fixed...
- problem with reducing measure in system to 0.... fixed
- disappearing beams, chords after open
- add lv sign as articulation...
- formatting across pages (beat inset as well)
- speech recognition added (in testing stages only)
- triplet reading problem...
- copy and paste bug fixed (between docs)
- overlapping barline/first spine button
- GUIDO import
1.940
- fix articulation
- multi-levels of undo (command Z and command-ShiftZ)
- counter added to score toolbar
- undo move tuplet
- playback tempo can now be adjusted during playback
- more redraw problems fixed...
- Command-delete forces delete in INSERT Mode.
- changed text selection size
- added make smaller and make larger to text font boxes
- MIDI Recorder redesigned (smaller)
- measure number addition (as offset in score)

1.941
- staff spacing - FIXED
- extraction of hidden staves...
- upbow and down bow to articulations (fermata?)
- barline height when staff type changes.. FIXED
- part extraction problems (measure rests) FIXED

1.942
- need to redesign the preferences
- repeat start barline.... location
- resetting of accidentals after time sig change
- include white versions of symbols (triangles, diamonds, etc.)- print reduction clips page - FIXED (sort of)
- creeping staves during system adjust with single line staves... FIXED
- flash beat 
- template file structure FIXED
- paste should become selected... DECIDED NOT TO...
- grace notes not transposed in change of clef...
- too many updates on scroll page
- preference overhall...
- use quartz DEBUG on doc setup
- support for Opus and InkPen2 fonts (check trill..)
- shift Images bug... (all images) FIXED
- fix UNDO after Shift Images - either make it work, or clear out the UNDO
- Sonata font positions of timeSignatures and eighth rest FIXED
- MusicKit 5.4.1...
- added new tremolo X circle square...

- (update page on change view size)
- text wrapping problem when not saving at 100%

1.951
- quicktime disabled when NA moves to background
- bug with flash measures not redrawing when front score changed.
- staff numbers updated in inspector pane
- clear staff types 
- check staff type on wrap...

- GUIDO paste is not updated and import was not working properly...
- GUIDO beaming was fixed...
- GUIDO rests...
- GUIDO a# imports..?

1.952
- added CMC Music paper size 9.5 X 12.5
- fixed discrepancy between Show Buttons menu item and preferences

1.953 (OS - 10.2 support)
- CMC paper 11 X 15...
- staff types includes various percussion configurations (in a view)
- Guido levels on export supported...
- import of GUIDO ties...
- import correct staff (graphics voice...)
- guido dynamics...

1.954-5-6 (new print layout view)
dulcimer panel
- 4 line wide staff...
- more duration (whole - dotted half)
- needs support for ties...
- font choices (thicker "+")
- numbers sitting on string - option
- variable stem lengths in preferences..
- tablature font added as a preference...
- (tie and slur tab.... added to both GUITAR AND TAB)
- selection color in lines, rects, lyrics, etc.
- autobeaming fixed - FIXED
- guitar panel added... FIXED
- make dashed tie... FIXED
- 1/4 tone transposition - FIXED
- GUIDO improvements (import)
- fix default stem lengths - FIXED
- flipping stems - beam positions.. FIXED
- paste problem across staves FIXED
- better page setup controls including greater number of staves.. FIXED
- slurtext FIXED
- transfer of extended characters.. FIXED
- GUIDO - fix beam and tie methods...
- fix read errors...
- doubled tempo map size (with scroll bars)

1.957
- guido notation/midi settings added
- playback map - different paths

1.960
- help redone and configured for Apple Help Viewer...
- help was moved inside the application bundle..
- support for midi banks (changes to preferences) connected to different devices
- support for quicktime and Midi at the same time
- banks added to Midi/QT setup
- new QT instrument chooser built - Apples stopped working... (and was a buggy modal dialog anyway)
- preference/graphics pane - some problems with radio buttons not being accessible
- added some more graphic prefs

1.962-1.970
- default stem lengths on 17thC notes
- MIDI Recorder overflow (>16 tracks) fixed
- multipage support added
(overview panel)
- check:
	printing (esp text) DONE
	preferences DONE
	multiple versions open... DONE
	ruler... DONE
	playback... (cross pages redraw..) DONE
	playback - switching screens during playback DONE
	page arrows... DONE
	overview update when using scrollbar - DONE
	shift selection DONE
	score selection DONE
	menu and button update DONE
	delete page DONE
	part extraction DONE
	check entry with all tools... highlighting is not correct... DONE
	move and arrow keys... with shift selection DONE
- toggle control panel tools, inspector from menu... DONE
- MaxMSP support - MIDI in background DONE
- passing of Max messages enabled. DONE
- panel for sending patch changes directly to MIDI synth DONE
- measure master bug... FIXED
- turn off MIDI preference should turn off MIDI... DONE
- shortcut for selection tool  DONE
- fixed bank offset problem (16) DONE	
- preference to not print patch changes... DONE
- centre text function DONE
- move button UNDO... DONE
- support for Swing font
- double-clicking of other file types loads the library... DONE
- graphics pasting at 200% (OK)
- lute tablature improvements (conversion to tab)

1.971
- 5/4 beat grouping fixed DONE
- velocities in copy/paste DONE
- preferences for articulation MIDI velocities DONE
- loading text libraries... DONE
- european number support (centimeters on page setup) DONE
- printing text bug fixed... DONE
- printing at percentage - reset size...  DONE

1.972-3
- fix dragging multiple selections...
- slur button...

1.974-5
- gliss across pages
- howardLock
1.976
- howardLock (working with chords)...
- dash size preference...
- tremolo adjustments..

1.977-8
- text moving fix (PDF files)

- beat groupings for C and C/

1.979
- revert to saved fixed... window

1.981

- stem adjustment in chords...
- insert rests in altered chords...
- paste should be selected..
- quartertones in QT
- panning in QT and MIDI
- playback adding pages... quartertone???
- add panning settings to Score document (MIDI data)
	1.990
	SonataStd font....
-- fontMap.h fontDefines.h
-- MusicKit upgrade

- guitar tab conversion
- line with text type
- check quickkeys undo...

1.993
EPS import support
fixed GUIDO paste
- lyric extended chars
- redraw on multipage FIXED
- line angle constrained with shift key

1.999...
- left click - not changing cursor back
- tiff along with EPS
- guitar tab conversion
- line with text type
- check quickkeys undo...
- align vertical order
- time sig changes - spine only.
- guido changes for paul
- check crashing bug during add / hide / show staves...
- check hide/show key signatures (wrong KS)
- beam on beat

Preferences...

accidental rule -- only applies to next note...
thickness of crescendo lines....

2.000 
- compiled with XCODE
- check redraw on entry with Multipage
- lyric extended chars...

- working on LOCKED SYSTEMS -------
warning....


HOWARD REQUESTS...
- check for start At measure (not larger than max) FIXED
- Remove all rests FIXED
- check rest completion (on insert rests) CHECKED...
- Edit Filter - select 1 voice only.. (for altering stem lengths)
- Locking System (stops all formatting)
- Enable screen buttons only when shift key is down (test..) Preference...
- Ruler indicators..
- Dotted lines FIXED
(shift keys restrict line angles) DONE...
- split slur button (and possibly other buttons)..
- 128th note input
dotted grid...


cursor adjustments should be check on different scales...

LOCK BUTTONS NOT COMPLETE FOR ALL FORMATTING

ADD MIDI TIME SIG AND TEMPO in SMF

Converting new controls
1) border type of box to NONE
2) add divider line and toggle button
3) remove X
4) move menu
5) Read TabControlView and TaggedBox
6) Connect Button action.. to TabControlView:showHideTab
7) connect Outlets.. taggedBox toggleButton and tabView in tabControlView
8) change spring (bottom) of TabControlView and Tabview (but not TaggedBox)
9) resize top of views

2.004
- niente circle added with shift key down..

3.003
- CHECK staff types changes across system

- pasting triplets (SD)
- new slur methods (5 points)
- quicktime extended instruments ??? (sound fonts)
- DLS and AS...

- fix preferences in AU
- check hotbuttons on score --- will disappear when score is closed
- prefs for inspector windows

- extraction is busted... check multiple files
- 
2.104
- dotted slurs
- menus
- auto save


2.108:
- midi files should save TEMPO changes


2.300
- universal binaries
- compile MusicKit
- MIDI recorder fixes
- PDF clipping fixed.??????
- printing page problem
- slur problem
- new staff appears in Midi setup
- interpolation bug
- SMF tempo options


2.317
- text boxes
- onscreen edit menu flip tie direction
- select next image routine
- slurs in extracted parts...

2.319
- split stems
- show timing after playback
- tuplet horizontal
- convert rests to graphic
- exact paste??
