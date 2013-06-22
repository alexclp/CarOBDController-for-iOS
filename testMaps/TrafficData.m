//
//  TrafficData.m
//  CarController
//
//  Created by Alexandru Clapa on 21.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "TrafficData.h"

@implementation TrafficData

@synthesize carID;
@synthesize date;
@synthesize latitude;
@synthesize longitude;
@synthesize speed;
@synthesize rpm;
@synthesize consumption;

+ (TrafficData *)trafficDataWithCarID:(NSString *)ID date:(NSString *)date latitude:(NSString *)lat longitude:(NSString *)lng speed:(NSString *)speed RPM:(NSString *)rpm andConsumption:(NSString *)consumption
{
	TrafficData *data = [[TrafficData alloc] init];
	
	data.carID = ID;
	data.date = date;
	data.latitude = lat;
	data.longitude = lng;
	data.rpm = rpm;
	data.speed = speed;
	data.consumption = consumption;
	
	return data;
}

@end
