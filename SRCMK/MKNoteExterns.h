/*
 *  MKNoteExterns.h
 *  ConductorKH
 *
 *  Created by Keith Hamel on 1/3/06.
 *  Copyright 2006 __MyCompanyName__. All rights reserved.
 *
 */

#include <Carbon/Carbon.h>

extern NSHashEnumerator *MKInitParameterIteration(id aNote);  //REMOVED BY KAH

extern int MKNextParameter(id aNote, NSHashEnumerator *aState);  // REMOVED BY KAH

extern id MKSetNoteParToDouble(id aNote,int par,double value);
extern id MKSetNoteParToInt(id aNote,int par,int value);
extern id MKSetNoteParToString(id aNote,int par,NSString *value);
extern id MKSetNoteParToEnvelope(id aNote,int par,id envObj);
extern id MKSetNoteParToWaveTable(id aNote,int par,id waveObj);
extern id MKSetNoteParToObject(id aNote,int par,id anObj);
extern double MKGetNoteParAsDouble(id aNote,int par);
extern int MKGetNoteParAsInt(id aNote,int par);
extern NSString *MKGetNoteParAsString(id aNote,int par);
extern NSString *MKGetNoteParAsStringNoCopy(id aNote,int par);
extern id MKGetNoteParAsEnvelope(id aNote,int par);
extern id MKGetNoteParAsWaveTable(id aNote,int par);
extern id MKGetNoteParAsObject(id aNote,int par);
extern BOOL MKIsNoteParPresent(id aNote,int par);
