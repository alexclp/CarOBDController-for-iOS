//
//  ToDoCustomCell.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "HHPanningTableViewCell.h"

@interface ToDoCustomCell : HHPanningTableViewCell

@property (strong, nonatomic) IBOutlet UILabel *toDoName;
@property (strong, nonatomic) IBOutlet UIImageView *dot;
@property (strong, nonatomic) IBOutlet UILabel *days;

@property (assign, nonatomic) BOOL supressDeleteButton;

+ (UITableViewCell *)cellFromNibNamed:(NSString *)nibName;

@end
