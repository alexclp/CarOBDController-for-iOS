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

@property (strong, nonatomic) FLScanTool *scanTool;
@property (strong, nonatomic) BSKeyboardControls *keyboardControls;

@property (strong, nonatomic) IBOutlet UITextField *errorCode;
@property (strong, nonatomic) IBOutlet UILabel *errorDescrption;

- (IBAction)callMechanic:(UIButton *)button;
- (IBAction)backButtonPressed:(UIButton *)button;

@end
