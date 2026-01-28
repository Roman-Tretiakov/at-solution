@JN @MenoraTrading @CampaignOrchestratorV2 @MessageSend @API @SO-7
Feature: Message Send Processing via API
  As a system integrator
  I want to manage message sends through API
  So that I can automate send monitoring and recovery

Background:
	Given API is accessible at base URL
	And Valid JWT token is obtained

@p1 @positive @smoke
Scenario: Get message sends for campaign
	Given Campaign "camp-uuid-001" has 20 message sends
	When GET request is sent to "/campaigns/camp-uuid-001/sends"
	Then Response status code is 200
	And Response contains array of 20 sends
	And Each send has required fields
	| field         |
	| uuid          |
	| phoneNumberId |
	| status        |
	| scheduledAt   |
	| attemptCount  |

@p1 @positive
Scenario: Get send details with attempts
	Given Message send "send-uuid-001" has 3 attempts
	When GET request is sent to "/sends/send-uuid-001"
	Then Response status code is 200
	And Response contains "attempts" array with 3 items
	And Each attempt shows result, error, and timestamp

@p1 @positive
Scenario: Requeue failed send via API
	Given Message send "send-uuid-002" is in FAILED status
	When POST request is sent to "/sends/send-uuid-002/requeue"
	Then Response status code is 200
	And Response field "status" equals "SCHEDULED"
	And Database shows send back in queue

@p1 @positive
Scenario: Get send decision explanation
	Given Message send "send-uuid-003" was reassigned
	When GET request is sent to "/sends/send-uuid-003/explain"
	Then Response status code is 200
	And Response contains "decisionTimeline" array
	And Timeline shows account selection and reassignment events

@p2 @negative
Scenario: Cannot requeue non-failed send
	Given Message send "send-uuid-004" is in SENT status
	When POST request is sent to "/sends/send-uuid-004/requeue"
	Then Response status code is 400
	And Response error code is "SEND_NOT_REQUEUE_ELIGIBLE"

@p1 @positive @smoke
Scenario: Validate campaign with phone number conflicts
	Given Active campaign targets phone "1001" on TELEGRAM_CLIENT
	When POST request is sent to "/campaigns/new-camp-001/validate" with body
		"""
		{
		  "targetPhoneNumbers": [1001, 1002],
		  "channel": "TELEGRAM_CLIENT"
		}
		"""
	Then Response status code is 200
	And Response field "valid" equals false
	And Response "conflicts" array contains 1 conflict for phone 1001

@p1 @positive
Scenario: No conflicts detected for different channels
	Given Active campaign targets phone "1001" on TELEGRAM_CLIENT
	When POST request is sent to "/campaigns/new-camp-002/validate" with body
		"""
		{
		  "targetPhoneNumbers": [1001],
		  "channel": "VIBER_CLIENT"
		}
		"""
	Then Response status code is 200
	And Response field "valid" equals true
	And Response "conflicts" array is empty

@p1 @positive
Scenario: Multiple phones with conflicts grouped correctly
	Given Active campaigns target phones "1001, 1002" on TELEGRAM_CLIENT
	When POST request is sent to "/campaigns/new-camp-003/validate" with body
		"""
		{
		  "targetPhoneNumbers": [1001, 1002, 1003],
		  "channel": "TELEGRAM_CLIENT"
		}
		"""
	Then Response status code is 200
	And Response "conflicts" array has 2 items
	And Each conflict shows phone number and conflicting campaigns


