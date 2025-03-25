@JN @MenoraTrading @Contacts @MEN-247
Feature: Track the Stop of Communication with the Bot for a Contact
    As an authorized system administrator
    I want to track when communication with a contact is stopped
    So that I can analyze user actions and system events for reporting and optimization

@p1 @positive @smoke
Scenario: Verify system records when user manually stops communication with a contact
    Given User with UUID 'user-123' is authorized in the system
    And Contact with ID 'contact-456' exists in the system with status "Processing"
    When User stops communication with contact 'contact-456' via context menu
    Then System records a stop event with following details:
        | parameter          | value                     |
        | action_type        | STOP_CONVERSATION         |
        | contact_id         | contact-456               |
        | initiator_type     | USER                      |
        | initiator_id       | user-123                  |
        | timestamp          | not null                  |
    And Response status from endpoint '/api/v1/system-action/user-123' is 200
    And Event is stored in the analytics database

@p2 @positive
Scenario: Verify system records when bot automatically stops communication due to failure
    Given Contact with ID 'contact-789' exists in the system with status "Processing"
    When Bot fails to deliver messages to contact 'contact-789' after 3 attempts
    Then System records a stop event with following details:
        | parameter          | value                     |
        | action_type        | STOP_CONVERSATION         |
        | contact_id         | contact-789               |
        | initiator_type     | SYSTEM                    |
        | initiator_id       | bot-service               |
        | timestamp          | not null                  |
    And Response status from endpoint '/api/v1/system-action/bot-service' is 200
    And Event is stored in the analytics database

@p2 @negative
Scenario: Verify system handles unauthorized stop attempt
    Given User with invalid credentials attempts to access the system
    When User tries to stop communication with any contact
    Then System returns 401 Unauthorized status
    And No stop event is recorded in the database

@p3 @positive
Scenario: Verify stop event contains correct timestamp
    Given User with UUID 'user-123' is authorized in the system
    And Contact with ID 'contact-456' exists in the system
    When User stops communication at "2025-03-25T10:30:00Z"
    Then Recorded stop event contains exact timestamp "2025-03-25T10:30:00Z"
    And Timestamp matches the server time zone

@p3 @positive
Scenario: Verify multiple stop events for the same contact
    Given Contact with ID 'contact-789' has existing stop events in the system
    When User stops communication with contact 'contact-789' again
    Then System creates new stop event with incremented event ID
    And Previous stop events remain unchanged in the database
    And Response contains new event ID in the response body
