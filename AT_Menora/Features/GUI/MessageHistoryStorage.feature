@JN @MenoraTrading @AddMessageHistoryStorageOnOurServer @MessageHistoryStorage @MEN-317 @MEN-446
Feature: Add message history storage on our server
       As a system administrator
       I want to store message history between clients and bot/agents on our server
       So that we can maintain complete conversation records and ensure data integrity

@p1 @positive @Api
Scenario: Retrieve message history for specific phone number via API
	Given Multiple messages exist for phone number "123"
	When GET request is made to /api/v1/history/123
	Then System returns 200 OK status
	And Response contains array of all messages for this phone number
	And Each message contains complete information:
	| Field          | Present |
	| conversationId | Yes     |
	| contactId      | Yes     |
	| messengerType  | Yes     |
	| senderType     | Yes     |
	| message        | Yes     |
	| timestamp      | Yes     |
	| createdAt      | Yes     |

@p2 @positive @Api
Scenario Outline: Filter message history by date range via API
	Given Messages exist from different dates for phone number "123"
	When GET request is made to /api/v1/history/123?from=<startDate>&to=<endDate>
	Then System returns 200 OK status
	And System returns only messages within specified date range
	And Response includes proper pagination metadata if needed
Examples:
	| startDate            | endDate              |
	| 2025-01-01T00:00:00Z | 2025-01-31T23:59:59Z |
	| 2025-02-01T00:00:00Z | 2025-02-01T00:00:00Z |

@p3 @positive @Api
Scenario Outline: Filter message history by messenger type via API
	Given Messages exist for different messengers for phone number "123"
	When GET request is made to /api/v1/history/123?messenger=<messenger>
	Then System returns 200 OK status
	And System returns only <messenger> messages
	And Excludes messages from Viber and WhatsApp
Examples:
	| messenger |
	| telegram  |
	| viber     |
	| whatsapp  |

@p1 @negative @Api
Scenario: Attempt to create message with invalid data via API
	When POST request is made to /api/v1/messages with invalid payload:
	| Field         | Value    |
	| contactId     | ""       |
	| messengerType | "TikTok" |
	Then System returns 400 Bad Request status
	And Error message indicates validation failures

@p2 @negative @Api
Scenario: Attempt to retrieve non-existent message via API
	When GET request is made to /api/v1/history/<phoneId>
	| phoneId |
	| 12345   |
	Then System returns 404 Not Found status
	And Error message indicates message not found

@p3 @positive @Gui
Scenario: Bulk message retrieval with pagination via API
	Given Exist dialog for phone number "123"
	When GET request is made to /api/v1/history/123 with payload
	| Parameter | Value |
	| skip      | 0     |
	| take      | 40    |
	Then 0-40 messages for this phone number is displayed

@p1 @positive @smoke @Gui
Scenario: Store complete message history from Telegram bot
	Given Customer is chatting with Telegram bot
	When Bot sends message to customer
	Then System stores message in our database with details:
	| Field      | Description       |
	| message_id | Unique identifier |
	| sender     | "bot"             |
	| receiver   | customer_id       |
	| content    | Message text      |
	| timestamp  | Current time      |
	| messenger  | "Telegram"        |
	And Message is immediately available in dashboard

@p2 @positive @Gui
Scenario: Group related customer messages into single tern entity
	Given Customer sends multiple related messages:
	| Message  | Timestamp |
	| "Hello"  | 10:00:00  |
	| "I need" | 10:00:02  |
	| "help"   | 10:00:03  |
	When 5-second pause occurs after last message
	Then System groups messages into single tern entity:
	| Field         | Value                       |
	| entity_id     | Unique group identifier     |
	| messages      | ["Hello", "I need", "help"] |
	| combined_text | "Hello I need help"         |
	| message_count | 3                           |
	And Tern entity is sent to LLM as single request

@p2 @positive @Gui
Scenario: Send tern entity to LLM after 5-second pause
	Given Customer is typing multiple messages
	When Last message is received and 5 seconds pass without new messages
	Then System creates tern entity from all pending messages
	And Sends combined text to LLM for processing
	And LLM receives single coherent request instead of multiple fragments

@p3 @positive @Gui
Scenario: Handle overlapping message groups correctly
	Given Customer sends message sequence:
	| Message          | Timestamp |
	| "Question about" | 10:00:00  |
	| "prices for"     | 10:00:01  |
	| "wheat"          | 10:00:02  |
	| [5-second pause] |           |
	| "Also need"      | 10:00:08  |
	| "corn prices"    | 10:00:09  |
	When System processes messages
	Then Creates two separate tern entities:
	| Entity | Messages                                  |
	| 1      | ["Question about", "prices for", "wheat"] |
	| 2      | ["Also need", "corn prices"]              |
	And Each entity is sent to LLM separately

@p2 @positive @Gui
Scenario: Display both individual messages and tern entities in history
	Given Customer messages were grouped into tern entity
	When User views conversation history
	Then System displays:
	| View Option         | Available |
	| Individual messages | Yes       |
	| Tern entities       | Yes       |
	| Combined view       | Yes       |
	And User can toggle between different display modes

@p3 @positive @Gui
Scenario: Preserve message context in tern entities
	Given Customer sends related messages with different intents
	When System creates tern entity
	Then Context and meaning are preserved in combined text
	And LLM receives complete thought rather than fragments
	And Response quality is improved due to better context

@p2 @negative @Gui
Scenario: Handle single messages as tern entities
	Given Customer sends only one message
	When 5-second pause occurs
	Then System creates tern entity with single message
	And Sends it to LLM normally
	And No grouping logic errors occur

@p3 @positive @Gui
Scenario: Real-time message monitoring for pause detection
	Given System is monitoring customer message stream
	When New message is received
	Then System starts/resets 5-second timer
	And Timer accurately detects pauses between messages
	And No false triggers occur during normal typing

@p2 @positive @Gui
Scenario: Tern entity metadata storage
    Given Messages are grouped into tern entity
    When System stores tern entity
    Then Database includes metadata:
        | Field             | Stored |
        | original_messages | Yes    |
        | message_count     | Yes    |
        | time_range        | Yes    |
        | combined_hash     | Yes    |
    And Individual messages retain reference to tern entity

@p3 @positive @Gui
Scenario: Handle rapid message bursts with proper grouping
    Given Customer sends 10 messages within 3 seconds
    When 5-second pause occurs after last message
    Then System groups all 10 messages into single tern entity
    And Combined text maintains message order
    And LLM receives complete burst as single input

@p2 @negative @Gui
Scenario: Network issues during tern processing
    Given System is creating tern entity
    When Network connectivity to LLM is lost
    Then System retries tern entity transmission
    And Preserves tern entity for later processing
    And Does not lose grouped messages

@p3 @positive @Gui
Scenario: Tern entity size limits and handling
    Given Customer sends very long message sequence (50+ messages)
    When System creates tern entity
    Then System enforces reasonable size limits
    And Splits extremely long sequences into multiple tern entities
    And Maintains logical grouping boundaries

@p2 @positive @Gui
Scenario: Message editing within tern entity context
    Given Customer edits message that is part of tern entity
    When Edit is detected
    Then System updates both individual message and tern entity
    And LLM receives corrected tern entity if not yet processed
    And History reflects the edit accurately

@p3 @positive @Gui
Scenario: Cross-device message grouping
    Given Customer uses multiple devices for same conversation
    When Messages are sent from different devices
    Then System correctly groups related messages into tern entities
    And Device switching doesn't interrupt grouping logic
    And Timestamps are normalized across devices

@p2 @positive @Gui
Scenario: Tern entity processing performance
    Given High volume of customer messages
    When System processes tern entities
    Then Grouping and LLM transmission occur within 100ms
    And No performance degradation during peak loads
    And System remains responsive

@p3 @positive @Gui
Scenario: Tern entity analytics and reporting
    Given Multiple tern entities created over time
    When Analyzing conversation data
    Then System provides metrics:
        | Metric                     | Available |
        | Average messages per tern  | Yes       |
        | Tern processing time       | Yes       |
        | LLM response quality       | Yes       |
        | Grouping effectiveness     | Yes       |

@p1 @positive @Gui
Scenario: Store customer messages from Telegram account
	Given Customer sends message to bot from Telegram
	When Message is received by our system
	Then System stores message in our database with details:
	| Field      | Description       |
	| message_id | Unique identifier |
	| sender     | customer_id       |
	| receiver   | "bot"             |
	| content    | Message text      |
	| timestamp  | Current time      |
	| messenger  | "Telegram"        |
	And Message is immediately available in dashboard

@p2 @positive @Gui
Scenario: Display complete conversation history for dialog
	Given Multiple messages exist in conversation between bot and customer
	When User views conversation history in dashboard
	Then System displays all messages in chronological order
	And Each message shows:
	| Element   | Displayed |
	| Sender    | Yes       |
	| Timestamp | Yes       |
	| Content   | Yes       |
	| Messenger | Yes       |
	And Bot and customer messages are clearly distinguished

@p2 @positive @Gui
Scenario: Real-time message synchronization
	Given Active conversation between bot and customer
	When New message is sent from either side
	Then System stores message within 1 second
	And Dashboard updates in real-time without refresh
	And New message appears in conversation history

@p3 @positive @Gui
Scenario: Handle high frequency message exchange
	Given Rapid message exchange (10+ messages per minute)
	When System processes incoming messages
	Then All messages are stored without loss
	And Order of messages is preserved
	And Timestamps reflect actual sending times

@p2 @positive @Gui
Scenario: Message storage during bot downtime
	Given Bot service is temporarily unavailable
	When Customer sends messages during downtime
	Then System stores messages when bot recovers
	And All messages are preserved with correct timestamps
	And Conversation history remains complete

@p3 @positive @Gui
Scenario: Message deduplication prevention
	Given Same message is received multiple times
	When System processes duplicate messages
	Then Each message is stored only once
	And Duplicate detection prevents data redundancy
	And Unique message_id ensures no duplicates

@p2 @negative @Gui
Scenario: Handle malformed message data
	Given Message with invalid format is received
	When System attempts to store message
	Then Message is stored with error flag
	And Original data is preserved for debugging
	And System continues processing other messages

@p1 @positive @Gui
Scenario: Search and filter message history
	Given Conversation history contains multiple messages
	When User applies search filter for specific keyword
	Then System displays only messages containing keyword
	And Search works across both bot and customer messages
	And Results maintain chronological order

@p3 @positive @Gui
Scenario: Message attachment storage
	Given Customer sends message with attachment (image, file)
	When System receives message with attachment
	Then Attachment is stored in our file storage
	And Message record includes attachment reference
	And Dashboard displays attachment appropriately

@p2 @positive @Gui
Scenario: Conversation history export
	Given Complete message history exists for conversation
	When User exports conversation history
	Then System generates export with all messages
	And Export includes all message metadata
	And Format preserves conversation flow

@p3 @positive @Gui
Scenario: Message encryption and security
	Given Messages are stored in our database
	When Examining database storage
	Then Sensitive message content is encrypted
	And Only authorized systems can decrypt messages
	And Customer privacy is maintained

@p2 @negative @Gui
Scenario: Network interruption during message transmission
	Given Network connectivity issues occur
	When Messages are being transmitted to our system
	Then System implements retry mechanism
	And Messages are eventually stored when connection resumes
	And No data is lost during interruptions

@p3 @positive @Gui
Scenario: Message storage performance with large history
	Given Conversation with 10,000+ messages
	When User accesses conversation history
	Then System loads history efficiently (under 3 seconds)
	And Pagination or lazy loading is implemented
	And User can navigate entire history smoothly

@p2 @positive @Gui
Scenario: Cross-platform message consistency
	Given Customer uses multiple devices for same conversation
	When Messages are sent from different devices
	Then System maintains single conversation history
	And All messages are stored in correct order
	And Device information is tracked if available

@p3 @positive @Gui
Scenario: Message editing and deletion handling
	Given Customer edits or deletes message in Telegram
	When Edit/delete event is detected
	Then System updates stored message accordingly
	And History reflects current message state
	And Audit trail tracks changes