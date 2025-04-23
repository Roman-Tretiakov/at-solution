@JN @MenoraTrading @MEN-327 @AddingTimeSelectionForScheduledTasksWithImageSending
Feature: Adding time selection for scheduled tasks with image sending

As a marketing manager
I want to configure various scheduling options for price image distribution
So that I can automate regular price updates to selected contacts

@p1 @positive @smoke
Scenario: Schedule daily price image sending at specific time
    Given User has selected contacts on Contacts page
    And User opened "Schedule image sending" dialog
    When User selects "Daily" frequency
    And Sets time to "09:00 AM"
    And Confirms the schedule
    Then System creates recurring task with cron expression "0 9 * * *"
    And Task appears in Scheduled Activities with correct parameters

@p1 @positive
Scenario Outline: Schedule monthly price sending with different day options
    Given User has selected contacts on Contacts page
    And User opened "Schedule image sending" dialog
    When User selects "Monthly" frequency
    And Chooses "<day_option>" day selection
    And Sets time to "10:00 AM"
    And Confirms the schedule
    Then System creates task with cron expression matching "<expected_expression>"
    
Examples:
    | day_option                     | expected_expression |
    | "Day 15 of every month"        | "0 10 15 * *"       |
    | "Last day of every month"      | "0 10 L * *"        |
    | "Day 5 before end of month"    | "0 10 -5 * *"       |

@p2 @positive
Scenario Outline: Schedule weekly sending with multiple weekdays
    Given User has selected contacts on Contacts page
    And User opened "Schedule image sending" dialog
    When User selects "Weekly" frequency
    And Selects "<weekdays>" as active days
    And Sets time to "08:30 AM"
    And Confirms the schedule
    Then System creates task with cron expression "<expected_expression>"
    
Examples:
    | weekdays          | expected_expression |
    | Monday, Wednesday | "0 8 * * 1,3"       |
    | Friday only       | "0 8 * * 5"         |
    | Mon-Fri           | "0 8 * * 1-5"       |

@p2 @positive
Scenario: Schedule hourly price updates
    Given User has selected contacts on Contacts page
    And User opened "Schedule image sending" dialog
    When User selects "Hourly" frequency
    And Sets "Every 3 hours" interval
    And Confirms the schedule
    Then System creates task with cron expression "0 */3 * * *"
    And Task description indicates "Every 3 hours" frequency

@p3 @positive
Scenario: Schedule minute-based price alerts
    Given User has selected contacts on Contacts page
    And User opened "Schedule image sending" dialog
    When User selects "Minutes" frequency
    And Sets "Every 15 minutes" interval
    And Confirms the schedule
    Then System creates task with cron expression "*/15 * * * *"
    And Warning message appears about high frequency sending

@p2 @negative
Scenario: Attempt to schedule without time selection
    Given User has selected contacts on Contacts page
    And User opened "Schedule image sending" dialog
    When User selects "Daily" frequency
    And Attempts to confirm without setting time
    Then System displays "Please select execution time" error
    And Schedule confirmation button remains disabled

@p3 @negative
Scenario: Attempt invalid custom cron expression
    Given User has selected contacts on Contacts page
    And User opened "Schedule image sending" dialog
    When User selects "Custom" frequency
    And Enters invalid expression "* * *"
    And Attempts to confirm
    Then System displays "Invalid cron expression" error
    And Provides link to expression format help

@p1 @positive
Scenario: Verify timezone consideration in scheduling
    Given User's profile timezone is set to "Europe/Kyiv"
    And User schedules daily sending for "09:00 AM"
    When Viewing task in global admin view (UTC)
    Then Task execution time displays as "07:00 AM UTC"
    And Timezone information appears in task details

@p2 @positive
Scenario: Modify existing scheduled task
    Given Existing scheduled task for daily at "09:00 AM"
    When User opens task details
    And Changes frequency to "Weekly on Monday, Friday"
    And Updates time to "11:00 AM"
    And Saves changes
    Then System updates cron expression to "0 11 * * 1,5"
    And "Updated at" timestamp reflects modification time

@p3 @positive
Scenario: Edge case - schedule at midnight month end
    Given User has selected contacts on Contacts page
    And User opened "Schedule image sending" dialog
    When User selects "Monthly" frequency
    And Chooses "Last day of every month"
    And Sets time to "11:59 PM"
    And Confirms the schedule
    Then System creates task with cron expression "59 23 L * *"
    And Task description indicates "Monthly at 23:59 on last day"

@p2 @negative
Scenario: Attempt to schedule in past time
    Given Current time is 10:00 AM
    When User tries to schedule task for "09:00 AM" today
    Then System displays "Cannot schedule in past" error
    And Suggests nearest future time slot

@p3 @positive
Scenario: Verify custom cron expression preview
    Given User opened "Schedule image sending" dialog
    When User selects "Custom" frequency
    And Enters "0 12 1,15 * *"
    Then System displays human-readable preview:
    | value                                     |
    | At 12:00 PM, on day 1 and 15 of the month |
    And Preview updates in real-time during editing

@p2 @positive
Scenario Outline: Boundary values for time selection
    Given User opened "Schedule image sending" dialog
    When User sets time to "<time_value>"
    Then Time selection is accepted without errors
    
Examples:
    | time_value |
    | 00:00 AM   |
    | 12:00 PM   |
    | 11:59 PM   |
    | 01:00 AM   |
    | 05:30 AM   |

@p3 @positive
Scenario: Schedule first weekday of month
    Given User has selected contacts on Contacts page
    And User opened "Schedule image sending" dialog
    When User selects "Monthly" frequency
    And Chooses "First weekday of month" option
    And Sets time to "08:00 AM"
    And Confirms the schedule
    Then System creates task with cron expression "0 8 1W * *"
    And Task description indicates "First weekday at 08:00 AM"

@p3 @negative
Scenario: Attempt invalid minute interval
    Given User opened "Schedule image sending" dialog
    When User selects "Minutes" frequency
    And Attempts to set "0 minutes" interval
    Then System displays "Interval must be between 1-59 minutes" error
    And Field resets to default 15 minutes

@p2 @positive
Scenario: Verify scheduling limits for user roles
    Given User has "Marketing" role with scheduling limits
    When User tries to schedule more frequent than allowed (e.g., every minute)
    Then System enforces role-based limits
    And Displays "Your role doesn't permit this frequency" warning
