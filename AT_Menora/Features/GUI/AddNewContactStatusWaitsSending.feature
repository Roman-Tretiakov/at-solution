@JN @MenoraTrading @AddNewContactStatusWaitsSending @MEN-9283
Feature: Add New Contact Status "Waits Sending"
       As a campaign manager
       I want to see which contacts are queued for sending but haven't received messages yet
       So that I can track the progress of mass sending campaigns more accurately

@p1 @positive @smoke
Scenario: Set contact status to "Waits Sending" when added to sending queue
    Given Mass sending campaign is initiated for selected contacts
    When System adds contacts to sending queue
    Then Each contact's status changes to "Waits Sending"
    And Status is visible in "Status" column on Contacts page
    And Timestamp of status change is recorded

@p1 @positive
Scenario: Automatically update status to "Processing" after successful message delivery
    Given Contact has status "Waits Sending" in sending queue
    When System successfully delivers message to contact's messenger
    Then Contact status automatically changes to "Processing"
    And Delivery timestamp is recorded
    And Status transition is logged in system

@p2 @positive
Scenario: Display "Waits Sending" status in Contacts table
    Given Multiple contacts have different statuses in system
    When User views Contacts page
    Then "Waits Sending" status appears in Status column
    And It is visually distinct from other statuses
    And Can be filtered like other status values

@p2 @positive
Scenario: Filter contacts by "Waits Sending" status
    Given Contacts with various statuses including "Waits Sending"
    When User applies status filter for "Waits Sending"
    Then Only contacts awaiting message delivery are displayed
    And Filter works correctly with other filter combinations
    And Count of waiting contacts is shown

@p3 @positive
Scenario: Handle status transition failures during sending
    Given Contact has status "Waits Sending"
    When Message delivery fails after multiple attempts
    Then Status may transition to "Failed" instead of "Processing"
    And Failure reason is logged
    And Contact can be retried or excluded from campaign

@p2 @positive
Scenario: Bulk status update for multiple contacts in campaign
    Given Mass sending campaign with 500 contacts
    When Campaign starts
    Then All 500 contacts receive "Waits Sending" status simultaneously
    And System handles bulk status updates efficiently
    And No contacts are missed in status assignment

@p3 @positive
Scenario: Status persistence during system restart
    Given Contacts have "Waits Sending" status in active campaign
    When System undergoes restart or maintenance
    Then After recovery, contacts retain "Waits Sending" status
    And Campaign can resume from correct state
    And No status corruption occurs

@p2 @negative
Scenario: Prevent manual status change to "Waits Sending"
    Given User tries to manually set contact status
    When User attempts to select "Waits Sending" from status dropdown
    Then Option is disabled or hidden in manual selection
    And System shows message "This status is system-managed"
    And Only system can assign "Waits Sending" status

@p3 @positive
Scenario: Integration with existing status workflow
    Given Contact goes through complete status lifecycle
    When Participating in mass sending campaign
    Then Status transitions follow sequence:
        | Previous Status    | New Status       | Trigger               |
        | Any status         | Waits Sending    | Added to send queue   |
        | Waits Sending      | Processing       | Message delivered     |
        | Processing         | Ready for agent  | Bot completes dialog  |
    And No conflicts with existing status logic

@p2 @positive
Scenario: Real-time status updates during campaign progress
    Given Mass sending campaign in progress
    When User monitors Contacts page in real-time
    Then Status changes from "Waits Sending" to "Processing" are visible
    And Progress can be tracked as contacts move through pipeline
    And Dashboard updates without page refresh

@p3 @positive
Scenario: "Waits Sending" status in analytics and reporting
    Given Contacts with "Waits Sending" status exist
    When User views analytics reports
    Then "Waits Sending" appears as distinct category in:
        | Report Type          | Included |
        | Status distribution  | Yes      |
        | Campaign progress    | Yes      |
        | Performance metrics  | Yes      |
    And Historical data includes this status

@p2 @negative
Scenario: Handle message delivery timeout for "Waits Sending" contacts
    Given Contact has been "Waits Sending" for extended period (e.g., 24 hours)
    When System detects timeout condition
    Then Status may be updated to reflect delivery issue
    And Alert is generated for campaign manager
    And Contact may be retried or marked as failed

@p3 @positive
Scenario: Concurrent mass sending campaigns status management
    Given Multiple mass sending campaigns running simultaneously
    When Contacts are added to different campaigns
    Then Each contact's "Waits Sending" status is campaign-aware
    And Status transitions correctly for each campaign independently
    And No cross-campaign status interference occurs