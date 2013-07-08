//
//  DocsDataViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface DocsDataViewController : UIViewController <UIActionSheetDelegate>

@property (strong, nonatomic) NSMutableDictionary *documentData;
@property (strong, nonatomic) UIDatePicker *datePicker;
@property (assign, nonatomic) BOOL editing;

@property (strong, nonatomic) IBOutlet UILabel *expirationDate;
@property (strong, nonatomic) IBOutlet UILabel *initialDate;
@property (strong, nonatomic) IBOutlet UILabel *duration;
@property (strong, nonatomic) IBOutlet UITextField *textField;
@property (strong, nonatomic) IBOutlet UIButton *saveButton;
@property (strong, nonatomic) IBOutlet UIButton *durationButton;

- (IBAction)selectDuration:(UIButton *)button;
- (IBAction)saveData:(UIButton *)button;

@end
