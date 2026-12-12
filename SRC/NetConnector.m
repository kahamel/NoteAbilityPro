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
#import "Socket.h"
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <netinet/in.h>
#include <netdb.h>
#include <arpa/inet.h>
#include "lo.h"
#import "AsyncUDPSocket.h"
#import "PSYDataScanner.h"
#import "OMConverter.h"

/***************************************/
/***************************************/
@implementation NetConnector
/***************************************/
/***************************************/
CFSocketRef createClientSocket(void);
CFSocketError connectSocket(CFSocketRef sRef, CFDataRef address);
CFSocketError sendData(CFSocketRef sRef, CFDataRef data);
void invalidateSocket(CFSocketRef sRef);

#define MAX_SPROCKET_CHANNELS 16

static CFSocketRef socketArray[MAX_SPROCKET_CHANNELS];
static lo_address newSocketArray[MAX_SPROCKET_CHANNELS];
static lo_address tempSocket;

void MyCallBack(CFSocketRef s, CFSocketCallBackType callbackType, CFDataRef address,const void *data, void *info);
/***************************************/
/***************************************/
void MyCallBack (CFSocketRef s, CFSocketCallBackType callbackType, CFDataRef address,
                 const void *data, void *info)
{
    
}
/***************************************/
/***************************************/
CFSocketRef createClientSocket(void)
{
	CFSocketRef sRef = CFSocketCreate (kCFAllocatorDefault, PF_INET, SOCK_DGRAM,
									   IPPROTO_UDP, kCFSocketConnectCallBack | kCFSocketDataCallBack, (CFSocketCallBack)&MyCallBack, NULL);
	return sRef;
}
/***************************************/
/***************************************/
CFSocketError connectSocket (CFSocketRef sRef, CFDataRef address)
{
	CFSocketError error = CFSocketConnectToAddress (sRef, address, 0);
	return error;
}
/***************************************/
/***************************************/
CFSocketError sendData(CFSocketRef sRef, CFDataRef data)
{
	CFSocketError error = 0;
	if (CFSocketIsValid(sRef)) error = CFSocketSendData (sRef, NULL, data, 0);
	return error;
}
/***************************************/
/***************************************/
void invalidateSocket(CFSocketRef sRef)
{
	if (CFSocketIsValid(sRef)) CFSocketInvalidate (sRef);
}
/***************************************/
/***************************************/
/***************************************/
/***************************************/
/***************************************/
- (id)init
{
	int i;
	for (i = 0; i < MAX_SPROCKET_CHANNELS; i++) socketArray[i] = 0;
	for (i = 0; i < MAX_SPROCKET_CHANNELS; i++) newSocketArray[i] = nil;
	for (i = 0; i < NUM_SERVERS; i++) servers[i] = nil;
	for (i = 0; i < NUM_SERVERS; i++) udpServers[i] = nil;
	mClients = [[NSMutableArray alloc] initWithCapacity:4];
	monitorOn = NO;
	method = 2;
	latency = 0;
	eventJumps = 2;
	eventErrors = 2;
	outputConnected = NO;
	inputProtocol = 0;
    
    self = [super init];
    return self;    
}
/***************************************/
void sendOSCMessage(char *message, lo_message t)
{
	if (t) {
		lo_send(t, message, NULL);
	}
}
/***************************************/
/***************************************/
- (void)setNetMessage:(NSString *)text onChannel:(int)chan inScore:(ScoreView *)score
{
	CFSocketRef socketID = socketArray[chan-1];
	lo_message t = newSocketArray[chan-1];
	CFDataRef messageData;
	char message[4096];
	int protocol = [CONTROLLER whichMessageProtocol] ;
	if (protocol == UDPRECEIVE) {
		sendOSCMessage((char *)[text UTF8String], t);
	}
	else if (protocol == OSCRECEIVE) {
		[self sendFormatedOSCMessage:text onChannel:chan];
	}
	else {
		sprintf((char *)message, "%s;\n", [text UTF8String]);
		if (socketID > 0) {
			messageData = CFDataCreate(kCFAllocatorDefault, (UInt8 *)message, strlen(message));
			sendData(socketID, messageData);
			CFRelease(messageData);
		}
	}
}

#define MAX_OSC_ARGS 256

/***************************************/
- (void)sendFormatedOSCMessage:(NSString *)text onChannel:(int)chan
{
	NSScanner *netScan;
	NSString *message;
	float fVal;
	int iVal;
	int i, j;
	char typeList[MAX_OSC_ARGS];
	int typeCounter = 0;
    //	for (i = 0; i < MAX_OSC_ARGS; ++i) typeList[i] = 0;
	NSArray *strings = [text componentsSeparatedByString:@";\n"];
	if ([strings count]) {
		NSMutableArray *argList = [[NSMutableArray alloc] initWithCapacity:4];
		for (i = 0; i < [strings count]; ++i) {
			if ([[strings objectAtIndex:i] length]) {
				typeCounter = 0;
				NSArray *numbers = [[strings objectAtIndex:i] componentsSeparatedByString:@" "];
				if ([numbers count]) {
					[argList removeAllObjects];
					message = [numbers objectAtIndex:0];
					for (j = 1; j < [numbers count]; j++) {
						netScan = [NSScanner scannerWithString:[numbers objectAtIndex:j]];
						NSMutableCharacterSet *digitsAndDots = (NSMutableCharacterSet *)[NSMutableCharacterSet decimalDigitCharacterSet];
						[digitsAndDots addCharactersInString:@"."];
						[digitsAndDots addCharactersInString:@"\n"];
						NSCharacterSet *notDigitsNorDots = [digitsAndDots invertedSet];
						if ([[numbers objectAtIndex:j] rangeOfCharacterFromSet:notDigitsNorDots].location == NSNotFound) {
							NSRange range = [[numbers objectAtIndex:j] rangeOfString:@"."];
							if (range.location == NSNotFound) {
								if ([netScan scanInt:&iVal]) {
									[argList addObject:[NSNumber numberWithInt:iVal]];
									typeList[typeCounter++] = 'i';
								}
							}
							else if ([netScan scanFloat:&fVal]) {
								[argList addObject:[NSNumber numberWithFloat:fVal]];
								typeList[typeCounter++] = 'f';
							}
						}
						else {
							[argList addObject:[numbers objectAtIndex:j]];
							typeList[typeCounter++] = 's';
						}
					}
					typeList[typeCounter] = 0;
					[self sendOSCTypedMessage:message :numbers :(char *)typeList onChan:chan];
				}
			}
		}
	}
}
/***************************************/

#include "lo_macros.h"
#include "lo.h"
int lo_send_internalKH(lo_address t, const char *file, const int line, const char *path, const char *types, dataUnion data[]);
/***************************************/

- (void)sendOSCTypedMessage:(NSString *)message :(NSArray *)numbers :(char *)typeList onChan:(int)chan
{
	lo_message t = newSocketArray[chan-1];
    char *sPath = (char *)[message UTF8String];
	dataUnion allData[MAX_OSC_ARGS];
	int i;
	for (i = 1; i < [numbers count] && i < MAX_OSC_ARGS; ++i) {
		switch ((char)typeList[i-1]) {
			case 'i': allData[i-1].iValue = [[numbers objectAtIndex:i] intValue]; break;
			case 'f': allData[i-1].fValue = [[numbers objectAtIndex:i] doubleValue]; break;
			case 's': allData[i-1].sValue = (char *)[[numbers objectAtIndex:i] UTF8String]; break;
		}
	}
	if (t) lo_sendKH(t, sPath, typeList, allData);
}
/***************************************/
//"<POLY> <TEMPERAMENT> 8 </TEMPERAMENT> <VOICE> <MEASURE> <METER> 4 1024 </METER> <C> <BR> <D> 1024  </D> <N> 7200 </N> </C> <C> <BR> <D> 1024  </D> <N> 7900 </N> </C> <C> <BR> <D> 1024  </D> <N> 8300 </N> </C> <C> <BR> <D> 1024  </D> <N> 8400 </N> </C> </MEASURE> </VOICE> </POLY>"

- (void)sendOMScore:(NSString *)title :(NSString *)scoreData :(ScoreView *)score
{
//    NSLog(@"sending title %@ and score %@", title, scoreData);
    
//    NSString *altered = [scoreData stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
    [self makeConnections:score];
    lo_address t = newSocketArray[0];
    if (t) {
        lo_bundle bundle = lo_bundle_new(LO_TT_IMMEDIATE);
        lo_message m1 = lo_message_new();
        lo_message_add_string(m1, [title UTF8String]);
        lo_message m2 = lo_message_new();
        lo_message_add_string(m2, [scoreData UTF8String]);
//        lo_message_add_string(m2, "<POLY> <TEMPERAMENT> 8 </TEMPERAMENT> <VOICE> <MEASURE> <METER> 4 1024 </METER> <C> <BR> <D> 1024  </D> <N> 7200 </N> </C> <C> <BR> <D> 1024  </D> <N> 7900 </N> </C> <C> <BR> <D> 1024  </D> <N> 8300 </N> </C> <C> <BR> <D> 1024  </D> <N> 8400 </N> </C> </MEASURE> </VOICE> </POLY>");
        lo_bundle_add_message(bundle, "/nap/docid", m1);
        lo_bundle_add_message(bundle, "/nap/contents", m2);
        lo_send_bundle(t, bundle);
        lo_message_free(m1);
        lo_message_free(m2);
        lo_bundle_free(bundle);
    }
    [self closeAllSockets];

}

/***************************************/
- (void)sendContimbreMessage
{
    ////	lo_send(t, "/foo/bar", "ff", 0.1f, 23.0f);
}
/***************************************/
#define CT_STAFF_MULT 2000
#define CT_NOTE_MULT 8
/***************************************/
- (void)conTimbreStartNoteData:(float)pitch :(int)velocity :(int)staff :(float)duration :(int)outChannel :(int)noteID
{
	if (outChannel < 1) outChannel = 1;
	lo_message t = newSocketArray[outChannel-1];
	int protocol = [CONTROLLER whichMessageProtocol];
	if ((protocol == UDPRECEIVE || protocol == OSCRECEIVE) && t) {
		lo_send(t, "ctnote", "iifif", staff+1, noteID, pitch, velocity, duration);
	}
}
/***************************************/
- (void)conTimbreProgramChange:(int)ctID :(int)staff :(int)outChannel
{
	if (outChannel < 1) outChannel = 1;
	lo_message t = newSocketArray[outChannel-1];
	int protocol = [CONTROLLER whichMessageProtocol];
	if ((protocol == UDPRECEIVE || protocol == OSCRECEIVE) && t) {
        lo_send(t, "ctprogram", "ii", staff+1, ctID);
        //        NSLog(@"sending ctNoteoff");
    }
}
/***************************************/
- (void)conTimbreStopNoteData:(float)pitch :(int)staff :(int)outChannel :(int)noteID
{
	if (outChannel < 1) outChannel = 1;
	lo_message t = newSocketArray[outChannel-1];
	int protocol = [CONTROLLER whichMessageProtocol];
	if ((protocol == UDPRECEIVE || protocol == OSCRECEIVE) && t) {
		lo_send(t, "ctnoteoff", "i", noteID);
        //        NSLog(@"sending ctNoteoff");
	}
}
/***************************************/
- (void)conTimbreStartNote:(NWNote *)noteImage :(int)noteID :(int)staff
{
	int velocity = [noteImage velocity];
	float pitch = (float)[noteImage keyNote];
	float duration = [noteImage noteDuration];
	if (tempSocket == nil) {
		ScoreView *score = [noteImage score];
		char portString[32];
		NSString *name = [[[score ipAddressOutlet] cellWithTag:0] stringValue];
		int port =  [[[score ipPortOutlet] cellWithTag:0] intValue];
		sprintf((char *)portString, "%d", port);
		tempSocket = lo_address_new([name UTF8String], portString);
	}
	int protocol = [CONTROLLER whichMessageProtocol];
	if ((protocol == UDPRECEIVE || protocol == OSCRECEIVE) && tempSocket) {
		lo_send(tempSocket, "ctnote", "iifif", staff+1, noteID, pitch, velocity, duration);
        //        NSLog(@"sending ctNote");
	}
}
/***************************************/
- (void)conTimbreStopNote:(int)noteID :(int)staff
{
	int protocol = [CONTROLLER whichMessageProtocol];
	if ((protocol == UDPRECEIVE || protocol == OSCRECEIVE) && tempSocket) {
		lo_send(tempSocket, "ctnoteoff", "i", noteID);
        //        NSLog(@"sending ctNoteoff");
	}
}
/***************************************/
- (void) conTimbreDynamicData:(float)dyn :(int)staff :(int)outChannel
{
	lo_message t = newSocketArray[outChannel-1];
	int protocol = [CONTROLLER whichMessageProtocol];
	if ((protocol == UDPRECEIVE || protocol == OSCRECEIVE) && t) {
		lo_send(t, "ctvoicedynamicnow", "if", staff+1, dyn);
        //        NSLog(@"sending ctvoicedynamicnow %d %f", staff+1, dyn);
	}
}
/***************************************/
- (char *)convertDynamic:(int)dyn
{
	switch (dyn) {
		case SFFP: return "sffp";
		case FFFF: return "ffff";
		case FFF: return "fff";
		case FF: return "ffff";
		case FORTE: return "f";
		case MF: return "mf";
		case MP: return "mp";
		case PIANO: return "p";
		case PP: return "pp";
		case PPP: return "ppp";
		case PPPP: return "pppp";
		case FP: return "fp";
		case SFZ: return "sfz";
		case SF: return "sf";
		case SFFZ: return "sffz";
		case FZ: return "fz";
		case SFP: return "sfp";
		case FPP: return "fpp";
		case FPPP: return "fppp";
		case FFP: return "ffp";
		case FFPP: return "ffpp";
		case FFPPP: return "ffppp";
		case FFFP: return "fffp";
		case FFFPP: return "fffpp";
		case FFFPPP: return "fffppp";
	}
	return "";
}
/***************************************/
- (BOOL)outputConnected { return outputConnected; }
/***************************************/
- (void)makeConnections:(ScoreView *)score
{
	int i;
	NSMatrix *ipMatrix = [score ipAddressOutlet];
	NSMatrix *portMatrix = [score ipPortOutlet];
	for (i = 0; i < MAX_SPROCKET_CHANNELS; i++) {
		if (![[[ipMatrix cellWithTag:i] stringValue] isEqualToString:@"0.0.0.0"]) {
			int protocol = [CONTROLLER whichMessageProtocol];
			if (protocol == UDPRECEIVE || protocol == OSCRECEIVE) {
				[self newConnectWith:[[ipMatrix cellWithTag:i] stringValue] :[[portMatrix cellWithTag:i] intValue] onChannel:i];
			}
			else {
				[self connectWith:[[ipMatrix cellWithTag:i] stringValue] :[[portMatrix cellWithTag:i] intValue] onChannel:i];
			}
		}
	}
	outputConnected = YES;
}
/***************************************/
/* NB chan - 0 - 15 -- accessed as 1 - 16 */
/***************************************/
- (void)newConnectWith:(NSString *)ip :(int)port onChannel:(int)chan
{
    lo_address t = newSocketArray[chan];
	char portString[32];
	if (t) {
		lo_address_free(t);
		t = nil;
	}
	sprintf((char *)portString, "%d", port);
	t = lo_address_new([ip UTF8String], portString);
    
	if (t) 	{
		newSocketArray[chan] = t;
	}
	else {
		newSocketArray[chan] = nil;
	}
}
/***************************************/
/***************************************/
- (void)newCloseAllSockets
{
    lo_address t;
	int i;
	for (i = 0; i < MAX_SPROCKET_CHANNELS; i++) {
		t = newSocketArray[i];
		if (t) {
			lo_address_free(t);
		}
		newSocketArray[i] = nil;
	}
}
/***************************************/
/***************************************/
/* NB chan - 0 - 15 -- accessed as 1 - 16 */
- (void)connectWith:(NSString *)ip :(int)port onChannel:(int)chan
{
	CFRunLoopSourceRef source;
	CFDataRef socketAddress;
	CFSocketError error;
	CFSocketRef socketID = socketArray[chan];
	struct sockaddr_in sa;
	bzero( &sa, sizeof(sa) );
	sa.sin_family = AF_INET;
	sa.sin_port = htons((u_short)port);
	inet_pton(AF_INET, [ip UTF8String], &sa.sin_addr );
	if (socketID > 0) invalidateSocket(socketID);
	socketAddress = CFDataCreate(kCFAllocatorDefault, (const UInt8*)&sa, sizeof(sa));
	socketID = createClientSocket();
	if (socketID > 0) {
		error = connectSocket(socketID, socketAddress);
		if (!error) {
			CFRelease(socketAddress);
			source = CFSocketCreateRunLoopSource(NULL, socketID, 0);
			CFRunLoopAddSource(CFRunLoopGetCurrent(), source, kCFRunLoopDefaultMode);
			CFRelease(source);
			socketArray[chan] = socketID;
		}
		else {
			CFRelease(socketAddress);
			socketArray[chan] = 0;
		}
	}
}
/***************************************/
/***************************************/
- (void)closeAllSockets
{
	CFSocketRef socketID;
	int i;
	int protocol = [CONTROLLER whichMessageProtocol];
	if (protocol == UDPRECEIVE || protocol == OSCRECEIVE)  [self newCloseAllSockets];
	else {
		for (i = 0; i < MAX_SPROCKET_CHANNELS; i++) {
			socketID = socketArray[i];
			if (socketID > 0) {
				invalidateSocket(socketID);
				CFRelease(socketID);
			}
			socketArray[i] = 0;
		}
	}
	outputConnected = NO;
}
/***************************************/
/***************************************/
- (void)dealloc
{
	int i;
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NetConnector\n");
#endif
	for (i = 0; i < NUM_SERVERS; i++) {
		if (servers[i]) {
			servers[i] = nil;
		}
	}
	for (i = 0; i < NUM_SERVERS; i++) {
		if (udpServers[i]) {
			udpServers[i] = nil;
		}
	}
	[mClients removeAllObjects]; // this should deallocate them
	flashOutlet = nil;
	if (tempSocket) {
		lo_address_free(tempSocket);
		tempSocket = nil;
	}
}
/***************************************/
/***************************************/

/***************************************/
/***************************************/
/*   NEW CODE FOR RECEIVING NET MESSAGES  */
/***************************************/

- (int)getSocketsOpen
{
	int i;
	int netPortsOpen = 0;
	int mult = 0;
	id portOutlet = [CONTROLLER networkPanelPortsOutlet];
	for (i = 0; i < NUM_SERVERS; i++) {
		if ([(NSButton *)[portOutlet cellWithTag:i] state]) {
			mult = pow(2, i);
			netPortsOpen += mult;
		}
	}
	return netPortsOpen;
}
/***************************************/
/***************************************/
/***************************************/
/***************************************/
/***************************************/
/***************************************/
enum {INPUT_PROTOCOL_TCP, INPUT_PROTOCOL_UDP };
/***************************************/
- (void)createListener
{
	BOOL activity = [[CONTROLLER getPreferences] activityMonitor];
	int netSocketsOpen = [[CONTROLLER getPreferences] netSocketsOpen];
	int followMethod = [[CONTROLLER getPreferences] followMethod];
	int ip = [[CONTROLLER getPreferences] networkInputProtocol];
	[[CONTROLLER followMethodOutlet] selectCellWithTag:followMethod];
	[[CONTROLLER networkInputProtocolOutlet] selectCellWithTag:ip];
	[[CONTROLLER monitorOutlet] setState:activity];
	monitorOn = activity;
	method = followMethod;
	
	if (ip == INPUT_PROTOCOL_TCP) {
		if (netSocketsOpen & ITEM0_MASK) [self setupListener:0 onOff:YES];
		if (netSocketsOpen & ITEM1_MASK) [self setupListener:1 onOff:YES];
		if (netSocketsOpen & ITEM2_MASK) [self setupListener:2 onOff:YES];
		if (netSocketsOpen & ITEM3_MASK) [self setupListener:3 onOff:YES];
		if (netSocketsOpen & ITEM4_MASK) [self setupListener:4 onOff:YES];
		if (netSocketsOpen & ITEM5_MASK) [self setupListener:5 onOff:YES];
		if (netSocketsOpen & ITEM6_MASK) [self setupListener:6 onOff:YES];
		if (netSocketsOpen & ITEM7_MASK) [self setupListener:7 onOff:YES];
	}
	else {
		if (netSocketsOpen & ITEM0_MASK) [self setupUDPListener:0 onOff:YES];
		if (netSocketsOpen & ITEM1_MASK) [self setupUDPListener:1 onOff:YES];
		if (netSocketsOpen & ITEM2_MASK) [self setupUDPListener:2 onOff:YES];
		if (netSocketsOpen & ITEM3_MASK) [self setupUDPListener:3 onOff:YES];
		if (netSocketsOpen & ITEM4_MASK) [self setupUDPListener:4 onOff:YES];
		if (netSocketsOpen & ITEM5_MASK) [self setupUDPListener:5 onOff:YES];
		if (netSocketsOpen & ITEM6_MASK) [self setupUDPListener:6 onOff:YES];
		if (netSocketsOpen & ITEM7_MASK) [self setupUDPListener:7 onOff:YES];
	}
	flashOutlet = [CONTROLLER networkFlashOutlet];
}
/**************************/
- (void)setupListener:(int)index onOff:(BOOL)state
{
	if (state) {
		if (servers[index] == nil) {
			servers[index] = [Socket netsocketListeningOnPort:3002+index];
			[servers[index] scheduleOnCurrentRunLoop];
			[servers[index] setDelegate:self];
		}
	}
	else {
		if (servers[index]) {
			[servers[index] close];
			servers[index] = nil;
		}
	}
	[[[CONTROLLER networkPanelPortsOutlet] cellWithTag:index] setState:state];
	[self getSocketsOpen];
}
/***************************************/
- (void)netsocketConnected:(Socket *)socket
{
	NSLog(@"netsocketConnected\n");
}
/***************************************/
- (void)netsocketDisconnected:(Socket *)socket
{
	NSLog(@"netsocketDisconnected\n");
	if ([mClients containsObject:socket]) {
		[mClients removeObject:socket];
		NSLog(@"removing client from list - now %ld clients\n", (unsigned long)[mClients count]);
	}
}
/***************************************/
- (void)netsocket:(Socket *)toSocket connectionAccepted:(Socket *)fromSocket
{
	Socket* client = fromSocket;
	NSLog(@"connectionAccepted on port %d\n", [fromSocket localPort]);
	[client open];
	[client scheduleOnCurrentRunLoop];
	[client setDelegate:self];
	[mClients addObject:client];
}
/***************************************/
- (void)netsocket:(Socket *)socket dataAvailable:(unsigned)bufLength
{
	NSData *data;
	int socketPort = 0;
	char message[1025];
	if (bufLength >= 1024) bufLength = 1024;
	data = [socket readData:bufLength];
	[data getBytes:(char *)message length:bufLength];
	message[bufLength] = 0;
	[PLAYER decodeMaxFromNetwork:(char *)message];
	socketPort = [socket localPort];
	if (monitorOn) {
		if (flashOutlet && socketPort >= 3002 && socketPort <= 3009 ) {
			[[flashOutlet cellWithTag:socketPort-3002] performClick:self];
		}
	}
}
/***************************************/
- (void)netsocket:(Socket *)socket connectionTimedOut:(NSTimeInterval)timeInterval
{
	NSLog(@"connectionTimedOut after %f\n", timeInterval);
}
/***************************************/
- (void)netsocketDataSent:(Socket *)socket
{
	NSLog(@"netsocketDataSent\n");
}
/***************************************/
/***************************************/
/***************************************/
/************UDP RECEIVER***************/
/***************************************/
/***************************************/
/***************************************/
/**************************/
- (void)setupUDPListener:(int)index onOff:(BOOL)state
{
	if (state) {
		if (udpServers[index] == nil) {
			udpServers[index] = [[AsyncUdpSocket alloc] initWithDelegate:self];
			[udpServers[index] setRunLoopModes:[NSArray arrayWithObject:(NSString *)kCFRunLoopCommonModes]];
			[udpServers[index] enableBroadcast:YES error:nil];
			[udpServers[index] bindToPort:index+3002 error:nil];
			[udpServers[index] receiveWithTimeout:-1 tag:0];
		}
	}
	else {
		if (udpServers[index]) {
			[udpServers[index] close];
			udpServers[index] = nil;
		}
	}
	[[[CONTROLLER networkPanelPortsOutlet] cellWithTag:index] setState:state];
	[self getSocketsOpen];
}
/***************************************/
- (void)shutDownListener
{
	int i;
	for (i = 0; i < NUM_SERVERS; ++i) {
		if (servers[i]) {
			[servers[i] close];
			servers[i] = nil;
		}
	}
	[mClients removeAllObjects];
}
/***************************************/
- (void)reopenListener
{
	int netSocketsOpen = [[CONTROLLER getPreferences] netSocketsOpen];
	if (netSocketsOpen & ITEM0_MASK) [self setupListener:0 onOff:YES];
	if (netSocketsOpen & ITEM1_MASK) [self setupListener:1 onOff:YES];
	if (netSocketsOpen & ITEM2_MASK) [self setupListener:2 onOff:YES];
	if (netSocketsOpen & ITEM3_MASK) [self setupListener:3 onOff:YES];
	if (netSocketsOpen & ITEM4_MASK) [self setupListener:4 onOff:YES];
	if (netSocketsOpen & ITEM5_MASK) [self setupListener:5 onOff:YES];
	if (netSocketsOpen & ITEM6_MASK) [self setupListener:6 onOff:YES];
	if (netSocketsOpen & ITEM7_MASK) [self setupListener:7 onOff:YES];
}
/***************************************/
- (void)shutDownUDPListener
{
	int i;
	for (i = 0; i < NUM_SERVERS; ++i) {
		if (udpServers[i]) {
			[udpServers[i] close];
			udpServers[i] = nil;
		}
	}
}
/***************************************/
- (void)reopenUDPListener
{
	int netSocketsOpen = [[CONTROLLER getPreferences] netSocketsOpen];
	if (netSocketsOpen & ITEM0_MASK) [self setupUDPListener:0 onOff:YES];
	if (netSocketsOpen & ITEM1_MASK) [self setupUDPListener:1 onOff:YES];
	if (netSocketsOpen & ITEM2_MASK) [self setupUDPListener:2 onOff:YES];
	if (netSocketsOpen & ITEM3_MASK) [self setupUDPListener:3 onOff:YES];
	if (netSocketsOpen & ITEM4_MASK) [self setupUDPListener:4 onOff:YES];
	if (netSocketsOpen & ITEM5_MASK) [self setupUDPListener:5 onOff:YES];
	if (netSocketsOpen & ITEM6_MASK) [self setupUDPListener:6 onOff:YES];
	if (netSocketsOpen & ITEM7_MASK) [self setupUDPListener:7 onOff:YES];
}
/***************************************/

/***************************************/
// IN NAPRO, assume the message comes first --
#define MAX_UDP_MESSAGES 32
char listArray[MAX_UDP_MESSAGES];

/***************************************/
- (void)alignParser:(PSYDataScanner *)ds
{
	int i;
	uint8_t value;
	int more = 4 - ([ds scanLocation] % 4);
	if (more < 4) {
		for (i = 0; i < more; ++i) [ds scanInt8:&value];
	}
}
/***************************************/
- (void)parseData:(NSData *)data
{
    uint8_t byteArray[8] = {0,0,0,0,0,0,0,0};
	int lCounter, saveLoc, newLoc;
	NSString *string;
	char type;
	NSString *name;
	BOOL cont = YES;
	float fValue;
	uint32_t iValue;
	char buffer[1] = {44};
    int len = 7;
	NSMutableArray *numberArray = [NSMutableArray arrayWithCapacity:4];
	uint8_t value;
	NSData *holder;
	NSData *comma = [NSData dataWithBytes:&buffer length:1];
	PSYDataScanner *ds = [PSYDataScanner scannerWithData:data];
    NSString *title = @"";
    NSString *score = @"";
	
	if ([data length] > 7) {
        [data getBytes:&byteArray length:len];
        if (!strcmp("#bundle", (char *)byteArray)) {
            
            [ds scanData:&holder ofLength:16];  // removes the bundle and the timetag
            [ds scanBigEndianInt32:&iValue];
             if (iValue > 0) {
                [ds scanString:&name usingEncoding:NSASCIIStringEncoding];
                [ds scanUpToData:comma intoData:&holder];
                lCounter = 0;
                 NSLog(@"name is %@", name);
                if ([name isEqualToString:@"/nap/docid"]) {
                    while (cont) {
                        cont = [ds scanInt8:&value];
                        if (value != ',') listArray[lCounter++] = value;
                        if (value == 0 || lCounter >= MAX_UDP_MESSAGES) cont = NO;
                    }
                    [self alignParser:ds];
                    lCounter = 0;
                    type = listArray[lCounter];
                    if (type == 's') {
                        saveLoc = [ds scanLocation];
                        cont = YES;
                        while (cont) {
                            cont = [ds scanInt8:&value];
                            if (!value) cont = NO;
                        }
                        newLoc = [ds scanLocation];
                        [ds setScanLocation:saveLoc];
                        [ds scanString:&title ofLength:newLoc-(saveLoc + 1) usingEncoding:NSASCIIStringEncoding];
                        NSLog(@"title is %@", title);
                   }
                    [self alignParser:ds];
                }
                [ds scanBigEndianInt32:&iValue];
                 NSLog(@"length of score is %d", iValue);
                if (iValue > 0) {
                    [ds scanString:&name usingEncoding:NSASCIIStringEncoding];
                    [ds scanUpToData:comma intoData:&holder];
                    lCounter = 0;
                    cont = YES;
                   NSLog(@"name is %@", name);
                   if ([name isEqualToString:@"/nap/contents"]) {
                        while (cont) {
                            cont = [ds scanInt8:&value];
                            if (value != ',') listArray[lCounter++] = value;
                            if (value == 0 || lCounter >= MAX_UDP_MESSAGES) cont = NO;
                        }
                        [self alignParser:ds];
                        lCounter = 0;
                        type = listArray[lCounter];
                        if (type == 's') {
                            saveLoc = [ds scanLocation];
                            cont = YES;
                            while (cont) {
                                cont = [ds scanInt8:&value];
                                if (!value) cont = NO;
                            }
                            newLoc = [ds scanLocation];
                            [ds setScanLocation:saveLoc];
                            [ds scanString:&score ofLength:newLoc-(saveLoc+1) usingEncoding:NSASCIIStringEncoding];
  //                          NSLog(@"score is %@", score);
                        }
                    [self alignParser:ds];
                    }
                }
                 
                 int numberOfVoices = [self countVoices:score];
                 ScoreView *scoreView = [CONTROLLER findScoreWithName:title :numberOfVoices];
                if (scoreView) {
                    [[scoreView window] makeKeyAndOrderFront:self];
                    [[CONTROLLER editor] deleteAllImagesInScore:scoreView];
                    [scoreView clearEditListAndUpdate];
                    [[CONTROLLER omConverter] initFromString:score :scoreView];

                    [[CONTROLLER formatter] formatAllOMPages:scoreView];
                    [self setOutputChannelInScore:scoreView to:3004];
                    [CONTROLLER saveNoteAbility:scoreView];

                }
            }
            
            return;
        
        }
    }
    
	[ds scanString:&name usingEncoding:NSASCIIStringEncoding];
	[ds scanUpToData:comma intoData:&holder];
	lCounter = 0;
	while (cont) {
		cont = [ds scanInt8:&value];
		listArray[lCounter++] = value;
		if (value == 0 || lCounter >= MAX_UDP_MESSAGES) cont = NO;
	}
	[self alignParser:ds];
	listArray[lCounter] = 0;
	lCounter = 0;
	while (listArray[lCounter] && lCounter < MAX_UDP_MESSAGES) {
		type = listArray[lCounter];
		if (type == 'i') {
			[ds scanBigEndianInt32:&iValue];
			[numberArray addObject:[NSNumber numberWithInt:iValue]];
		}
		else if (type == 'f') {
			[ds scanSwappedFloat:&fValue];
			[numberArray addObject:[NSNumber numberWithFloat:fValue]];
		}
		else if (type == 's') {
			saveLoc = [ds scanLocation];
			cont = YES;
			while (cont) {
				cont = [ds scanInt8:&value];
				if (!value) cont = NO;
			}
			newLoc = [ds scanLocation];
			[ds setScanLocation:saveLoc];
			[ds scanString:&string ofLength:newLoc-(saveLoc+1) usingEncoding:NSASCIIStringEncoding];
			[numberArray addObject:[NSString stringWithString:string]];
            
		}
		[self alignParser:ds];
		lCounter++;
	}
	[PLAYER processMessage :name :numberArray];
}
/************************/
- (int)countVoices:(NSString *)data
{
    NSArray *array = [data componentsSeparatedByString:@"<VOICE>"];
    NSLog(@"there are %ld elements", (unsigned long)[array count]);
    if ([array count] < 2) return 1;
    else return (int)([array count] -1);
    
}
/************************/
- (void)setOutputChannelInScore:(ScoreView *)score to:(int)port
{
    [[[score ipAddressOutlet] cellWithTag:0] setStringValue:@"localhost"];
    [[[score ipPortOutlet] cellWithTag:0] setIntValue:port];
  
}
/************************/

- (void)buildOM:(NSTimer *)timer
{
//    NSString *score = [timer userInfo];
}
/************************/
- (void)scanStringInto:(NSMutableString *)data :(PSYDataScanner *)ds
{
    BOOL cont = YES;
   	int lCounter = 0;
    int saveLoc, newLoc;
    uint8_t value;
    listArray[lCounter] = 0;
    char type;
    NSData *holder;
    char buffer[1] = {44};
    NSData *comma = [NSData dataWithBytes:&buffer length:1];
   [ds scanUpToData:comma intoData:&holder];
    while (cont) {
        cont = [ds scanInt8:&value];
        if (value != ',') listArray[lCounter++] = value;
        if (value == 0 || lCounter >= MAX_UDP_MESSAGES) cont = NO;
    }
    [self alignParser:ds];
    lCounter = 0;
    type = listArray[lCounter];
    if (type == 's') {
        saveLoc = [ds scanLocation];
        cont = YES;
        while (cont) {
            cont = [ds scanInt8:&value];
            if (!value) cont = NO;
        }
        newLoc = [ds scanLocation];
        [ds setScanLocation:saveLoc];
        [ds scanString:&data ofLength:newLoc-saveLoc usingEncoding:NSASCIIStringEncoding];
    }
    [self alignParser:ds];
}
/***************************************/
- (BOOL)onUdpSocket:(AsyncUdpSocket *)sock didReceiveData:(NSData *)data withTag:(long)tag fromHost:(NSString *)host port:(UInt16)port
{
	[sock receiveWithTimeout:-1 tag:0];
	[self parseData:data];
	return YES;
}
/***************************************/
- (void)onUdpSocket:(AsyncUdpSocket *)sock didSendDataWithTag:(long)tag
{
}
/***************************************/
- (void)onUdpSocket:(AsyncUdpSocket *)sock didNotSendDataWithTag:(long)tag dueToError:(NSError *)error;
{
    
}
/***************************************/
- (void)onUdpSocket:(AsyncUdpSocket *)sock didNotReceiveDataWithTag:(long)tag dueToError:(NSError *)error;
{
	NSLog (@"UDP didNotReceiveDataWithTag");
}

/***************************************/
- (void)onUdpSocketDidClose:(AsyncUdpSocket *)sock;
{
	NSLog (@"UDP socket closed");
}
/***************************************/
- (void)onSocket:(AsyncUdpSocket *)sock willDisconnectWithError:(NSError *)err
{
	NSLog (@"UDP willDisconnectWithError");
}
/***************************************/
- (void)onSocketDidDisconnect:(AsyncUdpSocket *)sock
{
	NSLog (@"UDP socket did disconnect");
}
/***************************************/
/***************************************/
/***************************************/
/***************************************/
- (void)setInputProtocol:(int)whichProtocol {
	if (whichProtocol != inputProtocol) {
		if (whichProtocol == INPUT_PROTOCOL_TCP) {
			[self shutDownUDPListener];
			[self reopenListener];
		}
		else {
			[self shutDownListener];
			[self reopenUDPListener];
		}
	}
	inputProtocol = whichProtocol;
}

/***************************************/
- (void)setMonitorOnOff:(BOOL)onOrOff { monitorOn = onOrOff; }
- (BOOL)monitorOn { return monitorOn; }
- (void)setFollowValue:(int)fMethod { method = fMethod; }
- (int)method { return method; }
- (void)setLatencyValue:(int)lat { latency = lat; }
- (int)latency { return latency; }
- (void)setEventJumps:(int)jumps {
	eventJumps = jumps;
}
- (void)setEventErrors:(int)errors { eventErrors = errors; }
- (int)eventErrors { return eventErrors; }
- (int)eventJumps { return eventJumps; }
- (int)inputProtocol { return inputProtocol; }

/***************************************/
@end
