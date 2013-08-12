//
//  CustomNavController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 09.08.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CustomNavController.h"

#import "FLECUSensor.h"
#import "FLLogging.h"

@interface CustomNavController ()

@end

@implementation CustomNavController

@synthesize scanTool;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark FLScanTool Delegate Methods

- (void)scanDidStart:(FLScanTool*)scanTool
{
	
}

- (void)scanDidPause:(FLScanTool*)scanTool
{
	
}

- (void)scanDidCancel:(FLScanTool*)scanTool
{
	
}

- (void)scanToolDidConnect:(FLScanTool*)scanTool
{
	
}

- (void)scanToolDidDisconnect:(FLScanTool*)scanTool
{
	
}


- (void)scanToolWillSleep:(FLScanTool*)scanTool
{
	
}

- (void)scanToolDidFailToInitialize:(FLScanTool*)scanTool
{
	
}


- (void)scanToolDidInitialize:(FLScanTool*)scanTool
{
	[self.scanTool setSensorScanTargets:[NSArray arrayWithObjects:
										 [NSNumber numberWithInt:0x0C], // Engine RPM
										 [NSNumber numberWithInt:0x0D], // Vehicle Speed
										 [NSNumber numberWithInt:0x05], // Engine coolant temperature
										 [NSNumber numberWithInt:0x5C], // Oil temp
										 [NSNumber numberWithInt:0x2F], // Fuel level
										 nil]];
}


- (void)scanTool:(FLScanTool*)scanTool didSendCommand:(FLScanToolCommand*)command
{
	
}


- (void)scanTool:(FLScanTool*)scanTool didReceiveResponse:(NSArray*)responses
{
	[[NSNotificationCenter defaultCenter] postNotificationName:@"ConnectedToOBD" object:self];
	
	/*
	FLECUSensor *sensor	=	nil;
	
	if (!self.connected){
		self.connected = YES;
		[self dismissViewControllerAnimated:YES completion:nil];
		NSString *currentDate = [self getCurrentDate];
		[[CarInfoDatabase database] insertNewSessionWithDate:currentDate];
		self.sessionID = [[NSString alloc] initWithString:[[CarInfoDatabase database] getSessionID]];
	}
	
	for (FLScanToolResponse* response in responses) {
		
		sensor	= [FLECUSensor sensorForPID:response.pid];
		[sensor setCurrentResponse:response];
		
		if (response.pid == 0x0C) {
			// Update RPM Display
			
			self.carData[5] = [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:YES], [sensor metricUnitString]];
			
			
			NSLog(@"RPM = %@", [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:YES], [sensor metricUnitString]]);
			self.rpmBar.value = [[NSString stringWithFormat:@"%@", [sensor valueForMeasurement1:YES]] floatValue]/1000;
			self.rpmLabel.text = [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:YES], [sensor metricUnitString]];
			[self.view setNeedsDisplay];
			
		} else if(response.pid == 0x0D) {
			//			Update Speed display
			
			self.carData[4] = [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:YES], [sensor metricUnitString]];
			self.speedLabel.text = [NSString stringWithFormat:@"%@", [sensor valueForMeasurement1:YES]];
			[self.view setNeedsDisplay];
			
			NSLog(@"SPEED = %@", [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:NO], [sensor metricUnitString]]);
		} else if(response.pid == 0x05) {
			//			engine coolant temp
			int temp = [[sensor valueForMeasurement1:YES] intValue];
			self.coolantTemp.text = [NSString stringWithFormat:@"%d C", temp - 40];
			[self.view setNeedsDisplay];
			
			
		} else if(response.pid == 0x5C){
			//			Oil temp
			int temp = [[sensor valueForMeasurement1:YES] intValue];
			self.oilTemp.text = [NSString stringWithFormat:@"%d C", temp - 40];
			[self.view setNeedsDisplay];
			
		} else if(response.pid == 0x2F) {
			//			fuel level
			self.fuelPercentage.text = [NSString stringWithFormat:@"%@ ", [sensor valueForMeasurement1:YES]];
			self.fuelBar.value = self.fuelPercentage.text.floatValue/10;
			NSLog(@"FUEL = %@", [NSString stringWithFormat:@"%@ ", [sensor valueForMeasurement1:YES]]);
			[self.view setNeedsDisplay];
			
		}
	}
	
	self.carData[1] = [self getCurrentDate];
	[self getNewLocation];
	
	[[CarInfoDatabase database] insertData:self.carData withSessionID:self.sessionID];
	*/
}

- (void)scanTool:(FLScanTool*)scanTool didReceiveVoltage:(NSString*)voltage
{
	
}

- (void)scanTool:(FLScanTool*)scanTool didTimeoutOnCommand:(FLScanToolCommand*)command
{
	
}

- (void)scanTool:(FLScanTool*)scanTool didReceiveError:(NSError*)error
{
	
}

#pragma mark Connection to Device

- (void)startScan
{
	scanTool = [FLScanTool scanToolForDeviceType:kScanToolDeviceTypeELM327];
	scanTool.useLocation = YES;
	scanTool.delegate = self;
	
	if (scanTool.isWifiScanTool) {
		scanTool.host = @"192.168.0.10";
		scanTool.port = 35000;
	}
	[scanTool startScan];
}

- (void)stopScan
{
	if (scanTool.isWifiScanTool) {
		[scanTool cancelScan];
	}
	scanTool.sensorScanTargets = nil;
	scanTool.delegate = nil;
}


#pragma mark View Lifecycle

- (void)viewWillAppear:(BOOL)animated
{
//	[self startScan];
	[self setNavigationBarHidden:YES];
	[super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
//	[self stopScan];
	
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"StopScan" object:nil];
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"StartScan" object:nil];
	
	[super viewWillDisappear:animated];
}

- (void)viewDidLoad
{
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(stopScan) name:@"StopScan" object:nil];
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(startScan) name:@"StartScan" object:nil];
	
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
	[self.scanTool release], self.scanTool = nil;
	
	[super viewDidUnload];
}

- (void)dealloc
{
	[self.scanTool release], self.scanTool = nil;
	
	[super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
