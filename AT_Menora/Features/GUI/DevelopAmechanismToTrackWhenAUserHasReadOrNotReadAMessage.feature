@JN @MenoraTrading @Contacts @MEN-244
Feature: Message Read Status Tracking
    As a sales manager
    I want to track when contacts read my messages
    So that I can prioritize follow-ups and measure engagement

@p1 @positive @smoke
Scenario: Status updates from 'unknown' to 'read' when contact interacts with message
    Given Contact with ID 'contact-789' has sent message with status "unknown"
    When Contact opens message and enters at least one character in reply field
    Then System updates status to "read" in:
        | location               | column        |
        | Contacts page table    | "Read msg"    |
        | Message history modal  | status badge  |
    And Timestamp of read event is recorded
    And UI updates status in real-time without page refresh

@p1 @positive @smoke
Scenario: Verify read status persists after page reload
    Given Contact has read a message (status = "read")
    When User refreshes Contacts page
    Then Status remains "read" for the message
    And Timestamp remains unchanged

@p2 @positive
Scenario: Verify partial message interaction doesn't trigger read status
    Given Contact opens message but doesn't interact
    When Contact only views message content
    Then Status remains "unknown"
    And No read event is recorded in analytics

@p2 @negative
Scenario: Handle read status update failure
    Given Network connection is unstable
    When Contact meets read conditions
    Then System retries status update 3 times
    And Shows "Sync pending" indicator
    And Eventually updates status when connection restores

@p3 @positive
Scenario: Verify read status with multiple messages
    Given Contact has 3 unread messages
    When Contact interacts with second message
    Then Only second message status changes to "read"
    And Other messages remain "unknown"
    And UI highlights newly read message

@p3 @positive
Scenario: Verify read status in exported data
    Given Multiple messages have various read statuses
    When User exports contacts data
    Then CSV/Excel file contains correct "Read msg" column
    And Status values match UI ("read"/"unknown")
    And Includes last read timestamps where available

@p3 @positive
Scenario: Verify status visibility in different views
    Given Message has been read by contact
    When User views contact in:
        | view                  |
        | Default table view    |
        | Compact view          |
        | Mobile view           |
        | Filtered view        |
    Then Read status is consistently displayed as "read"
    And Status indicator is visually distinct from "unknown"
