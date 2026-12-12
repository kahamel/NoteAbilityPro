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

#import "NWAll.h"
#import "Clements.h"
#import "NWSubBeam.h"
/**************************/
//
/*
Replace the UndoObject with a list ([undoList lastObject])
both imageList and copyList should be part of the UndoObject
-- the procedure is:
when a change is made, a new Undo Object is created and it is added to
the end of the list.
When an undo initiated, the last Undo object is used to perform the undo
That object is removed and added to the Redo list.

If a redo is initiated, the last object in the redo list is used  to perform the
redo (undo) and the object is added to the end of the undo list

command Z = undo command Z = redo
*/


/**************************/
 
@implementation Undoer

@synthesize controller;
@synthesize saveBeamList;
/**************************/
static char *const undoText[NUM_UNDO] = {
	"No Undo", "Image Added", "Image Removed", "Paste", "Paste Removed", "Cut",
	"Cut Reinstated", "Image Moved", "Image Moved Back", "Delete",
	"Delete Reinstated", 
	
	"Change Size of Image", "Stem Flipped", "Tie Flipped",
	"Note Transposed", "Note Enharmonically Shifted", "Beam Removed",
	"Beam Reinstated", "Beam Added", "Beam Removed", "Accidental Changed", 
	
	"Tuplet Formed", "Tuplet Removed", "Notes Tied", "Notes Untied",
	"Tie Removed", "Tie Reinstated", "Merge Notes or Rests", 
	"Split Merged Notes or Rests", "Show Or Hide Tuplet Ratios", "Swallow Tie", 
	
	"Tie Reinstated", "Flip Tuplet Direction",
	"Hide or Show Tuplet", "Hide or Show Tuplet Bracket",
	"Hide or Show Ledger Lines", "Hide or Show Note Stem",
	"Hide or Show Accidental Brackets", "Change Playback Duration",
	"Change Velocity Values", "Restore Playback Duration",
	
	"Restore Velocity Values", "Adding/Removing Mute on Notes",
	"Show Time Signature", "Hide Time Signature", "Insertion", 
	"Remove Insertion", "Paste Over", "Remove Paste Over", 
	"Shift Images", "Remove Shift Images", 
	
	"Add Articulations", "Remove Articulations", "Remove Articulations", 	
	"Reinstate Articulations", "Change Articulations", 
	"Change Articulations Back", "Change Characteristics of Graphics", 
	"Change Line Characteristics", "Change Line Width", "Change Lyric Font",
	
	"Link Lyrics With Dash", "Unlink Lyrics", "Unlink Lyrics", 
	"Relink Lyrics with Dash", "Extend Underscore", 
	"Remove Underscore", "Remove Underscore", "Reinstate Underscore", 
	"Force Accidental", "Don't Force Accidental", 
	
	"Toggle Global Text", "Toggle Frame Text", 
	"Switch Voice", "Change Staff", 
	"Build Chord", "Split Chord", "Add Dot", 
	"Remove Dot", "Change Rhythm", "Change Notehead Type",
	
	"Remove Tuplet", "Reinstate Tuplet", "Shift Accidental", "Shift Dot", 
	"Add Grace Slash", "Remove Grace Slash", "Add Tremolo", "Remove Tremolo", 		
	"Adjust Tremolo", "Add This Tremolo", 
	
	"Build Measure Rests", "Remove Measure Rests", "Toggle Note Parentheses", 
	"Remove Graphic Clefs", "Reinstate Graphic Clefs", "Hide / Show Import Graphics", 
	"Straighten Beam", "Undo Beam Straighten", "Change To/From Music Ficta",
	
	"Convert Note Types","Show / Hide Accidentals","Transpose Playback Interval","Undo Playback Transpose","Cancel Transpose Interval","Undo Transpose Cancel",
	"Undo Gliss Notes","Redo Gliss Notes","Undo Change Gliss Type","Remove Glissandi", 
        "Reinstate Glissandi",
        
	"Shift Gliss Start Position", "Shift Gliss End Position", "Move Tuplet", "Add Fermata", "Remove Fermata",
	"Remove Fermata", "Reinstate Fermata", "Change Fermata Position", "Change Fermata Position Back",
	"Undo Cut In Shift", 
		
	"Redo Cut In Shift", "Undo Make Ties Dashed", "Redo Make Ties Dashed", "Undo Make Ties Solid", "Redo Make Ties Solid",
	"Change Beat Position", "Change Staff Label Position", "Change Staff Position", "Change System Horizontal Position", "Change System Vertical Position", 
		
	"Change Top Margin Position", "Change Bottom Margin Position", "Change Right Margin Position", 
	"Change Left Margin Position", "Change Lyric Position", "Convert To Graphic Notes", "Convert To Regular Notes",
	"Convert To Extended Notes", "Convert to Regular Notes", "Toggle Text Annotation",
		
	"Reset Extended Slurs", "Restore Extended Slurs", "Flip Slur Direction", "Undo Feathered Beam","Redo Feathered Beam",
	"Undo Clear Feathered Beams", "Redo Clear Feathered Beams", "Hide/Show Selected Rests", "Undo Halve Rythm", "Redo Halve Rhythm",
		
	"Undo Double Rythm", "Redo Double Rhythm", "Toggle Note Ratio", "Toggle Duration Bar", "Undo Oval around Text",
	"Undo Articifical Harmonic", "Redo Artificial Harmonic", "Toggle Crescendo Niente", "Change Trill Accidental", "Revert Trill Accidental",
	"Undo Beam Extension", "Redo Beam Extension", "Undo Clear Beam Extension", "Redo Clear Beam Extension",
	"Undo Remove Pedal Markers", "Redo Remove Pedal Markers", "Undo Add Pedal Marker", "Redo Add Pedal Marker", "Undo Pedal Type,", "Redo Pedal Type", 	"Undo Straighten Cresc", "Redo Straighten Cresc", "Undo Tuning Change"

};


/**************************/
- (id)init
{
	self = [super init];
    if (self) {
        undoList = [[NSMutableArray alloc] initWithCapacity:4];
        saveBeamList = [[NSMutableArray alloc] initWithCapacity:16];
        currentUndoPos = 0;
    }
	return self;
}
/**************************/
- (void)setController:(Controller *)theController
{
	controller = theController;
}
/**************************/
- (id)lastScore
{
//    return [[undoList objectAtIndex:currentUndoPos] score];
    return score;
}
/**************************/
// this is the routine that is called for and UNDO
- (void)redoLast
{
    if (currentUndoPos > 0) {
        currentUndoPos--;
        if (![self chooseUndo]) {
            currentUndoPos++;
        }
    }
    [[score undoOutlet] setEnabled:YES];
    [[controller undoMenu] setEnabled:YES];
    [[controller controllerUndoOutlet] setEnabled:YES];
    if (currentUndoPos <= 0) {
        [[score redoOutlet] setEnabled:NO];
        [[controller controllerRedoOutlet] setEnabled:NO];
        [[controller redoMenu] setEnabled:NO];
    }
}
/**************************/
- (void)undoLast
{
    if ([undoList count] > currentUndoPos) {
        if ([self chooseUndo]) {
            currentUndoPos++;
        }
    }
    [[score redoOutlet] setEnabled:YES];
    [[controller controllerRedoOutlet] setEnabled:YES];
    [[controller redoMenu] setEnabled:YES];
    if (currentUndoPos >= [undoList count]) {
        [[score undoOutlet] setEnabled:NO];
        [[controller controllerUndoOutlet] setEnabled:NO];
        [[controller undoMenu] setEnabled:NO];
    }
}
/**************************/
- (BOOL)chooseUndo
{
    Undo *undoObject;
    NSMutableArray *imageList;
    NSMutableArray *copyList;
    undoObject = [undoList objectAtIndex:currentUndoPos];  //remove retain
    imageList = [undoObject imageList];
    copyList = [undoObject copyList];
    
//    NSLog(@"CHOOSE UNDO %d %d", currentUndoPos, [undoObject undoType]);

    if (score) {
        [controller setActivity:UNDO];
        switch ([undoObject undoType]) {
            case NO_UNDO: break;
            case ADD_IMAGE: 
                    [self undoImageProc:imageList :copyList]; break;
            case REMOVE_IMAGE:
                    [self redoImageProc:imageList :copyList]; break;
            case ADD_PASTE:
                    [self undoPasteProc:imageList :copyList]; break;
            case REMOVE_PASTE: 
                    [self redoPasteProc:imageList :copyList]; break;
            case CUT_IMAGE: 
                    [self undoCutProc:imageList :copyList]; break;
            case UNCUT_IMAGE: 
                    [self redoCutProc:imageList :copyList]; break;
            case MOVE_IMAGE: 
                    [self undoMoveProc:imageList :copyList]; break;
            case UNMOVE_IMAGE: 
                    [self redoMoveProc:imageList :copyList]; break;
            case DELETE_IMAGE: 
                    [self undoCutProc:imageList :copyList]; break;
            case UNDELETE_IMAGE: 
                    [self redoCutProc:imageList :copyList]; break;
            case CHANGE_SIZE: 
                    [self undoChangeSizeProc:imageList :copyList]; break;
            case FLIP_STEMS: 
                    [self undoFlipStemsProc:imageList :copyList]; break;
            case FLIP_TIES: 
                    [self undoFlipTiesProc:imageList :copyList]; break;
            case TRANSPOSE_NOTES: 
                    [self undoTransposeProc:imageList :copyList]; break;
            case ENHARMONIC_SHIFT: 
                    [self undoEnharmonicProc:imageList :copyList]; break;
            case REMOVE_BEAM: 
                    [self undoUnbeamProc:imageList :copyList]; break;
            case UNREMOVE_BEAM: 
                    [self redoUnbeamProc:imageList :copyList]; break;
            case ADD_BEAM: 
                    [self undoBeamProc:imageList :copyList]; break;
            case UNADD_BEAM: 
                    [self redoBeamProc:imageList :copyList]; break;
            case CHANGE_ACCIDENTAL:
                    [self undoAccidentalProc:imageList :copyList]; break;
            case FORM_TUPLET:
                    [self undoFormTupletProc:imageList :copyList]; break;
            case UNFORM_TUPLET:
                    [self redoFormTupletProc:imageList :copyList]; break;
            case TIE_NOTES:
                    [self undoTieNotesProc:imageList :copyList]; break;
            case UNTIE_NOTES:
                    [self redoTieNotesProc:imageList :copyList]; break;
            case REMOVE_TIES:
                    [self undoRemoveTieProc:imageList :copyList]; break;
            case UNREMOVE_TIES:
                    [self redoRemoveTieProc:imageList :copyList]; break;
            case MERGE_NOTES:
                    [self undoMergeProc:imageList :copyList]; break;
            case UNMERGE_NOTES:
                    [self redoMergeProc:imageList :copyList]; break;
            case TOGGLE_RATIO:
                    [self undoToggleProc:imageList :copyList]; break;
            case SWALLOW_TIES:
                    [self swallowTiesProc:imageList :copyList]; break;
            case UNSWALLOW_TIES:
                    [self unSwallowTiesProc:imageList :copyList]; break;
            case FLIP_TUPLET:
                    [self flipTupletProc:imageList :copyList]; break;
            case HIDE_TUPLET:
                    [self hideTupletProc:imageList :copyList]; break;
            case HIDE_BRACKET:
                    [self hideBracketProc:imageList :copyList]; break;
            case HIDE_LEDGERS:
                    [self hideLedgersProc:imageList :copyList]; break;
            case HIDE_STEMS:
                    [self hideStemsProc:imageList :copyList]; break;
            case HIDE_ACC_BRACKETS:
                    [self hideAccBracketProc:imageList :copyList]; break;
            case UNDO_RELDUR:
                    [self undoRelDurProc:imageList :copyList]; break;
            case UNDO_VELOCITY:
                    [self undoVelocityProc:imageList :copyList]; break;
            case UNDO_MUTENOTES:
                    [self undoMuteNotesProc:imageList :copyList]; break;
            case REDO_RELDUR:
                    [self undoRelDurProc:imageList :copyList]; break;
            case REDO_VELOCITY:
                    [self undoVelocityProc:imageList :copyList]; break;		
            case UNDO_SHOWTIME:
                    [self undoShowTimeProc:imageList :copyList]; break;		
            case UNDO_HIDETIME:
                    [self undoHideTimeProc:imageList :copyList]; break;		
            case UNDO_ADDARTIC:
                    [self undoAddArticProc:imageList :copyList]; break;		
            case REDO_ADDARTIC:
                    [self redoAddArticProc:imageList :copyList]; break;		
            case UNDO_REMOVEARTIC:
                    [self undoRemoveArticProc:imageList :copyList]; break;		
            case REDO_REMOVEARTIC:
                    [self redoRemoveArticProc:imageList :copyList]; break;		
            case UNDO_CHANGEARTIC:
                    [self undoChangeArticProc:imageList :copyList]; break;		
            case REDO_CHANGEARTIC:
                    [self undoChangeArticProc:imageList :copyList]; break;		
            case 	UNDO_CHANGEGRAPHICS:
                    [self undoChangeGraphicsProc:imageList :copyList]; break;		
            case 	UNDO_CHANGELINES:
                    [self undoChangeLinesProc:imageList :copyList]; break;		
            case 	UNDO_LINEWIDTH:
                    [self undoLineWidthProc:imageList :copyList]; break;		
            case 	UNDO_LYRICFONT:
                    [self undoLyricFontProc:imageList :copyList]; break;		
            case 	UNDO_LINKLYRICS:
                    [self undoLinkLyricProc:imageList :copyList]; break;		
            case 	REDO_LINKLYRICS:
                    [self redoLinkLyricProc:imageList :copyList]; break;		
            case 	UNDO_UNLINKLYRICS:
                    [self undoUnLinkLyricProc:imageList :copyList]; break;		
            case 	REDO_UNLINKLYRICS:
                    [self redoUnLinkLyricProc:imageList :copyList]; break;		
            case 	UNDO_EXTENDLYRICS:
                    [self undoExtendLyricProc:imageList :copyList]; break;		
            case 	REDO_EXTENDLYRICS:
                    [self redoExtendLyricProc:imageList :copyList]; break;		
            case 	UNDO_UNEXTENDLYRICS:
                    [self undoUnExtendLyricProc:imageList :copyList]; break;		
            case 	REDO_UNEXTENDLYRICS:
                    [self redoUnExtendLyricProc:imageList :copyList]; break;		
            case 	UNDO_FORCEACC:
                    [self undoForceAccProc:imageList :copyList]; break;		
            case 	UNDO_UNFORCEACC:
                    [self undoUnForceAccProc:imageList :copyList]; break;		
            case GLOBAL_TEXT:
                    [self undoGlobalTextProc:imageList :copyList]; break;
            case FRAME_TEXT:
                    [self undoFrameTextProc:imageList :copyList]; break;
            case SWITCH_VOICE:
                    [self undoSwitchVoiceProc:imageList :copyList]; break;
            case CHANGE_STAFF:
                    [self undoChangeStaffProc:imageList :copyList]; break;
            case BUILD_CHORD:
                    [self undoBuildChordProc:imageList :copyList]; break;
            case UNBUILD_CHORD:
                    [self redoBuildChordProc:imageList :copyList]; break;
            case ADD_DOT:
                    [self addDotProc:imageList :copyList]; break;
            case REMOVE_DOT:
                    [self removeDotProc:imageList :copyList]; break;
            case CHANGE_RHYTHM:
                    [self changeRhythmProc:imageList :copyList]; break;
            case CHANGE_NOTEHEAD:
                    [self changeNoteheadProc:imageList :copyList]; break;
            case REMOVE_TUPLET:
                    [self removeTupletProc:imageList :copyList]; break;
            case ADD_TUPLET:
                    [self addTupletProc:imageList :copyList]; break;
            case SHIFT_ACCIDENTAL:
                    [self shiftAccidentalProc:imageList :copyList]; break;
            case SHIFT_DOT:
                    [self shiftDotProc:imageList :copyList]; break;
            case ADD_SLASH:
                    [self addSlashProc:imageList :copyList]; break;
            case REMOVE_SLASH:
                    [self removeSlashProc:imageList :copyList]; break;
            case ADD_TREMOLO:
                    [self addTremoloProc:imageList :copyList]; break;
            case REMOVE_TREMOLO:
                    [self removeTremoloProc:imageList :copyList]; break;
            case ADJUST_TREMOLO:
                    [self adjustTremoloProc:imageList :copyList]; break;
            case FORCE_TREMOLO:
                    [self forceTremoloProc:imageList :copyList]; break;
            case BUILD_MRESTS:
                    [self buildMRestsProc:imageList :copyList]; break;
            case UNBUILD_MRESTS:
                    [self unbuildMRestsProc:imageList :copyList]; break;
            case HIDE_NOTE_BRACKETS:
                    [self hideNoteBracketProc:imageList :copyList]; break;			
            case REMOVE_GRAPHIC_CLEF:
                    [self removeGClefProc:imageList :copyList]; break;
            case REINSTATE_GRAPHIC_CLEF:
                    [self reinstateGClefProc:imageList :copyList]; break;
                    case TOGGLE_GRAPHICS:
                    [self toggleGraphicsProc:imageList :copyList]; break;
            case STRAIGHTEN_BEAM:
                    [self straightenBeamProc:imageList :copyList]; break;
            case UNSTRAIGHTEN_BEAM:
                    [self unstraightenBeamProc:imageList :copyList]; break;
            case TOGGLE_FICTA:
                    [self toggleFictaProc:imageList :copyList]; break;
            case CONVERT_IMAGES:
                    [self convertImagesProc:imageList :copyList]; break;
            case SHOW_ACCIDENTAL:
                    [self showAccidentalProc:imageList :copyList]; break;
            case UNDO_TRANSPOSE_PLAYBACK:
            case REDO_TRANSPOSE_PLAYBACK:
                    [self undoTransposePlaybackProc:imageList :copyList]; break;
            case UNDO_CANCEL_TRANSPOSE:
					[self undoCancelTransposeProc:imageList :copyList]; break;
            case REDO_CANCEL_TRANSPOSE:
					[self redoCancelTransposeProc:imageList :copyList]; break;
            case UNDO_GLISSNOTES:
                    [self undoGlissNotesProc:imageList :copyList]; break;
            case REDO_GLISSNOTES:
                    [self redoGlissNotesProc:imageList :copyList]; break;
            case UNDO_CHANGEGLISS:
                    [self undoChangeGlissProc:imageList :copyList]; break;
            case UNDO_REMOVEGLISS:
                    [self undoRemoveGlissProc:imageList :copyList]; break;
            case REDO_REMOVEGLISS:
                    [self redoRemoveGlissProc:imageList :copyList]; break;
            case SHIFT_GLISS_START:
                    [self shiftGlissStartProc:imageList :copyList]; break;
            case SHIFT_GLISS_END:
                    [self shiftGlissEndProc:imageList :copyList]; break;
            case UNDO_ADDFERMATA:
                    [self undoAddFermataProc:imageList :copyList]; break;		
            case REDO_ADDFERMATA:
                    [self redoAddFermataProc:imageList :copyList]; break;		
            case UNDO_REMOVEFERMATA:
                    [self undoRemoveFermataProc:imageList :copyList]; break;		
            case REDO_REMOVEFERMATA:
                    [self redoRemoveFermataProc:imageList :copyList]; break;		
            case UNDO_CHANGEFERMATA:
                    [self undoChangeFermataProc:imageList :copyList]; break;		
            case REDO_CHANGEFERMATA:
                    [self undoChangeFermataProc:imageList :copyList]; break;		
            case CUT_SHIFT: 
                    [self undoCutShiftProc:imageList :copyList]; break;
            case UNCUT_SHIFT: 
                    [self redoCutShiftProc:imageList :copyList]; break;
            case UNDO_DOTTEDTIES: 
                    [self undoDottedTiesProc:imageList :copyList]; break;
            case REDO_DOTTEDTIES: 
                    [self redoDottedTiesProc:imageList :copyList]; break;
            case UNDO_SOLIDTIES: 
                    [self undoSolidTiesProc:imageList :copyList]; break;
            case REDO_SOLIDTIES: 
                    [self redoSolidTiesProc:imageList :copyList]; break;
            case CHANGE_BEAT_POS: 
                    [self undoChangeBeatProc:imageList :copyList]; break;
            case CHANGE_STAFF_POS: 
                    [self undoChangeStaffPosProc:imageList :copyList]; break;
            case CHANGE_LYRIC_POS: 
                    [self undoChangeLyricPosProc:imageList :copyList]; break;
            case CHANGE_SYSH_POS:
                    [self undoChangeSysHPosProc:imageList :copyList]; break;
            case CHANGE_SYSV_POS: 
                    [self undoChangeSysVPosProc:imageList :copyList]; break;
            case CHANGE_PAGET_POS: 
                    [self undoChangePageTPosProc:imageList :copyList]; break;
            case CHANGE_PAGEB_POS: 
                    [self undoChangePageBPosProc:imageList :copyList]; break;
            case CHANGE_PAGER_POS: 
                    [self undoChangePageRPosProc:imageList :copyList]; break;
            case CHANGE_PAGEL_POS: 
                    [self undoChangePageLPosProc:imageList :copyList]; break;
            case CHANGE_SYS_LABEL_POS: 
                    [self undoChangeSysLabelPosProc:imageList :copyList]; break;
            case CHANGE_TO_GRAPHIC: 
				[self undoChangeToGraphicProc:imageList :copyList]; break;
            case CHANGE_TO_REGULAR: 
				[self undoChangeToRegularProc:imageList :copyList]; break;
            case CONVERT_TO_EXTENDED: 
				[self undoConvertToExtendedProc:imageList :copyList]; break;
            case CONVERT_TO_REGULAR: 
				[self undoConvertToRegularProc:imageList :copyList]; break;
            case ANNOTATION_TEXT: 
				[self undoAnnotationTextProc:imageList :copyList]; break;
			case CLEAR_SMARTSLUR:
				[self undoClearSlurProc:imageList :copyList]; break;				
			case RESTORE_SMARTSLUR:
				[self redoClearSlurProc:imageList :copyList]; break;				
			case FLIP_SLUR:
				[self undoFlipSlurProc:imageList :copyList]; break;				
			case UNDO_FEATHER:
				[self undoFeatherProc:imageList :copyList]; break;				
			case REDO_FEATHER:
				[self redoFeatherProc:imageList :copyList]; break;				
			case CLEAR_FEATHER:
				[self undoClearFeatherProc:imageList :copyList]; break;				
			case REINSTATE_FEATHER:
				[self redoClearFeatherProc:imageList :copyList]; break;				
            case HIDE_RESTS:
				[self undoHideRestsProc:imageList :copyList]; break;
			case UNDO_HALF_RHYTHM:
				[self undoHalfRhythmProc:imageList :copyList]; break;
			case REDO_HALF_RHYTHM:
				[self redoHalfRhythmProc:imageList :copyList]; break;
			case UNDO_DOUBLE_RHYTHM:
				[self undoDoubleRhythmProc:imageList :copyList]; break;
			case REDO_DOUBLE_RHYTHM:
				[self redoDoubleRhythmProc:imageList :copyList]; break;
            case TOGGLE_NOTE_RATIO:
				[self undoToggleNoteProc:imageList :copyList]; break;
            case TOGGLE_DURATIONBAR:
				[self toggleDurationBarProc:imageList :copyList]; break;
			case OVAL_TEXT:
				[self undoOvalTextProc:imageList :copyList]; break;
			case UNDO_ARTIFICIALHARMONIC:
				[self undoArtHarmProc:imageList :copyList]; break;
			case REDO_ARTIFICIALHARMONIC:
				[self redoArtHarmProc:imageList :copyList]; break;
			case TOGGLE_NIENTE:
				[self undoNienteProc:imageList :copyList]; break;
			case CHANGE_TRILLACC:
				[self undoTrillAccProc:imageList :copyList]; break;
			case REVERT_TRILLACC:
				[self redoTrillAccProc:imageList :copyList]; break;
			case UNDO_EXTEND_BEAM:
				[self undoExtendBeamProc:imageList :copyList]; break;
			case REDO_EXTEND_BEAM:
				[self redoExtendBeamProc:imageList :copyList]; break;
			case UNDO_CLEAR_EXTEND_BEAM:
				[self undoClearExtendBeamProc:imageList :copyList]; break;
			case REDO_CLEAR_EXTEND_BEAM:
				[self redoClearExtendBeamProc:imageList :copyList]; break;
			case UNDO_PEDAL_MARKERS:
				[self undoPedalMarkersProc:imageList :copyList]; break;
			case REDO_PEDAL_MARKERS:
				[self redoPedalMarkersProc:imageList :copyList]; break;
			case UNDO_ADD_PEDAL_MARKER:
				[self undoAddPedalProc:imageList :copyList]; break;
			case REDO_ADD_PEDAL_MARKER:
				[self redoAddPedalProc:imageList :copyList]; break;
			case UNDO_PEDAL_TYPE:
				[self undoPedalTypeProc:imageList :copyList]; break;
			case REDO_PEDAL_TYPE:
				[self redoPedalTypeProc:imageList :copyList]; break;
			case UNDO_STRAIGHTEN_CRESC:
				[self undoStraightenCrescProc:imageList :copyList]; break;
			case REDO_STRAIGHTEN_CRESC:
				[self redoStraightenCrescProc:imageList :copyList]; break;
            case UNDO_TUNING:
                [self undoTuningProc:imageList :copyList]; break;
			default: break;
        }
        [controller setActivity:NULL_ACTIVITY];
        return YES;
    }
    return NO;
}
/**************************/
- (void)undoStraightenCrescProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	float cmid, y2;
	int steps2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == CRESC && [oldImage routineCode] == CRESC) {
			y2 = [newImage y2];
			cmid = [newImage crescMidY];
			steps2 = [newImage steps2];
			
			[newImage setCrescMidY:[oldImage crescMidY]];
			[newImage sety2:[oldImage y2]];
			[newImage setSteps2:[oldImage steps2]];
			
			[oldImage setCrescMidY:cmid];
			[oldImage sety2:y2];
			[oldImage setSteps2:steps2];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_STRAIGHTEN_CRESC];
    [self setUndoText:REDO_STRAIGHTEN_CRESC];
}
/**************************/
- (void)redoStraightenCrescProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	float cmid, y2;
	int steps2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == CRESC && [oldImage routineCode] == CRESC) {
			y2 = [newImage y2];
			cmid = [newImage crescMidY];
			steps2 = [newImage steps2];
			
			[newImage setCrescMidY:[oldImage crescMidY]];
			[newImage sety2:[oldImage y2]];
			[newImage setSteps2:[oldImage steps2]];
			
			[oldImage setCrescMidY:cmid];
			[oldImage sety2:y2];
			[oldImage setSteps2:steps2];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_STRAIGHTEN_CRESC];
    [self setUndoText:UNDO_STRAIGHTEN_CRESC];
}

/**************************/
- (void)undoPedalTypeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	int pType;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == EXTENDED_PEDAL && [oldImage routineCode] == EXTENDED_PEDAL) {
			pType = [newImage pedalType];
			[newImage setPedalType:[oldImage pedalType]];
			[oldImage setPedalType:pType];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_PEDAL_TYPE];
    [self setUndoText:REDO_PEDAL_TYPE];
}
/**************************/
- (void)redoPedalTypeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	int pType;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == EXTENDED_PEDAL && [oldImage routineCode] == EXTENDED_PEDAL) {
			pType = [oldImage pedalType];
			[oldImage setPedalType:[newImage pedalType]];
			[newImage setPedalType:pType];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_PEDAL_TYPE];
    [self setUndoText:UNDO_PEDAL_TYPE];
}
/**************************/
/**************************/
- (void)undoAddPedalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	NSMutableArray *pList;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == EXTENDED_PEDAL && [oldImage routineCode] == EXTENDED_PEDAL) {
			pList = [[newImage pointList] mutableCopy];
			[newImage copyPointList:[oldImage pointList]];
			[oldImage copyPointList:pList];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_ADD_PEDAL_MARKER];
    [self setUndoText:REDO_ADD_PEDAL_MARKER];
}
/**************************/
- (void)redoAddPedalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	NSMutableArray *pList;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == EXTENDED_PEDAL && [oldImage routineCode] == EXTENDED_PEDAL) {
			pList = [[oldImage pointList] mutableCopy];
			[oldImage copyPointList:[newImage pointList]];
			[newImage copyPointList:pList];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_ADD_PEDAL_MARKER];
    [self setUndoText:UNDO_ADD_PEDAL_MARKER];
}
/**************************/
- (void)undoPedalMarkersProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	NSMutableArray *pList;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == EXTENDED_PEDAL && [oldImage routineCode] == EXTENDED_PEDAL) {
			pList = [newImage pointList];
			[newImage copyPointList:[oldImage pointList]];
			[oldImage copyPointList:pList];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_PEDAL_MARKERS];
    [self setUndoText:REDO_PEDAL_MARKERS];
}
/**************************/
- (void)redoPedalMarkersProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	NSMutableArray *pList;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == EXTENDED_PEDAL && [oldImage routineCode] == EXTENDED_PEDAL) {
			pList = [oldImage pointList];
			[oldImage copyPointList:[newImage pointList]];
			[newImage copyPointList:pList];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_PEDAL_MARKERS];
    [self setUndoText:REDO_PEDAL_MARKERS];
}
/**************************/
- (void)undoClearExtendBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	int bLeft, bRight;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == BEAM && [oldImage routineCode] == BEAM) {
			bLeft = [newImage beamExtensionLeft];
			bRight = [newImage beamExtensionRight];
			[newImage setBeamExtensionLeft:[oldImage beamExtensionLeft]];
			[newImage setBeamExtensionRight:[oldImage beamExtensionRight]];
			[oldImage setBeamExtensionLeft:bLeft];
			[oldImage setBeamExtensionRight:bRight];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_CLEAR_EXTEND_BEAM];
    [self setUndoText:REDO_CLEAR_EXTEND_BEAM];
}
/**************************/
- (void)redoClearExtendBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	int bLeft, bRight;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == BEAM && [oldImage routineCode] == BEAM) {
			bLeft = [oldImage beamExtensionLeft];
			bRight = [oldImage beamExtensionRight];
			[oldImage setBeamExtensionLeft:[newImage beamExtensionLeft]];
			[oldImage setBeamExtensionRight:[newImage beamExtensionRight]];
			[newImage setBeamExtensionLeft:bLeft];
			[newImage setBeamExtensionRight:bRight];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_CLEAR_EXTEND_BEAM];
    [self setUndoText:UNDO_CLEAR_EXTEND_BEAM];
}
/**************************/
- (void)undoExtendBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	int bLeft, bRight;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == BEAM && [oldImage routineCode] == BEAM) {
			bLeft = [newImage beamExtensionLeft];
			bRight = [newImage beamExtensionRight];
			[newImage setBeamExtensionLeft:[oldImage beamExtensionLeft]];
			[newImage setBeamExtensionRight:[oldImage beamExtensionRight]];
			[oldImage setBeamExtensionLeft:bLeft];
			[oldImage setBeamExtensionRight:bRight];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_EXTEND_BEAM];
    [self setUndoText:REDO_EXTEND_BEAM];
}
/**************************/
- (void)redoExtendBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	int bLeft, bRight;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == BEAM && [oldImage routineCode] == BEAM) {
			bLeft = [oldImage beamExtensionLeft];
			bRight = [oldImage beamExtensionRight];
			[oldImage setBeamExtensionLeft:[newImage beamExtensionLeft]];
			[oldImage setBeamExtensionRight:[newImage beamExtensionRight]];
			[newImage setBeamExtensionLeft:bLeft];
			[newImage setBeamExtensionRight:bRight];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_EXTEND_BEAM];
    [self setUndoText:UNDO_EXTEND_BEAM];
}

/**************************/
- (void)undoTrillAccProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
	int trillVal;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == TRILL && [oldImage routineCode] == TRILL) {
			trillVal = [newImage dashLineType];
			[newImage setTrillAccidental:[oldImage dashLineType]];
			[oldImage setTrillAccidental:trillVal];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REVERT_TRILLACC];
    [self setUndoText:REVERT_TRILLACC];
}
/**************************/
- (void)redoTrillAccProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
	int trillVal;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
		if ([newImage routineCode] == TRILL && [oldImage routineCode] == TRILL) {
			trillVal = [oldImage dashLineType];
			[oldImage setTrillAccidental:[newImage dashLineType]];
			[newImage setTrillAccidental:trillVal];
		}
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:CHANGE_TRILLACC];
    [self setUndoText:CHANGE_TRILLACC];
}
/**************************/
- (void)undoNienteProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == CRESC) {
            [image setHasNiente:![image hasNiente]];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:TOGGLE_NIENTE];
    [self setUndoText:TOGGLE_NIENTE];
}

/**************************/
- (void)undoArtHarmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	NSEnumerator *enum1 = [imageList objectEnumerator];
    id newImage;
   	[[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
         while ((newImage = [enum1 nextObject])) {
            if (isAnyNote([newImage routineCode])) {
                if ([newImage chord]) [[newImage chord] removeArtificialHarmonic];
			}
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_ARTIFICIALHARMONIC];
    [self setUndoText:REDO_ARTIFICIALHARMONIC];
}	
/**************************/
- (void)redoArtHarmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	NSEnumerator *enum1 = [imageList objectEnumerator];
    id newImage;
   	[[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
		while ((newImage = [enum1 nextObject])) {
            if (isAnyNote([newImage routineCode])) {
                if ([newImage chord]) [[newImage chord] setArtificialHarmonic];
			}
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
	[[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_ARTIFICIALHARMONIC];
    [self setUndoText:UNDO_ARTIFICIALHARMONIC];
}	
/**************************/
- (void)undoHalfRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveRCode;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrRest([newImage routineCode])) {
                saveRCode = [newImage routineCode];
                [newImage setRoutineCode:[oldImage routineCode]];
                [newImage recalcDuration];
                [oldImage setRoutineCode:saveRCode];
				[[controller editor] quickUnbeam:newImage];
            }
        }
    }
	[[controller editor] beamOnBeatUsing:imageList inScore:score];
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_HALF_RHYTHM];
    [self setUndoText:REDO_HALF_RHYTHM];
}
/**************************/
- (void)redoHalfRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveRCode;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrRest([newImage routineCode])) {
                saveRCode = [oldImage routineCode];
                [oldImage setRoutineCode:[newImage routineCode]];
                [oldImage recalcDuration];
                [newImage setRoutineCode:saveRCode];
				[[controller editor] quickUnbeam:oldImage];
            }
        }
    }
	[[controller editor] beamOnBeatUsing:imageList inScore:score];
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_HALF_RHYTHM];
    [self setUndoText:UNDO_HALF_RHYTHM];
}
/**************************/
- (void)undoDoubleRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveRCode;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrRest([newImage routineCode])) {
                saveRCode = [newImage routineCode];
                [newImage setRoutineCode:[oldImage routineCode]];
                [newImage recalcDuration];
                [oldImage setRoutineCode:saveRCode];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_DOUBLE_RHYTHM];
    [self setUndoText:REDO_DOUBLE_RHYTHM];
}
/**************************/
- (void)redoDoubleRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveRCode;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrRest([newImage routineCode])) {
                saveRCode = [oldImage routineCode];
                [oldImage setRoutineCode:[newImage routineCode]];
                [oldImage recalcDuration];
                [newImage setRoutineCode:saveRCode];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_DOUBLE_RHYTHM];
    [self setUndoText:UNDO_DOUBLE_RHYTHM];
}

/**************************/
- (void)undoHideRestsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isAnyRest([image routineCode])) {
            [image toggleRest];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:HIDE_RESTS];
    [self setUndoText:HIDE_RESTS];
}

/**************************/
- (void)undoClearFeatherProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id oldImage, newImage;
	int fType;
	NSEnumerator *enum1, *enum2;
	NSMutableArray *tempArray = [NSMutableArray arrayWithCapacity:2];
    if ([imageList count]) {
		enum1 = [imageList objectEnumerator];
		enum2 = [copyList objectEnumerator];
		while ((newImage = [enum1 nextObject])) {
			oldImage = [enum2 nextObject];
			if (newImage && oldImage) {
				if (([newImage isKindOfClass:[NWSubBeam class]]) &&
					[oldImage isKindOfClass:[NWSubBeam class]]) {
					fType = [oldImage featherType];
					[oldImage setFeatherType:0];
					[newImage setFeatherType:fType];
					[tempArray addObject:[newImage masterBeam]];
				}
			}
        }
		
		[[controller editor] setEraseRect:tempArray inScore:score];
        [[controller editor] setRedrawMeasures:tempArray inScore:score];
		[tempArray removeAllObjects];
    }
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REINSTATE_FEATHER];
    [self setUndoText:REINSTATE_FEATHER];
}
/**************************/
- (void)redoClearFeatherProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id newImage, oldImage;
	NSEnumerator *enum1, *enum2;
	int fType;
	NSMutableArray *tempArray = [NSMutableArray arrayWithCapacity:2];
    if ([imageList count]) {
		enum1 = [imageList objectEnumerator];
		enum2 = [copyList objectEnumerator];
		while ((newImage = [enum1 nextObject])) {
			oldImage = [enum2 nextObject];
			if (newImage && oldImage) {
				if (([newImage isKindOfClass:[NWSubBeam class]]) &&
					[oldImage isKindOfClass:[NWSubBeam class]]) {
					fType = [newImage featherType];
					[newImage setFeatherType:0];
					[oldImage setFeatherType:fType];	
					[tempArray addObject:[newImage masterBeam]];
				}
			}
        }
		[[controller editor] setEraseRect:tempArray inScore:score];
		[[controller editor] setRedrawMeasures:tempArray inScore:score];
		[tempArray removeAllObjects];
	}
	[[undoList objectAtIndex:currentUndoPos] setUndoType:CLEAR_FEATHER];
    [self setUndoText:CLEAR_FEATHER];
}
/**************************/
- (void)undoFeatherProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id oldImage, newImage;
	int fType;
	NSEnumerator *enum1, *enum2;
	NSMutableArray *tempArray = [NSMutableArray arrayWithCapacity:2];
    if ([imageList count]) {
		enum1 = [imageList objectEnumerator];
		enum2 = [copyList objectEnumerator];
		while ((newImage = [enum1 nextObject])) {
			oldImage = [enum2 nextObject];
			if (newImage && oldImage) {
				if (([newImage isKindOfClass:[NWSubBeam class]]) &&
					[oldImage isKindOfClass:[NWSubBeam class]]) {
					fType = [newImage featherType];
					[newImage setFeatherType:[oldImage featherType]];
					[oldImage setFeatherType:fType];
					[tempArray addObject:[newImage masterBeam]];
				}
			}
        }
		
		[[controller editor] setEraseRect:tempArray inScore:score];
        [[controller editor] setRedrawMeasures:tempArray inScore:score];
		[tempArray removeAllObjects];
    }
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_FEATHER];
    [self setUndoText:REDO_FEATHER];
}
/**************************/
- (void)redoFeatherProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id newImage, oldImage;
	NSEnumerator *enum1, *enum2;
	int fType;
	NSMutableArray *tempArray = [NSMutableArray arrayWithCapacity:2];
    if ([imageList count]) {
		enum1 = [imageList objectEnumerator];
		enum2 = [copyList objectEnumerator];
		while ((newImage = [enum1 nextObject])) {
			oldImage = [enum2 nextObject];
			if (newImage && oldImage) {
				if (([newImage isKindOfClass:[NWSubBeam class]]) &&
					[oldImage isKindOfClass:[NWSubBeam class]]) {
					fType = [oldImage featherType];
					[oldImage setFeatherType:[newImage featherType]];
					[newImage setFeatherType:fType];	
					[tempArray addObject:[newImage masterBeam]];
				}
			}
        }
		[[controller editor] setEraseRect:tempArray inScore:score];
		[[controller editor] setRedrawMeasures:tempArray inScore:score];
		[tempArray removeAllObjects];
	}
	[[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_FEATHER];
    [self setUndoText:UNDO_FEATHER];
}

/**************************/
/**************************/
- (void)undoFlipSlurProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id newImage;
	NSEnumerator *enum1 = [imageList objectEnumerator];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
		while ((newImage = [enum1 nextObject])) {
			if ([newImage routineCode] == SMARTSLUR) {
				[newImage flipSlurDirection];
			}
			if ([newImage routineCode] == EXTENDEDSLUR) {
					[[newImage mainSlur] flipSlurDirection];
			}
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
    }
    [[undoList objectAtIndex:currentUndoPos] setUndoType:FLIP_SLUR];
    [self setUndoText:FLIP_SLUR];
}
/**************************/
- (void)undoClearSlurProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id oldImage, newImage;
	NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
		enum1 = [imageList objectEnumerator];
		enum2 = [copyList objectEnumerator];
		while ((newImage = [enum1 nextObject])) {
			oldImage = [enum2 nextObject];
			if (newImage && oldImage) {
				if ([newImage routineCode] == SMARTSLUR || [newImage routineCode] == EXTENDEDSLUR) {
					[newImage reinstateOffsetsFrom:oldImage];
				}
			}
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
    }
    [[undoList objectAtIndex:currentUndoPos] setUndoType:RESTORE_SMARTSLUR];
    [self setUndoText:RESTORE_SMARTSLUR];
}
/**************************/
- (void)redoClearSlurProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id newImage;
	NSEnumerator *enum1;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
		enum1 = [imageList objectEnumerator];
		while ((newImage = [enum1 nextObject])) {
			if ([newImage routineCode] == SMARTSLUR || [newImage routineCode] == EXTENDEDSLUR) {
				[newImage resetOffsets];
			}
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
    }
    [[undoList objectAtIndex:currentUndoPos] setUndoType:CLEAR_SMARTSLUR];
    [self setUndoText:CLEAR_SMARTSLUR];
}
/**************************/
- (void)undoConvertToExtendedProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id oldImage, newImage;
	NSEnumerator *enum1, *enum2;
	id data;
	BOOL isExtended;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
		enum1 = [imageList objectEnumerator];
		enum2 = [copyList objectEnumerator];
		while ((newImage = [enum1 nextObject])) {
			oldImage = [enum2 nextObject];
			if (newImage && oldImage) {
				isExtended = [newImage isExtendedNote];
				data = [newImage getExtendedData];
				[oldImage setIsExtendedNote:isExtended];
				[oldImage setExtendedData:[data copy]];  // or should it be a copy??
				[newImage removeExtendedNote];  // or a softRemove...
			}
		}
	}
	[[controller editor] setRedrawMeasures:imageList inScore:score];
	[[undoList objectAtIndex:currentUndoPos] setUndoType:CONVERT_TO_REGULAR];
	[self setUndoText:CONVERT_TO_REGULAR];
}
/**************************/
/**************************/
- (void)undoConvertToRegularProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id oldImage, newImage;
	NSEnumerator *enum1, *enum2;
	id data;
	BOOL isExtended;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
				isExtended = [oldImage isExtendedNote];
				data = [oldImage getExtendedData];
				[newImage setIsExtendedNote:isExtended];
				[newImage setExtendedData:[data copy]];  // or should it be a copy??
                [oldImage removeExtendedNote];  // or should it be a soft remove
            }
        }
	}
	[[undoList objectAtIndex:currentUndoPos] setUndoType:CONVERT_TO_EXTENDED];
	[self setUndoText:CONVERT_TO_EXTENDED];
}
/**************************/
- (void)undoChangeToGraphicProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id oldImage, newImage;
	int i;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
		for (i = 0; i < [imageList count]; i++) {
			newImage = [imageList objectAtIndex:i];
			if (isAGraceNote([newImage routineCode])) {
				oldImage = [newImage convertToRegularNote];
				[[controller editor] swapImages:newImage :oldImage inScore:score];
				[imageList replaceObjectAtIndex:i withObject:oldImage];		
			}
			else if (isAGraceRest([newImage routineCode])) {
				oldImage = [newImage convertToRegularRest];
				[[controller editor] swapImages:newImage :oldImage inScore:score];
				[imageList replaceObjectAtIndex:i withObject:oldImage];		
			}
		}
	}
	[[controller editor] setRedrawMeasures:imageList inScore:score];
	[[undoList objectAtIndex:currentUndoPos] setUndoType:CHANGE_TO_REGULAR];
	[self setUndoText:CHANGE_TO_REGULAR];
}
/**************************/
/**************************/
- (void)undoChangeToRegularProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	id oldImage, newImage;
	int i;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
		for (i = 0; i < [imageList count]; i++) {
			newImage = [imageList objectAtIndex:i];
			if (isANote([newImage routineCode])) {
				oldImage = [newImage convertToGraphicNote];
				[[controller editor] swapImages:newImage :oldImage inScore:score];
				[imageList replaceObjectAtIndex:i withObject:oldImage];	
			}
			else if (isARest([newImage routineCode])) {
				oldImage = [newImage convertToGraphicRest];
				[[controller editor] swapImages:newImage :oldImage inScore:score];
				[imageList replaceObjectAtIndex:i withObject:oldImage];			
			}
		}
	}
	[[undoList objectAtIndex:currentUndoPos] setUndoType:CHANGE_TO_GRAPHIC];
	[self setUndoText:CHANGE_TO_GRAPHIC];
}
/**************************/
- (void)undoDottedTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode]))
                [image setDottedTie:NO];
			else if ([image routineCode] == SLUR) {
				[image setIsDottedLine:SOLID];        
			}
			else if ([image routineCode] == CURVE) {
				[image setIsDottedLine:SOLID];        
			}
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
    }
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_DOTTEDTIES];
    [self setUndoText:REDO_DOTTEDTIES];
}
/**************************/
- (void)redoDottedTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode]))
                [image setDottedTie:YES];
			else if ([image routineCode] == SLUR) {
				[image setIsDottedLine:DASH1];        
			}
			else if ([image routineCode] == CURVE) {
				[image setIsDottedLine:DASH1];        
			}
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
    }
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_DOTTEDTIES];
    [self setUndoText:UNDO_DOTTEDTIES];
}
/**************************/
- (void)undoSolidTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode]))
                [image setDottedTie:YES];
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
    }
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_SOLIDTIES];
    [self setUndoText:REDO_SOLIDTIES];
}
/**************************/
- (void)redoSolidTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode]))
                [image setDottedTie:NO];
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
    }
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_SOLIDTIES];
    [self setUndoText:UNDO_SOLIDTIES];
}
/**************************/
- (void)undoCutShiftProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [self rebuildChordsAndBeams];   // put this back in
        [score reinstateImages:copyList];
        [self adjustNewImages:copyList];
        [[controller editor] setRedrawMeasures:copyList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:UNCUT_SHIFT];
        [self setUndoText:UNCUT_SHIFT];
    }
}
/**************************/
- (void)redoCutShiftProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        [score extractImages:imageList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_SHIFT];
        [self setUndoText:UNDO_SHIFT];
    }
}

/**************************/
- (void)undoAddFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveFermata;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                saveFermata = [newImage fermata];
                [oldImage addFermataSoft:saveFermata];
                [newImage removeFermata];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_ADDFERMATA];
    [self setUndoText:REDO_ADDFERMATA];
}		
/**************************/
- (void)redoAddFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveFermata;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                saveFermata = [oldImage fermata];
                [newImage addFermataSoft:saveFermata];
                [oldImage removeFermata];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_ADDFERMATA];
    [self setUndoText:UNDO_ADDFERMATA];
}		
/**************************/
- (void)undoRemoveFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveFermata;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                saveFermata = [oldImage fermata];
                [newImage addFermataSoft:saveFermata];
                [oldImage removeFermata];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_REMOVEFERMATA];
    [self setUndoText:REDO_REMOVEFERMATA];
}		
/**************************/
- (void)redoRemoveFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveFermata;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
         enum1 = [imageList objectEnumerator];
         enum2 = [copyList objectEnumerator];
         while ((newImage = [enum1 nextObject])) {
             oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                saveFermata = [newImage fermata];
                [oldImage addFermataSoft:saveFermata];
                [newImage removeFermata];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_REMOVEFERMATA];
    [self setUndoText:UNDO_REMOVEFERMATA];
}		
/**************************/
- (void)undoChangeFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    int savePos, saveDist, saveOffset;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
         enum1 = [imageList objectEnumerator];
         enum2 = [copyList objectEnumerator];
         while ((newImage = [enum1 nextObject])) {
             oldImage = [enum2 nextObject];
            if (isAFermata([newImage routineCode])) {
                savePos = [newImage relativePos];
                saveDist = [newImage stepsFrom];
                saveOffset = [newImage horOffset];
                [newImage setRelativePos:[oldImage relativePos]];
                [newImage setStepsFrom:[oldImage stepsFrom]];
                [newImage setHorOffset:[oldImage horOffset]];
                [oldImage setRelativePos:savePos];
                [oldImage setStepsFrom:saveDist];
                [oldImage setHorOffset:saveOffset];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_CHANGEFERMATA];
    [self setUndoText:REDO_CHANGEFERMATA];
}			
/**************************/
- (void)shiftGlissStartProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveGlissPos;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isAnyNote([newImage routineCode])) {
                saveGlissPos = [newImage glissStartOffset];
                [newImage setGlissStartOffset:[oldImage glissStartOffset]];
                [oldImage setGlissStartOffset:saveGlissPos];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:SHIFT_GLISS_START];
    [self setUndoText:SHIFT_GLISS_START];
}
/**************************/
- (void)shiftGlissEndProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveGlissPos;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isAnyNote([newImage routineCode])) {
                saveGlissPos = [newImage glissEndOffset];
                [newImage setGlissEndOffset:[oldImage glissEndOffset]];
                [oldImage setGlissEndOffset:saveGlissPos];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:SHIFT_GLISS_END];
    [self setUndoText:SHIFT_GLISS_END];
}
/**************************/
- (void) undoRemoveGlissProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceGlissIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_REMOVEGLISS];
    [self setUndoText:REDO_REMOVEGLISS];
}
/**************************/
- (void) redoRemoveGlissProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceGlissIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_REMOVEGLISS];
    [self setUndoText:REDO_REMOVEGLISS];
}
/**************************/
- (void)undoGlissNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceGlissIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_GLISSNOTES];
    [self setUndoText:REDO_GLISSNOTES];
}
/**************************/
- (void)replaceGlissIn:(id)newImage with:(id)oldImage
{
    id glissTo, glissFrom;
    BOOL starts, ends;
    int type;
    if (isAnyNote([newImage routineCode])) {
        glissTo = [newImage glissTo];
        glissFrom = [newImage glissFrom];
        starts = [newImage startsGliss];
        ends = [newImage endsGliss];
        type = [newImage glissType];
        [newImage setGlissTo:[oldImage glissTo]];
        [newImage setGlissFrom:[oldImage glissFrom]];
        [newImage setStartsGliss:[oldImage startsGliss]];
        [newImage setEndsGliss:[oldImage endsGliss]];
        [newImage setGlissType:[oldImage glissType]];
        [oldImage setGlissTo:glissTo];
        [oldImage setGlissFrom:glissFrom];
        [oldImage setStartsGliss:starts];
        [oldImage setEndsGliss:ends];
        [oldImage setGlissType:type];
    }
}
/**************************/
- (void)redoGlissNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceGlissIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_GLISSNOTES];
    [self setUndoText:UNDO_GLISSNOTES];
}
/**************************/
- (void)undoChangeGlissProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    int saveType;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
         enum1 = [imageList objectEnumerator];
         enum2 = [copyList objectEnumerator];
         while ((newImage = [enum1 nextObject])) {
             oldImage = [enum2 nextObject];
            if (isAnyNote([newImage routineCode])) {
                saveType = [newImage glissType];
                [newImage setGlissType:[oldImage glissType]];
                [oldImage setGlissType:saveType];
             }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_CHANGEGLISS];
    [self setUndoText:UNDO_CHANGEGLISS];
}		
/**************************/
- (void)undoTransposePlaybackProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    int semitone = [[undoList objectAtIndex:currentUndoPos] transInterval];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[undoList objectAtIndex:currentUndoPos] setTransInterval:semitone * -1];
    if ([imageList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode])) {
                [image addTransInterval:semitone*-1];
            }
        }
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_TRANSPOSE_PLAYBACK];
        [self setUndoText:REDO_TRANSPOSE_PLAYBACK];
    }
}
/**************************/
- (void)undoCancelTransposeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    int saveTrans;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isAnyNote([newImage routineCode])) {
                saveTrans = [newImage transInterval];
                [newImage setTransInterval:[oldImage transInterval]];
                [oldImage setTransInterval:saveTrans];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_CANCEL_TRANSPOSE];
    [self setUndoText:REDO_CANCEL_TRANSPOSE];
}
/**************************/
- (void)redoCancelTransposeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    int saveTrans;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isAnyNote([newImage routineCode])) {
                saveTrans = [newImage transInterval];
                [newImage setTransInterval:[oldImage transInterval]];
                [oldImage setTransInterval:saveTrans];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_CANCEL_TRANSPOSE];
    [self setUndoText:UNDO_CANCEL_TRANSPOSE];
}

/**************************/
- (void)showAccidentalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveAccidental;
    BOOL saveAccOn, saveAccForce;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isAnyNote([newImage routineCode])) {
                saveAccidental = [newImage accidental];
                saveAccOn = [newImage accOn];
                saveAccForce = [newImage accForce];
                [newImage setAccidental:[oldImage accidental]];
                [newImage setAccOn:[oldImage accOn]];
                [newImage setAccForce:[oldImage accForce]];
                [oldImage setAccidental:saveAccidental];
                [oldImage setAccOn:saveAccOn];
                [oldImage setAccForce:saveAccForce];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:SHOW_ACCIDENTAL];
    [self setUndoText:SHOW_ACCIDENTAL];
}

/**************************/
- (void)buildMRestsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [[[undoList objectAtIndex:currentUndoPos] structureList] objectEnumerator];
    NSMutableArray *removedList = [[undoList objectAtIndex:currentUndoPos] removedList];
    id structure;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        [score extractImages:imageList];
        [score reinstateImages:removedList];
    }
    while ((structure = [enum1 nextObject])) {
        if ([structure isKindOfClass:[NWBarline class]]) {
            [structure setFromPrevType];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNBUILD_MRESTS];
    [self setUndoText:UNBUILD_MRESTS];
}
/**************************/
- (void)unbuildMRestsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSMutableArray *structureList = [[undoList objectAtIndex:currentUndoPos] structureList];
    NSMutableArray *removedList = [[undoList objectAtIndex:currentUndoPos] removedList];
    NSEnumerator *enum1 = [structureList objectEnumerator];
    id structure;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        [score extractImages:removedList];
        [score reinstateImages:imageList];
    }
    while ((structure = [enum1 nextObject])) {
        if ([structure isKindOfClass:[NWBarline class]]) {
            [structure setFromPrevType];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:BUILD_MRESTS];
    [self setUndoText:BUILD_MRESTS];
}
/**************************/
- (void)convertImagesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    register int i;
    id newImage, oldImage;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        for (i = 0; i < [imageList count]; i++) {
            newImage = [imageList objectAtIndex:i];
            oldImage = [copyList objectAtIndex:i];
            if (isAnyNoteOrLuteChar([newImage routineCode])) {
                [[controller converter] switchImages:newImage :oldImage  inScore:score];
                [imageList replaceObjectAtIndex:i withObject:oldImage];
                [copyList replaceObjectAtIndex:i withObject:newImage];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:CONVERT_IMAGES];
    [self setUndoText:CONVERT_IMAGES];
}
/**************************/
- (void)addTremoloProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveTrem, saveTremOff;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrNathan([newImage routineCode])) {
                saveTrem = [newImage tremolo];
                saveTremOff = [newImage tremOffset];
                [newImage setTremoloValue:[oldImage tremolo]];
                [newImage setTremOffset:[oldImage tremOffset]];
                [oldImage setTremoloValue:saveTrem];
                [oldImage setTremOffset:saveTremOff];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REMOVE_TREMOLO];
    [self setUndoText:REMOVE_TREMOLO];
}
/**************************/
- (void)removeTremoloProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveTrem, saveTremOff;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrNathan([newImage routineCode])) {
                saveTrem = [newImage tremolo];
                saveTremOff = [newImage tremOffset];
                [newImage setTremoloValue:[oldImage tremolo]];
                [newImage setTremOffset:[oldImage tremOffset]];
                [oldImage setTremoloValue:saveTrem];
                [oldImage setTremOffset:saveTremOff];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:ADD_TREMOLO];
    [self setUndoText:ADD_TREMOLO];
}
/**************************/
- (void)adjustTremoloProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveTremOff;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrNathan([newImage routineCode])) {
                saveTremOff = [newImage tremOffset];
                [newImage setTremOffset:[oldImage tremOffset]];
                [oldImage setTremOffset:saveTremOff];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:ADJUST_TREMOLO];
    [self setUndoText:ADJUST_TREMOLO];
}
/**************************/
- (void)forceTremoloProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveTrem, saveTremOff;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrNathan([newImage routineCode])) {
                saveTrem = [newImage tremolo];
                saveTremOff = [newImage tremOffset];
                [newImage setTremoloValue:[oldImage tremolo]];
                [newImage setTremOffset:[oldImage tremOffset]];
                [oldImage setTremoloValue:saveTrem];
                [oldImage setTremOffset:saveTremOff];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:FORCE_TREMOLO];
    [self setUndoText:FORCE_TREMOLO];
}
/**************************/

- (void)addSlashProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])) [image setHasSlash:NO];
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REMOVE_SLASH];
        [self setUndoText:REMOVE_SLASH];
    }
}
/**************************/
- (void)removeSlashProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])) [image setHasSlash:YES];
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:ADD_SLASH];
        [self setUndoText:ADD_SLASH];
    }
}
/**************************/
- (void)changeRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveRCode;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrRest([newImage routineCode])) {
                saveRCode = [newImage routineCode];
                [newImage setRoutineCode:[oldImage routineCode]];
                [newImage recalcDuration];
                [oldImage setRoutineCode:saveRCode];
            }
            else if (isAnyGraceNote([newImage routineCode])) {
                float saveDur = [newImage noteDuration];
                [newImage setNADuration:[oldImage noteDuration]];
                [oldImage setNADuration:saveDur];
				if ([newImage drawsDuration]) [newImage calculateDuration];
			}
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:CHANGE_RHYTHM];
    [self setUndoText:CHANGE_RHYTHM];
}
/**************************/
- (void)changeNoteheadProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveHead;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANote([newImage routineCode])) {
                saveHead = [newImage headType];
                [newImage setHeadType:[oldImage headType]];
                [oldImage setHeadType:saveHead];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:CHANGE_NOTEHEAD];
    [self setUndoText:CHANGE_NOTEHEAD];
}
/**************************/
- (void)removeTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    id saveTuplet;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrRest([newImage routineCode])) {
                saveTuplet = [newImage tupletImage];
                [newImage reinstateTuplet:[oldImage tupletImage]];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:ADD_TUPLET];
    [self setUndoText:ADD_TUPLET];
}
/**************************/
- (void)addTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    id saveTuplet;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isANoteOrRest([newImage routineCode])) {
                saveTuplet = [newImage tupletImage];
                [newImage removeTuplet];
                [oldImage setTupletImage:saveTuplet];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REMOVE_TUPLET];
    [self setUndoText:REMOVE_TUPLET];
}
/**************************/
- (void)shiftAccidentalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveAccPos;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isAnyNote([newImage routineCode])) {
                saveAccPos = [newImage accPos];
                [newImage setAccPos:[oldImage accPos]];
                [oldImage setAccPos:saveAccPos];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:SHIFT_ACCIDENTAL];
    [self setUndoText:SHIFT_ACCIDENTAL];
}
/**************************/
- (void)shiftDotProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveDotH, saveDotV;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isAnyNoteOrRest([newImage routineCode])) {
                saveDotH = [newImage dotHor];
                saveDotV = [newImage dotVert];
                [newImage setDotHor:[oldImage dotHor]];
                [newImage setDotVert:[oldImage dotVert]];
                [oldImage setDotHor:saveDotH];
                [oldImage setDotVert:saveDotV];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:SHIFT_DOT];
    [self setUndoText:SHIFT_DOT];
}
/**************************/
- (void)addDotProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])) [image removeDot];
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REMOVE_DOT];
        [self setUndoText:REMOVE_DOT];
    }
}
/**************************/
- (void)removeDotProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])) [image addDot];
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:ADD_DOT];
        [self setUndoText:ADD_DOT];
    }
}
/**************************/
- (void)undoBuildChordProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [score extractImages:imageList];
        [score reinstateImages:copyList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:UNBUILD_CHORD];
        [self setUndoText:UNBUILD_CHORD];
    }
}
/**************************/
- (void)redoBuildChordProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [score extractImages:copyList];
        [score reinstateImages:imageList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:BUILD_CHORD];
        [self setUndoText:BUILD_CHORD];
    }
}
/**************************/
- (void)undoChangeStaffProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    NWStaff *saveStaff;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            saveStaff = [newImage staffAssoc];
            [[controller editor] change:newImage toStaff:[oldImage staffAssoc]];
            [oldImage setStaffAssoc:saveStaff];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:CHANGE_STAFF];
    [self setUndoText:CHANGE_STAFF];
}
/**************************/
- (void)undoSwitchVoiceProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage;
    int saveVoice, vNum;
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
         enum1 = [imageList objectEnumerator];
         enum2 = [copyList objectEnumerator];
         while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            saveVoice = [newImage voiceNum];
            vNum = [oldImage voiceNum];
            if (!isTextOrLyric([newImage routineCode])) {
                [[controller editor] doSwitchTo:vNum :vNum % [score voicesPerStaff]
                     with:newImage inScore:score];
                [oldImage setVoiceNum:saveVoice];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:SWITCH_VOICE];
    [self setUndoText:SWITCH_VOICE];
}
/**************************/
- (void)undoGlobalTextProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isATextImage([image routineCode]) ||
            [image routineCode] == IMPORT_GRAPHIC) {
            [image toggleGlobal];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:GLOBAL_TEXT];
    [self setUndoText:GLOBAL_TEXT];
}
/**************************/
- (void)undoAnnotationTextProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isATextImage([image routineCode])){
            [image convertToAnnotation:![image isAnnotation]];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:ANNOTATION_TEXT];
    [self setUndoText:ANNOTATION_TEXT];
}

/**************************/
- (void)toggleGraphicsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == IMPORT_GRAPHIC) {
            [image toggleIsHidden];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:TOGGLE_GRAPHICS];
    [self setUndoText:TOGGLE_GRAPHICS];
}
/**************************/
- (void)undoFrameTextProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isATextImage([image routineCode])) {
            [image toggleHasBox];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:FRAME_TEXT];
    [self setUndoText:FRAME_TEXT];
}
/**************************/
- (void)undoOvalTextProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isATextImage([image routineCode])) {
            [image toggleHasCircle];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:OVAL_TEXT];
    [self setUndoText:OVAL_TEXT];
}
/**************************/
- (void)undoLinkLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveLink;
    BOOL saveDash;
    register int i, j;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count] - 1; i++) {
            newImage = [imageList objectAtIndex:i];
            oldImage = [copyList objectAtIndex:i];
            if ([newImage routineCode] == LYRICS) {
                for (j = i + 1; j < [imageList count]; j++) {
                    if ([[imageList objectAtIndex:j] routineCode] == LYRICS) {
                        saveDash = [newImage hasDash];
                        saveLink = [newImage dashTo];
                        [newImage setDashTo:[oldImage dashTo]];
                        [newImage setHasDash:[oldImage hasDash]];
                        [oldImage setDashTo:saveLink];
                        [oldImage setHasDash:saveDash];
                        break;
                    }
                }
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_LINKLYRICS];
    [self setUndoText:REDO_LINKLYRICS];
}
/**************************/
- (void)redoLinkLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveLink;
    BOOL saveDash;
    register int i, j;
    [[controller editor] setEraseRect:imageList inScore:score];
    [score undrawCursor];
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count] - 1; i++) {
            newImage = [imageList objectAtIndex:i];
            oldImage = [copyList objectAtIndex:i];
            if ([newImage routineCode] == LYRICS) {
                for (j = i + 1; j < [imageList count]; j++) {
                    if ([[imageList objectAtIndex:j] routineCode] == LYRICS) {
                        saveDash = [newImage hasDash];
                        saveLink = [newImage dashTo];
                        [newImage setDashTo:[oldImage dashTo]];
                        [newImage setHasDash:[oldImage hasDash]];
                        [oldImage setDashTo:saveLink];
                        [oldImage setHasDash:saveDash];
                        break;
                    }
                }
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_LINKLYRICS];
    [self setUndoText:UNDO_LINKLYRICS];
}
/**************************/
- (void)undoUnLinkLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveLink;
    BOOL saveDash;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    [score undrawCursor];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if ([newImage routineCode] == LYRICS) {
                saveDash = [newImage hasDash];
                saveLink = [newImage dashTo];
                [newImage setDashTo:[oldImage dashTo]];
                [newImage setHasDash:[oldImage hasDash]];
                [oldImage setDashTo:saveLink];
                [oldImage setHasDash:saveDash];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_UNLINKLYRICS];
    [self setUndoText:REDO_UNLINKLYRICS];
}
/**************************/
- (void)redoUnLinkLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveLink;
    BOOL saveDash;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    [score undrawCursor];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if ([newImage routineCode] == LYRICS) {
                saveDash = [newImage hasDash];
                saveLink = [newImage dashTo];
                [newImage setDashTo:[oldImage dashTo]];
                [newImage setHasDash:[oldImage hasDash]];
                [oldImage setDashTo:saveLink];
                [oldImage setHasDash:saveDash];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_UNLINKLYRICS];
    [self setUndoText:UNDO_UNLINKLYRICS];
}
/**************************/
- (void)undoExtendLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveLink;
    BOOL saveUnderscore;
    register int i, j;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count] - 1; i++) {
            newImage = [imageList objectAtIndex:i];
            oldImage = [copyList objectAtIndex:i];
            if ([newImage routineCode] == LYRICS) {
                for (j = i + 1; j < [imageList count]; j++) {
                    if (isAnyNote([[imageList objectAtIndex:j] routineCode])) {
                        saveUnderscore = [newImage hasUnderscore];
                        saveLink = [newImage underscoreTo];
                        [newImage setUnderscoreTo:[oldImage underscoreTo]];
                        [newImage setHasUnderscore:[oldImage hasUnderscore]];
                        [oldImage setUnderscoreTo:saveLink];
                        [oldImage setHasUnderscore:saveUnderscore];
                        break;
                    }
                }
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_EXTENDLYRICS];
    [self setUndoText:REDO_EXTENDLYRICS];
}
/**************************/
- (void)redoExtendLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveLink;
    BOOL saveUnderscore;
    register int i, j;
    [[controller editor] setEraseRect:imageList inScore:score];
    [score undrawCursor];
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count] - 1; i++) {
            newImage = [imageList objectAtIndex:i];
            oldImage = [copyList objectAtIndex:i];
            if ([newImage routineCode] == LYRICS) {
                for (j = i + 1; j < [imageList count]; j++) {
                    if (isAnyNote([[imageList objectAtIndex:j] routineCode])) {
                        saveUnderscore = [newImage hasUnderscore];
                        saveLink = [newImage underscoreTo];
                        [newImage setUnderscoreTo:[oldImage underscoreTo]];
                        [newImage setHasUnderscore:[oldImage hasUnderscore]];
                        [oldImage setUnderscoreTo:saveLink];
                        [oldImage setHasUnderscore:saveUnderscore];
                        break;
                    }
                }
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_EXTENDLYRICS];
    [self setUndoText:UNDO_EXTENDLYRICS];
}
/**************************/
- (void)undoUnExtendLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveLink;
    BOOL saveUnderscore;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if ([newImage routineCode] == LYRICS) {
                saveUnderscore = [newImage hasUnderscore];
                saveLink = [newImage underscoreTo];
                [newImage setUnderscoreTo:[oldImage underscoreTo]];
                [newImage setHasUnderscore:[oldImage hasUnderscore]];
                [oldImage setUnderscoreTo:saveLink];
                [oldImage setHasUnderscore:saveUnderscore];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_UNEXTENDLYRICS];
    [self setUndoText:REDO_UNEXTENDLYRICS];
}
/**************************/
- (void)redoUnExtendLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveLink;
    BOOL saveUnderscore;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    [score undrawCursor];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if ([newImage routineCode] == LYRICS) {
                saveUnderscore = [newImage hasUnderscore];
                saveLink = [newImage underscoreTo];
                [newImage setUnderscoreTo:[oldImage underscoreTo]];
                [newImage setHasUnderscore:[oldImage hasUnderscore]];
                [oldImage setUnderscoreTo:saveLink];
                [oldImage setHasUnderscore:saveUnderscore];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_UNEXTENDLYRICS];
    [self setUndoText:UNDO_UNEXTENDLYRICS];
}
/**************************/
- (void)undoForceAccProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [image setAccForce:NO];
            [image calcAccidental:[[[SCORE mInfoList] objectAtIndex:[image measureNum]]
                                keySigOn:[[image staffAssoc] gStaffNum]]];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_UNFORCEACC];
    [self setUndoText:UNDO_UNFORCEACC];
}
/**************************/
- (void)undoUnForceAccProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [image setAccForce:YES];
            [image calcAccidental:[[[SCORE mInfoList] objectAtIndex:[image measureNum]]
                                keySigOn:[[image staffAssoc] gStaffNum]]];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_FORCEACC];
    [self setUndoText:UNDO_FORCEACC];
}
/**************************/
- (void)setUndoText:(int)whichType
{
    if (whichType < NUM_UNDO) {
        [[controller activityText] setStringValue:[NSString stringWithCString:undoText[whichType] encoding:NSUTF8StringEncoding]];
    }
    else [[controller activityText] setStringValue:@"No Undo"];
}
/**************************/
- (void)undoLyricFontProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    NSFont *saveFont;
    register int i;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        for (i = 0; i < [imageList count]; i++) {
            newImage = [imageList objectAtIndex:i];
            oldImage = [copyList objectAtIndex:i];
            if ([newImage routineCode] == LYRICS) {
                saveFont = [newImage lyricFont];
                [newImage setLyricFont:oldImage];
                [copyList replaceObjectAtIndex:i withObject:saveFont];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_LYRICFONT];
    [self setUndoText:UNDO_LYRICFONT];
}		
/**************************/
- (void)undoLineWidthProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    float saveWidth;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (isADrawGraphic([newImage routineCode])) {
                saveWidth = [(NWGraphics *)newImage lineWidth];
                [(NWGraphics *)newImage setLineWidth:[(NWGraphics *)oldImage lineWidth]];
                [(NWGraphics *)oldImage setLineWidth:saveWidth];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_LINEWIDTH];
    [self setUndoText:UNDO_LINEWIDTH];
}		
/**************************/
- (void)undoChangeLinesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    int saveDash, saveType;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
		enum1 = [imageList objectEnumerator];
		enum2 = [copyList objectEnumerator];
		while ((newImage = [enum1 nextObject])) {
			oldImage = [enum2 nextObject];
            if ([newImage routineCode] == LINE || [newImage routineCode] == LINEHOR) {
                saveType = [newImage lineType];
                saveDash = [newImage dashLineType];
                [newImage setTheLineType:[oldImage lineType]];
                [newImage setIsDottedLine:[oldImage dashLineType]];
                [oldImage setTheLineType:saveType];
                [oldImage setIsDottedLine:saveDash];
            }
            else if ([newImage routineCode] == CURVE || [newImage routineCode] == FREEGRAPHIC) {
                saveDash = [newImage dashLineType];
                [newImage setIsDottedLine:[oldImage dashLineType]];
                [oldImage setIsDottedLine:saveDash];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_CHANGELINES];
    [self setUndoText:UNDO_CHANGELINES];
}		
/**************************/
- (void)undoChangeGraphicsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    int saveMethod;
    NSColor *saveLGray, *saveFGray;
    NSColor *saveTGray;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
         enum1 = [imageList objectEnumerator];
         enum2 = [copyList objectEnumerator];
         while ((newImage = [enum1 nextObject])) {
             oldImage = [enum2 nextObject];
            if (isADrawGraphic([newImage routineCode])) {
                saveMethod = [newImage fillMethod];
                saveLGray = [newImage lineColor];
                saveFGray = [newImage fillColor];
                [[controller editor] setGraphics:newImage :[oldImage fillMethod] :[oldImage lineColor] :[oldImage fillColor] :[NSColor blackColor]];
                [[controller editor] setGraphics:oldImage :saveMethod :saveLGray :saveFGray :[NSColor blackColor]];
            }
            else if (isATextImage([newImage routineCode])) {
                saveTGray = [newImage textColor];
                [[controller editor] setGraphics:newImage :0:[NSColor blackColor] :[NSColor blackColor] :[oldImage textColor]];
                [[controller editor] setGraphics:oldImage :0 :[NSColor blackColor] :[NSColor blackColor] :saveTGray];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_CHANGEGRAPHICS];
    [self setUndoText:UNDO_CHANGEGRAPHICS];
}		
/**************************/
- (void)undoAddArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveArtic;
    int vel, vel2;
    float relDur, relDur2;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
//                fprintf(stderr, "oldImage %d newImage %d\n", [oldImage routineCode], [newImage routineCode]);
                vel = [(NWNote *)newImage velocity];
                relDur = [newImage relDur];
                vel2 = [(NWNote *)oldImage velocity];
                relDur2 = [oldImage relDur];
//                fprintf(stderr, "oldImage Vel %d newImage Vel %d\n", [oldImage velocity], [newImage velocity]);
                saveArtic = [newImage articulation];
                [oldImage addArticulationSoft:saveArtic];
                [newImage removeArticulation];
                [(NWNote *)newImage setNoteVelocity:vel2];
                [newImage setRelDuration:relDur2];
                [(NWNote *)oldImage setNoteVelocity:vel];
                [oldImage setRelDuration:relDur];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_ADDARTIC];
    [self setUndoText:REDO_ADDARTIC];
}		
/**************************/
- (void)redoAddArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveArtic;
    int vel;
    float relDur;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                vel = [(NWNote *)oldImage velocity];
                relDur = [oldImage relDur];
                saveArtic = [oldImage articulation];
                [newImage addArticulationSoft:saveArtic];
                [oldImage removeArticulation];
                [(NWNote *)oldImage setNoteVelocity:[(NWNote *)newImage velocity]];
                [oldImage setRelDuration:[newImage relDur]];
                [(NWNote *)newImage setNoteVelocity:vel];
                [newImage setRelDuration:relDur];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_ADDARTIC];
    [self setUndoText:UNDO_ADDARTIC];
}		
/**************************/
- (void)undoRemoveArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveArtic;
    int vel;
    float relDur;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                vel = [(NWNote *)oldImage velocity];
                relDur = [oldImage relDur];
                saveArtic = [oldImage articulation];
                [newImage addArticulationSoft:saveArtic];
                [oldImage removeArticulation];
                [(NWNote *)oldImage setNoteVelocity:[(NWNote *)newImage velocity]];
                [oldImage setRelDuration:[newImage relDur]];
                [(NWNote *)newImage setNoteVelocity:vel];
                [newImage setRelDuration:relDur];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_REMOVEARTIC];
    [self setUndoText:REDO_REMOVEARTIC];
}		
/**************************/
- (void)redoRemoveArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    id saveArtic;
    int vel;
    float relDur;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
         enum1 = [imageList objectEnumerator];
         enum2 = [copyList objectEnumerator];
         while ((newImage = [enum1 nextObject])) {
             oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                vel = [(NWNote *)newImage velocity];
                relDur = [newImage relDur];
                saveArtic = [newImage articulation];
                [oldImage addArticulationSoft:saveArtic];
                [newImage removeArticulation];
                [(NWNote *)newImage setNoteVelocity:[(NWNote *)oldImage velocity]];
                [newImage setRelDuration:[oldImage relDur]];
                [(NWNote *)oldImage setNoteVelocity:vel];
                [oldImage setRelDuration:relDur];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_REMOVEARTIC];
    [self setUndoText:UNDO_REMOVEARTIC];
}		
/**************************/
- (void)undoChangeArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    int savePos, saveDist;
    NSEnumerator *enum1, *enum2;
    [score undrawCursor];
    [[controller editor] setEraseRect:imageList inScore:score];
    if ([imageList count]) {
         enum1 = [imageList objectEnumerator];
         enum2 = [copyList objectEnumerator];
         while ((newImage = [enum1 nextObject])) {
             oldImage = [enum2 nextObject];
            if (isAnArticulation([newImage routineCode])) {
                savePos = [newImage relativePos];
                saveDist = [newImage stepsFrom];
                [newImage setRelativePos:[oldImage relativePos]];
                [newImage setStepsFrom:[oldImage stepsFrom]];
                [oldImage setRelativePos:savePos];
                [oldImage setStepsFrom:saveDist];
            }
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_CHANGEARTIC];
    [self setUndoText:REDO_CHANGEARTIC];
}			
/**************************/
- (void)undoShowTimeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    int mNum;
    [score undrawCursor];
    mNum = [[undoList objectAtIndex:currentUndoPos] measureNum];
    [controller hideTS:mNum :score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_HIDETIME];
    [self setUndoText:UNDO_HIDETIME];
}
/**************************/
- (void)undoHideTimeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    int mNum;
    [score undrawCursor];
    mNum = [[undoList objectAtIndex:currentUndoPos] measureNum];
    [controller showTS:mNum :score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_SHOWTIME];
    [self setUndoText:UNDO_SHOWTIME];
}
/**************************/
- (void)undoImageProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        [[controller editor] setDeltaBeats:imageList];
        
//      [score removeImages:imageList];

        [score extractImages:imageList]; // use the reversible routines..

        [[controller editor] setRedrawMeasures:imageList inScore:score];
        if (isANoteOrRest([[imageList objectAtIndex:0] routineCode]) ||
            [[imageList objectAtIndex:0] routineCode] == LUTECHAR ||
            [[imageList objectAtIndex:0] routineCode] == LYRICS || [[imageList objectAtIndex:0] routineCode] == CYPHER
            || [[imageList objectAtIndex:0] routineCode] == ANCIENT)
            [score undoCursor:[[undoList objectAtIndex:currentUndoPos] measureNum] :[[undoList objectAtIndex:currentUndoPos] staffNum]
                                                  :[[undoList objectAtIndex:currentUndoPos] beatPos]];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REMOVE_IMAGE];
        [self setUndoText:REMOVE_IMAGE];
    }
}
/**************************/
- (void)redoImageProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        [score addImages:imageList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        if (isANoteOrRest([[imageList objectAtIndex:0] routineCode]) || [[imageList objectAtIndex:0] routineCode] == CYPHER
            || [[imageList objectAtIndex:0] routineCode] == ANCIENT)
            [score incrementCursorPast:[imageList lastObject]];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:ADD_IMAGE];
        [self setUndoText:ADD_IMAGE];
    }
}
/**************************/
- (void)removeGClefProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [score reinstateImages:imageList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REINSTATE_GRAPHIC_CLEF];
        [self setUndoText:REINSTATE_GRAPHIC_CLEF];
    }
}
/**************************/
- (void)reinstateGClefProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
{
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [score extractImages:imageList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REMOVE_GRAPHIC_CLEF];
        [self setUndoText:REMOVE_GRAPHIC_CLEF];
    }
}
/**************************/
- (void)undoPasteProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        [score extractImages:imageList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REMOVE_PASTE];
        [self setUndoText:REMOVE_PASTE];
    }
}
/**************************/
- (void)redoPasteProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        
        [self rebuildChordsAndBeams];  // put this back in....

        [score reinstateImages:imageList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:ADD_PASTE];
        [self setUndoText:ADD_PASTE];
    }
}
/**************************/
- (void)undoCutProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [self rebuildChordsAndBeams];  // put this back in....
        [score reinstateImages:imageList];
        [self adjustNewImages:imageList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:UNCUT_IMAGE];
        [self setUndoText:UNCUT_IMAGE];
    }
}
/**************************/
- (void)redoCutProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        [score undrawCursor];
        [score extractImages:imageList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:CUT_IMAGE];
        [self setUndoText:CUT_IMAGE];
    }
}
/**************************/
- (void)undoMoveProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [self repositionImages :imageList with:copyList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:UNMOVE_IMAGE];
        [self setUndoText:UNMOVE_IMAGE];
    }
}
/**************************/
- (void)redoMoveProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [self repositionImages:imageList with:copyList];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:MOVE_IMAGE];
        [self setUndoText:MOVE_IMAGE];
    }
}
/**************************/
- (void)undoChangeSizeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [self doImageSize:imageList with:copyList];
        [[controller editor] setRedrawMeasures:copyList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:CHANGE_SIZE];
        [self setUndoText:CHANGE_SIZE];
    }
}
/**************************/
- (void)undoRelDurProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    float saveDur;
    id newImage, oldImage;
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                saveDur = [newImage relDur];
                [newImage setRelDuration:[oldImage relDur]];
                [oldImage setRelDuration:saveDur];
            }
        }
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_RELDUR];
        [self setUndoText:REDO_RELDUR];
    }
}
/**************************/
- (void)straightenBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1;
    float saveStart,saveEnd, oldStart, oldEnd;
    id newImage;
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        enum1 = [imageList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            saveStart = [newImage savey1];
            saveEnd = [newImage savey2];
            [newImage savePositions];
            oldStart = [newImage y1];
            oldEnd = [newImage y2];
            
//           NSLog(@"pulled in y1 %f y2 %f", saveStart, saveEnd);
            [newImage savePositions];
            [newImage setStartY:saveStart endY:saveEnd];
            [newImage adjustToPoints];
            [newImage setSavey1:oldStart y2:oldEnd];  // swap these out
        }
/*        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                
                [saveBeamList addObject:newImage];
                
                [newImage savePositions];
                saveStart = [newImage startY];
                saveEnd = [newImage endY];
                [newImage setStartY:[oldImage y1] endY:[oldImage y2]];
                [oldImage setStartY:saveStart endY:saveEnd];
                [newImage adjustToPoints];
            }
        }
 */
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:UNSTRAIGHTEN_BEAM];
        [self setUndoText:UNSTRAIGHTEN_BEAM];
    }
}
/**************************/
- (void)unstraightenBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1;
    float saveStart, saveEnd, oldStart, oldEnd;
    id newImage;
    if ([imageList count]) {
        [[controller editor] setEraseRect:imageList inScore:score];
        enum1 = [imageList objectEnumerator];
        
        while ((newImage = [enum1 nextObject])) {
            saveStart = [newImage savey1];
            saveEnd = [newImage savey2];
            [newImage savePositions];
            oldStart = [newImage y1];
            oldEnd = [newImage y2];
            
 //           NSLog(@"pulled in y1 %f y2 %f", saveStart, saveEnd);
              [newImage setStartY:saveStart endY:saveEnd];
            [newImage adjustToPoints];
            [newImage setSavey1:oldStart y2:oldEnd];  // swap these out
        }
/*        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
               
                [saveBeamList addObject:newImage];
             
                [newImage savePositions];
                saveStart = [newImage startY];
                saveEnd = [newImage endY];
                [newImage setStartY:[oldImage y1] endY:[oldImage y2]];
                [oldImage setStartY:saveStart endY:saveEnd];
                [newImage adjustToPoints];
            }
        }
 */
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:STRAIGHTEN_BEAM];
        [self setUndoText:STRAIGHTEN_BEAM];
    }
}
/**************************/
- (void)undoVelocityProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    int saveVel;
    id newImage, oldImage;
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                saveVel = [(NWNote *)newImage velocity];
                [(NWNote *)newImage setNoteVelocity:[(NWNote *)oldImage velocity]];
                [(NWNote *)oldImage setNoteVelocity:saveVel];
            }
        }
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REDO_VELOCITY];
        [self setUndoText:REDO_VELOCITY];
    }
}
/**************************/
- (void)undoMuteNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    BOOL saveMute;
    id newImage, oldImage;
    if ([imageList count]) {
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                saveMute = [newImage isMuted];
                [newImage setIsMuted:[oldImage isMuted]];
                [oldImage setIsMuted:saveMute];
            }
        }
        [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_MUTENOTES];
        [self setUndoText:UNDO_MUTENOTES];
    }
}
/**************************/
- (void)undoAccidentalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    int saveAcc;
    id newImage, oldImage;
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                saveAcc = [newImage accidental];
                [newImage changeAccidentalTo:[oldImage accidental]];
                if ([newImage chord]) [[newImage chord] calcAccidentalPos];
                [oldImage setAccidental:saveAcc];
            }
        }
        [[controller editor] setRedrawMeasures:copyList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:CHANGE_ACCIDENTAL];
        [self setUndoText:CHANGE_ACCIDENTAL];
    }
}
/**************************/
- (void)undoFlipStemsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        while ((image = [enum1 nextObject]))
            [[controller editor] doStemFlip:image inScore:score];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:FLIP_STEMS];
        [self setUndoText:FLIP_STEMS];
    }
}
/**************************/
- (void)undoFlipTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode])) [image flipTie];
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:FLIP_TIES];
        [self setUndoText:FLIP_TIES];
    }
}
/**************************/
- (void)undoTransposeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    int interval = [[undoList objectAtIndex:currentUndoPos] transInterval];
    [[undoList objectAtIndex:currentUndoPos] setTransInterval:interval * -1];
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        [[controller editor] performTranspose:imageList :interval * -1];
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:TRANSPOSE_NOTES];
        [self setUndoText:TRANSPOSE_NOTES];
    }
}
/**************************/
- (void)undoEnharmonicProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    int dir = [[undoList objectAtIndex:currentUndoPos] enharmonicDir];
    [[undoList objectAtIndex:currentUndoPos] setEnharmonicDir:dir * -1];
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        while ((image = [enum1 nextObject])) {
             if (isAnyNote([image routineCode])) {
                [[[controller editor] transposer] transpose:image byInterval:ENHARMONIC * dir * -1];
            }
        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:ENHARMONIC_SHIFT];
        [self setUndoText:ENHARMONIC_SHIFT];
    }
}
/**************************/
- (void)undoUnbeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id oldImage, newImage;
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
//        NSLog(@"undoUNbeamProc - check copies");

        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            [self replaceBeamIn:newImage with:oldImage];
        }
        
//        while ((newImage = [enum1 nextObject])) {
//            oldImage = [enum2 nextObject];
//            if ([oldImage routineCode] == BEAM) {
//                [oldImage reconnectNotes];
//                [[score documentView] setNeedsDisplayInRect:[oldImage getGroupEraseRect]];
//          }
//        }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:UNREMOVE_BEAM];
        [self setUndoText:UNREMOVE_BEAM];
    }
}
/**************************/
- (void)redoUnbeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    id oldImage, newImage;
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
//        NSLog(@"redoUNbeamProc - check copies");

        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            [self replaceBeamIn:oldImage with:newImage];
        }

//        while ((newImage = [enum1 nextObject])) {
//            oldImage = [enum2 nextObject];
//            if ([oldImage routineCode] == BEAM) {
//                [[score documentView] setNeedsDisplayInRect:[oldImage getGroupEraseRect]];
//                [oldImage removeBeam];
//                [oldImage softRemoveSubBeams];
//            }
//       }
        [[controller editor] setRedrawMeasures:imageList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:REMOVE_BEAM];
        [self setUndoText:REMOVE_BEAM];
    }
}
/**************************/
- (void)undoBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    NSEnumerator *enum1, *enum2;
   [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
//    NSLog(@"undoBeamProc - check copies");
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceBeamIn:newImage with:oldImage];
    }
    
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNADD_BEAM];
    [self setUndoText:UNADD_BEAM];
}
/**************************/
- (void)redoBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
//    NSLog(@"redoBeamProc - check copies");
    while ((oldImage = [enum1 nextObject])) {
        newImage = [enum2 nextObject];
        [self replaceBeamIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:ADD_BEAM];
    [self setUndoText:ADD_BEAM];
}
/**************************/
- (void)replaceBeamIn:newImage with:oldImage
{
    NWBeam *saveBeam;
    BOOL isBeam, isFirst;
//    NSLog(@"replaceBeamIn %ld with %ld", newImage, oldImage);
    if (isAnyNoteOrRest([newImage routineCode])) {
        if (isAChord([newImage routineCode]) && isAChord([oldImage routineCode])) {
            saveBeam = [newImage beam];
            
//           if (saveBeam) [saveBeamList addObject:saveBeam];
            
            isBeam = [newImage isBeamed];
            isFirst = [newImage isFirstNote];
            [newImage setBeam:[oldImage beam]];
            [newImage setIsBeamed:[oldImage isBeamed]];
            [newImage setIsFirstNote:[oldImage isFirstNote]];
            if ([newImage isLastNote]) {
                [[newImage beam] reconnectNotes];
                [[newImage beam] adjustAllStems];
            }
            [oldImage setOnlyBeam:saveBeam];  // don't set the notes
            [oldImage setOnlyIsBeamed:isBeam];
            [oldImage setOnlyIsFirstNote:isFirst];
        }
        else {
            saveBeam = [newImage beam];
            
  //          if (saveBeam) ([saveBeamList addObject:saveBeam]);
            
            isBeam = [newImage isBeamed];
            isFirst = [newImage isFirstNote];
            [newImage setBeam:[oldImage beam]];
            [newImage setIsBeamed:[oldImage isBeamed]];
            [newImage setIsFirstNote:[oldImage isFirstNote]];
            if ([newImage isLastNote]) {
                [[newImage beam] reconnectNotes];
                [[newImage beam] adjustAllStems];
            }
            [oldImage setBeam:saveBeam];
            [oldImage setIsBeamed:isBeam];
            [oldImage setIsFirstNote:isFirst];
        }
    }
}	
/**************************/
- (void)undoFormTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceTupletIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNFORM_TUPLET];
    [self setUndoText:UNFORM_TUPLET];
}
/**************************/
- (void)redoFormTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id newImage, oldImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceTupletIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:FORM_TUPLET];
    [self setUndoText:FORM_TUPLET];
}
/**************************/
- (void)replaceTupletIn:(id)newImage with:(id)oldImage
{
    id tupletImage;
    int tuplet, inTimeOf;
    BOOL drawsTuplet;
    if (isAnyNoteOrRest([newImage routineCode])) {
        tupletImage = [newImage tupletImage];
        drawsTuplet = [newImage drawsTuplet];
        tuplet = [newImage tuplet];
        inTimeOf = [newImage inTimeOf];
        [newImage setTupletImage:[oldImage tupletImage]];
        [newImage setDrawsTuplet:[oldImage drawsTuplet]];
        [newImage setTupletValue:[oldImage tuplet]];
        [newImage setInTimeOf:[oldImage inTimeOf]];
        [oldImage setTupletImage:tupletImage];
        [oldImage setDrawsTuplet:drawsTuplet];
        [oldImage setTupletValue:tuplet];
        [oldImage setInTimeOf:inTimeOf];
    }
}
/**************************/
- (void)undoTieNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceTieIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNTIE_NOTES];
    [self setUndoText:UNTIE_NOTES];
}
/**************************/
- (void)replaceTieIn:(id)newImage with:(id)oldImage
{
    id tiedTo, tiedFrom;
    BOOL starts, ends, dotted;
    if (isAnyNote([newImage routineCode])) {
        tiedTo = [newImage tiedTo];
        tiedFrom = [newImage tiedFrom];
        starts = [newImage startsTie];
        ends = [newImage endsTie];
		dotted =[newImage dottedTie];
        [newImage setTiedTo:[oldImage tiedTo]];
        [newImage setTiedFrom:[oldImage tiedFrom]];
        [newImage setStartsTie:[oldImage startsTie]];
        [newImage setEndsTie:[oldImage dottedTie]];
        [oldImage setTiedTo:tiedTo];
        [oldImage setTiedFrom:tiedFrom];
        [oldImage setStartsTie:starts];
        [oldImage setEndsTie:ends];
        [oldImage setDottedTie:dotted];
		[newImage calcAcc];
		[oldImage calcAcc];
    }
}
/**************************/
- (void)redoTieNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceTieIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:TIE_NOTES];
    [self setUndoText:TIE_NOTES];
}
/**************************/
- (void)undoRemoveTieProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceTieIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNREMOVE_TIES];
    [self setUndoText:UNREMOVE_TIES];
}
/**************************/
- (void)redoRemoveTieProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        [self replaceTieIn:newImage with:oldImage];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:REMOVE_TIES];
    [self setUndoText:REMOVE_TIES];
}
/**************************/
- (void)doImageSize:(NSMutableArray *)imageList with:(NSMutableArray *)cList
{
    NSEnumerator *enum1, *enum2;
    NWImage *oldImage, *newImage;
    float saveSize;
    enum1 = [imageList objectEnumerator];
    enum2 = [cList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        if (newImage && oldImage) {
            saveSize = [newImage pointSize];
            [newImage setPointSize:[oldImage pointSize]];
            [oldImage setPointSize:saveSize];
        }
    }
}
/**************************/
- (void)undoMergeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        if (isANoteOrRest([newImage routineCode])) {
            [newImage setIsBeamed:NO];
            [newImage setBeam:nil];
            [newImage setIsFirstNote:NO];
            [newImage setNADuration:[oldImage noteDuration]];
            [newImage setRoutineCode:[oldImage routineCode]];
            [newImage setDotted:[oldImage dotted]];
            [[[[score voices] objectAtIndex:[newImage voiceNum]] objectAtIndex:[newImage measureNum]] addAnyImageIfAbsent:newImage];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNMERGE_NOTES];
    [self setUndoText:UNMERGE_NOTES];
}
/**************************/
- (void)redoMergeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    [[controller editor] setEraseRect:imageList inScore:score];
    [[controller editor] doMerge:imageList];
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:MERGE_NOTES];
    [self setUndoText:MERGE_NOTES];
}
/**************************/
- (void)swallowTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    id oldImage, newImage;
    NSEnumerator *enum1, *enum2;
    [[controller editor] setEraseRect:imageList inScore:score];
    enum1 = [imageList objectEnumerator];
    enum2 = [copyList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        if (isANoteOrRest([newImage routineCode])) {
            [newImage setTiedTo:[oldImage tiedTo]];
            [[newImage tiedTo] setTiedFrom:newImage];
            [newImage setTiedFrom:[oldImage tiedFrom]];
            [newImage setStartsTie:[oldImage startsTie]];
            [newImage setEndsTie:[oldImage endsTie]];
			[newImage setDottedTie:[oldImage dottedTie]];
            [newImage setNADuration:[oldImage noteDuration]];
            [newImage setRoutineCode:[oldImage routineCode]];
            [newImage setDotted:[oldImage dotted]];
            [[[[score voices] objectAtIndex:[newImage voiceNum]] objectAtIndex:[newImage measureNum]] addAnyImageIfAbsent:newImage];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:UNSWALLOW_TIES];
    [self setUndoText:UNSWALLOW_TIES];
}
/**************************/
- (void)unSwallowTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSMutableArray *sList;
    [[controller editor] setEraseRect:imageList inScore:score];
    [self addExtraImages:imageList];
    sList = [[controller editor] swallowTies:imageList];
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:SWALLOW_TIES];
    [self setUndoText:SWALLOW_TIES];
    [sList removeAllObjects];
}
/**************************/
- (void)undoToggleProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
         if (isANoteOrRest([image routineCode])) {
            if ([image drawsTuplet]) [[image tupletImage] toggleShowRatio];
        }
        else if ([image routineCode] == MOVETUPLET) [image toggleShowRatio];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:TOGGLE_RATIO];
    [self setUndoText:TOGGLE_RATIO];
}
/**************************/
- (void)undoToggleNoteProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
		if (isANoteOrRest([image routineCode])) {
            if ([image drawsTuplet]) [[image tupletImage] toggleShowNoteRatio];
        }
        else if ([image routineCode] == MOVETUPLET) [image toggleShowNoteRatio];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:TOGGLE_NOTE_RATIO];
    [self setUndoText:TOGGLE_NOTE_RATIO];
}
/**************************/
- (void)flipTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isANoteOrRest([image routineCode])) {
            if ([image drawsTuplet]) [[image tupletImage] flipTuplet];
        }
        else if ([image routineCode] == MOVETUPLET) [image flipTuplet];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:FLIP_TUPLET];
    [self setUndoText:FLIP_TUPLET];
}
/**************************/
- (void)hideTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isANoteOrRest([image routineCode])) {
            if ([image drawsTuplet]) [[image tupletImage] toggleIsHidden];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:HIDE_TUPLET];
    [self setUndoText:HIDE_TUPLET];
}
/**************************/
- (void)hideBracketProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isANoteOrRest([image routineCode])) {
            if ([image drawsTuplet]) [[image tupletImage] toggleHasBracket];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:HIDE_BRACKET];
    [self setUndoText:HIDE_BRACKET];
}
/**************************/
- (void)toggleFictaProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [image toggleFicta];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:TOGGLE_FICTA];
    [self setUndoText:TOGGLE_FICTA];
}
/**************************/
- (void)toggleDurationBarProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [image setDrawsDuration:![image drawsDuration]];
			[image calculateDuration];
        }
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:TOGGLE_DURATIONBAR];
    [self setUndoText:TOGGLE_DURATIONBAR];
}		
/**************************/
- (void)hideLedgersProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) [image toggleLedgers];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:HIDE_LEDGERS];
    [self setUndoText:HIDE_LEDGERS];
}
/**************************/
- (void)hideStemsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) [image toggleStems];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:HIDE_STEMS];
    [self setUndoText:HIDE_STEMS];
}
/**************************/
- (void)hideAccBracketProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) [image toggleAccBracket];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:HIDE_ACC_BRACKETS];
    [self setUndoText:HIDE_ACC_BRACKETS];
}
/**************************/
- (void)hideNoteBracketProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [[controller editor] setEraseRect:imageList inScore:score];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) [image toggleNoteBracket];
    }
    [[controller editor] setRedrawMeasures:imageList inScore:score];
    [[undoList objectAtIndex:currentUndoPos] setUndoType:HIDE_NOTE_BRACKETS];
    [self setUndoText:HIDE_NOTE_BRACKETS];
}
/**************************/
- (void)repositionImages:(NSMutableArray *)imageList with:(NSMutableArray *)cList
{
	int oldV, oldM, newV,newM;
    NSEnumerator *enum1, *enum2;
    id newImage, oldImage, tempImage;
    enum1 = [imageList objectEnumerator];
    enum2 = [cList objectEnumerator];
    while ((newImage = [enum1 nextObject])) {
        oldImage = [enum2 nextObject];
        if (newImage && oldImage) {
            tempImage = [newImage copy];
			if ([newImage routineCode] == CRESC && [newImage isSplitCresc]) {
				[tempImage setStaffAssocOnly:[newImage staffAssoc]];
				[tempImage setStaffAssoc2:[newImage staffAssoc2]];
			}
			else if ([newImage routineCode] == TRILL && [newImage isSplitTrill]) {
				[tempImage setStaffAssocOnly:[newImage staffAssoc]];
				[tempImage setStaffAssoc2:[newImage staffAssoc2]];
			}
			else if ([newImage routineCode] == LINEHOR && [newImage isSplitLine]) {
				[tempImage setStaffAssocOnly:[newImage staffAssoc]];
				[tempImage setStaffAssoc2:[newImage staffAssoc2]];
			}
			else if (([newImage routineCode] == OCTAVA || [newImage routineCode] == OCTAVAB) && [newImage isSplitOctava]) {
				[tempImage setStaffAssocOnly:[newImage staffAssoc]];
				[tempImage setStaffAssoc2:[newImage staffAssoc2]];
			}
			else if ([newImage routineCode] == EXTENDED_PEDAL && [newImage isSplitPedal]) {
				[tempImage setStaffAssocOnly:[newImage staffAssoc]];
				[tempImage setStaffAssoc2:[newImage staffAssoc2]];
			}
			else [tempImage setStaffAssoc:[newImage staffAssoc]];
			
			
			oldM = [oldImage measureNum];
			oldV = [oldImage voiceNum];
			newM = [newImage measureNum];
			newV = [newImage voiceNum];
            
            [self copyDataFrom:oldImage to:newImage withChord:YES];
			
  			if ((oldM != newM) || (oldV != newV)) [[newImage score] shiftImageToDifferentVoice:newImage :newV :newM :oldV :oldM];
			
			
          	if (isAnyNote([newImage routineCode]) && [newImage chord])
                [[newImage chord] resetChord];
            [newImage adjustToSpine];
            [newImage adjustToStaff];
            [newImage afterUndo];
            [self copyDataFrom:tempImage to:oldImage withChord:NO];
            
			if (isATextImage([newImage routineCode])) [newImage resetAfterUndo];
            
            [self checkFree:tempImage];
        }
    }
}
/**************************/
- (void)adjustNewImages:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
        [image adjustToStaff];
        [image adjustToSpine];
    }
}
/**************************/
- (void)copyDataFrom:(id)theImage to:(id)saveImage withChord:(BOOL)includeChord
{
 	if ([theImage routineCode] == SMARTSLUR) {
		[saveImage reinstateOffsetsAndCoordsFrom:theImage];
	}
	else if ([theImage routineCode] == EXTENDEDSLUR) {
		[saveImage fixOffsetsAndCoords:theImage];
	}
	else {

		[saveImage setx1:[theImage x1]];
		[saveImage sety1:[theImage y1]];
		if ([theImage numCP] > 1) {
			[saveImage setx2:[theImage x2]];
			[saveImage sety2:[theImage y2]];
		}
		if ([theImage numCP] > 2) {
			[saveImage setx3:[theImage x3]];
			[saveImage sety3:[theImage y3]];
		}

	}

    [saveImage setVoiceNum:[theImage voiceNum]];
    [saveImage setMeasureNum:[theImage measureNum]];
    [saveImage setXOffset:[theImage xOffset]];
    if (includeChord) {
        if (isAnyNote([saveImage routineCode]) && [saveImage chord])
            [[saveImage chord] setXOffset:[theImage xOffset]];
    }
    [saveImage setBeatPos:[theImage beatPos]];
	if ([theImage routineCode] == CRESC && [theImage isSplitCresc]) {
		[saveImage setStaffAssocOnly:[theImage staffAssoc]];
		[saveImage setStaffAssoc2:[theImage staffAssoc2]];		
	}
	else if ([theImage routineCode] == TRILL && [theImage isSplitTrill]) {
		[saveImage setStaffAssocOnly:[theImage staffAssoc]];
		[saveImage setStaffAssoc2:[theImage staffAssoc2]];		
	}
	else if ([theImage routineCode] == LINEHOR && [theImage isSplitLine]) {
		[saveImage setStaffAssocOnly:[theImage staffAssoc]];
		[saveImage setStaffAssoc2:[theImage staffAssoc2]];		
	}
	else if (([theImage routineCode] == OCTAVA || [theImage routineCode] == OCTAVAB) && [theImage isSplitOctava]) {
		[saveImage setStaffAssocOnly:[theImage staffAssoc]];
		[saveImage setStaffAssoc2:[theImage staffAssoc2]];		
	}
	else if ([theImage routineCode] == EXTENDED_PEDAL && [theImage isSplitPedal]) {
		[saveImage setStaffAssocOnly:[theImage staffAssoc]];
		[saveImage setStaffAssoc2:[theImage staffAssoc2]];
	}
    else [saveImage setStaffAssoc:[theImage staffAssoc]];
	[saveImage setSteps:[theImage steps]];
    if (isAnyNote([theImage routineCode]) || isANoteWriterNote([theImage routineCode])) {
        [saveImage setAccOn:[theImage accOn]];
        [saveImage setAccidental:[theImage accidental]];
        [saveImage setKeyNote:[theImage keyNote]];
        [saveImage setAccForce:[theImage accForce]];
        [saveImage setAccPos:[theImage accPos]];
    }
    if (isAChord([theImage routineCode])) {
        [saveImage setCoordsFromCopy:theImage];
    }
    if (isAGraphic([theImage routineCode])) {
        [saveImage setMeasureNum2:[theImage measureNum2]];
        [saveImage setBeatPos2:[theImage beatPos2]];
        [saveImage countSteps2];
		if ([theImage routineCode] == CRESC) [saveImage setCrescMidY:[theImage crescMidY]];
    }
    if (isASlur([theImage routineCode])) {
        [saveImage setx3:[theImage x3]];
        [saveImage sety3:[theImage y3]];
        [saveImage setMeasureNum3:[theImage measureNum3]];
        [saveImage setBeatPos3:[theImage beatPos3]];
		[saveImage setSteps3:[theImage steps3]];
		if ([theImage routineCode] == DOUBLESLUR) {
        	[saveImage setEx1:[theImage eX1]];
        	[saveImage setEy1:[theImage eY1]];
        	[saveImage setEx2:[theImage eX2]];
        	[saveImage setEy2:[theImage eY2]];
			[saveImage setMeasureNumE1:[theImage measureNumE1]];
			[saveImage setBeatPosE1:[theImage beatPosE1]];
			[saveImage setStepsE1:[theImage stepsE1]];
			[saveImage setMeasureNumE2:[theImage measureNumE2]];
			[saveImage setBeatPosE2:[theImage beatPosE2]];
			[saveImage setStepsE2:[theImage stepsE2]];
		}
		else {
        	[saveImage setx4:[theImage x4]];
        	[saveImage sety4:[theImage y4]];
        	[saveImage setx5:[theImage x5]];
        	[saveImage sety5:[theImage y5]];
			[saveImage setMeasureNum4:[theImage measureNum4]];
			[saveImage setBeatPos4:[theImage beatPos4]];
			[saveImage setSteps4:[theImage steps4]];
			[saveImage setMeasureNum5:[theImage measureNum5]];
			[saveImage setBeatPos5:[theImage beatPos5]];
			[saveImage setSteps5:[theImage steps5]];
		}
    }
    if ([theImage routineCode] == FREEGRAPHIC || [theImage routineCode] == EXTENDED_PEDAL) {
        int numCP = [theImage numCP];
        int i;
        for (i = 3 ; i <= numCP; ++i) {
            [saveImage setXExtra:i :[theImage xExtra:i]];
            [saveImage setYExtra:i :[theImage yExtra:i]];
            [saveImage setMeasureNumExtra:i :[theImage measureNumExtra:i]];
            [saveImage setBeatPosExtra:i :[theImage beatPosExtra:i]];
            [saveImage setStepsExtra:i :[theImage stepsExtra:i]];
        }
    }
    if (isATuplet([theImage routineCode])) {
        [saveImage setOffsetsFrom:theImage];
    }
}
/**************************/
- (void)saveScorePositions:(id)theScore
{
    [[undoList objectAtIndex:currentUndoPos] savePositions:theScore
        :[theScore beatCounter]
        :[theScore cMeasure]
        :[theScore cPage]
        :[theScore staffNumber]
        :[theScore gStaffNumber]];
}
/**************************/
- (void)setRedoType:(int)newType
{
    [[undoList objectAtIndex:currentUndoPos] setUndoType:newType];
}
/**************************/
#define UNDO_MAX 64
- (void)setUndoType:(int)newType
{
    register int i;
    int count;
//    NSEnumerator *enum1;
    Undo *lastObject;
//    Undo *releasedObject;
    Undo *undoObject = [[Undo alloc] init];
//    id image;
    if ([undoList count] > currentUndoPos) {
        lastObject = [undoList objectAtIndex:currentUndoPos];
        if ([lastObject undoType] == ADD_PASTE) {
//            enum1 = [[lastObject imageList] objectEnumerator];
//            while (image = [enum1 nextObject]) [image retain];
        }
    }
    
    if (currentUndoPos > 0) {
        count = currentUndoPos;
        for (i = 0; i < count && [undoList count]; i++) {
 //           releasedObject = [undoList objectAtIndex:0];
            [undoList removeObjectAtIndex:0];
            currentUndoPos--;
        }
    }
    [self setUndoText:newType];
    [undoObject setUndoType:newType];
    [undoList insertObject:undoObject atIndex:currentUndoPos];  // this is 0 at the moment...
   if ([undoList count] - currentUndoPos > UNDO_MAX) {
//        releasedObject = [undoList lastObject];
        [undoList removeLastObject];
//        [releasedObject release];
    }
    [[score undoOutlet] setEnabled:YES];
    [[controller undoMenu] setEnabled:YES];
    [[controller controllerUndoOutlet] setEnabled:YES];
    [[score redoOutlet] setEnabled:NO];
    [[controller controllerRedoOutlet] setEnabled:NO];
    [[controller redoMenu] setEnabled:NO];

//    if (score) [score setOMDirty:YES];
//    else if (currentUndoPos > UNDO_MAX) {
//        releasedObject = [undoList objectAtIndex:0];
//        [undoList removeObject:releasedObject];
//        [releasedObject release];
//        currentUndoPos--;       
//    }
}
/**************************/
- (void)saveSingleImage:(id)image
{
    Undo *undoObject;
    if (currentUndoPos < [undoList count]) {
        undoObject = [undoList objectAtIndex:currentUndoPos];
        if (![[undoObject imageList] containsObject:image]) [[undoObject imageList] addObject:image];
    }
}
/**************************/
- (void)addNextImage:(id)image
{
    Undo *undoObject;
    if (currentUndoPos < [undoList count]) {
        undoObject = [undoList objectAtIndex:currentUndoPos];
        if (![[undoObject imageList] containsObject:image]) [[undoObject imageList] addObject:image];
    }
}
/**************************/
- (void)addRemovedImage:(id)image
{
    Undo *undoObject;
    if (currentUndoPos < [undoList count]) {
        undoObject = [undoList objectAtIndex:currentUndoPos];
        if (![[undoObject removedList] containsObject:image]) [[undoObject removedList] addObject:image];
    }
}
/**************************/
- (void)emptyStructureList
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    [[undoObject structureList] removeAllObjects];
}
/**************************/
- (void)addStructure:(id)image
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    if (![[undoObject structureList] containsObject:image]) [[undoObject structureList] addObject:image];
}
/**************************/
- (void)addNextBeam:(id)theImage
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    NSInteger count = [[undoObject imageList] count];
    if (![[undoObject imageList] containsObject:theImage]) [[undoObject imageList] addObject:theImage];
    if (count != [[undoObject imageList] count]) {
        [[undoObject imageList] addObject:[theImage copy]];
        [[[undoObject imageList] lastObject] setStaffAssoc:[theImage staffAssoc]];
    }
}
/**************************/
- (Undo *)undoObject
{
    return [undoList objectAtIndex:currentUndoPos];
}
/**************************/
- (void)copyImage:(id)theImage
{
    [[[undoList objectAtIndex:currentUndoPos] copyList] removeAllObjects]; // probably not necessary....
    [self buildCopy:theImage];
}
/**************************/
- (void)emptyCopyList
{
    [[[undoList objectAtIndex:currentUndoPos] copyList] removeAllObjects];	// this  sends a release ...
}
/**************************/
- (void)emptyRemovedList
{
    [[[undoList objectAtIndex:currentUndoPos] removedList] removeAllObjects];
}
/**************************/
- (void)copyEditList:(NSMutableArray *)eList
{
    NSEnumerator *enum1 = [eList objectEnumerator];
    id image;
    [[[undoList objectAtIndex:currentUndoPos] copyList] removeAllObjects]; // necessary ???
    while ((image = [enum1 nextObject])) [self buildCopy:image];
}
/**************************/
- (void)saveImage:(id)image andPrevious:(id)pImage
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    if (![[undoObject imageList] containsObject:image]) [[undoObject imageList] addObject:image];
    if (![[undoObject copyList] containsObject:pImage]) [[undoObject copyList] addObject:pImage];
}
/**************************/
- (void)buildCopy:(id)theImage
{
    NSInteger count;
    id image, nImage;
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    NSMutableArray *imageList = [undoObject imageList];
    NSMutableArray *copyList = [undoObject copyList];
    NSEnumerator *enum1, *enum2;
    if (isAnyNoteOrRest([theImage routineCode]) && [theImage isBeamed]) {
        enum1 = [[[theImage beam] noteList] objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if (isAChord([image routineCode])) {
                enum2 = [[image noteList] objectEnumerator];
                while ((nImage = [enum2 nextObject])) {
                    count = [imageList count];
                    if (![imageList containsObject:nImage]) [imageList addObject:nImage];
                    if (count != [imageList count]) {
                        [copyList addObject:[nImage copy]];
                        [[copyList lastObject] setStaffAssoc:[nImage staffAssoc]];
                    }
                }
            }
            else {
                count = [imageList count];
                if (![imageList containsObject:image]) [imageList addObject:image];
                if (count != [imageList count]) {
                    [copyList addObject:[image copy]];
                    [[copyList lastObject] setStaffAssoc:[image staffAssoc]];
                }
            }
        }
    }
    else {
        [copyList addObject:[theImage copy]];
        [[copyList lastObject] setStaffAssoc:[theImage staffAssoc]];
        [[undoObject imageList] addObject:theImage];
    }
}
/**************************/
- (void)saveCopy:(id)theImage
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    NSInteger count = [[undoObject imageList] count];
    if (![[undoObject imageList] containsObject:theImage]) [[undoObject imageList] addObject:theImage];
    if (count != [[undoObject imageList] count]) {
        [[undoObject copyList] addObject:[theImage copy]];
        [[[undoObject copyList] lastObject] setStaffAssoc:[theImage staffAssoc]];
    }
}
/**************************/
- (void)saveCopyNoStaffAssoc:(id)theImage
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    NSInteger count = [[undoObject imageList] count];
    if (![[undoObject imageList] containsObject:theImage]) [[undoObject imageList] addObject:theImage];
    if (count != [[undoObject imageList] count]) {
        [[undoObject copyList] addObject:[theImage copy]];
//        [[[undoObject copyList] lastObject] setStaffAssoc:[theImage staffAssoc]];
    }
}

/**************************/
- (void)saveSubBeam:(id)theImage
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
	[[undoObject imageList] addObject:theImage];
	[[undoObject copyList] addObject:[theImage copy]];
}	
/**************************/
- (void)saveChord:(id)chordImage
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    [[undoObject imageList] removeAllObjects];
    [[undoObject imageList] addObject:chordImage];
}
/**************************/
- (void)saveFont:(id)theImage
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    NSUInteger count = [[undoObject imageList] count];
    if ([theImage routineCode] == LYRICS) {
        if (![[undoObject imageList] containsObject:theImage]) [[undoObject imageList] addObject:theImage];
        if (count != [[undoObject imageList] count]) {
            [[undoObject copyList] addObject:[theImage lyricFont]];
        }
    }
}
/**************************/
- (void)addExtraImages:(NSMutableArray *)nList
{
    NSEnumerator *enum1 = [nList objectEnumerator];
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    NSUInteger count;
    id theImage;
    while ((theImage = [enum1 nextObject])) {
        count = [[undoObject imageList] count];
        if (![[undoObject imageList] containsObject:theImage]) [[undoObject imageList] addObject:theImage];
        if (count != [[undoObject imageList] count]) {
            [[undoObject copyList] addObject:[theImage copy]];
            [[[undoObject copyList] lastObject] setStaffAssoc:[theImage staffAssoc]];
        }
    }
}
/**************************/
- (void)saveList:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    id theImage;
    while ((theImage = [enum1 nextObject])) {
        [[undoObject copyList] addObject:[theImage copy]];
        [[[undoObject copyList] lastObject] setStaffAssoc:[theImage staffAssoc]];
        [[undoObject imageList] addObject:theImage];
    }
}
/**************************/
- (void)rebuildChordsAndBeams
{
    Undo *undoObject = [undoList objectAtIndex:currentUndoPos];
    NSMutableArray *imageList = [undoObject imageList];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:[imageList count]];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
         if (isAChord([image routineCode])) {
            if (![newList containsObject:image]) [newList addObject:image];
        }
        else if (isAnyNote([image routineCode]) && [image chord]) {
            if ([image wasInBeam]) [[image chord] setWasInBeam:[image wasInBeam]];
            if (![newList containsObject:[image chord]]) {
                [newList addObject:[image chord]];
            }
            if (![[[image chord] noteList] containsObject:image]) {
                [[[image chord] noteList] addObject:image];
            }
            [[image chord] sortNotes];
        }
        else if (![newList containsObject:image]) [newList addObject:image];
    }
    [imageList removeAllObjects];
    enum1 = [newList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [self addNextImage:image];
    }
    [newList removeAllObjects];
}
/**************************/
- (void)setMeasureNum:(int)mNum
{
    [[undoList objectAtIndex:currentUndoPos] setMeasureNum:mNum];
}
/**************************/
- (void)freeList:(NSMutableArray *)theList
{
    [theList removeAllObjects];		// JUST RELEASE ALL THE OBJECTS .....
}
/**************************/
- (void)freeDeadObjects
{
/*
    NSEnumerator *enum1 = [masterFreeList objectEnumerator];
    NWImage *image;
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == TIMESIG) {
            //           [[[[image score] mInfoList] objectAtIndex:[image measureNum]]
            //                removeTSAt:0.0];  //      WAS     removeTimeSig:image];

            // FIX THIS - should be Measure not MeasureINFO
	}
    }
    [masterFreeList removeAllObjects];
    [undoObject setUndoType:NO_UNDO];
*/
}
/**************************/
- (void)checkFree:(id)image
{
    if ([image isKindOfClass:[NWImage class]]) {
        if ([image routineCode] == TIMESIG) {
            [[[[image score] mInfoList] objectAtIndex:[image measureNum]]
            removeTimeSig:image];
        }
    }
}
/**************************/
- (void)clearUndo
{
	//
	// THIS SHOULD SET THE currentUndoPos back to 0 and clear the undoList
	//
	
/*    int lastType = [undoObject undoType];
    if (lastType != NO_UNDO) {
        [self freeList:[undoObject imageList]]; // no longer free the undo List
        if (lastType == MOVE_IMAGE || lastType == UNMOVE_IMAGE ||
            lastType == CHANGE_SIZE || lastType == ADD_BEAM ||
            lastType == UNADD_BEAM || lastType == REMOVE_BEAM ||
            lastType == UNREMOVE_BEAM || lastType == CHANGE_ACCIDENTAL ||
            lastType == FORM_TUPLET || lastType == UNFORM_TUPLET ||
            lastType == TIE_NOTES || lastType == UNTIE_NOTES ||
            lastType == REMOVE_TIES || lastType == UNREMOVE_TIES ||
            lastType == MERGE_NOTES || lastType == UNMERGE_NOTES ||
            lastType == SWALLOW_TIES || lastType == UNSWALLOW_TIES ||
            lastType == UNDO_SHOWTIME || lastType == UNDO_HIDETIME||
            lastType == UNDO_ADDARTIC || lastType == REDO_ADDARTIC ||
            lastType == UNDO_REMOVEARTIC || lastType == REDO_REMOVEARTIC ||
            lastType == UNDO_CHANGEARTIC || lastType == REDO_CHANGEARTIC ||
            lastType == UNDO_CHANGELINES || lastType == UNDO_LINEWIDTH ||
            lastType == UNDO_LINKLYRICS || lastType == REDO_LINKLYRICS ||
            lastType == UNDO_UNLINKLYRICS || lastType == REDO_UNLINKLYRICS ||
            lastType == UNDO_EXTENDLYRICS || lastType == REDO_EXTENDLYRICS ||
            lastType == UNDO_UNEXTENDLYRICS || lastType == REDO_UNEXTENDLYRICS ||
            lastType == SWITCH_VOICE || lastType == CHANGE_STAFF ||
            lastType == CHANGE_RHYTHM || lastType == CHANGE_NOTEHEAD ||
            lastType == SHIFT_ACCIDENTAL || lastType == SHIFT_DOT ||
            lastType == REMOVE_TUPLET || lastType == ADD_TUPLET ||
            lastType == ADD_TREMOLO || lastType == REMOVE_TREMOLO ||
            lastType == ADJUST_TREMOLO || lastType == FORCE_TREMOLO ||
            lastType == CONVERT_IMAGES || lastType == SHOW_ACCIDENTAL ||
            lastType == UNDO_CHANGEGRAPHICS || lastType == UNDO_CHANGEGLISS ||
            lastType == UNDO_GLISSNOTES || lastType == REDO_GLISSNOTES ||
            lastType == UNDO_REMOVEGLISS || lastType == REDO_REMOVEGLISS ||
            lastType == SHIFT_GLISS_START || lastType == SHIFT_GLISS_END) {
            [self freeList:[undoObject copyList]];  // NO LONGER FREE THE COPY LIST....
        }
        [undoObject setUndoType:NO_UNDO];
    }
*/
}
/**************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/**************************/
- (BOOL)canRedo
{
    if ([undoList count] && currentUndoPos > 0) return YES;
    else return NO;
}
/**************************/
 - (BOOL)canUndo
{
    if ([undoList count] && currentUndoPos < [undoList count]) return YES;
    else return NO;
}    
/********************************/
- (void)undoChangeBeatProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int mNum = [undoObj measureNum];
	int beatNum = [undoObj beatMarker];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	MSpine *spine = [score spineFromMeasure:mNum];
	if (spine) {
		prevPos = [spine undoBeatButton:beatNum :bLoc];
		if (prevPos != NO_POSITION) {
			[undoObj setButtonLocation:prevPos];
			if ([score multiPageDisplay]) 
				[score doCache:[spine measureArea] onPage:[[score findPageOfMeasure:mNum] pageNumber]];
		}
	}
}
/********************************/
- (void)undoChangeStaffPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int mNum = [undoObj measureNum];
	int staffNum = [undoObj staffButtonNum];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	System *system = [score findSystemFromMeasure:mNum];
	if (system) {
		prevPos = [system undoStaffButton:staffNum :bLoc];
		if (prevPos != NO_POSITION) {
			[undoObj setButtonLocation:prevPos];
			if ([score multiPageDisplay]) 
				[score doCache:[system systemRect] onPage:[[score findPageOfMeasure:mNum] pageNumber]];
		}
	}
}
/********************************/
- (void)undoChangeLyricPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int mNum = [undoObj measureNum];
	int staffNum = [undoObj staffButtonNum];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	System *system = [score findSystemFromMeasure:mNum];
	if (system) {
		prevPos = [system undoLyricButton:staffNum :bLoc];
		if (prevPos != NO_POSITION) {
			[undoObj setButtonLocation:prevPos];
			if ([score multiPageDisplay]) 
				[score doCache:[system systemRect] onPage:[[score findPageOfMeasure:mNum] pageNumber]];
		}
	}
}
/********************************/
- (void)undoChangeSysHPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int mNum = [undoObj measureNum];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	System *system = [score findSystemFromMeasure:mNum];
	if (system) {
		prevPos = [system undoSystemHButton :bLoc];
		if (prevPos != NO_POSITION) {
			[undoObj setButtonLocation:prevPos];
			if ([score multiPageDisplay]) 
				[score doCache:[system systemRect] onPage:[[score findPageOfMeasure:mNum] pageNumber]];
		}
	}
}
/********************************/
- (void)undoChangeSysVPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int mNum = [undoObj measureNum];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	System *system = [score findSystemFromMeasure:mNum];
	if (system) {
		prevPos = [system undoSystemVButton :bLoc];
		if (prevPos != NO_POSITION) {
			[undoObj setButtonLocation:prevPos];
			if ([score multiPageDisplay]) 
				[score doCache:[system systemRect] onPage:[[score findPageOfMeasure:mNum] pageNumber]];
		}
	}
}
/********************************/
- (void)undoChangeSysLabelPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int mNum = [undoObj measureNum];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	System *system = [score findSystemFromMeasure:mNum];
	if (system) {
		prevPos = [system undoSysLabelButton :bLoc];
		if (prevPos != NO_POSITION) {
			[undoObj setButtonLocation:prevPos];
			if ([score multiPageDisplay]) 
				[score doCache:[system systemRect] onPage:[[score findPageOfMeasure:mNum] pageNumber]];
		}
	}
}
/********************************/
- (void)undoChangePageTPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int pNum = [undoObj pageNum];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	Page *page;
	if (pNum < [[score pageList] count]) {
		page = [[score pageList] objectAtIndex:pNum];
		if (page) {
			prevPos = [page undoPageTButton :bLoc];
			if (prevPos != NO_POSITION) {
				[undoObj setButtonLocation:prevPos];
				if ([score multiPageDisplay]) 
					[score updateCache];
			}
		}
	}
}
/********************************/
- (void)undoChangePageBPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int pNum = [undoObj pageNum];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	Page *page;
	if (pNum < [[score pageList] count]) {
		page = [[score pageList] objectAtIndex:pNum];
		if (page) {
			prevPos = [page undoPageBButton :bLoc];
			if (prevPos != NO_POSITION) {
				[undoObj setButtonLocation:prevPos];
				if ([score multiPageDisplay]) 
					[score updateCache];
			}
		}
	}
}
/********************************/
- (void)undoChangePageRPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int pNum = [undoObj pageNum];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	Page *page;
	if (pNum < [[score pageList] count]) {
		page = [[score pageList] objectAtIndex:pNum];
		if (page) {
			prevPos = [page undoPageRButton :bLoc];
			if (prevPos != NO_POSITION) {
				[undoObj setButtonLocation:prevPos];
				if ([score multiPageDisplay]) 
					[score updateCache];
			}
		}
	}
}
/********************************/
- (void)undoChangePageLPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
	Undo *undoObj = [undoList objectAtIndex:currentUndoPos];
	int pNum = [undoObj pageNum];
	float bLoc = [undoObj buttonLocation];
	float prevPos;
	Page *page;
	if (pNum < [[score pageList] count]) {
		page = [[score pageList] objectAtIndex:pNum];
		if (page) {
			prevPos = [page undoPageLButton :bLoc];
			if (prevPos != NO_POSITION) {
				[undoObj setButtonLocation:prevPos];
				if ([score multiPageDisplay]) 
					[score updateCache];
			}
		}
	}
}
/********************************/
- (void)moveBeatButton:(int)mNum :(int)beatNum :(float)xPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:0 :mNum :beatNum :xPos];
}
/********************************/
- (void)moveStaffButton:(int)mNum :(int)staffNum :(float)yPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:0 :mNum :staffNum :yPos];
}
/********************************/
- (void)moveLyricButton:(int)mNum :(int)staffNum :(float)yPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:0 :mNum :staffNum :yPos];
}
/********************************/
- (void)moveSystemVButton:(int)mNum :(float)yPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:0 :mNum :0 :yPos];
}
/********************************/
- (void)moveSystemHButton:(int)mNum :(float)xPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:0 :mNum :0 :xPos];
}
/********************************/
- (void)moveSysLabelButton:(int)mNum :(float)xPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:0 :mNum :0 :xPos];
}
/********************************/
- (void)movePageTButton:(int)pNum :(float)yPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:pNum :0 :0 :yPos];
}
/********************************/
- (void)movePageBButton:(int)pNum :(float)yPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:pNum :0 :0 :yPos];
}
/********************************/
- (void)movePageRButton:(int)pNum :(float)xPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:pNum :0 :0 :xPos];
}
/********************************/
- (void)movePageLButton:(int)pNum :(float)xPos
{
    [[undoList objectAtIndex:currentUndoPos] setButtonLocations:pNum :0 :0 :xPos];
}
/********************************/
- (void)undoTuningProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList
{
    NSEnumerator *enum1, *enum2;
    int saveTuning;
    id newImage, oldImage;
    if ([imageList count]) {
        [score undrawCursor];
        [[controller editor] setEraseRect:imageList inScore:score];
        enum1 = [imageList objectEnumerator];
        enum2 = [copyList objectEnumerator];
        while ((newImage = [enum1 nextObject])) {
            oldImage = [enum2 nextObject];
            if (newImage && oldImage) {
                saveTuning = [newImage tuningValue];
                [newImage setTuningValue:[oldImage tuningValue]];
                [oldImage setTuningValue:saveTuning];
            }
        }
        [[controller editor] setRedrawMeasures:copyList inScore:score];
        [[undoList objectAtIndex:currentUndoPos] setUndoType:UNDO_TUNING];
        [self setUndoText:UNDO_TUNING];
    }
}


- (void)dealloc
{
    [undoList removeAllObjects];
    [saveBeamList removeAllObjects];
#ifdef DEBUG_NA
    NSLog(@"Undoer dealloc finished\n");
#endif

}

@end
