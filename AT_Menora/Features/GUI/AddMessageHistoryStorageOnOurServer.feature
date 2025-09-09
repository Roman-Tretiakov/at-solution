@JN @MenoraTrading @AddMessageHistoryStorageOnOurServer @MEN-317
Feature: Add message history storage on our server
       As a system administrator
       I want to store message history between clients and bot/agents on our server
       So that we can maintain complete conversation records and ensure data integrity

@p1 @positive @smoke
Scenario: Store new message in history via API
    Given Message history database is accessible
    When POST request is made to /api/messages with valid payload:
        | Field         | Value                     |
        | contactId     | "contact-123"            |
        | messengerType | "Telegram"               |
        | senderType    | "bot"                    |
        | message       | "Hello, how can I help?" |
        | timestamp     | "2024-01-15T10:30:00Z"   |
    Then System returns 201 Created status
    And Message is stored in separate message history database
    And Response contains generated message ID

@p1 @positive
Scenario: Retrieve message history for specific contact via API
    Given Multiple messages exist for contact "contact-123"
    When GET request is made to /api/messages/contact-123
    Then System returns 200 OK status
    And Response contains array of all messages for this contact
    And Each message contains complete information:
        | Field         | Present |
        | id            | Yes     |
        | contactId     | Yes     |
        | messengerType | Yes     |
        | senderType    | Yes     |
        | message       | Yes     |
        | timestamp     | Yes     |
        | createdAt     | Yes     |

@p2 @positive
Scenario: Filter message history by date range via API
    Given Messages exist from different dates for contact "contact-123"
    When GET request is made to /api/messages/contact-123?from=2024-01-01&to=2024-01-31
    Then System returns only messages within specified date range
    And Response includes proper pagination metadata if needed

@p3 @positive
Scenario: Filter message history by messenger type via API
    Given Messages exist for different messengers for contact "contact-123"
    When GET request is made to /api/messages/contact-123?messenger=Telegram
    Then System returns only Telegram messages
    And Excludes messages from Viber and WhatsApp

@p2 @positive
Scenario: Update message content via API (if supported)
    Given Message with ID "msg-456" exists in database
    When PUT request is made to /api/messages/msg-456 with updated content
    Then System returns 200 OK status
    And Message content is updated in database
    And Updated timestamp is modified
    And Original created timestamp remains unchanged

@p1 @negative
Scenario: Attempt to create message with invalid data via API
    When POST request is made to /api/messages with invalid payload:
        | Field         | Value |
        | contactId     | ""    |
        | messengerType | "InvalidMessenger" |
    Then System returns 400 Bad Request status
    And Error message indicates validation failures
    And No message is stored in database

@p2 @negative
Scenario: Attempt to retrieve non-existent message via API
    When GET request is made to /api/messages/non-existent-id
    Then System returns 404 Not Found status
    And Error message indicates message not found

@p3 @negative
Scenario: Attempt to update non-existent message via API
    When PUT request is made to /api/messages/non-existent-id
    Then System returns 404 Not Found status
    And Error message indicates message not found

@p2 @positive
Scenario: Delete message from history via API (if required)
    Given Message with ID "msg-456" exists in database
    When DELETE request is made to /api/messages/msg-456
    Then System returns 204 No Content status
    And Message is removed from database
    And Subsequent GET requests return 404 for this ID

@p3 @positive
Scenario: Bulk message retrieval with pagination via API
    Given 150 messages exist for contact "contact-123"
    When GET request is made to /api/messages/contact-123?page=2&limit=50
    Then System returns messages 51-100
    And Response includes pagination headers:
        | Header          | Description            |
        | X-Total-Count   | 150                   |
        | X-Total-Pages   | 3                     |
        | X-Current-Page  | 2                     |

@p2 @positive
Scenario: Search within message history via API
    Given Messages contain various keywords for contact "contact-123"
    When GET request is made to /api/messages/contact-123?search=price
    Then System returns only messages containing "price" keyword
    And Search is case-insensitive
    And Results include partial matches