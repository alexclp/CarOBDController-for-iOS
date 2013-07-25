//
//  CarDocsViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 26.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CarDocsViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>

@property (strong, nonatomic) IBOutlet UITableView *tableView;
@property (strong, nonatomic) IBOutlet UIButton *itpButton;
@property (strong, nonatomic) IBOutlet UIButton *rcaButton;
@property (strong, nonatomic) IBOutlet UIButton *cascoButton;
@property (strong, nonatomic) IBOutlet UIButton *vignetteButton;

@property (strong, nonatomic) IBOutlet UITextField *expirationTextField;
@property (strong, nonatomic) IBOutlet UITextField *initialTextField;
@property (strong, nonatomic) IBOutlet UITextField *contractorTextField;

@property (strong, nonatomic) IBOutlet UILabel *contractorTitle;
@property (strong, nonatomic) IBOutlet UILabel *contractorName;
@property (strong, nonatomic) IBOutlet UILabel *expirationDateLabel;
@property (strong, nonatomic) IBOutlet UILabel *initialDateLabel;

@property (assign, nonatomic) BOOL editing;
@property (strong, nonatomic) UIDatePicker *initialDatePicker;
@property (strong, nonatomic) UIDatePicker *expirationDatePicker;

@property (strong, nonatomic) NSMutableDictionary *documentData;
@property (strong, nonatomic) NSString *selectedDocument;

- (IBAction)selectedITP:(UIButton *)button;
- (IBAction)selectedRCA:(UIButton *)button;
- (IBAction)selectedCasco:(UIButton *)button;
- (IBAction)selectedVignette:(UIButton *)button;

@end
