//
//  LeftViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 15.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface LeftViewController : UIViewController  <UITableViewDataSource, UITableViewDelegate>

@property (strong, nonatomic) IBOutlet UITableView *tableView;

@property (strong, nonatomic) NSArray *cellTitles;

@end
