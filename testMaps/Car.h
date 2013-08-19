//
//  Car.h
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Car : NSObject

@property (strong, nonatomic) NSString *makeName;
@property (strong, nonatomic) NSString *modelName;
@property (strong, nonatomic) NSString *fuelType;
@property (strong, nonatomic) NSString *vinCode;
@property (strong, nonatomic) NSString *chasisCode;
@property (strong, nonatomic) NSString *carYear;
@property (strong, nonatomic) NSString *ownerName;
@property (strong, nonatomic) NSString *mechanicNumber;
@property (strong, nonatomic) NSString *fuelID;
@property (strong, nonatomic) NSString *carMakeID;
@property (strong, nonatomic) NSString *carModelID;
@property (strong, nonatomic) NSString *carID;

@end
