//
//  TrafficData.h
//  CarController
//
//  Created by Alexandru Clapa on 21.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface TrafficData : NSObject

@property (strong, nonatomic) NSString *carID;
@property (strong, nonatomic) NSString *date;
@property (strong, nonatomic) NSString *latitude;
@property (strong, nonatomic) NSString *longitude;
@property (strong, nonatomic) NSString *speed;
@property (strong, nonatomic) NSString *rpm;
@property (strong, nonatomic) NSString *consumption;
@property (strong, nonatomic) NSString *address;

+ (TrafficData *)trafficDataWithCarID:(NSString *)ID date:(NSString *)date latitude:(NSString *)lat longitude:(NSString *)lng speed:(NSString *)speed RPM:(NSString *)rpm andConsumption:(NSString *)consumption andAddress:(NSString *)address;

@end
