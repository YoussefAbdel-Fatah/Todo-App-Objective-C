//
//  ViewController.m
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 27/04/2026.
//

#import "ViewController.h"
#import "Task.h"
#import "AddTaskViewController.h"
#import "EditTaskViewController.h"
#import "TaskCell.h"

@interface ViewController ()

@property (weak, nonatomic) IBOutlet UITableView *tableView;
@property (weak, nonatomic) IBOutlet UISegmentedControl *segmentControl;

@property (nonatomic, strong) UILabel *emptyStateLabel;

@property (nonatomic, strong) NSArray<Task *> *allTasks;

// What the table actually renders
@property (nonatomic, strong) NSArray<Task *> *displayedTasks;   // for segments 0-3
@property (nonatomic, strong) NSArray<Task *> *highTasks;        // for segment 4
@property (nonatomic, strong) NSArray<Task *> *mediumTasks;      // for segment 4
@property (nonatomic, strong) NSArray<Task *> *lowTasks;         // for segment 4

@property (nonatomic, assign) BOOL isPriorityMode; // YES when segment 4 is selected

@property (nonatomic, strong) UISearchController *searchController;
@property (nonatomic, strong) NSArray<Task *> *searchResults;
@property (nonatomic, assign) BOOL isSearching;

@end

@implementation ViewController
- (IBAction)segmentChanged:(UISegmentedControl*)sender {
    [self applySegment: sender.selectedSegmentIndex];
}


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self loadTasks];
    [self applySegment:0]; // start on "All"
    
    // Navigate to add task screen
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(goToAddTask)];
    
    [self setupEmptyStateLabel];
    
    
    // On first time check if the list is empty.
    [self updateEmptyState];
    
    
    
    [self setupSearchController];
}


// Add Task Part

- (void)goToAddTask {
    AddTaskViewController *atvc = [[self storyboard]
        instantiateViewControllerWithIdentifier:@"ATVC"];
    
    atvc.delegate = self;
    
    [self.navigationController pushViewController:atvc animated:YES];
}

- (void)saveTasksToLocalDataBase {
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self.allTasks];
    [[NSUserDefaults standardUserDefaults] setObject:data forKey:@"tasks"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}


- (void)addTaskToLocalDatabase:(Task *)task {
    NSMutableArray *mutableTasks = [self.allTasks mutableCopy];
    [mutableTasks addObject:task];
    self.allTasks = [mutableTasks copy];
    [self saveTasksToLocalDataBase];
    [self applySegment:self.segmentControl.selectedSegmentIndex];
}





// Edit Task Part



-(void) editTask:(Task *)task {
    // task is editing already, just reload the tableView
    [self saveTasksToLocalDataBase];
    [self applySegment:self.segmentControl.selectedSegmentIndex];
}


// Get the tapped task and navigate with it to Edit Screen
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    Task *task;
    if (self.isSearching) {
        task = self.searchResults[indexPath.row];
    } else if (self.isPriorityMode) {
        if (indexPath.section == 0) task = self.highTasks[indexPath.row];
        if (indexPath.section == 1) task = self.mediumTasks[indexPath.row];
        if (indexPath.section == 2) task = self.lowTasks[indexPath.row];
    } else {
        task = self.displayedTasks[indexPath.row];
    }
    
    EditTaskViewController *etvc = [self.storyboard instantiateViewControllerWithIdentifier:@"etvc"];
    
    etvc.task = task;
    etvc.delegate = self;

    [self.navigationController pushViewController:etvc animated:YES];
}


// Remove Task Part

// This method gets the index of the cell that was swiped.
- (void)tableView:(UITableView *)tableView
commitEditingStyle:(UITableViewCellEditingStyle)editingStyle
forRowAtIndexPath:(NSIndexPath *)indexPath {
    

    if (editingStyle == UITableViewCellEditingStyleDelete) {

        // Find which task was swiped
        Task *taskToRemove;
        if (self.isPriorityMode) {
            if (indexPath.section == 0) taskToRemove = self.highTasks[indexPath.row];
            if (indexPath.section == 1) taskToRemove = self.mediumTasks[indexPath.row];
            if (indexPath.section == 2) taskToRemove = self.lowTasks[indexPath.row];
        } else {
            taskToRemove = self.displayedTasks[indexPath.row];
        }

        // Show confirmation alert before deleting
        UIAlertController *alert = [UIAlertController
            alertControllerWithTitle:@"Delete Task"
                             message:@"Are you sure you want to delete this task?"
                      preferredStyle:UIAlertControllerStyleAlert];

        UIAlertAction *deleteAction = [UIAlertAction
            actionWithTitle:@"Delete"
                      style:UIAlertActionStyleDestructive
                    handler:^(UIAlertAction *action) {
                        // Remove from allTasks
                        NSInteger realIndex = [self.allTasks indexOfObject:taskToRemove];
                        [self removeTaskAtIndex:realIndex];
                        // Refresh the current segment
                        [self applySegment:self.segmentControl.selectedSegmentIndex];
                    }];

        UIAlertAction *cancelAction = [UIAlertAction
            actionWithTitle:@"Cancel"
                      style:UIAlertActionStyleCancel
                    handler:nil];

        [alert addAction:deleteAction];
        [alert addAction:cancelAction];

        [self presentViewController:alert animated:YES completion:nil];
    }
}

- (void)removeTaskAtIndex:(NSInteger)index {
    NSMutableArray *mutableTasks = [self.allTasks mutableCopy];
    [mutableTasks removeObjectAtIndex:index];
    self.allTasks = [mutableTasks copy];
    [self saveTasksToLocalDataBase];
}




// Empty State Part


- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 32;
}
- (void)updateEmptyState {
    BOOL isEmpty;

    if (self.isSearching) {
        isEmpty = self.searchResults.count == 0;
    } else if (self.isPriorityMode) {
        isEmpty = self.highTasks.count == 0 &&
                  self.mediumTasks.count == 0 &&
                  self.lowTasks.count == 0;
    } else {
        isEmpty = self.displayedTasks.count == 0;
    }

    if (isEmpty) {
        self.tableView.hidden       = YES;
        self.emptyStateLabel.hidden = NO;
        self.emptyStateLabel.text   = self.isSearching
            ? @"🔍 No tasks match your search."
            : [self emptyMessageForSegment:self.segmentControl.selectedSegmentIndex];
    } else {
        self.tableView.hidden       = NO;
        self.emptyStateLabel.hidden = YES;
    }
}

- (NSString *)emptyMessageForSegment:(NSInteger)index {
    switch (index) {
        case 0: return @"📋 No tasks yet.\nTap + to add your first task.";
        case 1: return @"✅ No tasks to do.\nEnjoy your day!";
        case 2: return @"⚙️ No tasks in progress.";
        case 3: return @"🏁 No completed tasks yet.";
        case 4: return @"📊 No tasks found for any priority.";
        default: return @"No tasks found.";
    }
}


- (void)setupEmptyStateLabel {
    self.emptyStateLabel = [[UILabel alloc] init];
    self.emptyStateLabel.textAlignment = NSTextAlignmentCenter;
    self.emptyStateLabel.textColor     = [UIColor lightGrayColor];
    self.emptyStateLabel.font          = [UIFont systemFontOfSize:16];
    self.emptyStateLabel.numberOfLines = 0;
    self.emptyStateLabel.hidden        = YES;

    [self.view addSubview:self.emptyStateLabel];

    // Only constrain the LABEL here, never touch the tableView in code
    self.emptyStateLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [self.emptyStateLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.emptyStateLabel.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [self.emptyStateLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:32],
        [self.emptyStateLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-32]
    ]];
}


// Search Part

- (void)setupSearchController {
    self.searchController = [[UISearchController alloc] initWithSearchResultsController:nil];
    self.searchController.searchResultsUpdater = self;
    self.searchController.obscuresBackgroundDuringPresentation = NO;
    self.searchController.searchBar.placeholder = @"Search tasks...";

    // Attach it to the navigation bar
    self.navigationItem.searchController = self.searchController;
    self.navigationItem.hidesSearchBarWhenScrolling = NO;
}

- (void)updateSearchResultsForSearchController:(UISearchController *)searchController {
    NSString *query = [searchController.searchBar.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];

    if (query.length == 0) {
        self.isSearching = NO;
    } else {
        self.isSearching = YES;
        // Search in name and desc
        NSPredicate *predicate = [NSPredicate predicateWithFormat:
            @"name CONTAINS[cd] %@ OR desc CONTAINS[cd] %@", query, query];
        self.searchResults = [self.allTasks filteredArrayUsingPredicate:predicate];
    }

    [self.tableView reloadData];
    [self updateEmptyState];
}







// Display Tasks with Segment controller and TableView Part

// LOAD
- (void)loadTasks {
    NSData *data = [[NSUserDefaults standardUserDefaults] objectForKey:@"tasks"];
    if (data) {
        self.allTasks = [NSKeyedUnarchiver unarchiveObjectWithData:data];
    } else {
        self.allTasks = [NSMutableArray array]; // first launch, empty list
        NSLog(@"No Tasks Available...");
    }
}

- (void)applySegment:(NSInteger)index {
    if (index == 4) {
        // Priority mode → 3 sections
        self.isPriorityMode = YES;
        self.highTasks   = [self filterByPriority:TaskPriorityHigh];
        self.mediumTasks = [self filterByPriority:TaskPriorityMed];
        self.lowTasks    = [self filterByPriority:TaskPriorityLow];
    } else {
        // Flat list mode → 1 section
        self.isPriorityMode = NO;
        switch (index) {
            case 0:
                self.displayedTasks = self.allTasks;
                break;
            case 1:
                self.displayedTasks = [self filterByStatus:TaskStatusTodo];
                break;
            case 2:
                self.displayedTasks = [self filterByStatus:TaskStatusInProgress];
                break;
            case 3:
                self.displayedTasks = [self filterByStatus:TaskStatusDone];
                break;
        }
    }
    [self.tableView reloadData];
    [self updateEmptyState];
}

// Filtering Helpers
- (NSArray<Task *> *)filterByStatus:(TaskStatus)status {
    return [self.allTasks filteredArrayUsingPredicate:
            [NSPredicate predicateWithFormat:@"status == %d", status]];
}

- (NSArray<Task *> *)filterByPriority:(TaskPriority)priority {
    return [self.allTasks filteredArrayUsingPredicate:
            [NSPredicate predicateWithFormat:@"priority == %d", priority]];
}

- (NSString *)statusLabel:(TaskStatus)status {
    switch (status) {
        case TaskStatusTodo:        return @"To Do";
        case TaskStatusInProgress:  return @"In Progress";
        case TaskStatusDone:        return @"Done";
    }
}

- (NSString *)priorityLabel:(TaskPriority)priority {
    switch (priority) {
        case TaskPriorityHigh:   return @"High";
        case TaskPriorityMed: return @"Medium";
        case TaskPriorityLow:    return @"Low";
    }
}

- (UIImage *)priorityImage:(TaskPriority)priority {
    switch (priority) {
        case TaskPriorityHigh:   return [UIImage imageNamed:@"high_priority"];
        case TaskPriorityMed: return [UIImage imageNamed:@"medium_priority"];
        case TaskPriorityLow:    return [UIImage imageNamed:@"low_priority"];
    }
}

// TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    // Search always shows flat list, no sections
    if (self.isSearching) return 1;
    return self.isPriorityMode ? 3 : 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.isSearching) {
        return self.searchResults.count;
    }

    if (self.isPriorityMode) {
        if (section == 0) return self.highTasks.count;
        if (section == 1) return self.mediumTasks.count;
        return self.lowTasks.count;
    }
    return self.displayedTasks.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (!self.isPriorityMode) return nil;
    if (section == 0) return @"🔴 High Priority";
    if (section == 1) return @"🟡 Medium Priority";
    return @"🟢 Low Priority";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    TaskCell *cell = [tableView dequeueReusableCellWithIdentifier:@"taskCell"];

    Task *task;
    if (self.isSearching) {
            task = self.searchResults[indexPath.row];
        } else if (self.isPriorityMode) {
            if (indexPath.section == 0) task = self.highTasks[indexPath.row];
            if (indexPath.section == 1) task = self.mediumTasks[indexPath.row];
            if (indexPath.section == 2) task = self.lowTasks[indexPath.row];
        } else {
            task = self.displayedTasks[indexPath.row];
        }
    
    [cell configureWithTask:task];
    
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 100;
}





@end
