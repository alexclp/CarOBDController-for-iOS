//
//  FuelTypesViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 10.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>

@class FuelTypesViewController;

@protocol SelectedFuelType <NSObject>

- (void)selectedFuel:(NSString *)fuel;

@end

@interface FuelTypesViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (strong, nonatomic) IBOutlet UITableView *tableView;

@property (strong, nonatomic) NSArray *fuelTypesArray;
@property (strong, nonatomic) id <SelectedFuelType> delegate;
@property (strong, nonatomic) NSIndexPath *checkedIndexPath;

@end
