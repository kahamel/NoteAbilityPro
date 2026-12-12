/*
  $Id: ScoreRecorderPrivate.h,v 1.3 2005/05/11 02:12:05 leighsmith Exp $
  Defined In: The MusicKit
 
  Copyright (c) 1988-1992, NeXT Computer, Inc.
  Portions Copyright (c) 1999-2005, The MusicKit Project.
*/
#ifndef __MK__ScoreRecorder_H___
#define __MK__ScoreRecorder_H___

#import "MKScoreRecorder.h"

@interface MKScoreRecorder(Private)

- (void) _firstNote: (MKNote *) aNote;
- _afterPerformance;

@end

#endif
