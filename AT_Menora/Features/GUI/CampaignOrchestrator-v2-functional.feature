@JN @MenoraTrading @CampaignOrchestratorV2 @GUI @SO-7
Feature: Campaign Management via GUI
  As an authorized user of Menora-Trading system
  I want to manage campaigns through web interface
  So that I can orchestrate multi-channel messaging

Background:
	Given User is authenticated in the system
	And User has role "Admin"

# Campaign Management
@p1 @positive @smoke
Scenario: Create new campaign in draft status
	Given User navigates to Campaigns page
	When User clicks "Create Campaign" button
	And User fills campaign form with following data
	| field            | value                |
	| name             | Test Campaign 1      |
	| channel          | TELEGRAM_CLIENT      |
	| message template | Hello {{firstName}}! |
	| priority         | MEDIUM               |
	And User clicks "Save as Draft" button
	Then Campaign is created successfully
	And Campaign status is "DRAFT"
	And Success notification is displayed

@p1 @positive @smoke
Scenario: Schedule campaign with recipients
	Given Campaign "Test Campaign 1" exists in DRAFT status
	And Campaign has 10 target phone numbers added
	When User opens campaign details
	And User clicks "Schedule" button
	And User selects schedule date "tomorrow 10:00"
	And User confirms scheduling
	Then Campaign status changes to "SCHEDULED"
	And Estimated completion time is displayed
	And Campaign appears in scheduled campaigns list

@p1 @positive @smoke
Scenario: Start campaign immediately
	Given Campaign "Test Campaign 1" exists in DRAFT status
	And Campaign has 5 target phone numbers added
	When User clicks "Start Now" button
	And User confirms immediate start
	Then Campaign status changes to "RUNNING"
	And Message sends are created with status "PENDING"
	And Campaign progress counter starts updating

@p1 @positive
Scenario: Pause running campaign
	Given Campaign "Test Campaign 1" is in RUNNING status
	And Campaign has 3 sends in PENDING status
	When User clicks "Pause" button
	And User confirms pause
	Then Campaign status changes to "PAUSED"
	And All PENDING sends remain in PENDING status
	And Pause notification is displayed

@p1 @positive
Scenario: Resume paused campaign
	Given Campaign "Test Campaign 1" is in PAUSED status
	When User clicks "Resume" button
	And User confirms resume
	Then Campaign status changes to "RUNNING"
	And Message processing resumes
	And Resume notification is displayed

@p1 @positive
Scenario: Cancel campaign
	Given Campaign "Test Campaign 1" is in RUNNING status
	When User clicks "Cancel" button
	And User enters cancellation reason "Testing completed"
	And User confirms cancellation
	Then Campaign status changes to "CANCELLED"
	And All PENDING sends are marked as CANCELLED
	And Cancellation reason is logged in audit trail

@p2 @negative
Scenario: Cannot schedule campaign without recipients
	Given Campaign "Empty Campaign" exists in DRAFT status
	And Campaign has 0 target phone numbers
	When User tries to schedule campaign
	Then Error message "No recipients specified" is displayed
	And Campaign remains in DRAFT status

@p2 @negative
Scenario: Cannot start cancelled campaign
	Given Campaign "Test Campaign 1" is in CANCELLED status
	When User tries to start campaign
	Then Error message "Cannot start cancelled campaign" is displayed
	And Campaign remains in CANCELLED status

@p1 @positive
Scenario: View campaign capacity forecast
	Given Campaign "Large Campaign" exists in DRAFT status
	And Campaign has 1000 target phone numbers
	When User clicks "Preview Schedule" button
	Then Forecast modal is displayed with following data
	| field                | value     |
	| Total recipients     |      1000 |
	| Estimated duration   | displayed |
	| Estimated completion | displayed |
	| Healthy accounts     | displayed |
	| Bottlenecks          | displayed |
	| Recommendations      | displayed |