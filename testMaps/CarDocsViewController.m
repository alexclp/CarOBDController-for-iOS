//
//  CarDocsViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 26.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarDocsViewController.h"
#import "DocsDataViewController.h"
#import "FlatButton.h"

@interface CarDocsViewController ()

@end

@implementation CarDocsViewController

@synthesize tableView;
@synthesize rcaButton;
@synthesize cascoButton;
@synthesize itpButton;
@synthesize vignetteButton;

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

#pragma mark User Interaction

- (IBAction)selectedITP:(UIButton *)button
{
	UIColor *selected = [UIColor colorWithRed:30/255.0 green:144/255.0 blue:255/255.0 alpha:1.0];
	if ([self.itpButton.titleLabel.textColor isEqual:selected]) {
		[self.itpButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	} else {
		[self.itpButton setTitleColor:selected forState:UIControlStateNormal];
		[self.cascoButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
		[self.rcaButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
		[self.vignetteButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	}
}

- (IBAction)selectedRCA:(UIButton *)button
{
	UIColor *selected = [UIColor colorWithRed:30/255.0 green:144/255.0 blue:255/255.0 alpha:1.0];
	if ([self.rcaButton.titleLabel.textColor isEqual:selected]) {
		[self.itpButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	} else {
		[self.rcaButton setTitleColor:selected forState:UIControlStateNormal];
		[self.itpButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
		[self.cascoButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
		[self.vignetteButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	}
}

- (IBAction)selectedCasco:(UIButton *)button
{
	UIColor *selected = [UIColor colorWithRed:30/255.0 green:144/255.0 blue:255/255.0 alpha:1.0];
	if ([self.cascoButton.titleLabel.textColor isEqual:selected]) {
		[self.itpButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	} else {
		[self.cascoButton setTitleColor:selected forState:UIControlStateNormal];
		[self.itpButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
		[self.rcaButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
		[self.vignetteButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	}
}

- (IBAction)selectedVignette:(UIButton *)button
{
	UIColor *selected = [UIColor colorWithRed:30/255.0 green:144/255.0 blue:255/255.0 alpha:1.0];
	if ([self.vignetteButton.titleLabel.textColor isEqual:selected]) {
		[self.itpButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	} else {
		[self.vignetteButton setTitleColor:selected forState:UIControlStateNormal];
		[self.cascoButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
		[self.rcaButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
		[self.itpButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
		
	}
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];

}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
