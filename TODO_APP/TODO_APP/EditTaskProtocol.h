//
//  EditTaskProtocol.h
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 27/04/2026.
//
#import "Task.h"

#ifndef EditTaskProtocol_h
#define EditTaskProtocol_h

@protocol EditTaskProtocol <NSObject>

- (void)editTask:(Task *)task;

@end

#endif /* EditTaskProtocol_h */
