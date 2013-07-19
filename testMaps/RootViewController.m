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
#import "STKSpinnerView.h"

@interface RootViewController ()

@property (strong, nonatomic) CLPlacemark *placemark;
@property (strong, nonatomic) CLGeocoder *geocoder;

@end

@implementation RootViewController

@synthesize carName;
@synthesize carVin;
@synthesize ownerName;
@synthesize skillLevel;
@synthesize placemark;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)computeDataFrom:(NSArray *)array
{
	NSArray *current = [array objectAtIndex:0];
	NSMutableArray *locations = [[NSMutableArray alloc] init];
	int speedSum = 0;
	int consumptionSum = 0;
	for (NSDictionary *data in current) {
		NSString *speed = [data objectForKey:@"speed"];
		speedSum += speed.intValue;
		NSString *consumption = [data objectForKey:@"consumption"];
		consumptionSum += consumption.intValue;
		NSString *lng = [data objectForKey:@"longitude"];
		NSString *lat = [data objectForKey:@"latitude"];
		CLLocation *location = [[CLLocation alloc] initWithLatitude:lng.doubleValue longitude:lat.doubleValue];
		[locations addObject:location];
	}
	NSString *distance = [self computeDistancesFromArray:locations andTimeline:1];
	self.firstSessionConsumption.text = [NSString stringWithFormat:@"%dL/100", consumptionSum/current.count];
	self.firstSessionSpeed.text = [NSString stringWithFormat:@"%dKM/H", speedSum/current.count];
	self.firstSessionLength.text = [NSString stringWithFormat:@"%@M", distance];
	
	current = [array objectAtIndex:1];
	locations = [[NSMutableArray alloc] init];
	speedSum = 0;
	consumptionSum = 0;
	for (NSDictionary *data in current) {
		NSString *speed = [data objectForKey:@"speed"];
		speedSum += speed.intValue;
		NSString *consumption = [data objectForKey:@"consumption"];
		consumptionSum += consumption.intValue;
		NSString *lng = [data objectForKey:@"longitude"];
		NSString *lat = [data objectForKey:@"latitude"];
		CLLocation *location = [[CLLocation alloc] initWithLatitude:lng.doubleValue longitude:lat.doubleValue];
		[locations addObject:location];
	}
	distance = [self computeDistancesFromArray:locations andTimeline:2];
	self.secondSessionConsumption.text = [NSString stringWithFormat:@"%dL/100", consumptionSum/current.count];
	self.secondSessionSpeed.text = [NSString stringWithFormat:@"%dKM/H", speedSum/current.count];
	self.secondSessionLength.text = [NSString stringWithFormat:@"%@M", distance];
}

- (NSString *)computeDistancesFromArray:(NSArray *)array andTimeline:(NSInteger)index
{
	CLLocation *firstLocation = [array objectAtIndex:0];
	int distance = 0;
	for (int i = 1; i < array.count; i++) {
		CLLocation *secondLocation = [array objectAtIndex:i];
		distance += [secondLocation distanceFromLocation:firstLocation];
		firstLocation = secondLocation;
	}
	firstLocation = [array objectAtIndex:0];
	CLLocation *lastLocation = [array objectAtIndex:array.count - 1];
	NSLog(@"last location = %@", lastLocation);
	/*
	 NSLog(@"Resolving the Address");
	 [geocoder reverseGeocodeLocation:currentLocation completionHandler:^(NSArray *placemarks, NSError *error) {
	 NSLog(@"Found placemarks: %@, error: %@", placemarks, error);
	 if (error == nil && [placemarks count] > 0) {
	 placemark = [placemarks lastObject];
	 addressLabel.text = [NSString stringWithFormat:@"%@ %@\n%@ %@\n%@\n%@",
	 placemark.subThoroughfare, placemark.thoroughfare,
	 placemark.postalCode, placemark.locality,
	 placemark.administrativeArea,
	 placemark.country];
	 } else {
	 NSLog(@"%@", error.debugDescription);
	 }
	 } ];
	 */
	
	
	self.geocoder = [[CLGeocoder alloc] init];
	self.placemark = [[CLPlacemark alloc] init];
	
	switch (index) {
		case 1: {
			[self.geocoder reverseGeocodeLocation:firstLocation completionHandler:^(NSArray *placemarks, NSError *error) {
				if (error == nil && [placemarks count] > 0) {
					self.placemark = [placemarks lastObject];
					self.firstSessionAddress.text = [NSString stringWithFormat:@"%@, %@, %@ - ", self.placemark.locality, self.placemark.administrativeArea, self.placemark.country];
				} else {
					NSLog(@"%@", error.debugDescription);
				}
			}];
		
			self.geocoder = [[CLGeocoder alloc] init];
			self.placemark = [[CLPlacemark alloc] init];
			
			[self.geocoder reverseGeocodeLocation:lastLocation completionHandler:^(NSArray *placemarks, NSError *error) {
				if (error == nil && [placemarks count] > 0) {
					self.placemark = [placemarks lastObject];
					self.firstSessionAddress.text = [self.firstSessionAddress.text stringByAppendingString:[NSString stringWithFormat:@"%@, %@, %@", self.placemark.locality, self.placemark.administrativeArea, self.placemark.country]];
				} else {
					NSLog(@"%@", error.debugDescription);
				}
			}];
			break;
		}
		case 2: {
			[self.geocoder reverseGeocodeLocation:firstLocation completionHandler:^(NSArray *placemarks, NSError *error) {
				if (error == nil && [placemarks count] > 0) {
					self.placemark = [placemarks lastObject];
					self.secondSessionAddress.text = [NSString stringWithFormat:@"%@, %@, %@ - ", self.placemark.locality, self.placemark.administrativeArea, self.placemark.country];
				} else {
					NSLog(@"%@", error.debugDescription);
				}
			}];
			
			self.geocoder = [[CLGeocoder alloc] init];
			self.placemark = [[CLPlacemark alloc] init];
			
			[self.geocoder reverseGeocodeLocation:lastLocation completionHandler:^(NSArray *placemarks, NSError *error) {
				if (error == nil && [placemarks count] > 0) {
					self.placemark = [placemarks lastObject];
					self.secondSessionAddress.text = [self.secondSessionAddress.text stringByAppendingString:[NSString stringWithFormat:@"%@, %@, %@", self.placemark.locality, self.placemark.administrativeArea, self.placemark.country]];
				} else {
					NSLog(@"%@", error.debugDescription);
				}
			}];
			break;

		}
			
		default:
			break;
	}
	
	return [NSString stringWithFormat:@"%d", distance];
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

#pragma mark View Lifecycle

- (void)setUpTimeline
{
	NSArray *sessionsData = [[CarInfoDatabase database] getTimelineDataFromSessions:[[CarInfoDatabase database] getLastTwoSessions]];
	
	[self computeDataFrom:sessionsData];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.navigationItem.hidesBackButton = YES;

	[self setUpTimeline];
	
	self.title = @"Choose action";
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];
	
	self.skillLevel.progress = 0.79;
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
