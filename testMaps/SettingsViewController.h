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
@property (retain, nonatomic) Car *carInfo;
@property (assign, nonatomic) BOOL first;

@property (retain, nonatomic) BSKeyboardControls *keyboardControls;
@property (retain, nonatomic) NSArray *textFields;
@property (retain, nonatomic) NSArray *carMakesArray;
@property (retain, nonatomic) NSArray *carModelsArray;
@property (retain, nonatomic) NSArray *fuelTypesArray;

@property (retain, nonatomic) IBOutlet UITextField *makeName;
@property (retain, nonatomic) IBOutlet UITextField *modelName;
@property (retain, nonatomic) IBOutlet UITextField *fuelType;
@property (retain, nonatomic) IBOutlet UITextField *carYear;
@property (retain, nonatomic) IBOutlet UITextField *vinCode;
@property (retain, nonatomic) IBOutlet UITextField *chasisCode;
@property (retain, nonatomic) IBOutlet UITextField *ownerName;
@property (retain, nonatomic) IBOutlet UITextField *mechanicNumber;

@property (retain, nonatomic) IBOutlet UIPickerView *carMakesPickerView;
@property (retain, nonatomic) IBOutlet UIPickerView *carModelPickerView;
@property (retain, nonatomic) IBOutlet UIPickerView *fuelTypesPickerView;

- (IBAction)doneButtonPressed:(UIButton *)button;

@end
