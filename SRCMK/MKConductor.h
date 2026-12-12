
#import <Foundation/Foundation.h>

@class MKMidi;
@class MKConductor;


#ifndef __MK_Conductor_H___
#define __MK_Conductor_H___

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSThread.h>
#import "SndKit/SndKit.h"

// Enforce C name mangling to allow linking MusicKit functions to C++ code
#ifdef __cplusplus
extern "C" {
#endif

typedef struct _MKMsgStruct { 
    double _timeOfMsg;     
    SEL _aSelector;       
    id _toObject;	       
    int _argCount;             
    BOOL _retainArg1;
    BOOL _retainArg2;
    id _arg1;
    id _arg2;
    struct _MKMsgStruct *_next;	
    IMP _methodImp;        
    id *_otherArgs;
    BOOL _conductorFrees;  
    BOOL _onQueue;      
    struct _MKMsgStruct *_prev;
    MKConductor *_conductor;
} MKMsgStruct;

#define MK_ENDOFTIME (6000000000.0) /* A long time, but not as long as MK_FOREVER */

/* Time functions */
extern double MKGetTime(void);           /* Returns the time in seconds. */
extern double MKGetDeltaT(void);         /* Returns deltaT, in seconds. */
extern void MKSetDeltaT(double val);     /* Sets deltaT, in seconds. */
extern double MKGetDeltaTTime(void);     /* Returns deltaT + time, in seconds. */

/* The following modes determine how deltaT is interpreted. */
#define MK_DELTAT_DEVICE_LAG 0
#define MK_DELTAT_SCHEDULER_ADVANCE 1
 
extern void MKSetDeltaTMode(int newMode);
extern int MKGetDeltaTMode(void);
extern double MKSetTime(double newTime); /* Rarely used */

extern MKMsgStruct 
  *MKNewMsgRequest(double timeOfMsg, SEL whichSelector, id destinationObject, int argCount, ...);

extern MKMsgStruct 
  *MKNewMsgRequestWithObjectArgs(double timeOfMsg, SEL whichSelector, id destinationObject,
		   int argCount, id arg1, BOOL, id arg2, BOOL);

extern void 
  MKScheduleMsgRequest(MKMsgStruct *aMsgStructPtr, id conductor);

extern MKMsgStruct *
  MKCancelMsgRequest(MKMsgStruct *aMsgStructPtr);

extern MKMsgStruct *
  MKRescheduleMsgRequest(MKMsgStruct *aMsgStructPtr, id conductor,
			 double timeOfNewMsg, SEL whichSelector,
			 id destinationObject, int argCount, ...);

extern MKMsgStruct *
  MKRescheduleMsgRequestWithObjectArgs(MKMsgStruct *aMsgStructPtr, id conductor,
			 double timeOfNewMsg, SEL whichSelector,
			 id destinationObject, int argCount,
			 id arg1, BOOL retainArg1,
			 id arg2, BOOL retainArg2);

extern MKMsgStruct *
  MKRepositionMsgRequest(MKMsgStruct *aMsgStructPtr, double newTimeOfMsg);

extern void MKFinishPerformance(void);

@interface MKConductor: NSObject
{
  /*! @var time Current Time in beats, updated (for all instances) after timed entry fires off. */
    double time;       
  /*! @var nextMsgTime Time, in seconds, when next message is scheduled to be sent by this MKConductor. */
    double nextMsgTime;           // sb: relative to start of performance, I think.
    /* nextMsgTime = (nextbeat - time) * beatSize */
  /*! @var beatSize The duration of a single beat in seconds. */
    double beatSize;    
  /*! @var timeOffset Performance timeOffset in seconds. */
    double timeOffset;
  /*! @var isPaused YES if this instance is paused. Note that pausing
    all MKConductors through the pause factory method doesn't set this
    to YES. */ 
    BOOL isPaused;      
  /*! @var delegate The object's delegate. */
    id delegate;
  /*! @var activePerformers NSMutableArray object of active performers
    using this conductor. Don't alter this NSMutableArray. */
    NSMutableArray *activePerformers;
  /*! @var MTCSync MIDI Time Code synchronization object, if any. */
    id MTCSynch;

    /* Internal use only */
@private
    MKMsgStruct *_msgQueue;
    MKConductor *_condNext;
    MKConductor *_condLast;
    double _pauseOffset;
    double inverseBeatSize;
    double oldAdjustedClockTime;
    MKMsgStruct *pauseFor;
    unsigned char archivingFlags;
    unsigned char delegateFlags;
}
 
//+ allocWithZone: (NSZone *) zone;

/*!
  @return Returns an id.
  @brief Creates and returns a new MKConductor object with a tempo of 60.0
  beats per minute, allocated from the default zone.

  You must send
  <b>init </b>to the new instance.  If a performance is currently in
  progress, this does nothing and returns <b>nil</b>.
*/
//+ alloc;

/*!
  @return Returns an id.
  @brief Initializes a new MKConductor.

  You must send this message after
  using <b>alloc</b> or <b>allocFromZone:</b> to create a
  MKConductor.
*/
- init;

/*!
  @return Returns an id.
  @brief <i>This method is superceded by <b>+lockPerformance </b>and
  <b>+unlockPerformance</b>.</i>  
  
  Updates every MKConductor's notion of time.

  This method
  may be invoked just before you send a message or call a
  C function that affects the performance.  Typical
  examples include methods that are in response to the
  user's actions, methods that send MKNotes directly to
  MKInstruments, and methods, such as <b>pause</b> and
  <b>resume</b>, that are sent to a MKConductor object or
  to the MKConductor class.  You do not need to send this
  message if you are invoked in response to MKConductor or
  MKMidi messages.  Returns the receiver.
*/
+ adjustTime; 

/*!
  @brief Starts a performance.
  @return Returns an id.
  
  All MKConductor objects begin at the same
  time.  If the performance is clocked and you don't have a running
  NSRunLoop, this does nothing and returns <b>nil</b>.
			  In all other cases, the receiver is returned; however,
  if the performance is unclocked, this method doesn't return until
  the performance is over.
*/
+ startPerformance;

/*!
  @return Returns an MKConductor.
  @brief Returns the defaultConductor.

  
*/
+ (MKConductor *) defaultConductor; 

/*!
  @return Returns a BOOL.
  @brief Returns <b>YES</b> if a performance is currently taking place (even
  if it's paused), otherwise returns <b>NO</b>.

  
*/
+(BOOL) inPerformance; 

/*!
  @return Returns an id.
  @brief Ends the performance.

  All enqueued messages are removed (from
  MKConductor instances' message queues - not from the before- and
  after-performance queues) and the <b>after-performance</b> messages
  are sent<b>. </b>If<b> finishWhenEmpty</b> is <b>YES</b>, this
  message is automatically sent when all message queues are exhausted.
  Returns <b>nil</b>.
*/
+ finishPerformance; 

/*!
  @return Returns an id.
  @brief Pauses the performance.

  The performance is suspended until the
  MKConductor class receives the <b>resumePerformance</b> message. 
  You can't pause an unclocked performance; returns <b>nil</b> if the
  performance is unclocked.  Otherwise returns the receiver.  This
  message is ignore and the receiver is returned if a performance
  isn't in progress.  You cannot pause a performance in which a
  MKConductor is synchronizing to MIDI time code.   An attempt to do
  so will be ignored.     
*/
+ pausePerformance; 

/*!
  @return Returns a BOOL.
  @brief Returns <b>YES</b> if the performance is paused, otherwise returns
  <b>NO</b>.

  
*/
+ (BOOL) isPaused; 

/*!
  @return Returns an id.
  @brief Resumes a  performance, allowing it to continue from where it was
  paused.

  If the performance is unclocked, return <b>nil</b>,
  otherwise returns the receiver.
*/
+ resumePerformance; 

/*!
  @return Returns an id.
  @brief Returns the MKConductor instance that's currently sending a message,
  or <b>nil</b> if no message is being sent.

  
*/
+ currentConductor; 

/*!
  @return Returns an id.
  @brief Returns the clockConductor.

  
*/
+ clockConductor;

/*!
  @param  yesOrNo is a BOOL.
  @return Returns an id.
  @brief If <i>yesOrNo</i> is <b>YES</b> (the default), the MKConductors
  dispatches each message at the specified time, waiting if necessary.

  
  If <b>NO</b>, messages are sent as quickly as possible.  In an
  unclocked performance, a subsequent startPerformance message doesn't
  return until the performance is over, thus effectively disabling the
  user interface.  Does nothing and returns <b><i>nil</i></b><i></i>
  if a performance is in progress, otherwise returns the
  receiver.<i></i>   Unclocked performances involving MIDI time code
  conductors are not supported.   
*/
+ setClocked: (BOOL) yesOrNo; 

/*!
  @return Returns a BOOL.
  @brief Returns <b>YES</b> if the performance is clocked, <b>NO</b> if it
  isn't.

  By default, a performance is clocked.
*/
+ (BOOL) isClocked; 

/*!
  @param  yesOrNo is a BOOL.
  @return Returns an id.
  @brief If <i>yesOrNo</i> is <b>YES</b> (the default), the performance is
  terminated when all the MKConductors' message queues are empty.

  If
  <b>NO</b>, the performance continues until the
	  <b>finishPerformance</b> message is sent to the MKConductor class.
*/
+ setFinishWhenEmpty: (BOOL) yesOrNo; 

/*!
  @return Returns a BOOL.
  @brief Returns <b>YES</b> if a performance is in progress and all the
  MKConductor instances' message request queues are are empty,
  otherwise returns <b>NO.</b>
*/
+ (BOOL) isEmpty;

/*!
  @return Returns a BOOL.
  @brief Returns <b>YES</b> if the performance will finish when all
  MKConductors' message queues are empty, <b>otherwise returns
  NO</b>.

  
*/
+ (BOOL) finishWhenEmpty;

/*!
  @param  newDeltaT is a double.
  @brief Set the delta time in seconds.

  
  @see <b>MKSetDeltaT()</b>
*/
+ (void) setDeltaT: (double) newDeltaT;

/*!
  @return Returns a double.
  @brief Returns the delta time in seconds.

  
*/
+ (double) deltaT;

/*!
  @return Returns an id.
  @brief Returns a new MKConductor created through <b>[MKConductor new]</b>.

  
*/
- copyWithZone: (NSZone *) zone;

/*!
  @return Returns a BOOL.
  @brief Returns <b>YES</b> if the receiver is paused.

  
*/
- (BOOL) isPaused; 

/*!
  @return Returns an id.
  @brief Pauses the performance of the receiver and sends <b>hasPaused:</b>
  to its delegate.

  The effect is restricted to the present
  performance.  Invoke <b>resume</b> to unpause a MKConductor.  You
  can't pause the clockConductor; returns <b>nil</b> in this case (and
  the delegate message isn't sent).  Otherwise returns the receiver. 
  Note that you can pause a MKConductor object before a performance
  begins.  You cannot pause a MKConductor that is synchronizing to
  MIDI time code.  An attempt to do so is ignored.
*/
- pause; 

/*!
  @param  seconds is a double.
  @return Returns an id.
  @brief A convenience method.

  Pauses the performance of the receiver, sends
  <b>hasPaused:</b> to its delegate, and schedules a request for
  <b>resume</b> to be sent to the receiver in <i>seconds</i> seconds. 
  If the receiver is currently paused through a previous invocation of
  this method, the current <b>resume</b> request supercedes the
  previous one.  The effect is restricted to the present performance. 
  You can't pause the clockConductor; returns <b>nil</b> in this case
  (and the delegate message isn't sent).  Otherwise returns the
  receiver.  Note that you can invoke this method before a performance
  begins; the <b>resume</b> message is enqueued to be sent
  <i>seconds</i> seconds after the performance starts.
*/
- pauseFor: (double) seconds;

/*!
  @return Returns an id.
  @brief Resumes the receiver's performance and returns the receiver.

  If the
  receiver isn't currently paused, this has no effect.
*/
- resume; 

/*!
  @param  newBeatSize is a double.
  @return Returns a double.
  @brief Sets the tempo by changing the size of a beat to <i>newBeatSize</i>,
  measured in seconds.

  The default beat size is 1.0 (one second). 
  Attempts to set the tempo of the clockConductor are ignored. 
  Returns the previous beat size.
*/
- (double) setBeatSize: (double) newBeatSize; 

/*!
  @return Returns a double.
  @brief Returns the size of the receiver's beat in seconds.

  
*/
- (double) beatSize; 

/*!
  @param  newTempo is a double.
  @return Returns a double.
  @brief Sets the receiver's tempo to <i>newTempo</i>, measured in beats per
  minute.

  Attempts to set the tempo of the clockConductor are
  ignored.  Returns the previous tempo.
*/
-(double) setTempo: (double) newTempo; 

/*!
  @return Returns a double.
  @brief Returns the receiver's tempo in beats per minute.

  
*/
- (double) tempo; 

// KAH ADDED THIS TO RESTART AFTER A PAUSE...

- (double) restartConductorAt:(double)cTime;

/*!
  @brief Sets the receiver's performance time offset to <i>newTimeOffset</i>
  seconds.

  Keep in mind that since the offset is measured in seconds,
  it's not affected by the receiver's tempo.  Attempts to set the
  offset of the clockConductor are ignored. Returns the previous time
  offset.
 @param  newTimeOffset is a double.
 @return Returns a double.
*/
- (double) setTimeOffset: (double) newTimeOffset; 

/*!
  @return Returns a double.
  @brief Returns the receiver's performance time offset in seconds.
*/
- (double) timeOffset; 

/*!
  @brief Places, in the receiver's message request queue, a request for
  <i>aSelector</i> to be sent to <i>toObject</i> at time <i>beats</i>
  beats from the receiver's notion of the current time.

  To ensure
  that the receiver's notion of time is up to date, you should send
  <b>lockPerformance</b> before invoking this method and
  <b>unlockPerformance</b>afterwards.   <i>argCount</i>  specifies the
  number of four-byte arguments to <i>aSelector</i> followed by the
  arguments themselves, seperated by commas (two arguments,
  maximum).
 @param  aSelector is a SEL.
 @param  toObject is an id.
 @param  beats is a double.
 @param  argCount,... is an int counting variable arguments.
 @return Returns an id.
 */
- sel: (SEL) aSelector to: toObject withDelay: (double) beats argCount: (int) argCount, ...;

/*!
  @brief Places, in the receiver's message request queue, a request for
  <i>aSelector</i> to be sent to <i>toObject</i> at time <i>beats</i>
  beats from the receiver's notion of the current time.

  To ensure that the receiver's notion of time is up to date, you should send
  <b>lockPerformance</b> before invoking this method and
  <b>unlockPerformance</b>afterwards.   <i>argCount</i>  specifies the
  number of four-byte arguments to <i>aSelector</i>. If arg1 or arg2 are
  objects, set the retain: argument following them to TRUE to prevent
  the object from any chance of deallocation between this method being
  called, and the message being dispatched.
  @param  aSelector is a SEL.
  @param  toObject is an id.
  @param  beats is a double.
  @param  argCount is an int
  @param  arg1 is an id or any 4-byte data type
  @param  retainArg1 is a BOOL
  @param  arg2 is an id or any 4-byte data type
  @param  retainArg2 is a BOOL
  @return Returns an id.
 */
- (id) sel: (SEL) aSelector
	to: (id) toObject
 withDelay: (double) beats
  argCount: (int) argCount
      arg1: (id) arg1 
    retain: (BOOL) retainArg1
      arg2: (id) arg2 
    retain: (BOOL) retainArg2;

/*!
  @brief Places, in the receiver's message request queue, a request for
  <i>aSelector</i> to be sent to <i>toObject</i> at time <i>time</i>
  beats from the beginning of the receiver's performance.

  <i>argCount</i> specifies the number of four-byte arguments to
  <i>aSelector</i> followed by the arguments themselves, seperated by
  commas (two arguments, maximum). 
 @param  aSelector is a SEL.
 @param  toObject is an id.
 @param  time is a double.
 @param  argCount,... is an int counting variable arguments.
 @return Returns an id.
 */
- sel: (SEL) aSelector to: toObject atTime: (double) time argCount: (int) argCount, ...;

/*!
  @brief Places, in the receiver's message request queue, a request for
  <i>aSelector</i> to be sent to <i>toObject</i> at time <i>time</i>
  beats from the beginning of the receiver's performance.

  <i>argCount</i> specifies the number of four-byte arguments to
  <i>aSelector</i>. If arg1 or arg2 are
	  objects, set the retain: argument following them to TRUE to prevent
	  the object from any chance of deallocation between this method being
	  called, and the message being dispatched.
 @param  aSelector is a SEL.
 @param  toObject is an id.
 @param  time is a double.
 @param  argCount,... is an int
 @param  arg1 is an object or any 4-byte type
 @param  retainArg1 is a BOOL
 @param  arg2 is an object or any 4-byte type
 @param  retainArg2 is a BOOL
 @return Returns an id.
 
 */
-    sel: (SEL) aSelector 
      to: (id) toObject 
  atTime: (double) time
argCount: (int) argCount
    arg1: (id) arg1 
  retain: (BOOL) retainArg1
    arg2: (id) arg2 
  retain: (BOOL) retainArg2;
/*!
  @brief Same as <tt>[[MKConductor clockConductor] time]</tt>.
  
  Returns the current performance time, in seconds.  This doesn't
  include time that the performance has been paused, nor does it
  include the performance's delta time.  If a performance isn't in
  progress, MK_NODVAL is returned .  Use <b>MKIsNoDVal()</b> to check
  for this return value.
 @return Returns a double.
*/
+ (double) timeInSeconds; 

/*!
  @brief Returns the receiver's notion of the current time in
  beats.
  @return Returns a double.
*/
- (double) timeInBeats; 

/*!
  @brief Removes all message requests from the receiver's message request
  queue and returns the receiver.

  Doesn't send any of the messages.
 @return Returns an id.
*/
- emptyQueue; 

/*!
  @brief Returns <b>YES</b> if the receiver is currently sending a message
  from its message request queue.
 @return Returns a BOOL.
*/
- (BOOL) isCurrentConductor;

/*!
  @param  aSelector is a SEL.
  @param  toObject is an id.
  @param  argCount,... is an int.
  @return Returns a MKMsgStruct *.
  @brief Enqueues a request for <i>aSelector</i> to be sent to
  <i>toObject</i> immediately after the current (or next) performance
  ends.

  <i>argCount</i> specifies the number of four-byte arguments
  to <i>aSelector</i> followed by the arguments themselves, separated
  by commas (two arguments, maximum).  You can enqueue as many of
  these requests as you want; they're sent in the order that they were
  enqueued.  Returns a pointer to a <i>message request structure that
  can be passed to</i><b> a C function such as MKCancelMsgRequest()</b>.
*/
+ (MKMsgStruct *) afterPerformanceSel: (SEL) aSelector
				   to: (id) toObject
			     argCount: (int) argCount, ...; 

/*!
  @brief Enqueues a request for <i>aSelector</i> to be sent to
  <i>toObject</i> immediately after the current (or next) performance
  ends.

  <i>argCount</i> specifies the number of four-byte arguments
  to <i>aSelector</i>. arg1 and arg2 can be objects or other 4-byte
  object types (eg int). If either is an object, specify retain:TRUE
  for that object, and it will receive retain and release messages, meaning
  that they should not become accidentally deallocated before the message
  containing them as arguments is dispatched.
  You can enqueue as many of
  these requests as you want; they're sent in the order that they were
  enqueued.  Returns a pointer to a <i>message request structure that
  can be passed to</i><b> a C function such as MKCancelMsgRequest()</b>.
 @param  aSelector is a SEL.
 @param  toObject is an id.
 @param  argCount is an int.
 @param  arg1 is an id or any 4-byte type.
 @param  retainArg1 is a BOOL.
 @param  arg2 is an id or any 4-byte type.
 @param  retainArg2 is a BOOL.
 @return Returns a MKMsgStruct *.
 */
+ (MKMsgStruct *) afterPerformanceSel: (SEL) aSelector 
				   to: (id) toObject 
			     argCount: (int) argCount
				 arg1: (id) arg1 
			       retain: (BOOL) retainArg1
				 arg2: (id) arg2
			       retain: (BOOL) retainArg2;

/*!
  @param  aSelector is a SEL.
  @param  toObject is an id.
  @param  argCount,... is an int.
  @return Returns a MKMsgStruct *.
  @brief Enqueues a request for <i>aSelector</i> to be sent to
  <i>toObject</i> at the beginning of the next performance.

  
  <i>argCount</i> specifies the number of four-byte arguments to
  <i>aSelector</i> followed by the arguments themselves, separated by
  commas (two arguments, maximum).  You can enqueue as many of these
  requests as you want; they're sent in the order that they were
  enqueued.  Returns a pointer to a <i>message request structure that
  can be passed to</i><b> a C function such as MKCancelMsgRequest()</b>.
*/
+ (MKMsgStruct *) beforePerformanceSel: (SEL) aSelector to: toObject argCount: (int) argCount, ...; 

/*!
  @brief Enqueues a request for <i>aSelector</i> to be sent to
  <i>toObject</i> at the beginning of the next performance.
  
  <i>argCount</i> specifies the number of four-byte arguments
  to <i>aSelector</i>. arg1 and arg2 can be objects or other 4-byte
  object types (eg int). If either is an object, specify retain:TRUE
  for that object, and it will receive retain and release messages, meaning
  that they should not become accidentally deallocated before the message
  containing them as arguments is dispatched.
  You can enqueue as many of these
  requests as you want; they're sent in the order that they were
  enqueued.  Returns a pointer to a <i>message request structure that
  can be passed to</i><b> a C function such as MKCancelMsgRequest()</b>.
  @param  aSelector is a SEL.
  @param  toObject is an id.
  @param  argCount is an int.
  @param  arg1 is an id or any 4-byte type.
  @param  retainArg1 is a BOOL.
  @param  arg2 is an id or any 4-byte type.
  @param  retainArg2 is a BOOL.
  @return Returns a MKMsgStruct *.
 */
+ (MKMsgStruct *) beforePerformanceSel: (SEL) aSelector
				    to: (id) toObject 
			      argCount: (int) argCount
				  arg1: (id) arg1
				retain: (BOOL) retainArg1
				  arg2: (id) arg2
				retain: (BOOL) retainArg2;

/*!
  @brief Sets the receiver's delegate object to <i>delegate</i> and returns
  the receiver.

  The delegate is sent <b>hasPaused:</b> and
  <b>hasResumed:</b> as the receiver is paused and resumed,
  respectively. 
 @param  delegate is an id.
 @return Returns an id.
*/
- (void) setDelegate: (id) delegate;

/*!
  @brief Returns the receiver's delegate object, as set through the <b>setDelegate:</b> method.
  @return Returns an id.
*/
- delegate;

/*!
  @brief Sets the receiver's delegate object to <i>delegate</i> and returns
  the receiver.

  The delegate is sent <b>hasPaused:</b> and
  <b>hasResumed:</b> as the receiver is paused and resumed,
  respectively. 
  @param  delegate is an id.
  @return Returns an id.
*/
+ (void) setDelegate: (id) delegate;

/*!
  @brief Returns the receiver's delegate object, as set through the
  <b>setDelegate:</b> method.
 @return Returns an id.
*/
+ delegate;

/*!
  @brief Returns a List of currently active Performers that are assigned to
  this MKConductor.

  The NSMutableArray is <i>not</i> copied and
  should not be freed or altered.
 @return Returns an id.
*/
- activePerformers;

- (void) encodeWithCoder: (NSCoder *) aCoder;
- (id) initWithCoder: (NSCoder *) aDecoder;
- awakeAfterUsingCoder: (NSCoder *) aDecoder;

/* Obsolete methods */
- (double) predictTime:(double)beatTime; 

@end

@interface MKConductor(MTC)

/*!
  @param  aMidiObj is an id.
  @return Returns an id.
  @brief Sets the MKConductor to synchronize to MIDI time code coming in on
  the specified MIDI object.

  Keep in mind that only one MKConductor
  at a time may have an MTCSynch object.   Unclocked performances
  involving MIDI time code conductors are not
	  supported. Hence, <b>setMTCSynch:</b> sends
	  <tt>[MKConductor setClocked:YES];</tt>.  For
  details, see 
<a href=http://www.musickit.org/MusicKitConcepts/miditimecode.html>
Appendix entitled MIDI Time Code in the MusicKit
</a> mentioned above.
*/
- setMTCSynch: (MKMidi *) aMidiObj;

/*!
  @return Returns an id.
  @brief Returns the MKMidi object previously set with <b>setMTCSynch:</b>, or
  <b>nil</b> if none.

  Keep in mind that only one MKConductor at a
  time may have an MTCSynch object.
*/
- (MKMidi *) MTCSynch;

/*!
  @return Returns a double.
  @brief A convenience method.

  Returns the current clock time for the
  object.  If the object is synchronizing to MIDI time code, the value
  returned is the current MIDI time code time, the same value returned
  by MKMidi's <b>time</b> method.   If the object is not synchronizing
  to MIDI time code, the value returend is the same value as the value
  returned by  <tt>[[MKConductor clockConductor] time]</tt>.
*/
- (double) clockTime;

@end


@interface MKConductor(SeparateThread)  <SndDelegateMessagePassing>

/*!
  @param  yesOrNo is a BOOL.
  @return Returns an id.
  @brief If invoked with an argument of YES, all following performances will
  be run in a separate Mach thread.

  Some restrictions apply to
  separate-threaded performances as follows:  You may not do any
  drawing or appkit calls from the separate thread.  If you need to
  send a message to the appkit, use <b>+sendMsgToApplicationThreadSel:
  to:argCount:</b>.  
  
  Default is NO.  You should not send this message if any MKMidi objects are open (or running or stopped. ) 
  
*/
+ useSeparateThread: (BOOL) yesOrNo;

/*!
  @function separateThreaded
  @brief Returns YES if the MKConductor is separate threaded, NO if it runs in the application thread.

  
*/
+ (BOOL) separateThreaded;

/*!
  @brief Returns YES if the MKConductor is separate threaded and the calling code is running
  in the separate thread, NO if the code is running in the application thread.

  
*/
+ (BOOL) separateThreadedAndInMusicKitThread;

/*!
  @return Returns an id.
  @brief In a separate-threaded performance, this method gets the MusicKit
  lock, then sends <b>[MKConductor adjustTime]</b>.

  
  <b>lockPerformance</b> may be called multiple times -- e.g. if you
  lock twice you must unlock twice to give up the lock.  In a
  performance that is not separate-threaded, this method is the same
  as <b>+adjustTime</b>. 
  
  <b>lockPerformanceNoBlock</b>
  <b>+ </b>(BOOL)<b>lockPerformanceNoBlock</b>
  
  Same as lockPerformance but does not wait and returns NO if the lock is  unavailable.  If the lock is successful, sends <b>[MKConductor adjustTime]</b> and returns YES. You rarely use this method.  It is provided for cases where you would prefer to give up than to wait (e.g. when simultaneously doing graphic animation.)
*/
+ lockPerformance;

/*!
  @return Returns an id.
  @brief Undoes lockPerformance.

  In a separate-threaded performace, sends
  <b>[MKOrchestra flushTimedMessages]</b> and then gives up the
  MusicKit lock.  In a performance that is not separate-threaded, this
  method is the same as MKOrchestra's <b>flushTimedMessages</b>,
  except that the flush is done only when the last recursive lock is
  given up (See MKOrchestra.h.)
*/
+ unlockPerformance;

/*!
  @return Returns a BOOL.
  @brief Same as lockPerformance but does not wait and returns NO if the lock
  is  unavailable.

  If the lock is successful, sends <b>[MKConductor
  adjustTime]</b> and returns YES. You rarely use this method.  It is
  provided for cases where you would prefer to give up than to wait
  (e.g. when simultaneously doing graphic animation.)
*/
+ (BOOL) lockPerformanceNoBlock;

/*!
  @param  priorityFactor is a float.
  @return Returns an id.
  @brief This method sets the thread priority of the following and all
  subsequent performances.

  The priority change takes effect when the
  <b>startPerformance</b> method is invoked and is set back to its
  original value in the <b>finishPerformance</b> method.  In a
  separate-threaded performance, the thread that is affected is the
  performance thread.  In the case of a performance that is not
  separate-threaded, the thread affected is the one that invoked the
  <b>startPerformance</b> method.
  
  Priority is specified as a "priorityFactor" between
  0.0 and 1.0.  1.0 corresponds to the maximum priority of a user
  process, 0.0 corresponds to the base priority. The default value is
  0.0.
  
  In addition, if priorityFactor is greater than 0, the
  MusicKit uses Mach's "fixed priority thread scheduling policy". 
  (See the Mach documentation for details on thread scheduling
  policies. )  This scheduling policy is more advantageous for
  real-time processes than  the ordinary time sharing policy.
  
*/
+ setThreadPriority: (float) priorityFactor;

/*!
  @return Returns an NSThread..
  @brief In a separate-threaded MusicKit performance, returns the NSThread
  used in that performance.

  When the thread has exited, returns
  nil. 
*/
+ (NSThread *) performanceThread;

/*!  
  @return returns an id.
  @param  aSelector is a SEL.
  @param  toObject is an id.
  @param  argCount is an integer.
  @param  variable arguments.
  @brief If called from the MusicKit thread, sends an Objective-C
  message from the MusicKit thread to the Application's
  main thread.

  This is the only safe way to invoke the
  Application Kit from within the MusicKit's thread.  The
  message will be run in the application as soon as the
  Application event loop threshold is NX_BASETHRESHOLD. To
  increase the priority of MusicKit-sent messages, use
  <b>+setInterThreadThreshold:</b>.  If called from the
  Application Kit thread, or there is no separate-threaded
  performance going on, this is the same as sending
  aSelector directly to toObject.
*/
+ sendMsgToApplicationThreadSel: (SEL) aSelector to: (id) toObject argCount: (int) argCount, ...;

/*!
  @return
  @brief Called by +initialize to detach a thread to handle messaging between
  any background thread and the application thread.

  It is imperative that
  +initialize is called from the application thread. In effect, this means
  that the very first use of [MKConductor ...] must be done in the
  application thread.
*/
+ (void) detachDelegateMessageThread;

/*!  
  @return none
  @param  target is an id.
  @param  aSelector is a SEL.
  @param  arg1 is any 4-byte argument.
  @param  arg2 is any 4-byte argument.
  @param  count is an integer.
  @brief This is the back end to sendMsgToApplicationThreadSel, above.

  
  It relies on the delegate message thread having been set up
  which is done from +initialize.
*/
+ (void) sendMessageInMainThreadToTarget: (id) target 
                                     sel: (SEL) aSelector
                                    arg1: (id) arg1
                                    arg2: (id) arg2
                                   count: (int) count;

/*!
  @param  newThreshold is an NSString.
  @return Returns an id.
  @brief Resets the threshold used for interthread
  communication.

  This message may only be sent from the Application
  thread.  Otherwise, it is ignored.
*/
+ setInterThreadThreshold: (NSString *) newThreshold;

/*!
  @param  mesg is an NSInvocation, but cast as an unsigned long so the runtime does
  not interpret it as an object, and mangle it (yes the casting has an
  effect at runtime in this situation!).
  @return void.
  @brief This is the method called in the application thread to actually deliver
  the message sent through form the background thread (eg background
  MKConductor thread).

  
*/
+ (void) _sendDelegateInvocation: (in unsigned long) mesg;

@end

#import "MKConductorDelegate.h"

#ifdef __cplusplus
}
#endif

#endif
