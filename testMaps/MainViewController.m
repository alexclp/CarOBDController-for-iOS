//
//  MainViewController.m
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "MainViewController.h"
#import "Car.h"
#import "CarInfoDatabase.h"
#import "FLECUSensor.h"
#import "FLLogging.h"
#import "ModalViewController.h"
#import "F3BarGauge.h"

@interface MainViewController ()

@end

@implementation MainViewController

@synthesize scanTool;
@synthesize carInfo;
@synthesize carData;
@synthesize locationManager;
@synthesize modalVC;
@synthesize lastLocation;
@synthesize connected;
@synthesize sessionID;
@synthesize rpmBar;
@synthesize speedLabel;
@synthesize coolantTemp;
@synthesize oilTemp;
@synthesize batteryVoltage;
@synthesize fuelPercentage;
@synthesize fuelBar;
@synthesize timer;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)debug
{
	self.rpmLabel.text = @"3200";
	self.rpmBar.value = 3.2;
	self.speedLabel.text = @"130";
	self.oilTemp.text = @"90C";
	self.batteryVoltage.text = @"14V";
	self.coolantTemp.text = @"90C";
	self.fuelBar.value = 3.0;
	self.fuelPercentage.text = @"50%";
	
}

- (void)customizeBars
{
	self.rpmBar.numBars = 16.0;
//	self.rpmBar.dangerThreshold = 5.0;
//	self.rpmBar.dangerBarColor = [UIColor redColor];
//	self.rpmBar.warnThreshold = 4.0;
//	self.rpmBar.warningBarColor = [UIColor yellowColor];
	self.rpmBar.maxLimit = 8.0;
	self.rpmBar.minLimit = 0.0;
	
	self.fuelBar.numBars = 10.0;
	self.fuelBar.maxLimit = 10.0;
	self.fuelBar.minLimit = 0.0;
	self.fuelBar.dangerBarColor = [UIColor redColor];
	self.fuelBar.warningBarColor = [UIColor yellowColor];
	self.fuelBar.warnThreshold = 3.0;
	self.fuelBar.dangerThreshold = 1.0;
}

- (NSString *)getCurrentDate
{
	NSDate *date = [NSDate date];
	NSDateFormatter *df = [[NSDateFormatter alloc] init];
	[df setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
	NSString *stringFromDate = [df stringFromDate:date];
	return stringFromDate;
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

#pragma mark Location Manager Delegate

- (void)locationManager:(CLLocationManager *)manager didUpdateToLocation:(CLLocation *)newLocation fromLocation:(CLLocation *)oldLocation
{/*
    if (!self.lastLocation) {
        self.lastLocation = newLocation;
    }
	*/
    if (newLocation.coordinate.latitude != self.lastLocation.coordinate.latitude &&
        newLocation.coordinate.longitude != self.lastLocation.coordinate.longitude) {
        self.lastLocation = newLocation;
        NSLog(@"New location: %f, %f",
              self.lastLocation.coordinate.latitude,
              self.lastLocation.coordinate.longitude);
        [self.locationManager stopUpdatingLocation];
    }
}

- (void)getNewLocation
{
    [self.locationManager startUpdatingLocation];
    NSLog(@"Old location: %f, %f",
          self.lastLocation.coordinate.latitude,
          self.lastLocation.coordinate.longitude);
	self.carData[3] = [NSString stringWithFormat:@"%f", self.lastLocation.coordinate.latitude];
	self.carData[2] = [NSString stringWithFormat:@"%f", self.lastLocation.coordinate.longitude];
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


#pragma mark View Lifecyle

- (void)viewWillAppear:(BOOL)animated
{
	[super viewWillAppear:animated];
	
	[self startScan];
}

- (void)viewWillDisappear:(BOOL)animated
{
	[super viewWillDisappear:animated];
	[self stopScan];
}

- (void)viewDidAppear:(BOOL)animated
{
	self.modalVC = [[ModalViewController alloc] init];
	[self startScan];
	if (!self.connected) {
		[self presentViewController:self.modalVC animated:NO completion:nil];
		[self startScan];
	}
	[super viewDidAppear:animated];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	[self customizeBars];
//	[self debug];
	
	self.timer = [NSTimer scheduledTimerWithTimeInterval:300.0
									 target:self
								   selector:@selector(startScan)
								   userInfo:nil
									repeats:YES];
	
	self.carData = [[NSMutableArray alloc] initWithObjects:@"", @"", @"", @"", @"", @"", @"", @"", @"", @"", nil];
	self.carData[0] = @"01";
	self.locationManager = [[CLLocationManager alloc] init];
	self.locationManager.delegate = self;
    self.locationManager.distanceFilter = kCLDistanceFilterNone; // whenever we move
    self.locationManager.desiredAccuracy = kCLLocationAccuracyBest; // 100 m
    [self.locationManager startUpdatingLocation];
	NSString *lng = [NSString stringWithFormat:@"%f", self.locationManager.location.coordinate.longitude];
	NSString *lat = [NSString stringWithFormat:@"%f", self.locationManager.location.coordinate.latitude];
	self.carData[2] = lng;
	self.carData[3] = lat;
	self.carData[6] = @"8";
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
