//
//  CustomNavController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 09.08.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FLScanTool.h"

@interface CustomNavController : UINavigationController <FLScanToolDelegate>

@property (strong, nonatomic) FLScanTool *scanTool;

@end
