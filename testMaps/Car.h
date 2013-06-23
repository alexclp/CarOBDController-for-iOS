//
//  Car.h
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Car : NSObject

@property (retain, nonatomic) NSString *carID;
@property (retain, nonatomic) NSString *carCode;
@property (retain, nonatomic) NSString *description;
@property (retain, nonatomic) NSString *formula;

+ (Car *)createCarWithID:(NSString *)ID carCode:(NSString *)code description:(NSString*)desc andFormula:(NSString *)form;

@end
