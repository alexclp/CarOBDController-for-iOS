//
//  SubclassToDoCell.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "ToDoCustomCell.h"

@interface SubclassToDoCell : ToDoCustomCell

@property (strong, nonatomic) IBOutlet UILabel *toDoName;
@property (strong, nonatomic) IBOutlet UIImageView *dot;
@property (strong, nonatomic) IBOutlet UILabel *days;

@end
