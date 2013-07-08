//
//  SubclassSessionCell.h
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "SessionCustomCell.h"

@interface SubclassSessionCell : SessionCustomCell

@property (strong, nonatomic) IBOutlet UILabel *averageSpeed;
@property (strong, nonatomic) IBOutlet UILabel *distance;
@property (strong, nonatomic) IBOutlet UILabel *numberOfAccelerations;
@property (strong, nonatomic) IBOutlet UIImageView *warningDot;

@end
