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
extern int isANumber(char c);
extern float khRound64(float value);
extern float khRound(float value);
extern int iRound(float value);
extern float roundThree(float value);
extern float roundFour(float value);
extern float roundTwo(float value);
extern float durRound(float value);
extern float fAbs(float value);
extern float fRem(float val1, float val2);
extern int khAbs(int value);
extern float halfRound(float value);
extern float quarterRound(float value);
extern BOOL isAGraceImage(int rCode);
extern BOOL isAColorGraphic(int rCode);
extern BOOL isANathanNote(int rCode);
extern BOOL isANathanGraceNote(int rCode);
extern BOOL isANoteOrNathan(int rCode);
extern BOOL isAnyGraceNote(int rCode);
extern BOOL isAnyNote(int rCode);
extern BOOL isAnyNoteOrRest(int rCode);
extern BOOL isAnyNoteOrRestOrLyric(int rCode);
extern BOOL isANoteOrRestOrLyric(int rCode);
extern BOOL isAnyNoteOrRestNotWhole(int rCode);
extern BOOL isANoteOrRestNotWhole(int rCode);
extern BOOL isAnyNoteOrLuteCharOrPChange(int rCode);
extern BOOL isAnyNoteOrLuteChar(int rCode);
extern BOOL isANote(int rCode);
extern BOOL isAGraceNote(int rCode);
extern BOOL isAChord(int rCode);
extern BOOL isARest(int rCode);
extern BOOL isAGraceRest(int rCode);
extern BOOL isAnyRest(int rCode);
extern BOOL isANoteOrRest(int rCode);
extern BOOL isABeamedNote(int rCode);
extern BOOL isATextImage(int rCode);
extern BOOL isAClef(int rCode);
extern BOOL isAMoveableClef(int rCode);
extern BOOL isAnOrnament(int rCode);
extern BOOL isADynamic(int rCode);
extern BOOL isAnArticulation(int rCode);
extern BOOL isAMoveArtic(int rCode);
extern BOOL isAGraphic(int rCode);
extern BOOL isANoteWriterGraphic(int rCode);
extern BOOL isASlur(int rCode);
extern BOOL isADrawGraphic(int rCode);
extern BOOL isTextOrLyric(int rCode);
extern BOOL isAMoveBarline(int rCode);
extern BOOL isALine(int rCode);
extern BOOL isATuplet(int rCode);
extern BOOL isALyric(int rCode);
extern BOOL isABrace(int rCode);
extern BOOL isAMoveAcc(int rCode);
extern BOOL shouldTranspose(int rCode);
extern float multForDots(int dCount);
extern int calcDots (float dur, float baseDur);
extern int braceConvert[];
extern int clefConvert[];
extern int moveClefConvert[];
extern int baseValueTable[];
extern int keyNoteTable[];
extern int keySigTable[];
extern int stepTable[];
extern int accTable[];
extern float durTable[];
extern float durRestTable[];
extern float measureDiv[];
extern float max(float x, float y);
extern float min(float x, float y);
extern int khlog2(float base, float *inValue);
extern int clefItemFromCode(int rCode);
extern BOOL isAnArrowKey(int kCode);
extern int whichArrowKey(int kCode);
extern int getBaseValue(int clef);
extern void reduceGuidoDur(int *durN, int *durD);
extern int meterFromCode(int nCode, int dCode);
extern int thirtyMap(int code);
extern int denomSlider(int value);
extern BOOL isAQuickKey(int kCode);
extern void transferString(char *outS, char *inS);
extern BOOL isAFermata(int rCode);
extern void hexEncode(char *inBuf, char *outBuf);
extern int tempoSliderFromValue(int value);
extern int convertRoutineCodeToGraphic(int inCode);
extern int convertRoutineCodeToRegular(int inCode);
extern BOOL isANoteWriterImage (int rCode);
extern BOOL isANoteWriterNote(int rCode);
extern BOOL isANoteWriterRest(int rCode);
extern BOOL isANoteWriterNoteOrRest(int rCode);
extern BOOL isANoteWriterBeam(int rCode);
extern BOOL isAnASText(int rCode);
extern float roundTempo(float value);
extern BOOL isADrawOrImportGraphic(int rCode);
extern float smartDurRound(float value);
extern float getBaseDuration(int inCode);
extern BOOL isAnyNoteOrRestOrCypher(int rCode);
extern BOOL isANoteOrRestOrCypher(int rCode);
extern BOOL isAnyNoteOrCypher(int rCode);
extern BOOL isADynamicOrCresc(int rCode);
extern double khRoundDuration(double inValue, float durationValue);
