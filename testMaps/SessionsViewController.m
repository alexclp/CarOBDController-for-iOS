//
//  SessionsViewController.m
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "SessionsViewController.h"
#import "SubclassSessionCell.h"
#import "CarInfoDatabase.h"
#import "MapViewController.h"
#import "TrafficData.h"

@interface SessionsViewController ()

@end

@implementation SessionsViewController

@synthesize tableView, numberOfSessions;
@synthesize averageSpeeds;
@synthesize distancesArray;
@synthesize accelerationsArray;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark Data Handling

- (void)getDataFromDatabase
{
	self.averageSpeeds = [[NSMutableArray alloc] init];
	NSArray *sessions = [[NSArray alloc] initWithArray:[[CarInfoDatabase database] getLastSessions]];
	self.numberOfSessions = sessions.count;
	for (int i = 0; i < sessions.count; i++) {
		[self.averageSpeeds addObject:[[CarInfoDatabase database] getAverageSpeedFromSession:[sessions objectAtIndex:i]]];
	}
	self.distancesArray = [[NSMutableArray alloc] init];
	NSArray *arrayFromRequest = [NSArray array];
	for (int i = 0; i < sessions.count; i++) {
		arrayFromRequest = [[CarInfoDatabase database] dataBaseInfoWithSessionID:[sessions objectAtIndex:i]];
		[self.distancesArray addObject:[self computeDistancesFromArray:arrayFromRequest]];
	}
	
	self.accelerationsArray = [[NSArray alloc] initWithArray:[[CarInfoDatabase database] getNumberOfAccelerationsOfEverySession]];
}

- (NSString *)computeDistancesFromArray:(NSArray *)array
{
	TrafficData *firstTrafficData = [[TrafficData alloc] init];
	TrafficData *secondTrafficData = [[TrafficData alloc] init];
	firstTrafficData = [array objectAtIndex:0];
	int distance = 0;
	CLLocation *firstLocation = [[CLLocation alloc] initWithLatitude:firstTrafficData.latitude.doubleValue longitude:firstTrafficData.longitude.doubleValue];
	for (int i = 1; i < array.count; i++) {
		secondTrafficData = [array objectAtIndex:i];
		CLLocation *secondLocation = [[CLLocation alloc] initWithLatitude:secondTrafficData.latitude.doubleValue longitude:secondTrafficData.longitude.doubleValue];
		distance += [secondLocation distanceFromLocation:firstLocation];
		firstLocation = secondLocation;
	}
	
	return [NSString stringWithFormat:@"%d", distance];
}

#pragma mark UITableView Delegate Methods

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	[self.tableView deselectRowAtIndexPath:indexPath animated:YES];
	MapViewController *mvc = [[MapViewController alloc] init];
	mvc.session = [[NSString alloc] initWithString:[NSString stringWithFormat:@"%d", indexPath.row+1]];
	[self.navigationController pushViewController:mvc animated:YES];
}

#pragma mark UITableView Data Source Methods

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSInteger rows = self.numberOfSessions;
	return rows;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	static NSString *CellIdentifier = @"SessionCell";
	SubclassSessionCell *cell = [self.tableView dequeueReusableCellWithIdentifier:CellIdentifier];
	if (cell == nil) {
		cell = (SubclassSessionCell *)[SubclassSessionCell cellFromNibNamed:@"SubclassSessionCell"];
	}
	
	cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
	cell.averageSpeed.text = [NSString stringWithFormat:@"%d km/h", [[self.averageSpeeds objectAtIndex:self.numberOfSessions - indexPath.row - 1] intValue]];
	cell.distance.text = [NSString stringWithFormat:@"%@ m", [self.distancesArray objectAtIndex:self.numberOfSessions - indexPath.row - 1]];
	if (self.numberOfSessions - indexPath.row - 1 < self.accelerationsArray.count) {
		cell.numberOfAccelerations.text = [NSString stringWithFormat:@"%@ accs", [self.accelerationsArray objectAtIndex:self.numberOfSessions - indexPath.row - 1]];
	} else {
		cell.numberOfAccelerations.text = @"0";
	}
	
	return cell;
}

#pragma mark Lifecycle Methods

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	[self getDataFromDatabase];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
