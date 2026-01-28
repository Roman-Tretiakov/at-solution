@JN @MenoraTrading @CampaignOrchestratorV2 @MessageSend @GUI @SO-7
Feature: Message Send Processing via GUI
  As a campaign manager
  I want to monitor and manage message sends
  So that I can track delivery and handle failures

Background:
	Given User is authenticated as Campaign Manager
	And Campaign "Test Campaign" exists in RUNNING status

@p1 @positive @smoke
Scenario: View message sends for campaign
	Given Campaign has 10 message sends
	When User opens campaign details
	And User clicks "View Sends" tab
	Then List of 10 message sends is displayed
	And Each send shows phone number, status, and timestamps

@p1 @positive
Scenario: View send attempt history
	Given Message send "send-001" has 2 retry attempts
	When User clicks on send "send-001"
	And User opens "Attempts" section
	Then 2 attempts are displayed with following data
	| attempt | result  | timestamp | error     |
	|       1 | FAILED  | displayed | displayed |
	|       2 | SUCCESS | displayed | -         |

@p1 @positive
Scenario: Requeue failed send
	Given Message send "send-002" is in FAILED status
	When User selects send "send-002"
	And User clicks "Requeue" button
	And User confirms requeue
	Then Send status changes to "SCHEDULED"
	And Send is added back to queue
	And Success notification is displayed

@p2 @positive
Scenario: View send decision explanation
	Given Message send "send-003" was reassigned to different account
	When User clicks "Explain" button for send "send-003"
	Then Decision trail modal is displayed showing
	| event              | reason    |
	| Account selected   | displayed |
	| Send failed        | displayed |
	| Account reassigned | displayed |

@p1 @positive
Scenario: Filter sends by status
	Given Campaign has sends in multiple statuses
	When User selects filter "Status: DELIVERED"
	Then Only sends with DELIVERED status are displayed
	And Send count is updated

#Phone Number Conflict Detection
@p1 @positive @smoke
Scenario: Detect conflict when scheduling campaign with duplicate phone number on same channel
	Given Active campaign "Campaign A" targets phone "+380501234567" on Telegram
	And New campaign "Campaign B" targets phone "+380501234567" on Telegram
	When User tries to schedule "Campaign B"
	Then Conflict warning is displayed
	And Warning shows "1 phone number already in active Telegram campaign"
	And Conflicting campaign "Campaign A" is listed

@p1 @positive
Scenario: No conflict when same phone on different channels
	Given Active campaign "Campaign A" targets phone "+380501234567" on Telegram
	And New campaign "Campaign B" targets phone "+380501234567" on Viber
	When User schedules "Campaign B"
	Then Campaign is scheduled successfully
	And No conflict warnings are shown

@p1 @positive
Scenario: No conflict when previous campaign is completed
	Given Completed campaign "Campaign A" targeted phone "+380501234567" on Telegram
	And New campaign "Campaign B" targets phone "+380501234567" on Telegram
	When User schedules "Campaign B"
	Then Campaign is scheduled successfully
	And No conflict warnings are shown

@p2 @positive
Scenario: View detailed conflict information
	Given Multiple campaigns have conflicts with 5 phone numbers
	When User clicks "View Conflicts" button
	Then Conflict modal shows 5 phones grouped with their conflicting campaigns
	And Each conflict shows campaign name, status, and scheduled time

