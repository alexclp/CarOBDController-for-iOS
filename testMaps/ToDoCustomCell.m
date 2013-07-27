//
//  ToDoCustomCell.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "ToDoCustomCell.h"

@implementation ToDoCustomCell

- (id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        // Initialization code
    }
    return self;
}

+ (UITableViewCell *)cellFromNibNamed:(NSString *)nibName
{
	NSArray *nibContents = [[NSBundle mainBundle] loadNibNamed:nibName owner:self options:NULL];
    NSEnumerator *nibEnumerator = [nibContents objectEnumerator];
    ToDoCustomCell *customCell = nil;
    NSObject* nibItem = nil;
    
    while ((nibItem = [nibEnumerator nextObject]) != nil) {
        if ([nibItem isKindOfClass:[ToDoCustomCell class]]) {
            customCell = (ToDoCustomCell *)nibItem;
            break; // we have a winner
        }
    }
    
    return customCell;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated
{
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
