//
//  SettingsViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 06.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CarListViewController.h"

@interface SettingsViewController : UIViewController <UITableViewDataSource, UITableViewDelegate, UIAlertViewDelegate, SelectedCar>

@property (strong, nonatomic) IBOutlet UITableView *tableView;
@property (strong, nonatomic) UIAlertView *inputName;

@property (strong, nonatomic) NSArray *tableTitles;
@property (strong, nonatomic) NSString *name;
@property (strong, nonatomic) NSMutableDictionary *contactsList;

@end
