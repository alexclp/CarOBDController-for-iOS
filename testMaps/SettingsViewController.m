//
//  SettingsViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 06.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "SettingsViewController.h"
#import "ContactsViewController.h"
#import "FavoriteContactsViewController.h"
#import "CarInfoDatabase.h"
#import "Car.h"
#import "RootViewController.h"
#import "DocsDataViewController.h"
#import "JASidePanelController.h"
#import "LeftViewController.h"

@interface SettingsViewController ()

@end

@implementation SettingsViewController

@synthesize tableView;
@synthesize tableTitles;
@synthesize name;
@synthesize inputName;
@synthesize contactsList;
@synthesize initialSetup;
@synthesize carInfo;
@synthesize viewController;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark Other Methods

- (void)insertDataFirstTime
{
	self.carInfo.carID = @"1";
	self.carInfo.ownerID = @"1";
	if (!self.carInfo.carName && !self.carInfo.ownerName) {
		UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Atentie!" message:@"Completati va rog numele dumneavoastra si informatiile despre masina" delegate:self cancelButtonTitle:@"OK" otherButtonTitles:nil];
		[alertView show];
		[alertView release];
	} else {
		self.initialSetup = NO;
		
		[[CarInfoDatabase database] insertCar:self.carInfo];
		
		self.viewController = [[JASidePanelController alloc] init];
		self.viewController.leftPanel = [[LeftViewController alloc] init];
		self.viewController.centerPanel = [[UINavigationController alloc] initWithRootViewController:[[RootViewController alloc] init]];
		self.viewController.rightPanel = nil;
		
		[self.navigationController pushViewController:viewController animated:YES];
	}
}

- (BOOL)checkForCarInfo
{	
	Car *car = [[CarInfoDatabase database] getCurrentCar];
	if (!car) {
		return NO;
	}
	return YES;
}

- (void)selectedCar:(NSString *)car
{
	self.carInfo.carName = car;
	[self.tableView reloadData];
}

- (void)selectedFuel:(NSString *)fuel
{
	self.carInfo.fuelType = fuel;
	[self.tableView reloadData];
}

#pragma mark UIAlertViewDelegate

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
	self.name = self.carInfo.ownerName = [[self.inputName textFieldAtIndex:0] text];
	[self.tableView reloadData];
}

#pragma mark UITableView Delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	[self.tableView deselectRowAtIndexPath:indexPath animated:YES];
	if (indexPath.row == 0) {
		[self.inputName show];
	} else if (indexPath.row == 1) {
		FavoriteContactsViewController *vc = [[FavoriteContactsViewController alloc] init];
		[self.navigationController pushViewController:vc animated:YES];
	} else if (indexPath.row == 2) {
		CarListViewController *vc = [[CarListViewController alloc] init];
		vc.delegate = self;
		[self.navigationController pushViewController:vc animated:YES];
	} else if (indexPath.row == 3) {
		FuelTypesViewController *vc = [[FuelTypesViewController alloc] init];
		vc.delegate = self;
		[self.navigationController pushViewController:vc animated:YES];
	} else if (indexPath.row > 3) {
		DocsDataViewController *vc = [[DocsDataViewController alloc] init];
		vc.documentData = [[NSMutableDictionary alloc] init];
		[vc.documentData setObject:[self.tableTitles objectAtIndex:indexPath.row] forKey:@"title"];
		[self.navigationController pushViewController:vc animated:YES];
		[vc release];
	}
}

#pragma mark UITableView Data Source

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSInteger rows = self.tableTitles.count;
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
	
	cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
	cell.selectionStyle = UITableViewCellSelectionStyleGray;
	cell.textLabel.text = [self.tableTitles objectAtIndex:indexPath.row];

	
	if (indexPath.row == 0) {
		cell.detailTextLabel.text = self.name;
		cell.accessoryType = UITableViewCellAccessoryNone;
	} else if (indexPath.row == 2) {
		cell.detailTextLabel.text = self.carInfo.carName;
	} else if (indexPath.row == 3) {
		cell.detailTextLabel.text = self.carInfo.fuelType;
	}
	
		
	return cell;
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	self.carInfo = [[Car alloc] init];
	
	if (initialSetup) {
		UIBarButtonItem *doneButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(insertDataFirstTime)];
		self.navigationItem.rightBarButtonItem = doneButton;
		self.inputName = [[UIAlertView alloc] initWithTitle:@"Name" message:nil delegate:self cancelButtonTitle:@"Done" otherButtonTitles:nil];
		self.inputName.alertViewStyle = UIAlertViewStylePlainTextInput;
		self.tableTitles = [[NSArray alloc] initWithObjects:@"Name", @"Contacts", @"Car", @"Fuel type", @"RCA", @"ITP", @"Casco", @"Revizie", nil];
		[doneButton release];
	} else {
		self.inputName = [[UIAlertView alloc] initWithTitle:@"Name" message:nil delegate:self cancelButtonTitle:@"Done" otherButtonTitles:nil];
		self.inputName.alertViewStyle = UIAlertViewStylePlainTextInput;
		self.tableTitles = [[NSArray alloc] initWithObjects:@"Name", @"Contacts", @"Car", @"Fuel type", nil];
	}
}

- (void)viewWillDisappear:(BOOL)animated
{
	[super viewWillDisappear:animated];
	if (!initialSetup) {
		[[CarInfoDatabase database] updateCarInfoWithData:self.carInfo];
	}
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
