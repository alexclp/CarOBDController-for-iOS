//
//  CarDocsViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 26.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AddToDoViewController.h"
#import "HHPanningTableViewCell.h"

@interface CarDocsViewController : UIViewController <ToDoDelegate, UITableViewDataSource, UITableViewDelegate, HHPanningTableViewCellDelegate>

@property (strong, nonatomic) IBOutlet UITableView *tableView;

- (IBAction)backButtonPressed:(UIButton *)button;
- (IBAction)addDoc:(UIButton *)button;
- (IBAction)deleteDoc:(UIButton *)button;

@end
