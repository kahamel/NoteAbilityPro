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
#import "VirtualRingBuffer.h"
#include <mach/mach.h>
#include <mach/mach_error.h>


/*********************************************************************/
/*********************************************************************/
@implementation VirtualRingBuffer

static void *allocateVirtualBuffer(UInt32 bufferLength);
static void deallocateVirtualBuffer(void *buffer, UInt32 bufferLength);

/*********************************************************************/
/*********************************************************************/
- (id)initWithLength:(UInt32)length
{
    if (![super init])
        return nil;
    bufferLength = round_page(length);
    buffer = allocateVirtualBuffer(bufferLength);
    if (buffer) {
        bufferEnd = buffer + bufferLength;
    } else {
        [self release];
        return nil;        
    }
    readPointer = NULL;
    writePointer = NULL;
	return self;
}
/*********************************************************************/
/*********************************************************************/
- (void)dealloc
{
    if (buffer)
        deallocateVirtualBuffer(buffer, bufferLength);

    [super dealloc];
}
/*********************************************************************/
/*********************************************************************/
- (void)empty
{
    readPointer = NULL;
    writePointer = NULL;
}
/*********************************************************************/
/*********************************************************************/
- (BOOL)isEmpty
{
    return (readPointer != NULL && writePointer != NULL);
}
/*********************************************************************/
/*********************************************************************/
- (UInt32)lengthAvailableToReadReturningPointer:(void **)returnedReadPointer
{
    UInt32 length;
     void *localWritePointer = writePointer;
    if (!readPointer || !localWritePointer) {
        length = 0;
    } else if (localWritePointer > readPointer) {
         length = localWritePointer - readPointer;
    } else {
        length = bufferLength - (readPointer - localWritePointer);
    }
    *returnedReadPointer = readPointer;
    return length;
}
/*********************************************************************/
/*********************************************************************/
- (void)didReadLength:(UInt32)length
{
	void *newReadPointer;
    newReadPointer = readPointer + length;
    if (newReadPointer >= bufferEnd)
        newReadPointer -= bufferLength;
    if (newReadPointer == writePointer) {
         newReadPointer = NULL;
    }
    readPointer = newReadPointer;    
}
/*********************************************************************/
/*********************************************************************/
- (UInt32)lengthAvailableToWriteReturningPointer:(void **)returnedWritePointer
{
    UInt32 length;
    void *localReadPointer = readPointer;
    if (!localReadPointer || !writePointer) {
		writePointer = buffer;
        length = bufferLength;
    } else if (writePointer <= localReadPointer) {
        length = localReadPointer - writePointer;
    } else {
        length = (bufferEnd - writePointer) + (localReadPointer - buffer);
    }
    *returnedWritePointer = writePointer;
    return length;
}
/*********************************************************************/
/*********************************************************************/
- (void)didWriteLength:(UInt32)length
{
	void *oldWritePointer = writePointer;
    void *newWritePointer;
    newWritePointer = writePointer + length;
    if (newWritePointer >= bufferEnd)
        newWritePointer -= bufferLength;
    writePointer = newWritePointer;
    if (!readPointer)
        readPointer = oldWritePointer;
}
/*********************************************************************/
/*********************************************************************/
@end

/*********************************************************************/
/*********************************************************************/
void *allocateVirtualBuffer(UInt32 bufferLength)
{
    kern_return_t error;
    vm_address_t originalAddress = (vm_address_t)NULL;
    vm_address_t realAddress = (vm_address_t)NULL;
    mach_port_t memoryEntry;
    vm_size_t memoryEntryLength;
    vm_address_t virtualAddress = (vm_address_t)NULL;
    error = vm_allocate(mach_task_self(), &originalAddress, 2 * bufferLength, TRUE);
    if (error) {
#if DEBUG
        mach_error("vm_allocate initial chunk", error);
#endif
        return NULL;
    }
    error = vm_deallocate(mach_task_self(), originalAddress, 2 * bufferLength);
    if (error) {
#if DEBUG
        mach_error("vm_deallocate initial chunk", error);
#endif
        return NULL;
    }
    realAddress = originalAddress;
    error = vm_allocate(mach_task_self(), &realAddress, bufferLength, FALSE);
    if (error) {
#if DEBUG
        mach_error("vm_allocate real chunk", error);
#endif
        return NULL;
    }
    if (realAddress != originalAddress) {
#if DEBUG
        NSLog(@"allocateVirtualBuffer: vm_allocate 2nd time didn't return same address (%p vs %p)", originalAddress, realAddress);
#endif
        goto errorReturn;
    }
    memoryEntryLength = bufferLength;
    error = mach_make_memory_entry(mach_task_self(), &memoryEntryLength, realAddress, VM_PROT_READ | VM_PROT_WRITE, &memoryEntry, (mem_entry_name_port_t)NULL);
    if (error) {
#if DEBUG
        mach_error("mach_make_memory_entry", error);
#endif
        goto errorReturn;
    }
    if (!memoryEntry) {
#if DEBUG
        NSLog(@"mach_make_memory_entry: returned memoryEntry of NULL");
#endif
        goto errorReturn;
    }
    if (memoryEntryLength != bufferLength) {
#if DEBUG
        NSLog(@"mach_make_memory_entry: size changed (from %0x to %0x)", bufferLength, memoryEntryLength);
#endif
        goto errorReturn;
    }
    virtualAddress = realAddress + bufferLength;
    error = vm_map(mach_task_self(), &virtualAddress, bufferLength, 0, FALSE, memoryEntry, 0, FALSE, VM_PROT_READ | VM_PROT_WRITE, VM_PROT_READ | VM_PROT_WRITE, VM_INHERIT_DEFAULT);
    if (error) {
#if DEBUG
        mach_error("vm_map", error);
#endif
        virtualAddress = (vm_address_t)NULL;
        goto errorReturn;
    }
    if (virtualAddress != realAddress + bufferLength) {
#if DEBUG
        NSLog(@"vm_map: didn't return correct address (%p vs %p)", realAddress + bufferLength, virtualAddress);
#endif
        goto errorReturn;
    }
    return (void *)realAddress;

#if DEBUG
    *realAddress = '?';
    if (*virtualAddress != '?')
        NSLog(@"VirtualRingBuffer: Test 1: vm magic failed");

    *(virtualAddress + 1) = '!';
    if (*(realAddress + 1) != '!')
        NSLog(@"VirtualRingBuffer: Test 2: vm magic failed");
#endif
    
errorReturn:
    if (realAddress)
        vm_deallocate(mach_task_self(), realAddress, bufferLength);
    if (virtualAddress)
        vm_deallocate(mach_task_self(), virtualAddress, bufferLength);
    return NULL;
}
/*********************************************************************/
/*********************************************************************/
void deallocateVirtualBuffer(void *buffer, UInt32 bufferLength)
{
    kern_return_t error;
    error = vm_deallocate(mach_task_self(), (vm_address_t)buffer, bufferLength * 2);
    if (error) {
#if DEBUG
        mach_error("vm_deallocate in dealloc", error);
#endif
    }
}
/*********************************************************************/
/*********************************************************************/
