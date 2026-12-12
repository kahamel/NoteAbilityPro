/*
 *  _ScorefileVarExterns.h
 *  ConductorKH
 *
 *  Created by Keith Hamel on 1/3/06.
 *  Copyright 2006 __MyCompanyName__. All rights reserved.
 *
 */

#include <Carbon/Carbon.h>

extern _MKParameter *_MKSFVarGetParameter(id sfVar);
extern _ScorefileVar *_MKNewScorefileVar(_MKParameter *aPar,NSString * name,BOOL untyped, BOOL isReadOnly);
extern int _MKSFVarInternalType(id sfVar);
extern _MKParameterUnion *_MKSFVarRaw(id sfVar);
extern int _MKSetDoubleSFVar(id sfVar,double floval);
extern int _MKSetIntSFVar(id sfVar,int  intval);
extern int _MKSetStringSFVar(id sfVar,NSString * strval);
extern int _MKSetEnvSFVar(id sfVar,id envelope);
extern int _MKSetWaveSFVar(id sfVar,id waveTable);
extern int _MKSetObjSFVar(id sfVar,id anObj);
extern id _MKSetScorefileVarPreDaemon();
extern id _MKSetScorefileVarPostDaemon();
extern id _MKSetReadOnlySFVar(id sfVar,BOOL yesOrNo);

