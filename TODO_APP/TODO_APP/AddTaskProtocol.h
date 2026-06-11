//
//  AddTaskProtocol.h
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 27/04/2026.
//
#import "Task.h"

#ifndef AddTaskProtocol_h
#define AddTaskProtocol_h

@protocol AddTaskProtocol <NSObject>

- (void)addTaskToLocalDatabase:(Task *)task;

@end

#endif /* AddTaskProtocol_h */
