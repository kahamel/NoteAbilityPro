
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


//  Version 0.9
//  Created by Dustin Mierau

#import <Foundation/Foundation.h>
#import <netinet/in.h>

@interface Socket : NSObject 
{
	CFSocketRef				mCFSocketRef;
	CFRunLoopSourceRef	mCFSocketRunLoopSourceRef;
	id							mDelegate;
	NSTimer*					mConnectionTimer;
	BOOL						mSocketConnected;
	BOOL						mSocketListening;
	NSMutableData*			mOutgoingBuffer;
	NSMutableData*			mIncomingBuffer;
}

// Creation
+ (Socket *)netsocket;
+ (Socket*)netsocketListeningOnRandomPort;
+ (Socket*)netsocketListeningOnPort:(UInt16)inPort;
+ (Socket*)netsocketConnectedToHost:(NSString*)inHostname port:(UInt16)inPort;

// Delegate
- (id)delegate;
- (void)setDelegate:(id)inDelegate;

// Opening and Closing
- (BOOL)open;
- (BOOL)openUDP;
- (void)close;

// Runloop Scheduling
- (BOOL)scheduleOnCurrentRunLoop;
- (BOOL)scheduleOnRunLoop:(NSRunLoop*)inRunLoop;

// Listening
- (BOOL)listenOnRandomPort;
- (BOOL)listenOnPort:(UInt16)inPort;
- (BOOL)listenOnPort:(UInt16)inPort maxPendingConnections:(int)inMaxPendingConnections;

// Connecting
- (BOOL)connectToHost:(NSString*)inHostname port:(UInt16)inPort;
- (BOOL)connectToHost:(NSString*)inHostname port:(UInt16)inPort timeout:(NSTimeInterval)inTimeout;

// Peeking
- (NSData*)peekData;

// Reading
- (unsigned)read:(void*)inBuffer amount:(unsigned)inAmount;
- (unsigned)readOntoData:(NSMutableData*)inData;
- (unsigned)readOntoData:(NSMutableData*)inData amount:(unsigned)inAmount;
- (unsigned)readOntoString:(NSMutableString*)inString encoding:(NSStringEncoding)inEncoding amount:(unsigned)inAmount;
- (NSData*)readData;
- (NSData*)readData:(unsigned)inAmount;
- (NSString*)readString:(NSStringEncoding)inEncoding;
- (NSString*)readString:(NSStringEncoding)inEncoding amount:(unsigned)inAmount;

// Writing
- (void)write:(const void*)inBytes length:(unsigned)inLength;
- (void)writeData:(NSData*)inData;
- (void)writeString:(NSString*)inString encoding:(NSStringEncoding)inEncoding;

// Properties
- (NSString*)remoteHost;
- (UInt16)remotePort;
- (NSString*)localHost;
- (UInt16)localPort;
- (BOOL)isConnected;
- (BOOL)isListening;
- (unsigned)incomingBufferLength;
- (unsigned)outgoingBufferLength;
- (CFSocketNativeHandle)nativeSocketHandle;
- (CFSocketRef)cfsocketRef;

// Convenience methods
+ (void)ignoreBrokenPipes;
+ (NSString*)stringWithSocketAddress:(struct in_addr*)inAddress;

@end

#pragma mark -

@interface NSObject (SocketDelegate)
- (void)netsocketConnected:(Socket*)inNetSocket;
- (void)netsocket:(Socket*)inNetSocket connectionTimedOut:(NSTimeInterval)inTimeout;
- (void)netsocketDisconnected:(Socket*)inNetSocket;
- (void)netsocket:(Socket*)inNetSocket connectionAccepted:(Socket*)inNewNetSocket;
- (void)netsocket:(Socket*)inNetSocket dataAvailable:(unsigned)inAmount;
- (void)netsocketDataSent:(Socket*)inNetSocket;
@end
