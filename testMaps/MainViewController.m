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
#import "MeterView.h"
#import "ModalViewController.h"

@interface MainViewController ()

@end

@implementation MainViewController

@synthesize scanTool;
@synthesize carInfo;
@synthesize speedometerView;
@synthesize rpmView;
@synthesize carData;
@synthesize locationManager;
@synthesize modalVC;
@synthesize lastLocation;
@synthesize connected;
@synthesize sessionID;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSString *)getCurrentDate
{
	NSDate *date = [NSDate date];
	NSDateFormatter *df = [[NSDateFormatter alloc] init];
	[df setDateFormat:@"dd/MM/yyyy HH:mm:ss"];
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
		[[CarInfoDatabase database] createNewSessionWithDate:currentDate];
		self.sessionID = [[NSString alloc] initWithString:[[CarInfoDatabase database] getSessionID]];
	}
	
	for (FLScanToolResponse* response in responses) {
		
		sensor	= [FLECUSensor sensorForPID:response.pid];
		[sensor setCurrentResponse:response];
		
		if (response.pid == 0x0C) {
			// Update RPM Display
			
			self.rpmView.value = [[NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:NO], [sensor metricUnitString]] floatValue]/1000;
			
			self.carData[5] = [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:NO], [sensor metricUnitString]];
			
//			NSLog(@"RPM = %@", [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:NO], [sensor metricUnitString]]);
			
		}
		else if(response.pid == 0x0D) {
//			Update Speed display
			 
			self.speedometerView.value = [[NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:NO], [sensor metricUnitString]] floatValue];
			self.carData[4] = [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:NO], [sensor metricUnitString]];
			
//			NSLog(@"SPEED = %@", [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:NO], [sensor metricUnitString]]);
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

- (void)customizeGauges
{
	self.speedometerView.textLabel.text = @"km/h";
	self.speedometerView.textLabel.font = [UIFont fontWithName:@"HelveticaNeue-UltraLight" size:18.0];
	self.speedometerView.lineWidth = 2.5;
	self.speedometerView.minorTickLength = 15.0;
	self.speedometerView.needle.width = 3.0;
	self.speedometerView.maxNumber = 200.0;
	self.speedometerView.minNumber = 0.0;
	self.speedometerView.textLabel.textColor = [UIColor colorWithRed:0.7 green:1.0 blue:1.0 alpha:1.0];
	
	self.speedometerView.value = 0.0;
	
	self.rpmView.textLabel.text = @"rpm*100";
	self.rpmView.textLabel.font = [UIFont fontWithName:@"HelveticaNeue-UltraLight" size:18.0];
	self.rpmView.lineWidth = 2.5;
	self.rpmView.minorTickLength = 15.0;
	self.rpmView.needle.width = 3.0;
	self.rpmView.maxNumber = 7.0;
	self.rpmView.minNumber = 0.5;
	self.rpmView.textLabel.textColor = [UIColor colorWithRed:0.7 green:1.0 blue:1.0 alpha:1.0];
	
	self.rpmView.value = 0.0;
}

- (void)viewWillAppear:(BOOL)animated
{
	[super viewWillAppear:animated];
	
	[self startScan];
}

- (void)viewWillDisappear:(BOOL)animated
{
	[super viewWillDisappear:animated];
//	[self stopScan];
}

- (void)viewDidAppear:(BOOL)animated
{
	self.modalVC = [[ModalViewController alloc] init];
	if (!self.connected) {
		[self presentViewController:self.modalVC animated:NO completion:nil];
	}
	[super viewDidAppear:animated];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	[self customizeGauges];
	
	self.carData = [[NSMutableArray alloc] initWithObjects:@"", @"", @"", @"", @"", @"", @"", @"", @"", @"", nil];
	self.carData[0] = @"01";
	self.locationManager = [[CLLocationManager alloc] init];
	self.locationManager.delegate = self;
    self.locationManager.distanceFilter = kCLDistanceFilterNone; // whenever we move
    self.locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters; // 100 m
    [self.locationManager startUpdatingLocation];
	NSString *theLocation = [NSString stringWithFormat:@"latitude: %f longitude: %f", locationManager.location.coordinate.latitude, locationManager.location.coordinate.longitude];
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
