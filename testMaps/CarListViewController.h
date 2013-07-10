//
//  CarListViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 09.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@class CarListViewController;

@protocol SelectedCar <NSObject>

- (void)selectedCar:(NSString *)car;

@end

@interface CarListViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>

@property (strong, nonatomic) IBOutlet UITableView *tableView;

@property (strong, nonatomic) NSArray *carList;
@property (strong, nonatomic) NSString *selectedCar;
@property (strong, nonatomic) NSIndexPath *checkedIndexPath;

@property (strong, nonatomic) id <SelectedCar> delegate;

@end
