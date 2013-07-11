//
//  FindMyCarViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 11.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "FindMyCarViewController.h"

@interface FindMyCarViewController ()

@end

@implementation FindMyCarViewController

@synthesize mapView;
@synthesize locationManager;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (CLLocation *)deviceLocation
{
	CLLocation *theLocation = [[CLLocation alloc]  initWithLatitude:self.locationManager.location.coordinate.latitude longitude:self.locationManager.location.coordinate.longitude];
    return theLocation;
}

- (NSString *)currentDate
{
	NSDate *date = [NSDate date];
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:@"dd/MM/yyyy HH:mm:ss"];
	
	NSString *stringFromDate = [formatter stringFromDate:date];
	return stringFromDate;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	self.locationManager = [[CLLocationManager alloc] init];
	self.locationManager.distanceFilter = kCLDistanceFilterNone; // whenever we move
    self.locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters; // 100 m
    [self.locationManager startUpdatingLocation];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
