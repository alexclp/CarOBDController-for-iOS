//
//  CarDocsViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 26.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AddToDoViewController.h"

@interface CarDocsViewController : UIViewController <ToDoDelegate>

- (IBAction)backButtonPressed:(UIButton *)button;
- (IBAction)addDoc:(UIButton *)button;
- (IBAction)deleteDoc:(UIButton *)button;

@end
