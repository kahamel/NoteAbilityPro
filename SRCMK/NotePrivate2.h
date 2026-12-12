/* Copyright 1988-1992, NeXT Inc.  All rights reserved. */
/*
  $Id: NotePrivate.h,v 1.2 1999/07/29 01:25:54 leigh Exp $
  Defined In: The MusicKit
*/
/*
  $Log: NotePrivate.h,v $
  Revision 1.2  1999/07/29 01:25:54  leigh
  Added Win32 compatibility, CVS logs, SBs changes

*/
#ifndef __MK__Note_H___
#define __MK__Note_H___

#import "MKNote.h"

#import "_MKParameter.h"


@interface MKNote(Private)

-_unionWith:aNote;
-_splitNoteDurNoCopy;
-(void)_setPerformer:anObj;
- _setPartLink:aPart order:(int)theOrder;
-_noteOffForNoteDur;

@end

#endif
