//
//  SessionsViewController.h
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface SessionsViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>

@property (strong, nonatomic) IBOutlet UITableView *tableView;
@property (assign, nonatomic) NSInteger numberOfSessions;
@property (strong, nonatomic) NSMutableArray *averageSpeeds;
@property (strong, nonatomic) NSMutableArray *distancesArray;
@property (strong, nonatomic) NSArray *accelerationsArray;
@property (strong, nonatomic) NSArray *sessionsArray;

@end
