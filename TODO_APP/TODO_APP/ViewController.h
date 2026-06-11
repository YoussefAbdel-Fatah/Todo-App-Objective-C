//
//  ViewController.h
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 27/04/2026.
//

#import <UIKit/UIKit.h>
#import "AddTaskProtocol.h"
#import "EditTaskProtocol.h"

@interface ViewController : UIViewController <UITableViewDelegate, UITableViewDataSource,AddTaskProtocol, EditTaskProtocol, UISearchResultsUpdating>


@end

