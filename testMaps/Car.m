//
//  Car.m
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "Car.h"

@implementation Car

@synthesize carID;
@synthesize ownerID;
@synthesize ownerName;
@synthesize carName;
@synthesize fuelType;

+ (Car *)createCarWithCarName:(NSString *)carName fuelType:(NSString *)fuel carID:(NSString *)cid ownerID:(NSString *)oid andOwnerName:(NSString *)owner
{
	Car *car = [[Car alloc] init];
	car.carName = carName;
	car.fuelType = fuel;
	car.carID = cid;
	car.ownerName = owner;
	car.ownerID = oid;
	return car;
}

@end
