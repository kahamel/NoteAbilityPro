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
/*********************************************************************/
#import "versionSettings.h"
#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>
#import <ApplicationServices/ApplicationServices.h>
/*********************************/
/*********************************/
/*********************************/
#import "RoutineCodes.h"
#import "undoCodes.h"
#import "buttonDefs.h"
#import "articDefs.h"
#import "dynamicDefs.h"
#import "ascii.h"
#import "Clements.h"
#import "NWImages.h"
#import "NWGlobals.h"
#import "NWCodes.h"
#import "NWdefs.h"
#import "NWSetup.h"
#import "noteDefs.h"

#import "NWTypes.h"

#import "NWImage.h"
#import "NWStaff.h"
#import "VABar.h"

#import "Owner.h"
#import "SystemKeySig.h"
#import "NWTimeSig.h"
#import "SystemTimeSig.h"
#import "MeasureNumber.h"
#import "MeasureInfo.h"

#import "ExtendedData.h"
#import "NWSubBeam.h"
#import "NWBeam.h"

#import "NWDynamics.h"
#import "NWArticulation.h"
#import "NWFermata.h"
#import "NWTuplet.h"
#import "NWNote.h"
#import "NWNathanNote.h"
#import "NWGraceNote.h"

#import "NWBarline.h"
#import "NWChord.h"
#import "NWGraceChord.h"
#import "NWGraceNathanNote.h"

#import "NWGraphics.h"
#import "NWImportGraphic.h"
#import "NWSlur.h"
#import "NWSlur5.h"
#import "NWCurve.h"
#import "KHTextView.h"
#import "NWText.h"
#import "NWDimText.h"
#import "NWMaxText.h"
#import "NWHeaderText.h"

#import "NWLyric.h"
#import "NWFiguredBass.h"
#import "NWRest.h"
#import "NWGraceRest.h"
#import "NWLute.h"
#import "NWMoveableAcc.h"
#import "NWMoveableArtic.h"
#import "NWMoveableBarline.h"
#import "NWMoveableBeam.h"
#import "NWMoveableTimeSig.h"
#import "NWMoveableTuplet.h"
#import "NWNull.h"
#import "NWOrnament.h"
#import "NWPatchChange.h"
#import "NWClef.h"
#import "NWMoveableClef.h"
#import "NWTab.h"
#import "NWExtendedPedal.h"

#import "GuidoTag.h"
#import "GuidoConverter.h"
#import "CsoundConverter.h"
#import "NoteWriterConverter.h"
#import "Preferences.h"
#import "MyPageLayout.h"
#import "PDFImageView.h"
#import "DLSController.h"
#import "TrackController.h"

#ifdef IIMPE_VERSION_1_0
#import "NWImportSound.h"
#import "NWImportBPF.h"
#endif

#import "Chooser.h"
#import "Controller.h"
#import "SystemButton.h"
#import "SystemButtonH.h"
#import "SystemButtonV.h"
#import "SysLabelButton.h"
#import "SystemShiftButton.h"
#import "NWBarline.h"
#import "NWSystemBarline.h"
#import "NWBrace.h"
#import "NWSystemBrace.h"
#import "StaffButton.h"
#import "MSpine.h"
#import "NWKeySig.h"
#import "NWMoveableKeySig.h"
#import "LyricButton.h"
#import "System.h"
#import "PageButtonH.h"
#import "PageButtonV.h"
#import "PageNumber.h"
#import "Page.h"
#import "PageView.h"
#import "ScoreView.h"
#import "MeasureMaster.h"
#import "Editor.h"

#import "SpineButton.h"
#import "BarlineButton.h"
#import "BeamView.h"
#import "BeatPoint.h"
#import "Beat.h"
#import "Clavier.h"
#import "ClefData.h"
#import "ClefPoint.h"
#import "ClefType.h"
#import "Converter.h"
#import "Extracter.h"
#import "Formatter.h"
#import "GuidePoint.h"
#import "ImageView.h"
#import "ImageView2.h"
#import "InspectorPanel.h"
#import "KeySigType.h"
#import "KeySigView.h"
#import "LayoutView.h"
#import "Measure.h"
#import "MidiFilter.h"
#import "MidiRecorder.h"
#import "MiniPageView.h"
#import "NAApp.h"

#import "ClefView.h"
#import "MNumView.h"
#import "OverView.h"
#import "PianoOctave.h"
#import "Player.h"
#import "SetupController.h"
#import "SmartSlider.h"
#import "StaffData.h"
#import "Transposer.h"
#import "TSView.h"
#import "Undo.h"
#import "Undoer.h"
#import "Utilities.h"
#import "SetupPanel.h"
#import "LyricPanel.h"

#import "MTSView.h"
#import "BeatGroupView.h"
#import "StaffSwitch.h"
#import "Scheduler.h"
#import "FontView.h"
#import "PrefMNumView.h"
#import "StaffView.h"
//#import "PDFImageView.h"
//#import "DLSController.h"
#import "AudioSystem.h"
#import "InstrumentsDataSource.h"

#ifdef NA_VERSION_3
#import "LockButton.h"
#import "FormatSystemButton.h"
#import "ScoreWindow.h"
#import "TaggedBox.h"
#import "TabControlView.h"
#import "ButtonView.h"
#import "ToolButtonView.h"
#import "SmallPopUpButton.h"
#import "TempView.h"
#import "StripedTableView.h"
#import "RollingButtonCell.h"
#endif

#import "NWPedalChange.h"
#import "NWImportBPF.h"
#import "BreakPointView.h"

#import "VelocityView.h"
#import "VelocityData.h"
#import "VelocityMeasure.h"
#import "NWFreeGraphic.h"
#import "PointData.h"


#import "MiniPageView2.h"
#import "InstrumentData.h"
#import "InstrumentController.h"
#import "QuickScoreController.h"
#import "EnsembleView.h"

#import "CypherView.h"
#import "CypherStruct.h"
#import "CypherSymbol.h"
#import "OrnStruct.h"
#import "SymbolView.h"
#import "NWCypher.h"

#import "AncientView.h"
#import "Drawer.h"
#import "glyphCodes.h"
#import "NWTremoloBeam.h"
#import "MIDIController.h"
#import "midiDefs.h"
#import "localStrings.h"
#import "AudioSystem.h"
#import "DLSController.h"
#import "NetConnector.h"
#import "TempoData.h"
#import "TempoView.h"
#import "OutputCapturer.h"
#import "AntescofoView.h"
#import "KHScore.h"
#import "KHPart.h"
#import "KHNote.h"
#import "MidiRecorderPanel.h"


#define CONTROLLER (Controller *)[NSApp delegate]
#define FORMATTER (Formatter *)[CONTROLLER formatter]
#define CONVERTER (Converter *)[CONTROLLER converter]
#define PLAYER (Player *)[CONTROLLER player]
#define EDITOR (Editor *)[CONTROLLER editor]
#define CHOOSER (Chooser *)[CONTROLLER chooser]
#define SCORE (ScoreView *)[CONTROLLER scoreView]
#define PREFS (Preferences *)[CONTROLLER getPreferences]
#define PREFERENCES (Preferences *)[CONTROLLER getPreferences]
#define UNDOER (Undoer *)[SCORE undoer]
#define DRAWER (Drawer *)[CONTROLLER drawer]

