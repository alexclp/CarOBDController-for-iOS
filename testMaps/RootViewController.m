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

@end

@implementation RootViewController

@synthesize carName;
@synthesize carVin;
@synthesize ownerName;
@synthesize skillLevel;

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
	NSString *distance = [self computeDistancesFromArray:locations];
	self.firstSessionConsumption.text = [NSString stringWithFormat:@"%dL/100", consumptionSum/current.count];
	self.firstSessionSpeed.text = [NSString stringWithFormat:@"%dKM/H", speedSum/current.count];
	self.firstSessionLength.text = distance;
	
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
	distance = [self computeDistancesFromArray:locations];
	self.secondSessionConsumption.text = [NSString stringWithFormat:@"%dL/100", consumptionSum/current.count];
	self.secondSessionSpeed.text = [NSString stringWithFormat:@"%dKM/H", speedSum/current.count];
	self.secondSessionLength.text = distance;

}

- (NSString *)computeDistancesFromArray:(NSArray *)array
{
	CLLocation *firstLocation = [array objectAtIndex:0];
	NSLog(@"class = %@", [[array objectAtIndex:1] class]);
	int distance = 0;
	for (int i = 1; i < array.count; i++) {
		CLLocation *secondLocation = [array objectAtIndex:i];
		distance += [secondLocation distanceFromLocation:firstLocation];
		firstLocation = secondLocation;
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
