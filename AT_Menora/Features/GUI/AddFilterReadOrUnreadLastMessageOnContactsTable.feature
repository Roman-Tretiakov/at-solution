@JN @MenoraTrading @Contacts @MEN-250
Feature: Filter Contacts by Message Read Status
    As a sales manager
    I want to filter contacts by message read status
    So that I can prioritize follow-ups based on engagement

@p1 @positive @smoke
Scenario: Filter contacts with read messages using "Is Read" condition
    Given Contacts table contains:
        | Name       | Read msg |
        | Contact A  | read     |
        | Contact B  | unknown  |
    When User applies filter:
        | Field       | Condition | Value |
        | Read msg    | Is        | Read  |
    Then Only "Contact A" is displayed
    And Table header shows "1 item" count

@p1 @positive @smoke
Scenario: Filter contacts with unread messages using "Is not Read" condition
    Given Contacts table contains:
        | Name       | Read msg |
        | Contact A  | read     |
        | Contact B  | unknown  |
    When User applies filter:
        | Field       | Condition | Value   |
        | Read msg    | Is not    | Read    |
    Then Only "Contact B" is displayed
    And Filter pill shows "Read msg: Is not Read"

@p2 @positive
Scenario: Filter contacts with empty read status using "Is empty" condition
    Given Contacts table contains:
        | Name       | Read msg |
        | Contact A  | read     |
        | Contact B  |          |
    When User applies filter:
        | Field       | Condition |
        | Read msg    | Is empty  |
    Then Only "Contact B" is displayed
    And Status column shows empty for all results

@p2 @positive
Scenario: Combine read status filter with other filters
    Given Contacts table with various statuses and read states
    When User applies filters:
        | Field       | Condition | Value     |
        | Read msg    | Is        | Read      |
        | Status      | Is        | Processing|
    Then Only Processing contacts with read messages shown
    And Filter pills show both conditions

@p2 @negative
Scenario: Attempt filter with invalid combination
    Given Filter dialog is open
    When User selects:
        | Field       | Condition   | Value |
        | Read msg    | Is empty    | Read  |
    Then "Apply" button is disabled
    And Error shows "Cannot combine 'Is empty' with value"

@p3 @positive
Scenario: Verify filter persistence after page refresh
    Given Active filter "Read msg: Is not Read"
    When User refreshes page
    Then Filter remains active
    And Filtered results are identical
    And Filter pill is visible

@p3 @positive
Scenario: Verify filter works with pagination
    Given 50 contacts matching "Read msg: Is Read"
    And Table pagination set to 20 items per page
    When User applies filter
    Then Table shows:
        | Page | Item count |
        | 1    | 20         |
        | 2    | 20         |
        | 3    | 10         |
    And Total count shows "50 items"

@p3 @positive
Scenario: Clear read status filter
    Given Active filter "Read msg: Is unknown"
    When User clicks filter pill "×" icon
    Then All contacts are displayed
    And Filter controls reset to default
    And No filter pills remain