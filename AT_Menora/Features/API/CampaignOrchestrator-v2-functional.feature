@JN @MenoraTrading @CampaignOrchestratorV2 @API @SO-7
Feature: Campaign Management via API
  As a system integrator
  I want to manage campaigns through REST API
  So that I can automate campaign operations

Background:
	Given API is accessible at base URL
	And Valid JWT token is obtained

# Campaign Management
@p1 @positive @smoke
Scenario: Create campaign via API
	When POST request is sent to "/campaigns" with body
		"""
		{
		  "name": "API Test Campaign",
		  "channel": "TELEGRAM_CLIENT",
		  "messageTemplate": {
		    "type": "TEXT",
		    "content": "Hello {{firstName}}!",
		    "variables": ["firstName"]
		  },
		  "priority": "MEDIUM"
		}
		"""
	Then Response status code is 201
	And Response body contains field "uuid"
	And Response field "status" equals "DRAFT"
	And Campaign is created in database

@p1 @positive @smoke
Scenario: Schedule campaign via API
	Given Campaign exists with uuid "camp-uuid-001" in DRAFT status
	And Campaign has 10 recipients added
	When POST request is sent to "/campaigns/camp-uuid-001/schedule" with body
		"""
		{
		  "scheduledStartAt": "2026-02-01T10:00:00Z"
		}
		"""
	Then Response status code is 200
	And Response field "status" equals "SCHEDULED"
	And Response contains "estimatedCompletionAt" field
	And Database shows campaign status as "SCHEDULED"

@p1 @positive
Scenario: Get campaign details via API
	Given Campaign exists with uuid "camp-uuid-001"
	When GET request is sent to "/campaigns/camp-uuid-001"
	Then Response status code is 200
	And Response contains all campaign fields
	| field           |
	| uuid            |
	| name            |
	| status          |
	| channel         |
	| totalRecipients |
	| sentCount       |
	| createdAt       |

@p1 @positive
Scenario: List campaigns with filters
	Given 5 campaigns exist in different statuses
	When GET request is sent to "/campaigns?status=RUNNING&channel=TELEGRAM_CLIENT"
	Then Response status code is 200
	And Response contains only RUNNING Telegram campaigns
	And Response contains pagination metadata

@p2 @negative
Scenario: Cannot create campaign with invalid channel
	When POST request is sent to "/campaigns" with body
		"""
		{
		  "name": "Invalid Channel Campaign",
		  "channel": "INVALID_CHANNEL",
		  "messageTemplate": {"type": "TEXT", "content": "Test"}
		}
		"""
	Then Response status code is 400
	And Response contains validation error for "channel"

@p2 @negative
Scenario: Cannot schedule campaign without recipients
	Given Campaign exists with uuid "empty-camp-001" in DRAFT status
	And Campaign has 0 recipients
	When POST request is sent to "/campaigns/empty-camp-001/schedule" with body
		"""
		{
		  "scheduledStartAt": "2026-02-01T10:00:00Z"
		}
		"""
	Then Response status code is 422
	And Response error code is "NO_RECIPIENTS"

@p1 @positive
Scenario: Cancel campaign via API
	Given Campaign exists with uuid "camp-uuid-002" in RUNNING status
	When POST request is sent to "/campaigns/camp-uuid-002/cancel" with body
		"""
		{
		  "reason": "Test cancellation"
		}
		"""
	Then Response status code is 200
	And Response field "status" equals "CANCELLED"
	And Audit log contains cancellation event

