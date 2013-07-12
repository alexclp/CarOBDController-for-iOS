//
//  RootViewController.m
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "RootViewController.h"
#import "MainViewController.h"
#import "MapViewController.h"
#import "SessionsViewController.h"
#import "CarDocsViewController.h"
#import "CarErrorViewController.h"
#import "SettingsViewController.h"
#import "FindMyCarViewController.h"
#import "CarInfoDatabase.h"

@interface RootViewController ()

@end

@implementation RootViewController

@synthesize carName;
@synthesize carVin;
@synthesize ownerName;
@synthesize locationManager;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSDictionary *)deviceLocation
{
//	CLLocation *theLocation = [[CLLocation alloc]  initWithLatitude:self.locationManager.location.coordinate.latitude longitude:self.locationManager.location.coordinate.longitude];
	NSMutableDictionary *theLocation = [[[NSMutableDictionary alloc] init] autorelease];
	[theLocation setObject:[NSString stringWithFormat:@"%f", self.locationManager.location.coordinate.latitude] forKey:@"latitude"];
	[theLocation setObject:[NSString stringWithFormat:@"%f" ,self.locationManager.location.coordinate.longitude] forKey:@"longitude"];
    return theLocation.copy;
}

- (NSString *)currentDate
{
	NSDate *date = [NSDate date];
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
	
	NSString *stringFromDate = [formatter stringFromDate:date];
	return stringFromDate;
}

#pragma mark User Interaction

- (IBAction)pushMapsViewController:(UIButton *)button
{
	SessionsViewController *svc = [[SessionsViewController alloc] init];
	[self.navigationController pushViewController:svc animated:YES];
	[svc release];
}

- (IBAction)pushGaugesViewController:(UIButton *)button
{
	MainViewController *mvc = [[MainViewController alloc] init];
	[self.navigationController pushViewController:mvc animated:YES];
	[mvc release];
}

- (IBAction)pushCarDocsViewController:(UIButton *)button
{
	CarDocsViewController *cvc = [[CarDocsViewController alloc] init];
	[self.navigationController pushViewController:cvc animated:YES];
	[cvc release];
}

- (IBAction)pushErrorViewController:(UIButton *)sender
{
	CarErrorViewController *err = [[CarErrorViewController alloc] init];
	[self.navigationController pushViewController:err animated:YES];
	[err release];
}

- (IBAction)pushSettingsViewController:(UIButton *)button
{
	SettingsViewController *svc = [[SettingsViewController alloc] init];
	[self.navigationController pushViewController:svc animated:YES];
	[svc release];
}

- (IBAction)pushFindMyCarViewController:(UIButton *)button
{
	FindMyCarViewController *fvc = [[FindMyCarViewController alloc] init];
	[self.navigationController pushViewController:fvc animated:YES];
	[fvc release];
}

- (IBAction)parkMycar:(UIButton *)button
{
	NSDictionary *currentLocation = [self deviceLocation];
	NSLog(@"current = %@", currentLocation);
	NSString *date = [self currentDate];
	NSMutableDictionary *dictionary = [[NSMutableDictionary alloc] init];
	[dictionary setObject:[currentLocation objectForKey:@"latitude"] forKey:@"latitude"];
	[dictionary setObject:[currentLocation objectForKey:@"longitude"] forKey:@"longitude"];
	[dictionary setObject:date forKey:@"date"];
	[dictionary setObject:@"01" forKey:@"carID"];
	NSLog(@"dictionary = %@", dictionary);
	//	Writting to database next
	[[CarInfoDatabase database] insertParkingSpotWithData:dictionary];
	UIAlertView *success = [[UIAlertView alloc] initWithTitle:@"Success!" message:@"Parcare realizata cu success" delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
	[success show];
	[success release];
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.navigationItem.hidesBackButton = YES;

	self.locationManager = [[CLLocationManager alloc] init];
	self.locationManager.distanceFilter = kCLDistanceFilterNone; // whenever we move
    self.locationManager.desiredAccuracy = kCLLocationAccuracyBest; // 100 m
    [self.locationManager startUpdatingLocation];
	
	self.title = @"Choose action";
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"rrevb" ofType:@"jpg"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
