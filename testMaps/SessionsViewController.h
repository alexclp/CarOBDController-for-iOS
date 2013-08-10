//
//  SessionsViewController.h
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface SessionsViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>

@property (retain, nonatomic) IBOutlet UITableView *tableView;
@property (assign, nonatomic) NSInteger numberOfSessions;
@property (retain, nonatomic) NSMutableArray *averageSpeeds;
@property (retain, nonatomic) NSMutableArray *distancesArray;
@property (retain, nonatomic) NSArray *accelerationsArray;
@property (retain, nonatomic) NSArray *sessionsArray;

@end
