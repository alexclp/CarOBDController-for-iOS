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

#import "CarInfoDatabase.h"
#import "DrivingStyleAnalyzer.h"

@interface CustomNavController ()

@property (retain, nonatomic) NSTimer *locationTimer;
@property (retain, nonatomic) CLPlacemark *placemark;
@property (retain, nonatomic) NSTimer *monitoringTimer;

@end

@implementation CustomNavController

@synthesize scanTool;
@synthesize timer;
@synthesize locationTimer;
@synthesize placemark;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (CMMotionManager *)motionManager
{
	CMMotionManager *motionManager = nil;
	
	DrivingStyleAnalyzer *analyzer = [[DrivingStyleAnalyzer alloc] init];
	
	if ([analyzer respondsToSelector:@selector(motionManager)]) {
		motionManager = [analyzer motionManager];
	}
	
	return motionManager;
}

- (NSString *)getCurrentDate
{
	NSDate *date = [NSDate date];
	NSDateFormatter *df = [[NSDateFormatter alloc] init];
	[df setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
	NSString *stringFromDate = [df stringFromDate:date];
	return stringFromDate;
}

#pragma mark Alerting the User

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
	if (buttonIndex == 0) {
		[self.audioPlayer stop];
		[self.audioPlayer release];
	}
}

- (void)alertUser
{
	NSURL *url = [NSURL fileURLWithPath:[NSString stringWithFormat:@"%@/foo.mp3", [[NSBundle mainBundle] resourcePath]]];
	
    NSError *error;
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Caution!" message:@"Driving too aggressively" delegate:self cancelButtonTitle:@"OK" otherButtonTitles:nil];
	self.audioPlayer = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&error];
    self.audioPlayer.numberOfLoops = 1;
    [self.audioPlayer play];
    [alert show];
	[alert release];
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
	if (!self.connected){
		[[NSNotificationCenter defaultCenter] postNotificationName:@"ConnectedToOBD" object:nil];
		self.connected = YES;
		NSString *currentDate = [self getCurrentDate];
		[[CarInfoDatabase database] insertNewSessionWithDate:currentDate];
		self.sessionID = [[NSString alloc] initWithString:[[CarInfoDatabase database] getSessionID]];
		
		NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
		NSString *documentsDirectory = [paths objectAtIndex:0];

		NSString *pathFile = [documentsDirectory stringByAppendingPathComponent:@"connectionstatus.txt"];
		NSString *status = @"YES";
		[status writeToFile:pathFile atomically:YES encoding:NSUTF8StringEncoding error:nil];
	}
	NSLog(@"DID CONNECT");
}

- (void)scanToolDidDisconnect:(FLScanTool*)scanTool
{
	self.connected = NO;
	[self.timer invalidate];
	[self.locationTimer invalidate];
	
	NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
	NSString *documentsDirectory = [paths objectAtIndex:0];
	
	NSString *pathFile = [documentsDirectory stringByAppendingPathComponent:@"connectionstatus.txt"];
	NSString *status = @"NO";
	[status writeToFile:pathFile atomically:YES encoding:NSUTF8StringEncoding error:nil];

	[self.motionManager stopAccelerometerUpdates];
	
	NSLog(@"DID DISCONNECT");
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
	[self startMotionDetect];
}


- (void)scanTool:(FLScanTool*)scanTool didSendCommand:(FLScanToolCommand*)command
{
	
}


- (void)scanTool:(FLScanTool*)scanTool didReceiveResponse:(NSArray*)responses
{	
	FLECUSensor *sensor	= nil;
	
	for (FLScanToolResponse* response in responses) {
		
		sensor	= [FLECUSensor sensorForPID:response.pid];
		[sensor setCurrentResponse:response];
		
		if (response.pid == 0x0C) {
			// Update RPM Display
			
			self.carData[5] = [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:YES], [sensor metricUnitString]];
			
			NSLog(@"RPM = %@", [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:YES], [sensor metricUnitString]]);
			
		} else if(response.pid == 0x0D) {
			// Update Speed display
			
			self.carData[4] = [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:YES], [sensor metricUnitString]];
			
			NSLog(@"SPEED = %@", [NSString stringWithFormat:@"%@ %@", [sensor valueStringForMeasurement1:NO], [sensor metricUnitString]]);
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

	if (self.connected) {
		[self getSpeedAndLocation];
	}
	
    if (newLocation.coordinate.latitude != self.lastLocation.coordinate.latitude &&
        newLocation.coordinate.longitude != self.lastLocation.coordinate.longitude) {
        self.lastLocation = newLocation;
        NSLog(@"New location: %f, %f",
              self.lastLocation.coordinate.latitude,
              self.lastLocation.coordinate.longitude);
//        [self.locationManager stopUpdatingLocation];
    }
}

- (void)getNewLocation
{
    [self.locationManager startUpdatingLocation];
    NSLog(@"Old location: %f, %f",
          self.lastLocation.coordinate.latitude,
          self.lastLocation.coordinate.longitude);
	if (self.lastLocation.speed * 18/5 > 0 && self.lastLocation.speed * 18/5 < 420) {
		self.carData[4] = [NSString stringWithFormat:@"%f", self.lastLocation.speed * 18/5];
	}
	self.carData[3] = [NSString stringWithFormat:@"%f", self.lastLocation.coordinate.latitude];
	self.carData[2] = [NSString stringWithFormat:@"%f", self.lastLocation.coordinate.longitude];
}

- (void)writeNewLocation
{
	[self getNewLocation];
	self.carData[1] = [self getCurrentDate];
	[[CarInfoDatabase database] insertData:self.carData withSessionID:self.sessionID];
}


#pragma mark Connection to Device

- (void)startScan
{
	self.timer = [NSTimer timerWithTimeInterval:50.0 target:self selector:@selector(startScan) userInfo:nil repeats:YES];
	self.locationTimer = [NSTimer timerWithTimeInterval:30.0 target:self selector:@selector(writeNewLocation) userInfo:nil repeats:YES];
	
	scanTool = [FLScanTool scanToolForDeviceType:kScanToolDeviceTypeELM327];
	scanTool.useLocation = YES;
	scanTool.delegate = self;
	
	if (scanTool.isWifiScanTool) {
		scanTool.host = @"192.168.0.10";
		scanTool.port = 35000;
	}
	[scanTool startScan];
}

- (void)startMotionDetect
{
	[self.motionManager startAccelerometerUpdatesToQueue:[[NSOperationQueue alloc] init]
											 withHandler:^(CMAccelerometerData *data, NSError *error) {
		dispatch_async(dispatch_get_main_queue(), ^{
			
			// GETTING DATA
			
			NSString *y = [NSString stringWithFormat:@"%f", data.acceleration.y];
			NSString *z = [NSString stringWithFormat:@"%f", data.acceleration.z];
			
			
			if ([self.carData[5] doubleValue] > 4200) {
				// check acceleremeter data if ok
				
				if (z.doubleValue < -0.6 && y.doubleValue > 0.4) {
					// alert user
					
					[[NSNotificationCenter defaultCenter] postNotificationName:@"AggressiveDriving" object:nil];
				}
			}
													 
		 });
	 }];
	
}

- (void)stopScan
{
	if (scanTool.isWifiScanTool) {
		[scanTool cancelScan];
	}
	scanTool.sensorScanTargets = nil;
	scanTool.delegate = nil;
	
	self.connected = NO;
	[self.timer invalidate];
	
	NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
	NSString *documentsDirectory = [paths objectAtIndex:0];
	
	NSString *pathFile = [documentsDirectory stringByAppendingPathComponent:@"connectionstatus.txt"];
	NSString *status = @"NO";
	[status writeToFile:pathFile atomically:YES encoding:NSUTF8StringEncoding error:nil];
}

#pragma mark Monitoring Without Device

- (void)getSpeedAndLocation
{
	[self getNewLocation];
	[self writeNewLocation];
}

- (void)startMonitoringWithoutDevice
{
	self.monitoringTimer = [[NSTimer alloc] init];
	self.monitoringTimer = [NSTimer timerWithTimeInterval:5.0 target:self selector:@selector(getSpeedAndLocation) userInfo:nil repeats:YES];
	self.connected = YES;
	NSString *currentDate = [self getCurrentDate];
	[[CarInfoDatabase database] insertNewSessionWithDate:currentDate];
	self.sessionID = [[NSString alloc] initWithString:[[CarInfoDatabase database] getSessionID]];
	[self getSpeedAndLocation];
}

- (void)stopMonitoring
{
	self.connected = NO;
	[self.monitoringTimer invalidate];
}


#pragma mark View Lifecycle

- (void)viewWillAppear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:YES];
	[super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"StopScan" object:nil];
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"StartScan" object:nil];
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"AggressiveDriving" object:nil];
	
	[super viewWillDisappear:animated];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.

//	self.timer = [NSTimer timerWithTimeInterval:50.0 target:self selector:@selector(startScan) userInfo:nil repeats:YES];
	
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(stopScan) name:@"StopScan" object:nil];
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(startScan) name:@"StartScan" object:nil];
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(alertUser) name:@"AggressiveDriving" object:nil];
	
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(startMonitoringWithoutDevice) name:@"MonitorWithoutDevice" object:nil];
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(stopMonitoring) name:@"StopMonitoringWithoutDevice" object:nil];
	
	self.carData = [[NSMutableArray alloc] initWithObjects:@"", @"", @"", @"", @"", @"", @"", @"", @"", nil];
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

- (void)viewDidAppear:(BOOL)animated
{
	[self stopScan];
	
	[super viewDidAppear:animated];
}

- (void)viewDidUnload
{
	[super viewDidUnload];
}

- (void)dealloc
{
	
	[super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
