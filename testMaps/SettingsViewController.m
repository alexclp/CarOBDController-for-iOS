//
//  SettingsViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 06.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "SettingsViewController.h"
#import "CarInfoDatabase.h"
#import "Car.h"
#import "RootViewController.h"
#import "SVProgressHUD.h"
#import "IQKeyBoardManager.h"

#define kOFFSET_FOR_KEYBOARD 80.0
#define IS_IPHONE_5 ( fabs( ( double )[ [ UIScreen mainScreen ] bounds ].size.height - ( double )568 ) < DBL_EPSILON )
#define NSLog(__FORMAT__, ...) TFLog((@"%s [Line %d] " __FORMAT__), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)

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
//@synthesize keyboardControls;
@synthesize carMakesPickerView;
@synthesize carModelPickerView;
@synthesize fuelTypesPickerView;
@synthesize carMakesArray;
@synthesize carModelsArray;
@synthesize fuelTypesArray;
@synthesize first;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark Other Methods

- (void)checkForLastSettings
{
	self.carInfo = [[CarInfoDatabase database] getCurrentCar];
	if (self.carInfo) {
		self.first = NO;
	} else {
		self.first = YES;
	}
	
	self.carModelsArray = [[CarInfoDatabase database] getCarModelsForMake:self.carInfo.makeName];
	
	self.makeName.text = self.carInfo.makeName;
	self.modelName.text = self.carInfo.modelName;
	self.fuelType.text = self.carInfo.fuelType;
	self.vinCode.text = self.carInfo.vinCode;
	self.chasisCode.text = self.carInfo.chasisCode;
	self.ownerName.text = self.carInfo.ownerName;
	self.mechanicNumber.text = self.carInfo.mechanicNumber;
	self.carYear.text = self.carInfo.carYear;
	
	UIColor *whiteColor = [UIColor whiteColor];
	
	if ([self.carInfo.makeName isEqualToString:@"(null)"]) {
		self.makeName.text = nil;
		self.makeName.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Make name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	}
	
	if ([self.carInfo.modelName isEqualToString:@"(null)"]) {
		self.modelName.text = nil;
		self.modelName.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Model name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	}

	if ([self.carInfo.fuelType isEqualToString:@"(null)"]) {
		self.fuelType.text = nil;
		self.fuelType.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Fuel type" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	}

	if ([self.carInfo.vinCode isEqualToString:@"(null)"]) {
		self.vinCode.text = nil;
		self.vinCode.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Vin code" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	}

	if ([self.carInfo.chasisCode isEqualToString:@"(null)"]) {
		self.chasisCode.text = nil;
		self.chasisCode.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Chasis code" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	}

	if ([self.carInfo.ownerName isEqualToString:@"(null)"]) {
		self.ownerName.text = nil;
		self.carYear.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Car year" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	}

	if ([self.carInfo.mechanicNumber isEqualToString:@"(null)"]) {
		self.mechanicNumber.text = nil;
		self.ownerName.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Owner name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	}

	if ([self.carInfo.carYear isEqualToString:@"(null)"]) {
		self.carYear.text = nil;
		self.mechanicNumber.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Mechanic phone no" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	}

}

#pragma mark UITextField delegate

- (void)textFieldDidEndEditing:(UITextField *)textField
{
	if ([textField isEqual:self.vinCode]) {
		self.carInfo.vinCode = self.vinCode.text;
	} else if ([textField isEqual:self.chasisCode]) {
		self.carInfo.chasisCode = self.chasisCode.text;
	} else if ([textField isEqual:self.carYear]) {
		self.carInfo.carYear = self.carYear.text;
	} else if ([textField isEqual:self.ownerName]) {
		self.carInfo.ownerName = self.ownerName.text;
	} else if ([textField isEqual:self.mechanicNumber]) {
		self.carInfo.mechanicNumber = self.mechanicNumber.text;
	}
}

#pragma mark UIPickerView methods

- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component
{
	if ([pickerView isEqual:self.carMakesPickerView]) {
		self.carModelsArray = [[CarInfoDatabase database] getCarModelsForMake:[self.carMakesArray objectAtIndex:row]];
		[self.carModelPickerView reloadAllComponents];
		self.makeName.text = [self.carMakesArray objectAtIndex:row];
		self.carInfo.makeName = [self.carMakesArray objectAtIndex:row];
		if (row >= 10) {
			self.carInfo.carMakeID = [NSString stringWithFormat:@"%d", row+1];
		} else {
			self.carInfo.carMakeID = [NSString stringWithFormat:@"0%d", row+1];
		}
	} else if ([pickerView isEqual:self.carModelPickerView]) {
		self.modelName.text = [self.carModelsArray objectAtIndex:row];
		self.carInfo.modelName = [self.carModelsArray objectAtIndex:row];
		if (row >= 10) {
			self.carInfo.carModelID = [NSString stringWithFormat:@"%d", row+1];
		} else {
			self.carInfo.carModelID = [NSString stringWithFormat:@"0%d", row+1];
		}
	} else if ([pickerView isEqual:self.fuelTypesPickerView]) {
		self.fuelType.text = [self.fuelTypesArray objectAtIndex:row];
		self.carInfo.fuelType = [self.fuelTypesArray objectAtIndex:row];
		self.carInfo.fuelID = [NSString stringWithFormat:@"0%d", row+1];
	}
}

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component
{
    if (pickerView.tag == 1) {
		return [self.carMakesArray objectAtIndex:row];
	} else if (pickerView.tag == 2) {
		return [self.carModelsArray objectAtIndex:row];
	} else if (pickerView.tag == 3) {
		return [self.fuelTypesArray objectAtIndex:row];
	}
}

- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component
{
    if (pickerView.tag == 1) {
		return self.carMakesArray.count;
	} else if (pickerView.tag == 2) {
		return self.carModelsArray.count;
	} else if (pickerView.tag == 3) {
		return self.fuelTypesArray.count;
	}
}

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView
{
	return 1;
}

#pragma mark BSKeyboardControls

- (void)keyboardControlsDonePressed:(BSKeyboardControls *)keyboardControls
{
//    [self.keyboardControls.activeField resignFirstResponder];
}

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
//    [self.keyboardControls setActiveField:textField];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
	[textField resignFirstResponder];
	return NO;
}

#pragma mark User Interaction

- (IBAction)doneButtonPressed:(UIButton *)button
{
//	Save data, then pop view controller
	if (self.initialSetup) {
		[[CarInfoDatabase database] insertCar:self.carInfo];
		
		if (IS_IPHONE_5) {
			[self.navigationController pushViewController:[[RootViewController alloc] initWithNibName:@"RootViewController" bundle:nil] animated:YES];
		} else {
			[self.navigationController pushViewController:[[RootViewController alloc] initWithNibName:@"RootViewController@3.5" bundle:nil] animated:YES];
		}
		self.initialSetup = NO;
		
	} else {
		[[CarInfoDatabase database] updateCarInfoWithData:self.carInfo];
		[self.navigationController popViewControllerAnimated:YES];
	}
}

- (void)dismissKeyboard
{
	[self.view endEditing:YES];
}

#pragma mark View Lifecycle

- (void)tweakTextFields
{
	if (IS_IPHONE_5) {
		self.makeImage.frame = CGRectMake(33, 41, 255, 50);
		self.modelImage.frame = CGRectMake(33, 99, 255, 50);
		self.fuelImage.frame = CGRectMake(33, 157, 255, 50);
		self.vinCodeImage.frame = CGRectMake(33, 215, 255, 50);
		self.chasisCodeImage.frame = CGRectMake(33, 273, 255, 50);
		self.carYearImage.frame = CGRectMake(33, 331, 255, 50);
		self.ownerNameImage.frame = CGRectMake(33, 389, 255, 50);
		self.mechanicNumberImage.frame = CGRectMake(33, 447, 255, 50);
		self.doneButtonImage.frame = CGRectMake(33, 505, 255, 50);
	} else {
		self.makeImage.frame = CGRectMake(33, 8, 255, 50);
		self.modelImage.frame = CGRectMake(33, 60, 255, 50);
		self.fuelImage.frame = CGRectMake(33, 113, 255, 50);
		self.vinCodeImage.frame = CGRectMake(33, 164, 255, 50);
		self.chasisCodeImage.frame = CGRectMake(33, 217, 255, 50);
		self.carYearImage.frame = CGRectMake(33, 270, 255, 50);
		self.ownerNameImage.frame = CGRectMake(33, 323, 255, 50);
		self.mechanicNumberImage.frame = CGRectMake(33, 376, 255, 50);
		self.doneButtonImage.frame = CGRectMake(33, 505, 426, 50);
	}
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
	return UIStatusBarStyleLightContent;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background-Blur@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];
	
	UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
								   initWithTarget:self
								   action:@selector(dismissKeyboard)];
	
	[self.view addGestureRecognizer:tap];
	
	UIColor *whiteColor = [UIColor whiteColor];
	self.makeName.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Make name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.modelName.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Model name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.fuelType.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Fuel type" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.vinCode.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Vin code" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.chasisCode.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Chasis code" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.carYear.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Car year" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.ownerName.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Owner name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.mechanicNumber.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Mechanic phone no" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	
	self.carInfo = [[Car alloc] init];
	
	if (!self.initialSetup) {
		[self checkForLastSettings];
	} else {
//		[SVProgressHUD showWithStatus:@"Configuring database for the first time. This might take a while."];
//		[[CarInfoDatabase database] checkIfDatabaseExists];
//		[SVProgressHUD dismiss];
	}

	self.carMakesPickerView = [[UIPickerView alloc] initWithFrame:CGRectMake(0, 43, 320, 480)];
	self.carMakesPickerView.delegate = self;
	self.carMakesPickerView.dataSource = self;
	[self.carMakesPickerView setShowsSelectionIndicator:YES];
	self.carMakesPickerView.tag = 1;
	self.makeName.inputView = self.carMakesPickerView;
	
	self.carModelPickerView = [[UIPickerView alloc] initWithFrame:CGRectMake(0, 43, 320, 480)];
	self.carModelPickerView.delegate = self;
	self.carModelPickerView.dataSource = self;
	self.carModelPickerView.tag = 2;
	[self.carModelPickerView setShowsSelectionIndicator:YES];
	self.modelName.inputView = self.carModelPickerView;
	
	self.fuelTypesPickerView = [[UIPickerView alloc] initWithFrame:CGRectMake(0, 43, 320, 480)];
	self.fuelTypesPickerView.delegate = self;
	self.fuelTypesPickerView.dataSource = self;
	self.fuelTypesPickerView.tag = 3;
	[self.fuelTypesPickerView setShowsSelectionIndicator:YES];
	self.fuelType.inputView = self.fuelTypesPickerView;
	
	self.carMakesArray = [[CarInfoDatabase database] getCarMakes];
	
	self.fuelTypesArray = [[CarInfoDatabase database] getAllFuelTypes];
	
//	NSArray *textFields = @[self.makeName, self.modelName, self.fuelType, self.vinCode, self.chasisCode, self.carYear, self.ownerName, self.mechanicNumber];
	
//	self.keyboardControls = [[BSKeyboardControls alloc] initWithFields:textFields];
//	[self setKeyboardControls:self.keyboardControls];
//	[self.keyboardControls setDelegate:self];
	
	if (IS_IPHONE_5) {
		[self tweakTextFields];
	} else {
		[self tweakTextFields];
	}
}

- (void)viewWillDisappear:(BOOL)animated
{
	[super viewWillDisappear:animated];
}

- (void)viewWillAppear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:YES];
	[super viewWillAppear:animated];	
}

- (void)viewDidUnload
{
	[self.carInfo release], self.carInfo = nil;
	[self.fuelTypesArray release], self.fuelTypesArray = nil;
	/*
	[self.makeName release], self.makeName = nil;
	[self.modelName release], self.modelName = nil;
	[self.fuelType release], self.fuelType = nil;
	[self.carYear release], self.carYear = nil;
	[self.vinCode release], self.vinCode = nil;
	[self.chasisCode release], self.chasisCode = nil;
	[self.ownerName release], self.ownerName = nil;
	[self.mechanicNumber release], self.mechanicNumber = nil;*/
	[self.carMakesPickerView release], self.carMakesPickerView = nil;
	[self.carModelPickerView release], self.carModelPickerView = nil;
	[self.fuelTypesPickerView release], self.fuelTypesPickerView = nil;
	
	[super viewDidUnload];
}

- (void)dealloc
{
	[self.carInfo release], self.carInfo = nil;
	[self.fuelTypesArray release], self.fuelTypesArray = nil;
	/*
	[self.makeName release], self.makeName = nil;
	[self.modelName release], self.modelName = nil;
	[self.fuelType release], self.fuelType = nil;
	[self.carYear release], self.carYear = nil;
	[self.vinCode release], self.vinCode = nil;
	[self.chasisCode release], self.chasisCode = nil;
	[self.ownerName release], self.ownerName = nil;
	[self.mechanicNumber release], self.mechanicNumber = nil;*/
	[self.carMakesPickerView release], self.carMakesPickerView = nil;
	[self.carModelPickerView release], self.carModelPickerView = nil;
	[self.fuelTypesPickerView release], self.fuelTypesPickerView = nil;

	[super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
