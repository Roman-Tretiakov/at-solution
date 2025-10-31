@JN @MenoraTrading @FreezeHandling @MEN-538
Feature: Freeze Handling
       As a system administrator
       I want to properly handle Telegram account freeze states
       So that message delivery continues uninterrupted while maintaining control over SIM card management

@p1 @positive @smoke
Scenario: Prevent task assignment to frozen SIM card for new conversation
    Given SIM card "SIM-001" has status "Frozen"
    And Available SIM cards "SIM-002", "SIM-003" have status "Active"
    When User starts new conversation with contact
    Then System excludes "SIM-001" from available cards
    And Assigns task to one of active cards ("SIM-002" or "SIM-003")
    And Logs "frozen_card_skipped" event

@p1 @positive
Scenario: Automatically redistribute tasks when SIM card becomes frozen
    Given SIM card "SIM-001" has pending tasks: 15 messages
    And Available SIM cards "SIM-002", "SIM-003" have status "Active"
    When System detects "freeze_on" event for "SIM-001"
    Then All 15 pending tasks are redistributed to active cards
    And "SIM-001" status changes to "Frozen" in database and UI
    And Task redistribution is logged with details

@p2 @positive
Scenario: Display frozen status in SIM-cards settings UI
    Given SIM card "SIM-001" receives freeze event
    When User navigates to Sim-cards settings page
    Then "SIM-001" displays "Frozen" status with visual indicator
    And Frozen cards are clearly distinguishable from active ones
    And Freeze timestamp is displayed

@p1 @positive
Scenario: Manual unfreeze via UI by admin user
    Given User with "Admin" role is logged in
    And SIM card "SIM-001" has status "Frozen"
    When Admin clicks "Unfreeze" button for "SIM-001"
    Then "SIM-001" status changes to "Active"
    And Card returns to available pool for task assignment
    And Unfreeze event is logged with admin user info

@p2 @negative
Scenario: Prevent non-admin users from unfreezing SIM cards
    Given User with "Agent" role is logged in
    And SIM card "SIM-001" has status "Frozen"
    When Agent views Sim-cards settings page
    Then "Unfreeze" button is disabled or hidden
    And Agent cannot change frozen status
    And System shows "Insufficient permissions" message

@p3 @positive
Scenario: Load balancing with multiple frozen cards
    Given System has 5 SIM cards with statuses:
        | SIM ID   | Status  |
        | SIM-001  | Frozen  |
        | SIM-002  | Active  |
        | SIM-003  | Frozen  |
        | SIM-004  | Active  |
        | SIM-005  | Active  |
    When Starting mass sending to 1000 contacts
    Then System uses only active cards: SIM-002, SIM-004, SIM-005
    And Tasks are distributed evenly among available active cards
    And Frozen cards are completely excluded

@p2 @positive
Scenario: Handle freeze during mass sending campaign
    Given Mass sending campaign in progress with SIM card "SIM-001"
    And 200/500 messages already sent from "SIM-001"
    When System detects "freeze_on" event for "SIM-001"
    Then Remaining 300 messages are redistributed to other active cards
    And Campaign continues without interruption
    And Completion percentage is updated accordingly

@p3 @positive
Scenario: Freeze detection from Telegram API response
    Given System sends message via SIM card "SIM-001"
    When Telegram API returns freeze error code
    Then System immediately marks "SIM-001" as "Frozen"
    And Stops all current sending operations for this card
    And Triggers task redistribution process

@p2 @negative
Scenario: Attempt to use frozen card for manual sending
    Given SIM card "SIM-001" has status "Frozen"
    When User tries to manually select "SIM-001" for message sending
    Then System prevents selection of frozen card
    And Shows warning "SIM card is frozen, please select another card"
    And Only active cards are available in dropdown

@p3 @positive
Scenario: Task redistribution performance with large queue
    Given SIM card "SIM-001" has 10,000 pending tasks
    And System detects freeze event
    When Redistributing tasks to other active cards
    Then Process completes within 5 minutes
    And No tasks are lost during redistribution
    And System remains responsive during process

@p2 @positive
Scenario: Freeze event logging and audit trail
    Given SIM card "SIM-001" is operational
    When Freeze event occurs
    Then System logs comprehensive information:
        | Log Field          | Description                    |
        | SIM card ID        | SIM-001                        |
        | Freeze timestamp   | 2024-01-15T10:30:00Z           |
        | Trigger reason     | Telegram API error code        |
        | Pending tasks      | Count and details              |
        | Redistribution     | Target cards and task counts   |

@p3 @positive
Scenario: SIM card status recovery monitoring
    Given SIM card "SIM-001" has status "Frozen"
    When Admin performs unfreeze action
    Then System monitors card performance after unfreeze
    And Logs any subsequent issues
    And May temporarily limit sending volume for recently unfrozen cards

@p2 @negative
Scenario: All SIM cards frozen - system behavior
    Given All SIM cards in system have "Frozen" status
    When User attempts to start conversation or mass sending
    Then System prevents task creation
    And Shows alert "No active SIM cards available"
    And Suggests contacting administrator