//
//  CarErrorViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CarErrorViewController : UIViewController

@property (strong, nonatomic) IBOutlet UILabel *errorCodeLabel;
@property (strong, nonatomic) IBOutlet UITextView *errorDescriptionText;

- (IBAction)turnOffEngineLight:(UIButton *)button;
- (IBAction)sendError:(UIButton *)button;

@end
