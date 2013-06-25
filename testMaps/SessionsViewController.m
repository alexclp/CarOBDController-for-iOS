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

@interface SessionsViewController ()

@end

@implementation SessionsViewController

@synthesize tableView, numberOfSessions;
@synthesize averageSpeeds;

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
	self.averageSpeeds = [[NSMutableArray alloc] initWithCapacity:numberOfSessions+1];
	for (int i = 0; i < self.numberOfSessions; i++) {
		[self.averageSpeeds addObject:[[CarInfoDatabase database] getAverageSpeedFromSession:[NSString stringWithFormat:@"%d", i+1]]];
	}
}

#pragma mark UITableView Delegate Methods

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	[self.tableView deselectRowAtIndexPath:indexPath animated:YES];
	MapViewController *mvc = [[MapViewController alloc] init];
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
	cell.averageSpeed.text = [self.averageSpeeds objectAtIndex:indexPath.row];
	
	return cell;
}

#pragma mark Lifecycle Methods

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.numberOfSessions = 2;
	[self getDataFromDatabase];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
