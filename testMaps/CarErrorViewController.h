//
//  CarErrorViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FLScanTool.h"
#import "BSKeyboardControls.h"

@interface CarErrorViewController : UIViewController <FLScanToolDelegate, UITextFieldDelegate, BSKeyboardControlsDelegate>

@property (retain, nonatomic) FLScanTool *scanTool;
@property (retain, nonatomic) BSKeyboardControls *keyboardControls;

@property (retain, nonatomic) IBOutlet UITextField *errorCode;
@property (retain, nonatomic) IBOutlet UILabel *errorDescrption;

- (IBAction)callMechanic:(UIButton *)button;
- (IBAction)backButtonPressed:(UIButton *)button;

@end
