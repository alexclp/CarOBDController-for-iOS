//
//  Car.m
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "Car.h"

@implementation Car

@synthesize carCode;
@synthesize carID;
@synthesize formula;
@synthesize description;

+ (Car *)createCarWithID:(NSString *)ID carCode:(NSString *)code description:(NSString*)desc andFormula:(NSString *)form
{
	Car *car = [[Car alloc] init];
	car.carID = ID;
	car.carCode = code;
	car.description = desc;
	car.formula = form;
	return car;
}

@end
