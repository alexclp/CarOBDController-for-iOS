//
//  SettingsViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 06.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CarListViewController.h"
#import "FuelTypesViewController.h"
#import "BSKeyboardControls.h"


@class Car;
@class JASidePanelController;

@interface SettingsViewController : UIViewController <BSKeyboardControlsDelegate, UITextFieldDelegate, UITextViewDelegate, UIPickerViewDataSource, UIPickerViewDelegate>

@property (assign, nonatomic) BOOL initialSetup;
@property (strong, nonatomic) Car *carInfo;
@property (assign, nonatomic) BOOL first;

@property (strong, nonatomic) BSKeyboardControls *keyboardControls;
@property (strong, nonatomic) NSArray *textFields;
@property (strong, nonatomic) NSArray *carMakesArray;
@property (strong, nonatomic) NSArray *carModelsArray;
@property (strong, nonatomic) NSArray *fuelTypesArray;

@property (strong, nonatomic) IBOutlet UIToolbar *keyboardToolbar;

@property (strong, nonatomic) IBOutlet UITextField *makeName;
@property (strong, nonatomic) IBOutlet UITextField *modelName;
@property (strong, nonatomic) IBOutlet UITextField *fuelType;
@property (strong, nonatomic) IBOutlet UITextField *carYear;
@property (strong, nonatomic) IBOutlet UITextField *vinCode;
@property (strong, nonatomic) IBOutlet UITextField *chasisCode;
@property (strong, nonatomic) IBOutlet UITextField *ownerName;
@property (strong, nonatomic) IBOutlet UITextField *mechanicNumber;

@property (strong, nonatomic) IBOutlet UIPickerView *carMakesPickerView;
@property (strong, nonatomic) IBOutlet UIPickerView *carModelPickerView;
@property (strong, nonatomic) IBOutlet UIPickerView *fuelTypesPickerView;

- (IBAction)doneButtonPressed:(UIButton *)button;

@end
