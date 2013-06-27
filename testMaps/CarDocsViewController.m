//
//  CarDocsViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 26.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarDocsViewController.h"
#import "DocsDataViewController.h"

@interface CarDocsViewController ()

@end

@implementation CarDocsViewController

@synthesize tableView;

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
	[self.tableView deselectRowAtIndexPath:indexPath animated:YES];
	DocsDataViewController *vc = [[DocsDataViewController alloc] init];
	if (indexPath.row == 0) {
		vc.documentData = [[NSMutableDictionary alloc] init];
		[vc.documentData setObject:@"RCA" forKey:@"title"];
		[self.navigationController pushViewController:vc animated:YES];
	} else if (indexPath.row == 1) {
		vc.documentData = [[NSMutableDictionary alloc] init];
		[vc.documentData setObject:@"ITP" forKey:@"title"];
		[self.navigationController pushViewController:vc animated:YES];
	} else if (indexPath.row == 2) {
		vc.documentData = [[NSMutableDictionary alloc] init];
		[vc.documentData setObject:@"Casco" forKey:@"title"];
		[self.navigationController pushViewController:vc animated:YES];
	} else if (indexPath.row == 3) {
		vc.documentData = [[NSMutableDictionary alloc] init];
		[vc.documentData setObject:@"Revizie" forKey:@"title"];
		[self.navigationController pushViewController:vc animated:YES];
	}
}

#pragma mark UITableView Data Source Methods

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSInteger rows = 4;
	return rows;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	UITableViewCell *cell = nil;
	static NSString *identifier = @"cell";
	cell = [self.tableView dequeueReusableCellWithIdentifier:identifier];
	if (cell == nil) {
		cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
	}
	cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
	
	if (indexPath.row == 0) {
		cell.textLabel.text = @"RCA";
	} else if (indexPath.row == 1) {
		cell.textLabel.text = @"ITP";
	} else if (indexPath.row == 2) {
		cell.textLabel.text = @"Casco";
	} else if (indexPath.row == 3) {
		cell.textLabel.text = @"Revizie";
	}

	return cell;
}

#pragma mark View Lifecycle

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
