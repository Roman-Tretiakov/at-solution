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