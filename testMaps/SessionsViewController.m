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

@synthesize tableView;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark Data Handling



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
	NSInteger rows = 1;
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
	
	cell.averageSpeed.text = [[CarInfoDatabase database] getAverageSpeedFromSession:@"1"];
	NSLog(@"avg speed = %@", cell.averageSpeed.text);
	cell.sessionTitle.text = @"Session 1";
	
	return cell;
}

#pragma mark Lifecycle Methods

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
