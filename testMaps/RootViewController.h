//
//  RootViewController.h
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface RootViewController : UIViewController

- (IBAction)pushMapsViewController:(UIButton *)button;
- (IBAction)pushGaugesViewController:(UIButton *)button;
- (IBAction)pushCarDocsViewController:(UIButton *)button;
- (IBAction)pushErrorViewController:(UIButton *)sender;

@end
