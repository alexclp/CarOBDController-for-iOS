//
//  FavoriteContactsViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 09.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface FavoriteContactsViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>

@property (strong, nonatomic) IBOutlet UITableView *tableView;

@property (strong, nonatomic) NSArray *contactList;

- (void)reloadAllData;

- (IBAction)reloadData:(UIButton *)sender;

@end
