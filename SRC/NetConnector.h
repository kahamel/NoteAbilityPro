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

#import "NWAll.h"

@class Socket;
@class PSYDataScanner;
@class AsyncUdpSocket;
@class ScoreView;
#define NUM_SERVERS 8


@interface NetConnector : NSObject 
{
	
	NSMutableArray*	mClients;	
	Socket*         servers[NUM_SERVERS];
	AsyncUdpSocket* udpServers[NUM_SERVERS];

	NSMatrix*		flashOutlet;
	BOOL			monitorOn;
	int				method;
	int				latency;
	BOOL			outputConnected;
	int 			eventJumps;
	int				eventErrors;
	int				inputProtocol;
}
- (void)makeConnections:(ScoreView *)score;
- (void)setNetMessage:(NSString *)text onChannel:(int)chan inScore:(ScoreView *)score;
- (void)connectWith:(NSString *)ip :(int)port onChannel:(int)chan;
- (void)closeAllSockets;
- (void)netsocketConnected:(Socket *)socket;
- (void)netsocketDisconnected:(Socket *)socket;
- (void)netsocket:(Socket *)toSocket connectionAccepted:(Socket *)fromSocket;
- (void)netsocket:(Socket *)socket dataAvailable:(unsigned)bufLength;
- (void)netsocket:(Socket *)socket connectionTimedOut:(NSTimeInterval)timeInterval;
- (void)netsocketDataSent:(Socket *)socket;
- (void)createListener;
- (void)setupListener:(int)index onOff:(BOOL)state;
- (int)getSocketsOpen;
- (void)setMonitorOnOff:(BOOL)onOrOff;
- (BOOL)monitorOn;
- (void)setFollowValue:(int)fMethod;
- (int)method;
- (void)setInputProtocol:(int)whichProtocol;
- (int)inputProtocol;

- (int)latency;
- (void)setLatencyValue:(int)lat;
- (void)newConnectWith:(NSString *)ip :(int)port onChannel:(int)chan;
- (BOOL)outputConnected;
- (int)eventErrors;
- (int)eventJumps;
- (void)setEventJumps:(int)jumps;
- (void)setEventErrors:(int)errors;
/******* UDP METHODS ********/
- (void)setupUDPListener:(int)index onOff:(BOOL)state;
- (void)alignParser:(PSYDataScanner *)ds;
- (BOOL)onUdpSocket:(AsyncUdpSocket *)sock didReceiveData:(NSData *)data withTag:(long)tag fromHost:(NSString *)host port:(UInt16)port;
- (void)onUdpSocket:(AsyncUdpSocket *)sock didSendDataWithTag:(long)tag;
- (void)onUdpSocket:(AsyncUdpSocket *)sock didNotSendDataWithTag:(long)tag dueToError:(NSError *)error;
- (void)onUdpSocket:(AsyncUdpSocket *)sock didNotReceiveDataWithTag:(long)tag dueToError:(NSError *)error;
- (void)onUdpSocketDidClose:(AsyncUdpSocket *)sock;
- (void)onSocket:(AsyncUdpSocket *)sock willDisconnectWithError:(NSError *)err;
- (void)onSocketDidDisconnect:(AsyncUdpSocket *)sock;
- (void)shutDownListener;
- (void)reopenListener;
- (void)shutDownUDPListener;
- (void)reopenUDPListener;
- (void)sendContimbreMessage;
- (void)conTimbreStartNote:(NWNote *)noteImage :(int)noteID :(int)staff;
- (void)conTimbreStopNote:(int)noteID :(int)staff;
- (void)conTimbreStartNoteData:(float)pitch :(int)velocity :(int)staff :(float)duration :(int)outChannel :(int)noteID;
- (void)conTimbreStopNoteData:(float)pitch :(int)staff :(int)outChannel :(int)noteID;
- (void)conTimbreDynamicData:(float)dyn :(int)staff :(int)outChannel;
- (char *)convertDynamic:(int)dyn;
- (void)conTimbreProgramChange:(int)ctID :(int)staff :(int)outChannel;
- (void)sendFormatedOSCMessage:(NSString *)text onChannel:(int)chan;
- (void)sendOSCTypedMessage:(NSString *)message :(NSArray *)numbers :(char*)typeList onChan:(int)chan;
- (void)scanStringInto:(NSString *)data :(PSYDataScanner *)ds;
- (void)sendOMScore:(NSString *)title :(NSString *)scoreData :(ScoreView *)score;
- (void)buildOM:(NSTimer *)timer;
- (void)setOutputChannelInScore:(ScoreView *)scoreView to:(int)port;
- (int)countVoices:(NSString *)data;
@end
