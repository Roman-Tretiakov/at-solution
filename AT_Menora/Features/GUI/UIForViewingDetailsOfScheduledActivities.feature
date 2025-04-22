@JN @MenoraTrading @MEN-296 @UIForViewingDetailsOfScheduledActivities
Feature: UI for viewing details of scheduled activities
       As an authorized system manager
       I want to view details of scheduled activities
       So that I can monitor task execution statuses and troubleshoot issues

@p1 @positive @smoke
Scenario: View main scheduled activities table
    Given User navigates to Scheduled Activities page
    Then The following columns are displayed in the main table:
    | Details       |
    | Name          |
    | Run type      |
    | Status        |
    | Repeatable    |
    | Email         |
    | Run at        |
    | Created at    |
    | Updated at    |
    And All scheduled activities are listed with non-empty "Name" and "Status" fields

@p1 @positive
Scenario: Expand activity details for succeeded task
    Given There is a scheduled activity with status "Succeeded"
    When User clicks "Details" button for this activity
    Then Detailed sub-table appears with columns:
    | Name          |
    | Status        |
    | Info          |
    | Result        |
    | Errors        |
    | Created at    |
    | Updated at    |
    And All sub-tasks show "Succeeded" status
    And "Result" column contains clickable buttons for successful tasks

@p2 @positive
Scenario: View successful task results
    Given User has expanded details for "Succeeded" activity
    When User clicks "Result" button for a successful sub-task
    Then Pop-up window displays contact name and execution timestamp
    And Contact name matches the original recipient from Contacts page

@p2 @positive
Scenario: View failed task error details
    Given There is a scheduled activity with status "Failed"
    When User clicks "Details" button for this activity
    And Clicks "Errors" button for a failed sub-task
    Then Pop-up window displays error messages from all 3 execution attempts
    And Error log contains timestamps and technical details for each attempt

@p2 @negative
Scenario: Attempt to view details for canceled activity
    Given User has canceled a scheduled activity
    When User tries to click "Details" button for canceled activity
    Then System displays "Activity expired" warning message
    And Detailed sub-table remains inaccessible

@p1 @positive
Scenario: Verify activity status aggregation
    Given Activity contains both succeeded and failed sub-tasks
    When User views main activities table
    Then Activity status is displayed as "Warning"
    And Status color follows system warning palette (orange)

@p2 @positive
Scenario Outline: Filter activities by status
    Given User is on Scheduled Activities page
    When User applies "<status_filter>" filter
    Then Only activities with "<expected_status>" status are displayed
    
Examples:
    | status_filter | expected_status |
    | Succeeded     | Succeeded       |
    | Failed        | Failed          |
    | Warning       | Warning         |

@p3 @positive
Scenario: Verify activity timestamps
    Given User has created a new scheduled activity
    When User views the activity in main table
    Then "Created at" matches actual scheduling time (UTC+2)
    And "Updated at" matches last modification time
    And Timezone indicator is displayed in table header

@p2 @negative
Scenario: View activities without permissions
    Given User has "Agent" role without scheduling privileges
    When User tries to access Scheduled Activities page
    Then System displays "Access denied" error message
    And Main activities table remains hidden
