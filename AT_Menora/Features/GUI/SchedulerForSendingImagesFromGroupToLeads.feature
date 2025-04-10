@JN @MenoraTrading @MEN-281 @SchedulerForSendingImagesFromGroupToLeads
Feature: Scheduler for mass sending images with prices to selected contacts
       As an authorized user of Menora Trading system
       I want to schedule mass sending of price images to selected contacts
       So that I can automatically distribute price information to interested parties at optimal times

@p1 @positive @smoke
Scenario: Schedule daily price image sending to selected contacts
    Given User is on the Contacts page with at least one contact selected
    And User has opened the mass communication dialog
    When User selects "Send price image" option
    And User configures daily schedule for 09:00 AM
    And User confirms the scheduling
    Then System displays confirmation message "Price image sending scheduled successfully"
    And Scheduled task appears in the system tasks list with correct parameters

@p1 @positive
Scenario: Verify scheduled price image contains correct price data
    Given Price list contains current grain prices
    And User has scheduled price image sending for selected contacts
    When Scheduled time arrives (09:00 AM)
    Then System automatically generates image with current prices
    And Image contains correct product names and prices from Prices table
    And Image is sent to all selected contacts via chosen messenger

@p2 @positive
Scenario: Cancel scheduled price image sending
    Given User has created scheduled price image sending for selected contacts
    When User opens scheduled tasks list
    And User cancels the price image sending task
    Then System displays confirmation message "Scheduled task canceled"
    And Task is removed from scheduled tasks list
    And No price images are sent at the scheduled time

@p2 @negative
Scenario: Attempt to schedule sending with no contacts selected
    Given User is on the Contacts page with no contacts selected
    When User tries to open mass communication dialog for price image sending
    Then System displays error message "Please select at least one contact"
    And Scheduling options remain disabled

@p3 @negative
Scenario: Attempt to schedule sending with invalid time
    Given User is on the Contacts page with contacts selected
    And User has opened the mass communication dialog
    When User tries to set schedule time to invalid value (e.g., 25:70)
    Then System displays error message "Please enter valid time"
    And Schedule confirmation button remains disabled

@p1 @positive
Scenario Outline: Verify different scheduling frequencies
    Given User is on the Contacts page with contacts selected
    And User has opened the mass communication dialog
    When User selects "<frequency>" scheduling option
    And User confirms the scheduling
    Then System creates recurring task with correct "<frequency>" interval
    And Price images are sent according to the schedule
    
Examples:
    | frequency  |
    | daily      |
    | weekly     |
    | monthly    |

@p2 @positive
Scenario: Verify contact filtering for scheduled sending
    Given Contacts are filtered by status "Interested"
    And User selects all filtered contacts
    When User schedules price image sending for these contacts
    Then Only contacts with "Interested" status receive the price images
    And Contacts with other statuses do not receive the messages

@p3 @positive
Scenario: Verify SIM card selection for scheduled sending
    Given Multiple SIM cards are available in system settings
    And User is scheduling price image sending
    When User selects specific SIM card for the scheduled task
    Then All scheduled messages are sent using the selected SIM card
    And System logs confirm correct SIM card usage

@p2 @positive
Scenario: Verify scheduled sending with different messenger types
    Given User has contacts with different messenger availability
    When User schedules price image sending for all selected contacts
    Then System automatically detects appropriate messenger for each contact
    And Images are sent via correct messenger for each contact
    And Unavailable contacts are logged with "Messenger not defined" status

@p3 @positive
Scenario: Verify system behavior when prices change before scheduled sending
    Given Price image sending is scheduled for tomorrow
    When Prices are updated in the system before sending time
    Then System uses most current prices when generating the image
    And Sent image contains updated price information

@p2 @negative
Scenario: Attempt to schedule during system maintenance window
    Given System has scheduled maintenance at 08:00-09:00 AM
    When User tries to schedule price sending for 08:30 AM
    Then System displays warning about maintenance window
    And Suggests alternative time outside maintenance period
