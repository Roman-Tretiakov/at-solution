@JN @MenorahCommunity @ChatEndEvent @MEN-9269
Feature: [Menorah community] Chat End Event
       As an AskMe system administrator
       I want to send webhook notification when agent finishes conversation
       So that external systems are notified about conversation completion and AI model can resume communication

@p1 @positive @smoke
Scenario: Send webhook when agent finishes conversation
	Given Active conversation between User and Agent in AskMe system
	And Conversation ID "23a2c0a5-2df2-4d3a-b441-573f6c09adea" exists
	And Channel ID "631c6a11-6648-4d0e-9562-a1ec84bb5cf0" is configured
	When Agent clicks "Finish" button to end conversation
	Then System sends POST request to webhook URL:
	| Parameter | Value                                                                                    |
	| URL       | https://test-api.menorahcommunity.ai/askme/23a2c0a5-2df2-4d3a-b441-573f6c09adea/messages |
	| Method    | POST                                                                                     |
	And Payload contains correct data structure:
	| Field          | Value                                  |
	| Text           | "CONVERSATION_CLOSED"                  |
	| ConversationId | "23a2c0a5-2df2-4d3a-b441-573f6c09adea" |
	| ChannelID      | "631c6a11-6648-4d0e-9562-a1ec84bb5cf0" |
	| Type           | 7                                      |
	| Content        | "CONVERSATION_CLOSED"                  |
	| ContentType    | "CloseRoom"                            |

@p1 @positive
Scenario: Verify webhook payload data integrity
	Given Agent finishes conversation at specific time
	When Webhook is sent
	Then Payload contains accurate timestamps:
	| Field     | Format        | Example              |
	| Time      | RFC3339 (UTC) | 2025-10-20T17:15:15Z |
	| Timestamp | RFC3339 (UTC) | 2025-10-20T17:15:15Z |
	And Time and Timestamp fields match exactly
	And ID field is set to 0 as specified

@p2 @positive
Scenario: Conversation returns to AI model after finish
	Given Agent has finished conversation with User
	When Webhook is successfully sent
	Then Communication with User automatically resumes with AI model
	And Agent is no longer involved in the conversation
	And Conversation status is updated to "Completed"

@p2 @negative
Scenario: Handle webhook endpoint unavailability
	Given Agent clicks "Finish" button
	When Webhook endpoint https://test-api.menorahcommunity.ai is unavailable
	Then System implements retry mechanism (3 attempts with exponential backoff)
	And Conversation completion is logged as "pending webhook"
	And Agent sees appropriate warning message

@p2 @positive
Scenario: Webhook security and authentication
	Given Webhook request is being sent
	When Examining request headers
	Then System includes proper authentication:
	| Header        | Required |
	| Authorization | Yes      |
	| Content-Type  | Yes      |
	| User-Agent    | Yes      |
	And Sensitive data is not exposed in logs

@p2 @negative
Scenario: Finish conversation with invalid ConversationId
	Given Conversation with invalid or non-existent ID
	When Agent attempts to finish conversation
	Then System validates ConversationId existence
	And Prevents webhook sending for invalid conversations
	And Shows error "Invalid conversation" to agent

@p3 @positive
Scenario: Webhook delivery confirmation and logging
	Given Webhook is sent to external endpoint
	When Endpoint responds with status code
	Then System logs delivery status:
	| Status Code | Action                |
	| 200-299     | Log as "delivered"    |
	| 400-499     | Log as "client error" |
	| 500-599     | Log as "server error" |
	And Retry logic follows appropriate status codes

@p2 @positive
Scenario: Conversation state transition after finish
	Given Active conversation with status "In Progress"
	When Agent finishes conversation and webhook is sent
	Then Conversation status changes to "Completed"
	And Conversation is archived appropriately
	And User can start new conversation with AI model

@p3 @positive
Scenario: Webhook payload validation before sending
	Given Webhook data is prepared for sending
	When System validates payload
	Then All required fields are present and valid:
	| Field          | Required | Validation              |
	| ConversationId | Yes      | UUID format             |
	| ChannelID      | Yes      | UUID format             |
	| Type           | Yes      | Must be 7               |
	| Time           | Yes      | Valid RFC3339 timestamp |
	| ContentType    | Yes      | Must be "CloseRoom"     |
	And Invalid payloads are rejected before sending