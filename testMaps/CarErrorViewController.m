//
//  CarErrorViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarErrorViewController.h"
#import "CarInfoDatabase.h"
#import "FLECUSensor.h"
#import "FLLogging.h"
#import "CarInfoDatabase.h"

@interface CarErrorViewController ()

@end

@implementation CarErrorViewController

@synthesize errorCodeLabel;
@synthesize errorDescriptionText;
@synthesize scanTool;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)getErrorInfo
{
	
}

#pragma mark FLScanTool Delegate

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
										 [NSNumber numberWithInt:0x01], // Engine RPM
										 [NSNumber numberWithInt:0x0D], // Vehicle Speed
										 nil]];
}


- (void)scanTool:(FLScanTool*)scanTool didSendCommand:(FLScanToolCommand*)command
{
	
}


- (void)scanTool:(FLScanTool*)scanTool didReceiveResponse:(NSArray*)responses
{
	FLECUSensor *sensor	=	nil;
	NSLog(@"connected");
	
	for (FLScanToolResponse* response in responses) {
		
		sensor	= [FLECUSensor sensorForPID:response.pid];
		[sensor setCurrentResponse:response];
		
		if (response.pid == 0x01) {
			NSLog(@"got response");
			NSLog(@"resuult = %@", [sensor valueForMeasurement1:NO]);
			//			NSLog(@"RPM = %@", [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:NO], [sensor metricUnitString]]);
			NSLog(@"response string = %@", [response responseString]);
		}
		else if(response.pid == 0x0D) {
			
		}
	}
	
	
	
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

#pragma mark Car Connection

- (void)startScan
{
	self.scanTool = [FLScanTool scanToolForDeviceType:kScanToolDeviceTypeELM327];
	self.scanTool.useLocation = YES;
	self.scanTool.delegate = self;
	
	if (self.scanTool.isWifiScanTool) {
		self.scanTool.host = @"192.168.0.10";
		self.scanTool.port = 35000;
	}
	[self.scanTool startScan];
	
}

- (void)stopScan
{
	if (self.scanTool.isWifiScanTool) {
		[self.scanTool cancelScan];
	}
	self.scanTool.sensorScanTargets = nil;
	self.scanTool.delegate = nil;
}


#pragma mark User Interaction

- (IBAction)turnOffEngineLight:(UIButton *)button
{
	
}

- (IBAction)sendError:(UIButton *)button
{
	
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.title = @"Error";
	[self getErrorInfo];
	NSString *error = @"P0001";
	self.errorCodeLabel.text = error;
	NSLog(@"description = %@", [[CarInfoDatabase database] getErrorInfo:error]);
	[self.scanTool getTroubleCodes];
	self.errorDescriptionText.text = [[CarInfoDatabase database] getErrorInfo:error];
}

- (void)viewDidAppear:(BOOL)animated
{
	[self startScan];
	[super viewDidAppear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
	[self stopScan];
	[super viewDidDisappear:animated];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
