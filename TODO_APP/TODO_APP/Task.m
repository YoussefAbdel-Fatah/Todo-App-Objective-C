//
//  Task.m
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 27/04/2026.
//

/**
 // Saving (The hole list, can't save just one task)
 NSData *data = [NSKeyedArchiver archivedDataWithRootObject:tasks];
 [[NSUserDefaults standardUserDefaults] setObject:data forKey:@"tasks"];

 // Loading
 NSData *data = [[NSUserDefaults standardUserDefaults] objectForKey:@"tasks"];
 NSArray *tasks = [NSKeyedUnarchiver unarchiveObjectWithData:data];
 */

#import <Foundation/Foundation.h>
#import "Task.h"

@implementation Task

// Task.m
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.name forKey:@"name"];
    [coder encodeObject:self.desc forKey:@"desc"];
    [coder encodeInteger:self.priority forKey:@"priority"];
    [coder encodeObject:self.creationDate forKey:@"date"];
    [coder encodeInteger:self.status forKey:@"status"];
}

- (Task*)initWithCoder:(NSCoder *)coder {
    self = [super init];
    self.name = [coder decodeObjectForKey:@"name"];
    self.desc = [coder decodeObjectForKey:@"desc"];
    self.priority = [coder decodeIntegerForKey:@"priority"];
    self.creationDate = [coder decodeObjectForKey:@"date"];
    self.status = [coder decodeIntegerForKey:@"status"];
    
    return self;
}

@end
