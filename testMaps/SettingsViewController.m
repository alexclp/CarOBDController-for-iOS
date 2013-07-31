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

#define kOFFSET_FOR_KEYBOARD 80.0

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
@synthesize makeName;
@synthesize modelName;
@synthesize fuelType;
@synthesize vinCode;
@synthesize chasisCode;
@synthesize carYear;
@synthesize ownerName;
@synthesize mechanicNumber;
@synthesize textFields;
@synthesize keyboardToolbar;
@synthesize keyboardControls;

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

#pragma mark BSKeyboardControls

- (void)keyboardControlsDonePressed:(BSKeyboardControls *)keyboardControls
{
    [self.keyboardControls.activeField resignFirstResponder];
}

- (void)keyboardControls:(BSKeyboardControls *)keyboardControls selectedField:(UIView *)field inDirection:(BSKeyboardControlsDirection)direction
{
    UIView *view = self.keyboardControls.activeField.superview.superview;
//    [self.tableView scrollRectToVisible:view.frame animated:YES];
}

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    [self.keyboardControls setActiveField:textField];
}


#pragma mark User Interaction

- (IBAction)doneButtonPressed:(UIButton *)button
{
//	Save data, then pop view controller
	
	[self.navigationController popViewControllerAnimated:YES];
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background-Blur@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];

	UIColor *whiteColor = [UIColor whiteColor];
	self.makeName.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Make name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.modelName.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Model name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.fuelType.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Fuel type" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.vinCode.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Vin code" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.chasisCode.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Chasis code" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.carYear.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Car year" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.ownerName.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Owner name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.mechanicNumber.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Mechanic phone no" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	
	
	self.textFields = [[NSArray alloc] initWithObjects:self.makeName, self.modelName, self.fuelType, self.vinCode, self.chasisCode, self.carYear, self.ownerName, self.mechanicNumber, nil];
	
	[self setKeyboardControls:[[BSKeyboardControls alloc] initWithFields:self.textFields]];
	[self.keyboardControls setDelegate:self];

}

- (void)viewWillDisappear:(BOOL)animated
{
	[super viewWillDisappear:animated];
	[self.navigationController setNavigationBarHidden:NO];
	if (!initialSetup) {
		[[CarInfoDatabase database] updateCarInfoWithData:self.carInfo];
	}
}

- (void)viewWillAppear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:YES];
	
	[super viewWillAppear:animated];
	
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
