//
//  Task.h
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 27/04/2026.
//

#import <Foundation/Foundation.h>

#ifndef Task_h
#define Task_h

typedef NS_ENUM(NSInteger, TaskPriority) {
    TaskPriorityHigh = 0,
    TaskPriorityMed,
    TaskPriorityLow
};

typedef NS_ENUM(NSInteger, TaskStatus) {
    TaskStatusTodo = 0,
    TaskStatusInProgress,
    TaskStatusDone
};

@interface Task : NSObject <NSCoding>

@property NSString *name;
@property NSString *desc;
@property TaskPriority priority;
@property NSDate *creationDate;
@property TaskStatus status;

@end

#endif /* Task_h */
