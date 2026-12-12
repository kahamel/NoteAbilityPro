/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
//
// Acknowledgements:
//
// Contributions from Kurt Revis and
// Ben Haller -- threading bug fixes
// Steven Frank -- bug fixes
// Frank Vernon -- changes for QuickTime 4 AAC decoding (VBR)
//
/*********************************************************************/
/*********************************************************************/

#import <Foundation/Foundation.h>


@interface VirtualRingBuffer : NSObject
{
    void *buffer;
    void *bufferEnd;
    UInt32 bufferLength;
    void *readPointer;
    void *writePointer;
}

- (id)initWithLength:(UInt32)length;
- (void)empty;
- (BOOL)isEmpty;

// Read operations:
- (UInt32)lengthAvailableToReadReturningPointer:(void **)returnedReadPointer;
- (void)didReadLength:(UInt32)length;

// Write operations:
- (UInt32)lengthAvailableToWriteReturningPointer:(void **)returnedWritePointer;
- (void)didWriteLength:(UInt32)length;

@end
