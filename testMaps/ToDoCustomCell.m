//
//  ToDoCustomCell.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "ToDoCustomCell.h"

@implementation ToDoCustomCell

@synthesize toDoName;
@synthesize days;
@synthesize dot;
@synthesize supressDeleteButton;

- (id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        // Initialization code
		/*
		self.toDoName = [[UILabel alloc] init];
		self.toDoName.font = [UIFont fontWithName:@"Helvetica-Neue" size:17.0];
		self.toDoName.textAlignment = UITextAlignmentLeft;
		
		self.days = [[UILabel alloc] init];
		self.days.font = [UIFont fontWithName:@"Helvetica-Neue" size:10.0];

		self.dot = [[UIImageView alloc] init];
		
		[self.contentView addSubview:self.toDoName];
		[self.contentView addSubview:self.days];
		[self.contentView addSubview:self.dot];
		*/
		
	}
    return self;
}
/*
- (void)layoutSubviews
{
	[super layoutSubviews];
//    CGRect contentRect = self.contentView.bounds;
//    CGFloat boundsX = contentRect.origin.x;
    CGRect frame;
	
	frame = CGRectMake(20, 11, 115, 21);
	self.toDoName.frame = frame;
	
	frame = CGRectMake(284 , 12, 19, 20);
	self.days.frame = frame;
	
	frame = CGRectMake(280, 12, 24, 20);
	self.dot.frame = frame;
}
*/

- (UITableView *)getTableView:(UIView *)theView
{
	if (!theView.superview) {
		return nil;
	}
	
	if ([theView.superview isKindOfClass:[UITableView class]]) {
		return (UITableView *)theView.superview;
	}
	
	return [self getTableView:theView.superview];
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

- (void)setEditing:(BOOL)editing animated:(BOOL)animated
{
	if (self.supressDeleteButton) {
		UITableView *tableView = [self getTableView:self];
		tableView.editing = NO;
	} else {
		[super setEditing:editing animated:animated];
	}
}

@end
