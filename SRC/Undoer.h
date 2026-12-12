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

@class ScoreView;
@class Controller;
@interface Undoer:NSObject

{
        int		currentUndoPos;
        NSMutableArray	*undoList;
        ScoreView		*score;
}
/*********************************************************************/
@property (nonatomic, assign) Controller *controller;
@property (nonatomic, retain) NSMutableArray *saveBeamList;

- (id)init;
- (void)setController:(Controller *)theController;
- (void)setNAScore:(ScoreView *)theScore;
- (id)lastScore;
- (void)undoLast;
- (void)redoLast;
- (BOOL)chooseUndo;
- (void)saveScorePositions:(id)theScore;
- (void)saveSingleImage:(id)image;
- (void)addNextImage:(id)image;
- (void)setUndoType:(int)newType;
- (void)setMeasureNum:(int)mNum;
- (void)clearUndo;
- (void)undoImageProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoImageProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoPasteProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoPasteProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoMoveProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoMoveProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoCutProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoCutProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeSizeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoFlipStemsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoFlipTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoTransposeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoEnharmonicProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoUnbeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoUnbeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoAccidentalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoFormTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoFormTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoTieNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoTieNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoRemoveTieProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoRemoveTieProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoMergeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoMergeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoToggleProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)swallowTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)unSwallowTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)flipTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)hideTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)hideBracketProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)hideLedgersProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)hideStemsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)hideAccBracketProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoRelDurProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoVelocityProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoMuteNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoShowTimeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)undoHideTimeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)undoAddArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)redoAddArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)undoRemoveArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)redoRemoveArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)undoChangeArticProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)undoChangeGraphicsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)undoChangeLinesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)undoLineWidthProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)undoLyricFontProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;		
- (void)undoLinkLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoLinkLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoUnLinkLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoUnLinkLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoExtendLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoExtendLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoUnExtendLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoUnExtendLyricProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoForceAccProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoUnForceAccProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoGlobalTextProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoFrameTextProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoSwitchVoiceProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeStaffProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoBuildChordProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoBuildChordProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)addDotProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)removeDotProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)changeRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)changeNoteheadProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)removeTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)addTupletProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)shiftAccidentalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)shiftDotProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)addSlashProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)removeSlashProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)addTremoloProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)removeTremoloProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)adjustTremoloProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)forceTremoloProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)buildMRestsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)unbuildMRestsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)hideNoteBracketProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)removeGClefProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)reinstateGClefProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)toggleGraphicsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)straightenBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)unstraightenBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)toggleFictaProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)convertImagesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)showAccidentalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)replaceTupletIn:(id)newImage with:(id)oldImage;
- (void)replaceBeamIn:(id)newImage with:(id)oldImage;
- (void)replaceTieIn:(id)newImage with:(id)oldImage;
- (void)undoTransposePlaybackProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeGlissProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoGlissNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoGlissNotesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)replaceGlissIn:(id)newImage with:(id)oldImage;
- (void) undoRemoveGlissProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void) redoRemoveGlissProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)shiftGlissStartProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)shiftGlissEndProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoAddFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoAddFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoRemoveFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoRemoveFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeFermataProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoCutShiftProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoCutShiftProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoDottedTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoDottedTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoSolidTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoSolidTiesProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeBeatProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeStaffPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeSysHPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeSysVPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeLyricPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangePageTPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangePageBPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangePageRPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangePageLPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeSysLabelPosProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;

- (Undo *)undoObject;
- (void)copyImage:(id)theImage;
- (void)copyEditList:(NSMutableArray *)eList;
- (void)buildCopy:(id)theImage;
- (void)repositionImages:(NSMutableArray *)imageList with:(NSMutableArray *)cList;
- (void)doImageSize:(NSMutableArray *)imageList with:(NSMutableArray *)cList;
- (void)rebuildChordsAndBeams;
- (void)copyDataFrom:(id)theImage to:(id)saveImage withChord:(BOOL)includeChord;
- (void)adjustNewImages:(NSMutableArray *)imageList;
- (void)freeList:(NSMutableArray *)theList;
- (void)checkFree:(id)image;
- (void)emptyCopyList;
- (void)saveCopy:(id)theImage;
- (void)saveList:(NSMutableArray *)imageList;
- (void)addNextBeam:(id)image;
- (void)addExtraImages:(NSMutableArray *)nList;
- (void)setUndoText:(int)newType;
- (void)saveFont:(id)image;
- (void)saveChord:(id)chordImage;
- (void)freeDeadObjects;
- (void)emptyRemovedList;
- (void)emptyStructureList;
- (void)addRemovedImage:(id)image;
- (void)addStructure:(id)image;
- (void)saveImage:(id)image andPrevious:(id)pImage;
- (void)dealloc;
- (BOOL)canRedo;
- (BOOL)canUndo;
//1.962
- (void)moveBeatButton:(int)mNum :(int)beatNum :(float)xPos;
- (void)moveStaffButton:(int)mNum :(int)staffNum :(float)yPos;
- (void)moveLyricButton:(int)mNum :(int)staffNum :(float)yPos;
- (void)moveSystemVButton:(int)mNum :(float)yPos;
- (void)moveSystemHButton:(int)mNum :(float)xPos;
- (void)moveSysLabelButton:(int)mNum :(float)xPos;
- (void)movePageTButton:(int)pNum :(float)yPos;
- (void)movePageBButton:(int)pNum :(float)yPos;
- (void)movePageRButton:(int)pNum :(float)xPos;
- (void)movePageLButton:(int)pNum :(float)xPos;
- (void)undoChangeToGraphicProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoChangeToRegularProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoConvertToExtendedProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoConvertToRegularProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoAnnotationTextProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoClearSlurProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoClearSlurProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoFlipSlurProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoFeatherProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoFeatherProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoClearFeatherProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoClearFeatherProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)saveSubBeam:(id)theImage;
- (void)undoHideRestsProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoDoubleRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoDoubleRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoHalfRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoHalfRhythmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoToggleNoteProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)toggleDurationBarProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoOvalTextProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoArtHarmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoArtHarmProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoNienteProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoTrillAccProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoTrillAccProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoExtendBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoExtendBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoClearExtendBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoClearExtendBeamProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoCancelTransposeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoCancelTransposeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoPedalMarkersProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoPedalMarkersProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoAddPedalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoAddPedalProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoPedalTypeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoPedalTypeProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoStraightenCrescProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)redoStraightenCrescProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)undoTuningProc:(NSMutableArray *)imageList :(NSMutableArray *)copyList;
- (void)saveCopyNoStaffAssoc:(id)theImage;

/*********************************************************************/

@end
