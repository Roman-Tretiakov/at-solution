@JN @MenoraTrading @Contacts @MEN-249
Feature: Bulk Messaging UI Implementation
    As a marketing manager
    I want to send messages to multiple contacts at once
    So that I can efficiently communicate with potential business partners

@p1 @positive @smoke
Scenario: Successfully open bulk messaging modal with valid contacts selected
	Given User is on the Contacts page
	And User has selected 3 contacts with valid phone numbers
	When User clicks "Start Bulk Messaging" button
	Then Bulk messaging modal window appears containing:
	| element            | state     |
	| Messenger dropdown | enabled   |
	| SIM card dropdown  | enabled   |
	| Send button        | disabled  |
	| Contact counter    | shows "3" |

@p1 @positive @smoke
Scenario: Complete bulk messaging with valid parameters
	Given Bulk messaging modal is open with 5 contacts selected
	When User selects:
	| field     | value      |
	| Messenger | Telegram   |
	| SIM card  | SIM-123456 |
	And User clicks "Send" button
	Then System makes API request with payload:
	| field          | contains          |
	| contact_ids    | array of 5 IDs    |
	| messenger_type | "telegram"        |
	| sim_card_id    | "SIM-123456"      |
	| user_id        | current user UUID |
	And System displays "Messages sent successfully" notification
	And Modal closes automatically
	And Contact statuses change to "Processing"

@p2 @positive
Scenario: Verify SIM card dropdown shows only active SIMs for selected messenger
	Given Bulk messaging modal is open
	And User selects "WhatsApp" as messenger
	Then SIM card dropdown shows only SIMs registered for WhatsApp
	And Each SIM card displays:
	| property     | visible |
	| Phone number | yes     |
	| Carrier      | yes     |
	| Status       | yes     |

@p2 @negative
Scenario: Attempt bulk messaging without required fields
	Given Bulk messaging modal is open with contacts selected
	When User clicks "Send" without selecting:
	| field     |
	| Messenger |
	| SIM card  |
	Then "Send" button remains disabled
	And System displays inline errors:
	| field     | error message               |
	| Messenger | "Please select a messenger" |
	| SIM card  | "Please select a SIM card"  |

@p2 @negative
Scenario: Handle API error during bulk messaging
	Given Bulk messaging modal is open with valid selections
	When API returns 500 error
	Then System displays "Failed to send messages" error
	And Modal remains open with selections preserved
	And "Send" button becomes active again

@p3 @positive
Scenario: Verify contact selection counter updates correctly
	Given User selects 10 contacts
	And Opens bulk messaging modal
	When User deselects 2 contacts from main table
	Then Contact counter updates from "10" to "8"
	And Send button remains enabled if other conditions met

@p3 @positive
Scenario: Verify message status indicators after bulk send
	Given Bulk messaging was successfully sent to 3 contacts
	When User returns to Contacts page
	Then Each contact shows status indicator:
	| element                   | state                      |
	| Messenger icon            | matches selected messenger |
	| Phone number highlight    | colored by status          |
	| "Processing" status label | visible                    |

@p3 @positive
Scenario: Verify UI state during message sending
	Given Bulk messaging modal with valid selections
	When User clicks "Send"
	Then UI enters loading state:
	| element        | state         |
	| Send button    | shows spinner |
	| All inputs     | disabled      |
	| Close button   | disabled      |
	| Status message | "Sending..."  |
