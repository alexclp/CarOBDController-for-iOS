//
//  Car.h
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Car : NSObject

@property (strong, nonatomic) NSString *carID;
@property (strong, nonatomic) NSString *ownerName;
@property (strong, nonatomic) NSString *carName;
@property (strong, nonatomic) NSString *fuelType;
@property (strong, nonatomic) NSString *ownerID;

+ (Car *)createCarWithCarName:(NSString *)carName fuelType:(NSString *)fuel carID:(NSString *)cid ownerID:(NSString *)oid andOwnerName:(NSString *)owner;

@end
