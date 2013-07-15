//
//  LeftViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 15.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "LeftViewController.h"
#import "MainViewController.h"
#import "RootViewController.h"
#import "FindMyCarViewController.h"
#import "SessionsViewController.h"
#import "CarDocsViewController.h"
#import "CarErrorViewController.h"
#import "UIViewController+JASidePanel.h"

@interface LeftViewController ()

@end

@implementation LeftViewController

@synthesize tableView;
@synthesize cellTitles;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark UITableView Delegate Methods

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	if (indexPath.row == 0) {
		RootViewController *vc = [[RootViewController alloc] init];
//		[self setCenterPanel:vc];
		[vc release];
		self.sidePanelController.centerPanel = [[UINavigationController alloc] initWithRootViewController:vc];
	} else if (indexPath.row == 1) {
		SessionsViewController *vc = [[SessionsViewController alloc] init];
//		[self setCenterPanel:vc];
		[vc release];
		self.sidePanelController.centerPanel = [[UINavigationController alloc] initWithRootViewController:vc];
	} else if (indexPath.row == 2) {
		CarDocsViewController *vc = [[CarDocsViewController alloc] init];
//		[self setCenterPanel:vc];
		[vc release];
		self.sidePanelController.centerPanel = [[UINavigationController alloc] initWithRootViewController:vc];
	} else if (indexPath.row == 3) {
		MainViewController *vc = [[MainViewController alloc] init];
//		[self setCenterPanel:vc];
		[vc release];
		self.sidePanelController.centerPanel = [[UINavigationController alloc] initWithRootViewController:vc];
	} else if (indexPath.row == 4) {
		CarErrorViewController *vc = [[CarErrorViewController alloc] init];
//		[self setCenterPanel:vc];
		[vc release];
		self.sidePanelController.centerPanel = [[UINavigationController alloc] initWithRootViewController:vc];
	} else if (indexPath.row == 5) {
		FindMyCarViewController *vc = [[FindMyCarViewController alloc] init];
//		[self setCenterPanel:vc];
		[vc release];
		self.sidePanelController.centerPanel = [[UINavigationController alloc] initWithRootViewController:vc];
	}
}

#pragma mark UITableView Data Source Methods

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSInteger rows = 6;
	return rows;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	UITableViewCell *cell = nil;
	static NSString *identifier = @"cell";
	
	cell = [self.tableView dequeueReusableCellWithIdentifier:identifier];
	if (cell == nil) {
		cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:identifier];
	}
	
	cell.textLabel.text = [self.cellTitles objectAtIndex:indexPath.row];
	
	return cell;
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	self.cellTitles = [[NSArray alloc] initWithObjects:@"Dashboard", @"Maps", @"Docs", @"Gauges", "Error codes", @"Park", nil];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
