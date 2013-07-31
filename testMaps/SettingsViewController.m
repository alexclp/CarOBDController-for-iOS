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
@synthesize carMakesPickerView;
@synthesize carModelPickerView;
@synthesize fuelTypesPickerView;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark Other Methods


#pragma mark BSKeyboardControls

- (void)keyboardControlsDonePressed:(BSKeyboardControls *)keyboardControls
{
    [self.keyboardControls.activeField resignFirstResponder];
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
