@JN @MenoraTrading @CancellationAndDeletionOfScheduledTasks @MEN-305
Feature: Cancellation and deletion of scheduled tasks
       As a system administrator
       I want to cancel and delete scheduled tasks from the Scheduled Activities page
       So that I can manage the task queue and prevent unnecessary executions

@p1 @positive @smoke
Scenario: Cancel single scheduled task from main view
    Given User is on Scheduled Activities page
    And There is a scheduled task with status "Scheduled"
    When User selects the task and clicks "Cancel" button
    Then System changes task status to "Cancelled"
    And Task is removed from execution queue
    And Task remains visible in activities list with cancelled status

@p1 @positive
Scenario: Delete single cancelled task from activities list
    Given User is on Scheduled Activities page
    And There is a task with status "Cancelled"
    When User selects the task and clicks "Delete" button
    Then System permanently removes the task from database
    And Task disappears from activities list
    And System shows confirmation message "Task deleted successfully"

@p2 @positive
Scenario: Cancel multiple scheduled tasks using bulk selection
    Given User is on Scheduled Activities page
    And There are multiple tasks with status "Scheduled"
    When User selects multiple tasks using checkboxes
    And Clicks "Cancel Selected" button
    Then All selected tasks change status to "Cancelled"
    And All are removed from execution queue
    And System shows bulk cancellation confirmation

@p2 @positive
Scenario: Delete multiple cancelled tasks using bulk selection
    Given User is on Scheduled Activities page
    And There are multiple tasks with status "Cancelled"
    When User selects multiple tasks using checkboxes
    And Clicks "Delete Selected" button
    Then All selected tasks are permanently removed
    And Tasks disappear from activities list
    And System shows bulk deletion confirmation

@p3 @positive
Scenario: Cancel task with detailed view
    Given User is on Scheduled Activities page
    And Task has detailed sub-tasks
    When User expands task details and cancels from detail view
    Then Main task and all sub-tasks are cancelled
    And All related executions are stopped
    And Status propagates to all sub-items

@p2 @negative
Scenario: Attempt to cancel already executing task
    Given User is on Scheduled Activities page
    And There is a task with status "In Progress"
    When User attempts to cancel the task
    Then System shows warning "Cannot cancel task in progress"
    And Cancel option is disabled or hidden
    And Task continues execution

@p2 @negative
Scenario: Attempt to delete scheduled (not cancelled) task
    Given User is on Scheduled Activities page
    And There is a task with status "Scheduled"
    When User attempts to delete the task directly
    Then Delete option is disabled or hidden
    And System requires cancellation before deletion
    And Shows message "Cancel task before deletion"

@p3 @positive
Scenario: Automatic cleanup of old cancelled tasks
    Given System has cancellation retention policy (e.g., 30 days)
    And There are tasks cancelled more than 30 days ago
    When System runs automated cleanup job
    Then Old cancelled tasks are automatically deleted
    And System logs cleanup operations
    And Recent cancelled tasks remain intact

@p2 @positive
Scenario: Undo cancellation for recently cancelled task
    Given User is on Scheduled Activities page
    And There is a task recently cancelled (within 5 minutes)
    When User clicks "Undo Cancellation" option
    Then Task status reverts to "Scheduled"
    And Task is re-added to execution queue
    And Original schedule is maintained

@p3 @positive
Scenario: Filter tasks by status for cancellation operations
    Given User is on Scheduled Activities page
    When User applies filter "Status: Scheduled"
    Then Only scheduleds tasks are displayed
    And Bulk cancellation operations affect only filtered tasks
    And Other status tasks remain unchanged

@p2 @negative
Scenario: Attempt to cancel completed task
    Given User is on Scheduled Activities page
    And There is a task with status "Completed"
    When User attempts to cancel the task
    Then System shows message "Cannot cancel completed task"
    And Cancel option is disabled or hidden
    And Task history remains intact

@p2 @positive
Scenario: Confirmation dialog for destructive operations
    Given User attempts to cancel or delete tasks
    When Clicking cancel/delete button
    Then System shows confirmation dialog:
        | For cancellation | "Cancel selected tasks?" |
        | For deletion     | "Permanently delete?"    |
    And Operation only proceeds after confirmation
    And Cancellation prevents accidental operations

@p3 @positive
Scenario: Performance with large number of tasks
    Given Scheduled Activities page has 1000+ tasks
    When User performs cancellation or deletion operations
    Then System handles operations efficiently
    And UI remains responsive
    And Operations complete within acceptable time limits